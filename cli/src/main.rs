// bc-engines: install, update, list and run BoardCraft Engines from the
// command line (Windows, Linux, macOS).

use bc_engines::{default_root, platform_key, Catalog, Engine, Store, VERSION};
use std::process::{Command, ExitCode};

const HELP: &str = "\
bc-engines - BoardCraft Engines from the command line

Usage:
  bc-engines list [--all]          engines for this computer (--all: every one)
  bc-engines info <id>             about one engine
  bc-engines install <id>... | --all
  bc-engines update [<id>...]      newer builds (all installed ones by default)
  bc-engines remove <id>...
  bc-engines path <id>             the program (or its launcher) to give a GUI
  bc-engines run <id> [args...]    start the engine here (UCI, USI, GTP...)
  bc-engines dir                   the folder of the engines and registry.json
  bc-engines --version

Engines go to the same folder as the BoardCraft Engines app, so BoardCraft
finds them. BCE_HOME sets another folder.
https://boardcraft.me/engines/";

fn main() -> ExitCode {
    let args: Vec<String> = std::env::args().skip(1).collect();
    let cmd = args.first().map(String::as_str).unwrap_or("help");
    let rest = &args[args.len().min(1)..];
    let store = Store::open(default_root());
    let result = match cmd {
        "help" | "-h" | "--help" => {
            println!("{HELP}");
            Ok(())
        }
        "-V" | "--version" | "version" => {
            println!("bc-engines {VERSION}");
            Ok(())
        }
        "dir" => {
            println!("{}", store.root.display());
            Ok(())
        }
        "list" | "ls" => list(&store, rest.iter().any(|a| a == "--all" || a == "-a")),
        "info" => info(&store, rest),
        "install" | "add" => install(&store, rest),
        "update" | "upgrade" => update(&store, rest),
        "remove" | "uninstall" | "rm" => remove(&store, rest),
        "path" => path(&store, rest),
        "run" => return run(&store, rest),
        other => Err(format!("unknown command: {other}\n\n{HELP}")),
    };
    match result {
        Ok(()) => ExitCode::SUCCESS,
        Err(e) => {
            eprintln!("bc-engines: {e}");
            ExitCode::FAILURE
        }
    }
}

fn catalog(store: &Store) -> Result<Catalog, String> {
    store.catalog()
}

fn engine<'a>(all: &'a [Engine], id: &str) -> Result<&'a Engine, String> {
    all.iter()
        .find(|e| e.id == id)
        .ok_or_else(|| format!("no engine called '{id}' (see: bc-engines list --all)"))
}

fn mb(bytes: u64) -> String {
    format!("{:.1} MB", bytes as f64 / 1048576.0)
}

fn list(store: &Store, all: bool) -> Result<(), String> {
    let c = catalog(store)?;
    let key = platform_key().unwrap_or("");
    let engines = store.all_engines(&c);
    let rows: Vec<(String, String, String, String)> = engines
        .iter()
        .filter(|e| all || e.is_custom() || c.available(e, key) || store.installed(e).is_some())
        .map(|e| {
            let status = match store.installed(e) {
                Some(b) if store.update_available(e) => format!("update ({})", mb(b)),
                Some(b) => format!("installed ({})", mb(b)),
                None if c.available(e, key) => "-".into(),
                None => format!("no {key} build"),
            };
            let games: Vec<&str> = e.games.keys().map(String::as_str).collect();
            (e.id.clone(), e.name.clone(), games.join(", "), status)
        })
        .collect();
    let w0 = rows.iter().map(|r| r.0.len()).max().unwrap_or(2).max(2);
    let w1 = rows.iter().map(|r| r.1.chars().count()).max().unwrap_or(4).max(4);
    let w2 = rows.iter().map(|r| r.2.len()).max().unwrap_or(5).clamp(5, 40);
    println!("{:w0$}  {:w1$}  {:w2$}  STATUS", "ID", "NAME", "GAMES");
    for (id, name, games, status) in rows {
        let games = if games.len() > w2 { format!("{}...", &games[..w2 - 3]) } else { games };
        println!("{id:w0$}  {name:w1$}  {games:w2$}  {status}");
    }
    println!("\n{} · catalogue {} · {}", key, c.version, store.root.display());
    Ok(())
}

fn info(store: &Store, ids: &[String]) -> Result<(), String> {
    let c = catalog(store)?;
    let all = store.all_engines(&c);
    let id = ids.first().ok_or("which engine? bc-engines info <id>")?;
    let e = engine(&all, id)?;
    println!("{} ({})", e.name, e.id);
    if !e.author.is_empty() {
        println!("  author    {}", e.author);
    }
    if !e.license.is_empty() {
        println!("  license   {}", e.license);
    }
    if !e.homepage.is_empty() {
        println!("  homepage  {}", e.homepage);
    }
    for (g, u) in &e.games {
        println!("  game      {g} ({})", u.protocol);
    }
    let plats: Vec<&str> = e.files.keys().map(String::as_str).collect();
    println!("  builds    {}", plats.join(", "));
    match store.installed(e) {
        Some(b) => println!("  installed {} · {}", mb(b), store.exe_of(e).display()),
        None => println!("  installed no"),
    }
    if !e.about_en.is_empty() {
        println!("\n{}", e.about_en);
    }
    Ok(())
}

fn install(store: &Store, ids: &[String]) -> Result<(), String> {
    let c = catalog(store)?;
    let key = platform_key().ok_or("no engines are built for this computer")?;
    let todo: Vec<&Engine> = if ids.iter().any(|a| a == "--all" || a == "-a") {
        c.engines.iter().filter(|e| c.available(e, key)).collect()
    } else if ids.is_empty() {
        return Err("which engines? bc-engines install <id>... (or --all)".into());
    } else {
        ids.iter()
            .map(|id| c.find(id).ok_or_else(|| format!("no engine called '{id}'")))
            .collect::<Result<_, _>>()?
    };
    let mut failed = vec![];
    for e in todo {
        eprintln!("{} ...", e.name);
        match store.install(&c, e) {
            Ok(()) => eprintln!("  installed {}", store.exe_of(e).display()),
            Err(err) => {
                eprintln!("  failed: {err}");
                failed.push(e.id.clone());
            }
        }
    }
    store.write_registry(&c)?;
    if failed.is_empty() {
        Ok(())
    } else {
        Err(format!("not installed: {}", failed.join(", ")))
    }
}

fn update(store: &Store, ids: &[String]) -> Result<(), String> {
    let c = catalog(store)?;
    let todo: Vec<&Engine> = c
        .engines
        .iter()
        .filter(|e| store.update_available(e))
        .filter(|e| ids.is_empty() || ids.contains(&e.id))
        .collect();
    if todo.is_empty() {
        println!("Everything is up to date.");
        store.write_registry(&c)?;
        return Ok(());
    }
    let ids: Vec<String> = todo.iter().map(|e| e.id.clone()).collect();
    install(store, &ids)
}

fn remove(store: &Store, ids: &[String]) -> Result<(), String> {
    if ids.is_empty() {
        return Err("which engines? bc-engines remove <id>...".into());
    }
    let c = catalog(store)?;
    let all = store.all_engines(&c);
    for id in ids {
        let e = engine(&all, id)?;
        if store.installed(e).is_none() {
            eprintln!("{id}: not installed");
            continue;
        }
        store.remove(e)?;
        eprintln!("{id}: removed");
    }
    store.write_registry(&c)
}

fn path(store: &Store, ids: &[String]) -> Result<(), String> {
    let id = ids.first().ok_or("which engine? bc-engines path <id>")?;
    let c = catalog(store)?;
    let all = store.all_engines(&c);
    let e = engine(&all, id)?;
    if store.installed(e).is_none() {
        return Err(format!("{id} is not installed (bc-engines install {id})"));
    }
    // The launcher starts the engine in its folder with its arguments
    // (networks); without one, the program itself.
    let l = store.launcher_of(e);
    println!("{}", if l.is_file() { l } else { store.exe_of(e) }.display());
    Ok(())
}

fn run(store: &Store, args: &[String]) -> ExitCode {
    let Some(id) = args.first() else {
        eprintln!("bc-engines: which engine? bc-engines run <id> [args...]");
        return ExitCode::FAILURE;
    };
    // Installed engines are run without asking the network.
    let c = match std::fs::read_to_string(store.root.join("catalog.json"))
        .ok()
        .and_then(|t| Catalog::parse(&t).ok())
    {
        Some(c) => c,
        None => match catalog(store) {
            Ok(c) => c,
            Err(e) => {
                eprintln!("bc-engines: {e}");
                return ExitCode::FAILURE;
            }
        },
    };
    let all = store.all_engines(&c);
    let e = match engine(&all, id) {
        Ok(e) => e,
        Err(err) => {
            eprintln!("bc-engines: {err}");
            return ExitCode::FAILURE;
        }
    };
    if store.installed(e).is_none() {
        eprintln!("bc-engines: {id} is not installed (bc-engines install {id})");
        return ExitCode::FAILURE;
    }
    let mut a = store.args_for(e);
    a.extend(args[1..].iter().cloned());
    match Command::new(store.exe_of(e))
        .args(&a)
        .current_dir(store.work_dir_of(e))
        .status()
    {
        Ok(s) => ExitCode::from(s.code().unwrap_or(1).clamp(0, 255) as u8),
        Err(err) => {
            eprintln!("bc-engines: {id}: {err}");
            ExitCode::FAILURE
        }
    }
}
