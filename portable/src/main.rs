// BoardCraft Engines in one file (Windows): the app's zip is inside this
// program. The first start of a version unpacks it into
// %LOCALAPPDATA%\BoardCraft Engines\app-<version> (through a temporary
// folder, so a stopped unpack never counts); every start runs the app
// from there with the same arguments. The engines themselves live where
// the app always keeps them (%APPDATA%\boardcraft-engines).
#![cfg_attr(windows, windows_subsystem = "windows")]

use std::fs;
use std::io::Cursor;
use std::path::{Path, PathBuf};
use std::process::Command;

static APP: &[u8] = include_bytes!(env!("BCE_PORTABLE_ZIP"));
const VERSION: &str = env!("CARGO_PKG_VERSION");
const EXE: &str = if cfg!(windows) { "boardcraft_engines.exe" } else { "boardcraft_engines" };

fn base() -> PathBuf {
    let root = std::env::var_os("LOCALAPPDATA")
        .or_else(|| std::env::var_os("XDG_CACHE_HOME"))
        .map(PathBuf::from)
        .unwrap_or_else(std::env::temp_dir);
    root.join("BoardCraft Engines")
}

fn unpack(to: &Path) -> Result<(), String> {
    let tmp = to.with_extension("unpacking");
    let _ = fs::remove_dir_all(&tmp);
    fs::create_dir_all(&tmp).map_err(|e| e.to_string())?;
    let mut z = zip::ZipArchive::new(Cursor::new(APP)).map_err(|e| e.to_string())?;
    z.extract(&tmp).map_err(|e| e.to_string())?;
    // Compress-Archive keeps the folder's contents at the top; a zip
    // with one folder at the top is used from inside it.
    let mut top = tmp.clone();
    if !top.join(EXE).exists() {
        if let Some(d) = fs::read_dir(&tmp)
            .ok()
            .and_then(|mut r| r.next())
            .and_then(|e| e.ok())
            .map(|e| e.path())
            .filter(|p| p.join(EXE).exists())
        {
            top = d;
        }
    }
    if !top.join(EXE).exists() {
        return Err(format!("{EXE} is not in the package"));
    }
    let _ = fs::remove_dir_all(to);
    fs::rename(&top, to).map_err(|e| e.to_string())?;
    let _ = fs::remove_dir_all(&tmp);
    Ok(())
}

fn main() {
    let base = base();
    let dir = base.join(format!("app-{VERSION}"));
    if !dir.join(EXE).exists() {
        if let Err(e) = unpack(&dir) {
            eprintln!("BoardCraft Engines: {e}");
            std::process::exit(1);
        }
        // Older versions unpacked before are no longer needed.
        if let Ok(list) = fs::read_dir(&base) {
            for x in list.flatten() {
                let n = x.file_name().to_string_lossy().to_string();
                if n.starts_with("app-") && x.path() != dir {
                    let _ = fs::remove_dir_all(x.path());
                }
            }
        }
    }
    let args: Vec<String> = std::env::args().skip(1).collect();
    match Command::new(dir.join(EXE)).args(&args).current_dir(&dir).spawn() {
        Ok(_) => {}
        Err(e) => {
            eprintln!("BoardCraft Engines: {e}");
            std::process::exit(1);
        }
    }
}
