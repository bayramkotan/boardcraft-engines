// Installed engines, in the same folder and the same layout as the
// BoardCraft Engines app, so the app, this command and BoardCraft see
// one set of engines:
//   Linux and FreeBSD
//            $XDG_DATA_HOME or ~/.local/share/boardcraft-engines/
//   Windows  %APPDATA%\boardcraft-engines\
//   macOS    ~/Library/Application Support/boardcraft-engines/
// engines/<id>/ holds a program and its data files, registry.json lists
// the installed engines for BoardCraft, bin/ holds launchers for other
// programs (Arena, Cute Chess, Sabaki...).

use crate::catalog::{platform_key, Catalog, Engine, CATALOG_URL};
use serde_json::{json, Map, Value};
use sha2::{Digest, Sha256};
use std::collections::BTreeMap;
use std::fs;
use std::io::{Read, Write};
use std::path::{Path, PathBuf};
use std::time::Duration;

pub const VERSION: &str = env!("CARGO_PKG_VERSION");

pub struct Store {
    pub root: PathBuf,
    pub agent: ureq::Agent,
}

/// The app's folder for this user (BCE_HOME overrides it).
pub fn default_root() -> PathBuf {
    if let Ok(h) = std::env::var("BCE_HOME") {
        if !h.is_empty() {
            return PathBuf::from(h);
        }
    }
    if cfg!(windows) {
        let base = std::env::var("APPDATA")
            .or_else(|_| std::env::var("USERPROFILE"))
            .unwrap_or_else(|_| ".".into());
        return PathBuf::from(base).join("boardcraft-engines");
    }
    let home = std::env::var("HOME").unwrap_or_else(|_| ".".into());
    if cfg!(target_os = "macos") {
        return PathBuf::from(home).join("Library/Application Support/boardcraft-engines");
    }
    match std::env::var("XDG_DATA_HOME") {
        Ok(x) if !x.is_empty() => PathBuf::from(x).join("boardcraft-engines"),
        _ => PathBuf::from(home).join(".local/share/boardcraft-engines"),
    }
}

fn read_json(p: &Path) -> Option<Value> {
    serde_json::from_str(&fs::read_to_string(p).ok()?).ok()
}

fn write_atomic(p: &Path, text: &str) -> std::io::Result<()> {
    let tmp = p.with_extension("json.tmp");
    fs::write(&tmp, text)?;
    if p.exists() {
        fs::remove_file(p)?;
    }
    fs::rename(&tmp, p)
}

/// '{data:NAME}' replaced by the path of the engine's data file NAME.
fn fill(text: &str, dir: &Path) -> String {
    let mut out = String::new();
    let mut rest = text;
    while let Some(i) = rest.find("{data:") {
        out.push_str(&rest[..i]);
        let after = &rest[i + 6..];
        match after.find('}') {
            Some(j) => {
                out.push_str(&dir.join(&after[..j]).to_string_lossy());
                rest = &after[j + 1..];
            }
            None => {
                out.push_str(&rest[i..]);
                rest = "";
            }
        }
    }
    out.push_str(rest);
    out
}

impl Store {
    pub fn open(root: PathBuf) -> Store {
        let _ = fs::create_dir_all(&root);
        // Folders left by an install that stopped halfway.
        if let Ok(list) = fs::read_dir(root.join("engines")) {
            for x in list.flatten() {
                let n = x.file_name().to_string_lossy().to_string();
                if n.ends_with(".new") || n.ends_with(".old") {
                    let _ = fs::remove_dir_all(x.path());
                }
            }
        }
        let agent = ureq::AgentBuilder::new()
            .try_proxy_from_env(true)
            .timeout_connect(Duration::from_secs(10))
            .timeout_read(Duration::from_secs(60))
            .user_agent(&format!("bc-engine/{VERSION}"))
            .build();
        Store { root, agent }
    }

    pub fn registry_file(&self) -> PathBuf {
        self.root.join("registry.json")
    }

    pub fn engine_dir(&self, id: &str) -> PathBuf {
        self.root.join("engines").join(id)
    }

    fn exe_name(id: &str) -> String {
        if cfg!(windows) {
            format!("{id}.exe")
        } else {
            id.to_string()
        }
    }

    pub fn exe_of(&self, e: &Engine) -> PathBuf {
        if e.is_custom() {
            PathBuf::from(&e.custom_path)
        } else {
            self.engine_dir(&e.id).join(Self::exe_name(&e.id))
        }
    }

    /// The folder an engine runs in.
    pub fn work_dir_of(&self, e: &Engine) -> PathBuf {
        if e.is_custom() {
            Path::new(&e.custom_path)
                .parent()
                .map(Path::to_path_buf)
                .unwrap_or_default()
        } else {
            self.engine_dir(&e.id)
        }
    }

    /// Bytes of an installed engine, None when it is not installed.
    pub fn installed(&self, e: &Engine) -> Option<u64> {
        let exe = self.exe_of(e);
        if !exe.is_file() {
            return None;
        }
        if e.is_custom() {
            return Some(fs::metadata(&exe).map(|m| m.len()).unwrap_or(0));
        }
        let mut bytes = 0;
        if let Ok(list) = fs::read_dir(self.engine_dir(&e.id)) {
            for x in list.flatten() {
                if let Ok(m) = x.metadata() {
                    if m.is_file() {
                        bytes += m.len();
                    }
                }
            }
        }
        Some(bytes)
    }

    /// A newer build of an installed engine is in the catalogue.
    pub fn update_available(&self, e: &Engine) -> bool {
        if e.build.is_empty() || self.installed(e).is_none() {
            return false;
        }
        match fs::read_to_string(self.engine_dir(&e.id).join("build.txt")) {
            Ok(b) => b.trim() != e.build,
            Err(_) => true,
        }
    }

    pub fn args_for(&self, e: &Engine) -> Vec<String> {
        let dir = self.engine_dir(&e.id);
        e.args.iter().map(|a| fill(a, &dir)).collect()
    }

    // -------------------------------------------------------- catalogue

    /// The newest catalogue: from the repository, else the copy kept from
    /// last time (also the app's copy).
    pub fn catalog(&self) -> Result<Catalog, String> {
        let cache = self.root.join("catalog.json");
        let cached = fs::read_to_string(&cache)
            .ok()
            .and_then(|t| Catalog::parse(&t).ok().map(|c| (t, c)));
        let remote = self
            .agent
            .get(CATALOG_URL)
            .call()
            .ok()
            .and_then(|r| r.into_string().ok())
            .and_then(|t| Catalog::parse(&t).ok().map(|c| (t, c)));
        let mut best = match (cached, remote) {
            (Some((_, c)), Some((t, r))) => {
                if r.version >= c.version {
                    let _ = fs::write(&cache, &t);
                    r
                } else {
                    c
                }
            }
            (None, Some((t, r))) => {
                let _ = fs::write(&cache, &t);
                r
            }
            (Some((_, c)), None) => c,
            (None, None) => {
                return Err("no catalogue: no internet connection and none kept".into())
            }
        };
        best.load_builds(&self.agent);
        Ok(best)
    }

    /// Engines added by hand in the app (custom_engines.json).
    pub fn custom_engines(&self) -> Vec<Engine> {
        match read_json(&self.root.join("custom_engines.json")) {
            Some(Value::Array(a)) => a
                .iter()
                .filter_map(|x| x.as_object().and_then(Engine::from_json))
                .collect(),
            _ => vec![],
        }
    }

    pub fn all_engines(&self, c: &Catalog) -> Vec<Engine> {
        let mut v = self.custom_engines();
        v.extend(c.engines.iter().cloned());
        v
    }

    // -------------------------------------------------------- install

    fn download(&self, url: &str, to: &Path, label: &str) -> Result<(), String> {
        let part = to.with_extension("part");
        let mut last = String::new();
        for attempt in 0..4 {
            if attempt > 0 {
                std::thread::sleep(Duration::from_secs(2 * attempt));
            }
            match self.download_once(url, &part, label) {
                Ok(()) => {
                    fs::rename(&part, to).map_err(|e| e.to_string())?;
                    return Ok(());
                }
                Err(e) => last = e,
            }
        }
        let _ = fs::remove_file(&part);
        Err(format!("{label}: {last}"))
    }

    fn download_once(&self, url: &str, part: &Path, label: &str) -> Result<(), String> {
        let resp = self.agent.get(url).call().map_err(|e| e.to_string())?;
        let size: Option<u64> = resp.header("Content-Length").and_then(|v| v.parse().ok());
        let mut r = resp.into_reader();
        let mut f = fs::File::create(part).map_err(|e| e.to_string())?;
        let mut buf = vec![0u8; 1 << 16];
        let mut got: u64 = 0;
        let mut shown = u64::MAX;
        loop {
            let n = r.read(&mut buf).map_err(|e| e.to_string())?;
            if n == 0 {
                break;
            }
            f.write_all(&buf[..n]).map_err(|e| e.to_string())?;
            got += n as u64;
            let step = match size {
                Some(s) if s > 0 => got * 100 / s,
                _ => got >> 20,
            };
            if step != shown {
                shown = step;
                match size {
                    Some(s) if s > 0 => eprint!("\r  {label}  {step:>3}%  {:.1} MB ", s as f64 / 1048576.0),
                    _ => eprint!("\r  {label}  {:.1} MB ", got as f64 / 1048576.0),
                }
            }
        }
        eprintln!();
        if let Some(s) = size {
            if got != s {
                return Err(format!("download cut off ({got} of {s} bytes)"));
            }
        }
        Ok(())
    }

    fn sha256(p: &Path) -> Result<String, String> {
        let mut f = fs::File::open(p).map_err(|e| e.to_string())?;
        let mut h = Sha256::new();
        let mut buf = vec![0u8; 1 << 16];
        loop {
            let n = f.read(&mut buf).map_err(|e| e.to_string())?;
            if n == 0 {
                break;
            }
            h.update(&buf[..n]);
        }
        Ok(h.finalize().iter().map(|b| format!("{b:02x}")).collect())
    }

    /// Downloads [e]'s program and data files for this computer into a
    /// fresh folder, checks each against the release's SHA-256, then
    /// swaps it in (an engine already there keeps working until then).
    pub fn install(&self, c: &Catalog, e: &Engine) -> Result<(), String> {
        let key = platform_key().ok_or("no engines are built for this computer")?;
        let asset = e
            .files
            .get(key)
            .filter(|_| c.available(e, key))
            .ok_or_else(|| format!("{} has no build for {key}", e.id))?;
        let dir = self.engine_dir(&e.id);
        let stage = PathBuf::from(format!("{}.new", dir.display()));
        let _ = fs::remove_dir_all(&stage);
        fs::create_dir_all(&stage).map_err(|e| e.to_string())?;
        let mut jobs = vec![(c.url(asset), stage.join(Self::exe_name(&e.id)), asset.clone())];
        for (name, a) in &e.data {
            jobs.push((c.url(a), stage.join(name), a.clone()));
        }
        let result = (|| -> Result<(), String> {
            for (url, to, asset) in &jobs {
                let label = to.file_name().unwrap().to_string_lossy().to_string();
                self.download(url, to, &label)?;
                if let Some(want) = c.sha256.get(asset) {
                    if &Self::sha256(to)? != want {
                        return Err(format!("checksum mismatch: {asset}"));
                    }
                }
            }
            #[cfg(unix)]
            {
                use std::os::unix::fs::PermissionsExt;
                let exe = stage.join(Self::exe_name(&e.id));
                fs::set_permissions(&exe, fs::Permissions::from_mode(0o755))
                    .map_err(|e| e.to_string())?;
            }
            if !e.build.is_empty() {
                fs::write(stage.join("build.txt"), &e.build).map_err(|e| e.to_string())?;
            }
            let old = PathBuf::from(format!("{}.old", dir.display()));
            let _ = fs::remove_dir_all(&old);
            let had = dir.exists();
            if had {
                fs::rename(&dir, &old).map_err(|e| e.to_string())?;
            }
            if let Err(err) = fs::rename(&stage, &dir) {
                if had {
                    let _ = fs::rename(&old, &dir);
                }
                return Err(err.to_string());
            }
            let _ = fs::remove_dir_all(&old);
            Ok(())
        })();
        if result.is_err() {
            let _ = fs::remove_dir_all(&stage);
        }
        result
    }

    pub fn remove(&self, e: &Engine) -> Result<(), String> {
        if e.is_custom() {
            return Err(format!("{} was added in the app; remove it there", e.id));
        }
        fs::remove_dir_all(self.engine_dir(&e.id)).map_err(|e| e.to_string())
    }

    // -------------------------------------------------------- registry

    /// Options chosen in the app for [e] (engine_settings.json).
    fn chosen_options(&self, id: &str) -> Map<String, Value> {
        let mut m = Map::new();
        if let Some(Value::Object(all)) = read_json(&self.root.join("engine_settings.json")) {
            if let Some(Value::Object(x)) = all.get(id) {
                if let Some(Value::Object(o)) = x.get("options") {
                    for (k, v) in o {
                        m.insert(k.clone(), Value::String(value_text(v)));
                    }
                } else {
                    if let Some(h) = x.get("hash") {
                        m.insert("Hash".into(), Value::String(value_text(h)));
                    }
                    if let Some(t) = x.get("threads") {
                        m.insert("Threads".into(), Value::String(value_text(t)));
                    }
                }
            }
        }
        m
    }

    /// Writes the list of installed engines for BoardCraft. An engine
    /// already listed keeps the options the app wrote for it (its
    /// defaults come from asking the engine); a new one gets the options
    /// chosen in the app and the game's own.
    pub fn write_registry(&self, c: &Catalog) -> Result<(), String> {
        let mut old: BTreeMap<String, Value> = BTreeMap::new();
        if let Some(Value::Object(r)) = read_json(&self.registry_file()) {
            if let Some(Value::Array(a)) = r.get("engines") {
                for e in a {
                    if let Some(id) = e.get("id").and_then(|v| v.as_str()) {
                        old.insert(id.to_string(), e.clone());
                    }
                }
            }
        }
        let mut engines = vec![];
        for e in self.all_engines(c) {
            if self.installed(&e).is_none() {
                continue;
            }
            let dir = self.engine_dir(&e.id);
            let mut games = Map::new();
            for (g, u) in &e.games {
                let kept = old
                    .get(&e.id)
                    .and_then(|o| o.get("games"))
                    .and_then(|gs| gs.get(g))
                    .and_then(|x| x.get("options"))
                    .and_then(|o| o.as_object())
                    .cloned();
                let options = match kept {
                    Some(o) => o,
                    None => {
                        let mut o = self.chosen_options(&e.id);
                        for (k, v) in &u.options {
                            o.insert(k.clone(), Value::String(fill(v, &dir)));
                        }
                        o
                    }
                };
                games.insert(g.clone(), json!({ "protocol": u.protocol, "options": options }));
            }
            let mut m = Map::new();
            m.insert("id".into(), json!(e.id));
            m.insert("name".into(), json!(e.name));
            m.insert("path".into(), json!(self.exe_of(&e).to_string_lossy()));
            m.insert("license".into(), json!(e.license));
            if !e.args.is_empty() {
                m.insert("args".into(), json!(self.args_for(&e)));
            }
            m.insert("games".into(), Value::Object(games));
            engines.push(Value::Object(m));
        }
        let text = serde_json::to_string_pretty(&json!({
            "app": "boardcraft-engines",
            "version": VERSION,
            "engines": engines,
        }))
        .map_err(|e| e.to_string())?;
        write_atomic(&self.registry_file(), &text).map_err(|e| e.to_string())?;
        self.write_launchers(c);
        crate::pathlink::refresh(self, c);
        Ok(())
    }

    // -------------------------------------------------------- launchers

    pub fn launcher_of(&self, e: &Engine) -> PathBuf {
        let name = if cfg!(windows) {
            format!("{}.cmd", e.id)
        } else {
            e.id.clone()
        };
        self.root.join("bin").join(name)
    }

    fn launchers_on(&self) -> bool {
        match read_json(&self.root.join("prefs.json")) {
            Some(Value::Object(p)) => p.get("launchers") != Some(&Value::Bool(false)),
            _ => true,
        }
    }

    /// One small program per installed engine for other programs: its
    /// path never changes when the engine is updated, and it starts the
    /// engine in its own folder with the arguments it needs.
    /// A small script that starts [e] in its own folder with the
    /// arguments it needs (a .cmd file on Windows, sh elsewhere); [mark]
    /// is written in its comment line.
    pub fn launcher_text(&self, e: &Engine, mark: &str) -> String {
        let exe = self.exe_of(e).to_string_lossy().to_string();
        let dir = self.work_dir_of(e).to_string_lossy().to_string();
        let args = self.args_for(e);
        if cfg!(windows) {
            let q = |s: &str| format!("\"{}\"", s.replace('"', "\"\"").replace('%', "%%"));
            let mut cmd = vec![q(&exe)];
            cmd.extend(args.iter().map(|a| q(a)));
            format!(
                "@echo off\r\nrem {} - {mark}\r\ncd /d {}\r\n{} %*\r\n",
                e.name,
                q(&dir),
                cmd.join(" ")
            )
        } else {
            let q = |s: &str| format!("'{}'", s.replace('\'', "'\\''"));
            let mut cmd = vec![q(&exe)];
            cmd.extend(args.iter().map(|a| q(a)));
            format!(
                "#!/bin/sh\n# {} - {mark}\ncd {} || exit 1\nexec {} \"$@\"\n",
                e.name,
                q(&dir),
                cmd.join(" ")
            )
        }
    }

    pub fn write_launchers(&self, c: &Catalog) {
        let bin = self.root.join("bin");
        let mut want = vec![];
        if self.launchers_on() {
            let _ = fs::create_dir_all(&bin);
            for e in self.all_engines(c) {
                if self.installed(&e).is_none() {
                    continue;
                }
                let f = self.launcher_of(&e);
                let text = self.launcher_text(&e, "BoardCraft Engines launcher");
                if fs::read_to_string(&f).ok().as_deref() != Some(text.as_str()) {
                    let _ = fs::write(&f, &text);
                    #[cfg(unix)]
                    {
                        use std::os::unix::fs::PermissionsExt;
                        let _ = fs::set_permissions(&f, fs::Permissions::from_mode(0o755));
                    }
                }
                want.push(f);
            }
        }
        if let Ok(list) = fs::read_dir(&bin) {
            for x in list.flatten() {
                if x.path().is_file() && !want.contains(&x.path()) {
                    let _ = fs::remove_file(x.path());
                }
            }
        }
    }
}

fn value_text(v: &Value) -> String {
    match v {
        Value::String(s) => s.clone(),
        x => x.to_string(),
    }
}
