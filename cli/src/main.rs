// bc-engines: install, update, list and run BoardCraft Engines from the
// command line (Windows, Linux, macOS).

use bc_engines::pathlink::{self, Added};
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
  bc-engines add-path <id>... | --all [--as NAME] [--force]
                                   run engines by name in any terminal
  bc-engines remove-path <name>... | --all
  bc-engines add-path --list       the engines you can run by name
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
        "add-path" | "link" => add_path(&store, rest),
        "remove-path" | "unlink" => remove_path(&store, rest),
        "paths" => list_paths(&store),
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
    // Engines not yet runnable by name: say how, once.
    let linked: Vec<String> = pathlink::links(store).into_iter().map(|l| l.id).collect();
    let new: Vec<&str> = ids
        .iter()
        .filter(|a| !a.starts_with('-') && !linked.contains(a))
        .map(String::as_str)
        .collect();
    if !new.is_empty() && failed.is_empty() && ids.len() < 5 {
        eprintln!("To run it by name in any terminal: bc-engines add-path {}", new.join(" "));
    }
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

fn list_paths(store: &Store) -> Result<(), String> {
    let links = pathlink::links(store);
    if links.is_empty() {
        println!("No engine runs by name yet: bc-engines add-path <id>");
    }
    for l in &links {
        let note = if l.name == l.id { String::new() } else { format!("  ({})", l.id) };
        println!("{}{note}", l.name);
    }
    println!("\nFolder: {}", pathlink::dir(store).display());
    if !pathlink::on_path(store) {
        println!("Not on PATH in this terminal yet: open a new one.");
    }
    Ok(())
}

fn add_path(store: &Store, args: &[String]) -> Result<(), String> {
    if args.iter().any(|a| a == "--list" || a == "-l") {
        return list_paths(store);
    }
    let force = args.iter().any(|a| a == "--force" || a == "-f");
    let all = args.iter().any(|a| a == "--all" || a == "-a");
    let mut name: Option<String> = None;
    let mut ids = vec![];
    let mut i = 0;
    while i < args.len() {
        match args[i].as_str() {
            "--as" => {
                name = args.get(i + 1).cloned();
                i += 1;
            }
            a if a.starts_with('-') => {}
            a => ids.push(a.to_string()),
        }
        i += 1;
    }
    let c = catalog(store)?;
    let engines = store.all_engines(&c);
    let todo: Vec<&Engine> = if all {
        engines.iter().filter(|e| store.installed(e).is_some()).collect()
    } else if ids.is_empty() {
        return Err("which engines? bc-engines add-path <id>... (or --all)".into());
    } else {
        ids.iter().map(|id| engine(&engines, id)).collect::<Result<_, _>>()?
    };
    if name.is_some() && todo.len() != 1 {
        return Err("--as names one engine".into());
    }
    let mut taken = 0;
    let mut added = 0;
    for e in todo {
        match pathlink::add(store, e, name.as_deref(), force)? {
            Added::Done { name, shadows } => {
                added += 1;
                println!("{name}: ready ({})", e.name);
                for o in shadows {
                    if pathlink::other_first(store, &o) {
                        println!("  note: {} comes first on PATH, so '{name}' still starts that one", o.display());
                    } else {
                        println!("  note: this now starts instead of {}", o.display());
                    }
                }
            }
            Added::Taken { name, by } => {
                taken += 1;
                println!("{name}: not added, another program has this name:");
                for o in by {
                    println!("  {}", o.display());
                }
                println!(
                    "  another name: bc-engines add-path {} --as {}-bce   (or --force to take '{name}')",
                    e.id, e.id
                );
            }
            Added::NotInstalled => {
                println!("{}: not installed (bc-engines install {})", e.id, e.id);
            }
        }
    }
    if added > 0 && !pathlink::on_path(store) {
        let changed = pathlink::ensure_on_path(store);
        let d = pathlink::dir(store);
        if changed.is_empty() && pathlink::configured(store) {
            println!("\nOpen a new terminal, then run them by name.");
        } else if changed.is_empty() {
            println!("\nAdd {} to PATH to run them by name.", d.display());
        } else {
            println!("\n{} put on PATH ({}).", d.display(), changed.join(", "));
            println!("Open a new terminal, then run them by name.");
        }
    }
    if taken > 0 && added == 0 {
        Err("nothing added".into())
    } else {
        Ok(())
    }
}

fn remove_path(store: &Store, args: &[String]) -> Result<(), String> {
    let names: Vec<String> = if args.iter().any(|a| a == "--all" || a == "-a") {
        pathlink::links(store).into_iter().map(|l| l.name).collect()
    } else {
        args.iter().filter(|a| !a.starts_with('-')).cloned().collect()
    };
    if names.is_empty() {
        return Err("which names? bc-engines remove-path <name>... (or --all)".into());
    }
    for n in names {
        if pathlink::remove(store, &n)? {
            println!("{n}: removed from PATH");
        } else {
            println!("{n}: was not added by bc-engines");
        }
    }
    Ok(())
}
