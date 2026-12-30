package tech.kotan.boardcraft_engines

import android.app.Notification
import android.app.NotificationChannel
import android.app.NotificationManager
import android.app.Service
import android.content.ComponentName
import android.content.Context
import android.content.Intent
import android.os.Build
import android.os.IBinder
import org.json.JSONObject
import java.io.BufferedReader
import java.io.File
import java.io.IOException
import java.io.InputStreamReader
import java.io.OutputStream
import java.net.InetAddress
import java.net.InetSocketAddress
import java.net.ServerSocket
import java.net.Socket
import java.util.Locale
import java.util.concurrent.Executors
import java.util.concurrent.TimeUnit

/**
 * The engine server: runs the installed engines for BoardCraft, because
 * only this app may run programs from its own folder. It listens on
 * 127.0.0.1:47811 (this device only). A client sends one line:
 *   who        -> this app's id, then the connection closes
 *   list       -> registry.json, then the connection closes
 *   run <id>   -> "ok", then the engine's input and output are joined to
 *                 the connection until either side closes
 * BoardCraft may start the service itself (it is exported) with
 * startForegroundService and the component
 * tech.kotan.boardcraft_engines/.EngineHostService.
 * The notification has a Stop button (action STOP); a stopped or killed
 * server does not start again by itself. Stopping also ends the engines
 * that are running. With no engine running for IDLE_MINUTES the server
 * stops by itself (BoardCraft starts it again when it needs an engine).
 */
class EngineHostService : Service() {
    companion object {
        const val PORT = 47811
        const val EXTRA_PORT = "port"
        private const val CHANNEL = "engine_server"
        private const val NOTIFICATION = 1
        const val ACTION_STOP = "tech.kotan.boardcraft_engines.STOP"
        private const val IDLE_MINUTES = 10L

        /** The app's id up to v0.1.29. When it is still installed, its
         *  server holds the port, starts again by itself and has no Stop. */
        const val OLD_APP = "com.bayramkotan.boardcraft_engines"

        /** Ends the server of the old app; true when it was running. */
        fun stopOldApp(context: Context): Boolean = try {
            context.stopService(
                Intent().setComponent(ComponentName(OLD_APP, "$OLD_APP.EngineHostService"))
            )
        } catch (e: Exception) {
            false
        }
    }

    @Volatile private var server: ServerSocket? = null
    /** Off from Stop until the next start. */
    @Volatile private var wanted = false
    @Volatile private var port = PORT
    private val pool = Executors.newCachedThreadPool()

    /** Connections and engine processes now open (closed on stop). */
    private val clients = java.util.Collections.synchronizedSet(mutableSetOf<Socket>())
    private val processes = java.util.Collections.synchronizedSet(mutableSetOf<Process>())

    /** When the last engine ended (or the server started). */
    @Volatile private var lastActive = System.currentTimeMillis()
    private val idle = Executors.newSingleThreadScheduledExecutor()
    private var idleWatch: java.util.concurrent.ScheduledFuture<*>? = null

    override fun onBind(intent: Intent?): IBinder? = null

    override fun onStartCommand(intent: Intent?, flags: Int, startId: Int): Int {
        if (intent?.action == ACTION_STOP) {
            shutDown()
            return START_NOT_STICKY
        }
        startForeground(NOTIFICATION, notification())
        // A start with another port (changed in the app's settings) moves
        // the server there; running engines keep their connections.
        // A start without a port (BoardCraft starting the server) uses the
        // port saved in the app's settings.
        val asked = if (intent != null && intent.hasExtra(EXTRA_PORT)) intent.getIntExtra(EXTRA_PORT, PORT)
        else savedPort()
        if (server != null && asked != port) {
            try { server?.close() } catch (ignored: IOException) {}
            server = null
        }
        port = if (asked in 1024..65535) asked else PORT
        wanted = true
        if (server == null) startServer()
        lastActive = System.currentTimeMillis()
        if (idleWatch == null) {
            idleWatch = idle.scheduleAtFixedRate({
                val quiet = System.currentTimeMillis() - lastActive
                val minutes = idleMinutes()
                if (minutes > 0 && processes.isEmpty() && quiet > TimeUnit.MINUTES.toMillis(minutes)) {
                    android.os.Handler(mainLooper).post { shutDown() }
                }
            }, 1, 1, TimeUnit.MINUTES)
        }
        return START_NOT_STICKY
    }

    /** The port of the app's settings (prefs.json): the default unless
     *  the custom port is on. */
    private fun savedPort(): Int = try {
        val j = JSONObject(File(filesDir, "prefs.json").readText())
        val p = j.optInt("port", PORT)
        if (j.optBoolean("customPort", false) && p in 1024..65535) p else PORT
    } catch (e: Exception) {
        PORT
    }

    /** Minutes without an engine after which the server stops (prefs.json);
     *  0: it stays on. */
    private fun idleMinutes(): Long = try {
        JSONObject(File(filesDir, "prefs.json").readText())
            .optLong("serverIdle", IDLE_MINUTES).coerceIn(0, 24 * 60)
    } catch (e: Exception) {
        IDLE_MINUTES
    }

    /** Closes the port, removes the notification and ends the service. */
    private fun shutDown() {
        wanted = false
        try { server?.close() } catch (ignored: IOException) {}
        server = null
        endAll()
        idleWatch?.cancel(false)
        idleWatch = null
        if (Build.VERSION.SDK_INT >= 24) {
            stopForeground(STOP_FOREGROUND_REMOVE)
        } else {
            @Suppress("DEPRECATION")
            stopForeground(true)
        }
        stopSelf()
    }

    private val turkish: Boolean
        get() = Locale.getDefault().language == "tr"

    private fun notification(): Notification {
        val builder = if (Build.VERSION.SDK_INT >= 26) {
            val nm = getSystemService(NotificationManager::class.java)
            nm.createNotificationChannel(
                NotificationChannel(CHANNEL, "Engine server", NotificationManager.IMPORTANCE_LOW)
            )
            Notification.Builder(this, CHANNEL)
        } else {
            @Suppress("DEPRECATION")
            Notification.Builder(this)
        }
        val launch = packageManager.getLaunchIntentForPackage(packageName)
        val flags = if (Build.VERSION.SDK_INT >= 23) android.app.PendingIntent.FLAG_IMMUTABLE else 0
        val stop = android.app.PendingIntent.getService(
            this,
            1,
            Intent(this, EngineHostService::class.java).setAction(ACTION_STOP),
            flags,
        )
        // A one-colour icon for the status bar; the app icon if it is missing.
        val small = resources.getIdentifier("ic_stat_engines", "drawable", packageName)
            .takeIf { it != 0 } ?: applicationInfo.icon
        val stopLabel = if (turkish) "Durdur" else "Stop"
        val action = Notification.Action.Builder(
            android.graphics.drawable.Icon.createWithResource(this, small),
            stopLabel,
            stop,
        ).build()
        return builder
            .setSmallIcon(small)
            .setContentTitle("BoardCraft Engines")
            .setContentText(
                if (turkish) "Motor sunucusu çalışıyor (BoardCraft için)"
                else "Engine server is running (for BoardCraft)"
            )
            .setOngoing(true)
            .addAction(action)
            .setContentIntent(
                if (launch == null) null
                else android.app.PendingIntent.getActivity(this, 0, launch, flags)
            )
            .build()
    }

    /** Opens the port. When something holds it (the server of the old app)
     *  that one is ended and the port tried again for some seconds; a
     *  server that cannot open its port does not stay in the bar. */
    private fun startServer() {
        stopOldApp(this)
        if (openPort()) return
        pool.execute {
            for (i in 1..20) {
                try { Thread.sleep(250) } catch (e: InterruptedException) { return@execute }
                if (!wanted || openPort()) return@execute
            }
            android.os.Handler(mainLooper).post { if (server == null) shutDown() }
        }
    }

    @Synchronized
    private fun openPort(): Boolean {
        if (server != null) return true
        val s = ServerSocket()
        try {
            s.reuseAddress = true
            s.bind(InetSocketAddress(InetAddress.getByName("127.0.0.1"), port))
        } catch (e: IOException) {
            try { s.close() } catch (ignored: IOException) {}
            return false
        }
        server = s
        pool.execute {
            while (!s.isClosed) {
                try {
                    val client = s.accept()
                    pool.execute { handle(client) }
                } catch (e: IOException) {
                    break
                }
            }
        }
        return true
    }

    /** Ends every running engine and closes every connection. */
    private fun endAll() {
        synchronized(processes) {
            for (p in processes) p.destroyForcibly()
            processes.clear()
        }
        synchronized(clients) {
            for (c in clients) try { c.close() } catch (ignored: IOException) {}
            clients.clear()
        }
    }

    private fun handle(client: Socket) {
        clients.add(client)
        try {
            client.use { c ->
                val input = BufferedReader(InputStreamReader(c.getInputStream(), Charsets.UTF_8))
                val out = c.getOutputStream()
                val first = input.readLine()?.trim() ?: return
                val registry = File(filesDir, "registry.json")
                when {
                    first == "who" -> {
                        out.write("$packageName\n".toByteArray(Charsets.UTF_8))
                        out.flush()
                    }
                    first == "list" -> {
                        val text = if (registry.exists()) registry.readText() else "{\"engines\":[]}"
                        out.write(text.toByteArray(Charsets.UTF_8))
                        out.flush()
                    }
                    first.startsWith("run ") -> run(first.substring(4).trim(), registry, c, input, out)
                    else -> {
                        out.write("error unknown command\n".toByteArray())
                        out.flush()
                    }
                }
            }
        } catch (ignored: Exception) {
        } finally {
            clients.remove(client)
        }
    }

    /** Command line arguments of an installed engine (GTP engines). */
    private fun engineArgs(id: String, registry: File): List<String> {
        if (!registry.exists()) return emptyList()
        val engines = JSONObject(registry.readText()).optJSONArray("engines") ?: return emptyList()
        for (i in 0 until engines.length()) {
            val e = engines.getJSONObject(i)
            if (e.optString("id") != id) continue
            val a = e.optJSONArray("args") ?: return emptyList()
            return (0 until a.length()).map { a.getString(it) }
        }
        return emptyList()
    }

    /** Path of an installed engine; only programs inside this app's folder. */
    private fun enginePath(id: String, registry: File): File? {
        if (!registry.exists()) return null
        val engines = JSONObject(registry.readText()).optJSONArray("engines") ?: return null
        for (i in 0 until engines.length()) {
            val e = engines.getJSONObject(i)
            if (e.optString("id") != id) continue
            val f = File(e.optString("path")).canonicalFile
            return if (f.path.startsWith(filesDir.canonicalPath) && f.exists()) f else null
        }
        return null
    }

    private fun run(id: String, registry: File, client: Socket, input: BufferedReader, out: OutputStream) {
        val exe = enginePath(id, registry)
        if (exe == null) {
            out.write("error no engine $id\n".toByteArray())
            out.flush()
            return
        }
        exe.setExecutable(true, false)
        // A program that cannot run here (another processor, a broken
        // download) answers with the reason instead of a silent hang.
        val process = try {
            ProcessBuilder(listOf(exe.path) + engineArgs(id, registry))
                .directory(exe.parentFile).start()
        } catch (e: Exception) {
            val why = (e.message ?: e.javaClass.simpleName).replace('\n', ' ')
            out.write("error cannot start $id: $why\n".toByteArray(Charsets.UTF_8))
            out.flush()
            return
        }
        processes.add(process)
        out.write("ok\n".toByteArray())
        out.flush()
        val pump = Thread {
            val buf = ByteArray(8192)
            try {
                val from = process.inputStream
                while (true) {
                    val n = from.read(buf)
                    if (n < 0) break
                    synchronized(out) {
                        out.write(buf, 0, n)
                        out.flush()
                    }
                }
            } catch (ignored: IOException) {
            }
            // The engine has ended (or crashed): the caller sees the end of
            // the stream instead of waiting for lines that never come.
            try { client.shutdownOutput() } catch (ignored: IOException) {}
        }
        pump.isDaemon = true
        pump.start()
        Thread {
            val buf = ByteArray(4096)
            try {
                while (process.errorStream.read(buf) >= 0) {}
            } catch (ignored: IOException) {
            }
        }.apply { isDaemon = true }.start()
        try {
            val to = process.outputStream.bufferedWriter()
            while (true) {
                val line = input.readLine() ?: break
                to.write(line)
                to.newLine()
                to.flush()
            }
        } catch (ignored: IOException) {
        } finally {
            try {
                process.outputStream.write("quit\n".toByteArray())
                process.outputStream.flush()
            } catch (ignored: IOException) {
            }
            if (!process.waitFor(1, TimeUnit.SECONDS)) process.destroyForcibly()
            processes.remove(process)
            lastActive = System.currentTimeMillis()
        }
    }

    override fun onDestroy() {
        try { server?.close() } catch (ignored: IOException) {}
        server = null
        endAll()
        idle.shutdownNow()
        pool.shutdownNow()
        super.onDestroy()
    }
}
