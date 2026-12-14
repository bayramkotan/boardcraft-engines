// Engines by name in any terminal: `bc-engines add-path stockfish` puts a
// small launcher called `stockfish` into a folder on PATH.
//   Linux, macOS  ~/.local/bin (made and put on PATH in the shell's
//                 startup file when it is not there yet)
//   Windows       %APPDATA%\boardcraft-engines\path (added once to the
//                 user's PATH)
// Before a name is taken, PATH is searched: a program of that name from
// somewhere else (a system Stockfish, another GNU Go) is never replaced
// or hidden without --force; --as gives the engine another name. The
// launchers made here are listed in path.json and carry a mark line, so
// only they are ever rewritten (when an engine is updated) or removed
// (when it is removed).

use crate::catalog::{Catalog, Engine};
use crate::store::Store;
use serde_json::{json, Value};
use std::fs;
use std::path::{Path, PathBuf};

const MARK: &str = "bc-engines add-path";

/// One engine put on PATH: the name typed in a terminal and the engine.
#[derive(Clone, Debug)]
pub struct Link {
    pub name: String,
    pub id: String,
}

/// The folder the launchers go into.
pub fn dir(store: &Store) -> PathBuf {
    if cfg!(windows) {
        store.root.join("path")
    } else {
        let home = std::env::var("HOME").unwrap_or_else(|_| ".".into());
        PathBuf::from(home).join(".local").join("bin")
    }
}

fn file_of(store: &Store, name: &str) -> PathBuf {
    dir(store).join(if cfg!(windows) {
        format!("{name}.cmd")
    } else {
        name.to_string()
    })
}

fn list_file(store: &Store) -> PathBuf {
    store.root.join("path.json")
}

pub fn links(store: &Store) -> Vec<Link> {
    let Ok(t) = fs::read_to_string(list_file(store)) else { return vec![] };
    let Ok(Value::Array(a)) = serde_json::from_str::<Value>(&t) else { return vec![] };
    a.iter()
        .filter_map(|x| {
            Some(Link {
                name: x.get("name")?.as_str()?.to_string(),
                id: x.get("id")?.as_str()?.to_string(),
            })
        })
        .collect()
}

fn save(store: &Store, links: &[Link]) -> Result<(), String> {
    let v: Vec<Value> = links
        .iter()
        .map(|l| json!({ "name": l.name, "id": l.id }))
        .collect();
    fs::write(
        list_file(store),
        serde_json::to_string_pretty(&v).map_err(|e| e.to_string())?,
    )
    .map_err(|e| e.to_string())
}

/// A file of ours (it has the mark line).
fn ours(p: &Path) -> bool {
    fs::read_to_string(p)
        .map(|t| t.contains(MARK))
        .unwrap_or(false)
}

/// The folders of PATH, in order.
fn path_dirs() -> Vec<PathBuf> {
    std::env::var_os("PATH")
        .map(|p| std::env::split_paths(&p).collect())
        .unwrap_or_default()
}

fn same_dir(a: &Path, b: &Path) -> bool {
    let ca = fs::canonicalize(a).unwrap_or_else(|_| a.to_path_buf());
    let cb = fs::canonicalize(b).unwrap_or_else(|_| b.to_path_buf());
    if cfg!(windows) {
        ca.to_string_lossy().to_lowercase() == cb.to_string_lossy().to_lowercase()
    } else {
        ca == cb
    }
}

/// Whether our folder is on PATH (in this terminal).
pub fn on_path(store: &Store) -> bool {
    let d = dir(store);
    path_dirs().iter().any(|p| same_dir(p, &d))
}

/// Programs called [name] on PATH other than ours, in PATH order.
pub fn others(store: &Store, name: &str) -> Vec<PathBuf> {
    let d = dir(store);
    let exts: Vec<String> = if cfg!(windows) {
        std::env::var("PATHEXT")
            .unwrap_or_else(|_| ".COM;.EXE;.BAT;.CMD".into())
            .split(';')
            .filter(|x| !x.is_empty())
            .map(|x| x.to_lowercase())
            .collect()
    } else {
        vec![String::new()]
    };
    let mut found = vec![];
    for p in path_dirs() {
        if same_dir(&p, &d) {
            continue;
        }
        for x in &exts {
            let f = p.join(format!("{name}{x}"));
            if is_program(&f) {
                found.push(f);
            }
        }
    }
    found
}

fn is_program(f: &Path) -> bool {
    let Ok(m) = fs::metadata(f) else { return false };
    if !m.is_file() {
        return false;
    }
    #[cfg(unix)]
    {
        use std::os::unix::fs::PermissionsExt;
        m.permissions().mode() & 0o111 != 0
    }
    #[cfg(not(unix))]
    {
        true
    }
}

/// Where a program of [name] stands on PATH compared with ours: true when
/// the other one comes first (and so would still start instead).
pub fn other_first(store: &Store, other: &Path) -> bool {
    let d = dir(store);
    let dirs = path_dirs();
    let ours_at = dirs.iter().position(|p| same_dir(p, &d));
    let theirs_at = other
        .parent()
        .and_then(|o| dirs.iter().position(|p| same_dir(p, o)));
    match (ours_at, theirs_at) {
        (Some(a), Some(b)) => b < a,
        (None, Some(_)) => true,
        _ => false,
    }
}

fn write(store: &Store, e: &Engine, name: &str) -> Result<(), String> {
    let f = file_of(store, name);
    fs::create_dir_all(dir(store)).map_err(|e| e.to_string())?;
    let text = store.launcher_text(e, MARK);
    if fs::read_to_string(&f).ok().as_deref() != Some(text.as_str()) {
        fs::write(&f, &text).map_err(|e| e.to_string())?;
        #[cfg(unix)]
        {
            use std::os::unix::fs::PermissionsExt;
            fs::set_permissions(&f, fs::Permissions::from_mode(0o755)).map_err(|e| e.to_string())?;
        }
    }
    Ok(())
}

/// What add() did for one engine.
pub enum Added {
    Done { name: String, shadows: Vec<PathBuf> },
    Taken { name: String, by: Vec<PathBuf> },
    NotInstalled,
}

/// Puts [e] on PATH as [name] (its id by default). A program of that name
/// elsewhere on PATH, or a file of that name in our folder that is not
/// ours, stops it unless [force].
pub fn add(store: &Store, e: &Engine, name: Option<&str>, force: bool) -> Result<Added, String> {
    if store.installed(e).is_none() {
        return Ok(Added::NotInstalled);
    }
    let name = name.unwrap_or(&e.id).to_string();
    if name.is_empty() || name.contains(['/', '\\', ' ']) {
        return Err(format!("'{name}' cannot be a command name"));
    }
    let f = file_of(store, &name);
    if f.exists() && !ours(&f) {
        return Ok(Added::Taken { name, by: vec![f] });
    }
    let by = others(store, &name);
    if !by.is_empty() && !force {
        return Ok(Added::Taken { name, by });
    }
    write(store, e, &name)?;
    let mut list: Vec<Link> = links(store).into_iter().filter(|l| l.name != name).collect();
    list.push(Link { name: name.clone(), id: e.id.clone() });
    save(store, &list)?;
    Ok(Added::Done { name, shadows: by })
}

/// Takes [name] off PATH (only a launcher made here).
pub fn remove(store: &Store, name: &str) -> Result<bool, String> {
    let list = links(store);
    if !list.iter().any(|l| l.name == name) {
        return Ok(false);
    }
    let f = file_of(store, name);
    if f.exists() && ours(&f) {
        fs::remove_file(&f).map_err(|e| e.to_string())?;
    }
    save(store, &list.into_iter().filter(|l| l.name != name).collect::<Vec<_>>())?;
    Ok(true)
}

/// After installs, updates and removals: launchers of installed engines
/// are rewritten when they changed, those of removed engines go.
pub fn refresh(store: &Store, c: &Catalog) {
    let list = links(store);
    if list.is_empty() {
        return;
    }
    let all = store.all_engines(c);
    let mut keep = vec![];
    for l in list {
        let f = file_of(store, &l.name);
        match all.iter().find(|e| e.id == l.id) {
            Some(e) if store.installed(e).is_some() => {
                if !f.exists() || ours(&f) {
                    let _ = write(store, e, &l.name);
                }
                keep.push(l);
            }
            _ => {
                if f.exists() && ours(&f) {
                    let _ = fs::remove_file(&f);
                }
            }
        }
    }
    let _ = save(store, &keep);
}

/// Puts our folder on PATH for new terminals when it is not there:
/// Windows: the user's PATH; elsewhere: a line in the startup files of
/// bash and zsh and a fish config file. Returns what it changed.
pub fn ensure_on_path(store: &Store) -> Vec<String> {
    let d = dir(store);
    let mut done = vec![];
    if cfg!(windows) {
        let ds = d.to_string_lossy().to_string();
        let script = format!(
            "$d='{}'; $p=[Environment]::GetEnvironmentVariable('Path','User'); \
             if (-not $p) {{ $p='' }}; \
             if (($p -split ';') -notcontains $d) {{ \
               [Environment]::SetEnvironmentVariable('Path', ($p.TrimEnd(';') + ';' + $d).TrimStart(';'), 'User'); 'added' }}",
            ds.replace('\'', "''")
        );
        if let Ok(out) = std::process::Command::new("powershell")
            .args(["-NoProfile", "-NonInteractive", "-Command", &script])
            .output()
        {
            if String::from_utf8_lossy(&out.stdout).contains("added") {
                done.push(format!("user PATH + {ds}"));
            }
        }
        return done;
    }
    let home = PathBuf::from(std::env::var("HOME").unwrap_or_else(|_| ".".into()));
    let line = "export PATH=\"$HOME/.local/bin:$PATH\"  # bc-engines";
    for rc in [".bashrc", ".zshrc"] {
        let f = home.join(rc);
        let shell_used = f.exists()
            || std::env::var("SHELL").map(|s| s.ends_with(&rc[1..rc.len() - 2])).unwrap_or(false);
        if !shell_used {
            continue;
        }
        let text = fs::read_to_string(&f).unwrap_or_default();
        if text.contains(".local/bin") {
            continue;
        }
        let sep = if text.is_empty() || text.ends_with('\n') { "" } else { "\n" };
        if fs::write(&f, format!("{text}{sep}{line}\n")).is_ok() {
            done.push(f.display().to_string());
        }
    }
    let fish = home.join(".config/fish");
    if fish.is_dir() {
        let f = fish.join("conf.d").join("bc-engines.fish");
        if !f.exists() {
            let _ = fs::create_dir_all(f.parent().unwrap());
            if fs::write(&f, "fish_add_path -g $HOME/.local/bin  # bc-engines\n").is_ok() {
                done.push(f.display().to_string());
            }
        }
    }
    done
}

/// Our folder is set up for new terminals already (the user's PATH on
/// Windows, a startup file elsewhere), only not in this one.
pub fn configured(store: &Store) -> bool {
    let d = dir(store);
    if cfg!(windows) {
        let ds = d.to_string_lossy().to_string();
        let script = "[Environment]::GetEnvironmentVariable('Path','User')";
        return std::process::Command::new("powershell")
            .args(["-NoProfile", "-NonInteractive", "-Command", script])
            .output()
            .map(|o| {
                String::from_utf8_lossy(&o.stdout)
                    .split(';')
                    .any(|p| p.trim().eq_ignore_ascii_case(&ds))
            })
            .unwrap_or(false);
    }
    let home = PathBuf::from(std::env::var("HOME").unwrap_or_else(|_| ".".into()));
    [".bashrc", ".zshrc", ".profile", ".bash_profile", ".config/fish/conf.d/bc-engines.fish"]
        .iter()
        .any(|f| {
            fs::read_to_string(home.join(f))
                .map(|t| t.contains(".local/bin"))
                .unwrap_or(false)
        })
}
