// The engine catalogue (catalog.json in the repository): every engine,
// the games it plays and where its files come from, plus the release's
// builds.json (which files were really built, and their SHA-256). The
// same files the BoardCraft Engines app reads.

use serde_json::{Map, Value};
use std::collections::{BTreeMap, HashSet};

pub const CATALOG_URL: &str =
    "https://raw.githubusercontent.com/kotan-tech/boardcraft-engines/main/catalog.json";

/// How BoardCraft talks to an engine in one game.
#[derive(Clone, Debug)]
pub struct GameUse {
    /// uci, usi, uciXiangqi, uciFairy, uciMancala, uciBoard, ucci, gtp, hub.
    pub protocol: String,
    /// Options set before the first search; '{data:NAME}' stands for the
    /// path of one of the engine's data files.
    pub options: BTreeMap<String, String>,
}

#[derive(Clone, Debug)]
pub struct Engine {
    pub id: String,
    pub name: String,
    pub author: String,
    pub license: String,
    /// open (built and hosted by us), free (from its author) or custom.
    pub kind: String,
    pub homepage: String,
    pub about_en: String,
    pub games: BTreeMap<String, GameUse>,
    /// Platform key -> asset name in the release, or a full URL.
    pub files: BTreeMap<String, String>,
    /// Data file name -> asset name or URL (networks and the like).
    pub data: BTreeMap<String, String>,
    /// Command line arguments; '{data:NAME}' stands for a data file.
    pub args: Vec<String>,
    /// Build stamp of the hosted program; a different one is an update.
    pub build: String,
    /// The program of an engine added by hand in the app (kind custom).
    pub custom_path: String,
}

fn s(v: Option<&Value>) -> String {
    match v {
        Some(Value::String(x)) => x.clone(),
        Some(Value::Null) | None => String::new(),
        Some(x) => x.to_string(),
    }
}

fn strings(v: Option<&Value>) -> BTreeMap<String, String> {
    let mut m = BTreeMap::new();
    if let Some(Value::Object(o)) = v {
        for (k, x) in o {
            m.insert(k.clone(), s(Some(x)));
        }
    }
    m
}

impl Engine {
    pub fn from_json(j: &Map<String, Value>) -> Option<Engine> {
        let mut games = BTreeMap::new();
        if let Some(Value::Object(g)) = j.get("games") {
            for (k, v) in g {
                if let Value::Object(u) = v {
                    games.insert(
                        k.clone(),
                        GameUse {
                            protocol: s(u.get("protocol")),
                            options: strings(u.get("options")),
                        },
                    );
                }
            }
        }
        Some(Engine {
            id: j.get("id")?.as_str()?.to_string(),
            name: s(j.get("name")),
            author: s(j.get("author")),
            license: s(j.get("license")),
            kind: j
                .get("kind")
                .and_then(|v| v.as_str())
                .unwrap_or("open")
                .to_string(),
            homepage: s(j.get("homepage")),
            about_en: s(j.get("about_en")),
            games,
            files: strings(j.get("files")),
            data: strings(j.get("data")),
            args: match j.get("args") {
                Some(Value::Array(a)) => a.iter().map(|x| s(Some(x))).collect(),
                _ => vec![],
            },
            build: s(j.get("build")),
            custom_path: s(j.get("path")),
        })
    }

    pub fn is_custom(&self) -> bool {
        self.kind == "custom"
    }
}

pub struct Catalog {
    pub version: i64,
    /// Base URL of the release assets.
    pub release: String,
    pub engines: Vec<Engine>,
    /// Files the latest release really has (None: unknown).
    pub built: Option<HashSet<String>>,
    /// SHA-256 of the release files.
    pub sha256: BTreeMap<String, String>,
}

impl Catalog {
    pub fn parse(text: &str) -> Result<Catalog, String> {
        let j: Value = serde_json::from_str(text).map_err(|e| e.to_string())?;
        let o = j.as_object().ok_or("catalog is not an object")?;
        let engines = o
            .get("engines")
            .and_then(|v| v.as_array())
            .ok_or("catalog has no engines")?
            .iter()
            .filter_map(|e| e.as_object().and_then(Engine::from_json))
            .collect();
        Ok(Catalog {
            version: o.get("version").and_then(|v| v.as_i64()).unwrap_or(0),
            release: s(o.get("release")),
            engines,
            built: None,
            sha256: BTreeMap::new(),
        })
    }

    /// Full URL of an asset name or URL.
    pub fn url(&self, asset: &str) -> String {
        if asset.starts_with("http://") || asset.starts_with("https://") {
            asset.to_string()
        } else {
            format!("{}{}", self.release, asset)
        }
    }

    /// Reads builds.json of the latest release (quietly offline).
    pub fn load_builds(&mut self, agent: &ureq::Agent) {
        let url = format!("{}builds.json", self.release);
        let Ok(resp) = agent.get(&url).call() else { return };
        let Ok(text) = resp.into_string() else { return };
        let Ok(Value::Object(j)) = serde_json::from_str::<Value>(&text) else { return };
        if let Some(Value::Array(f)) = j.get("files") {
            self.built = Some(f.iter().map(|x| s(Some(x))).collect());
        }
        if let Some(Value::Object(h)) = j.get("sha256") {
            for (k, v) in h {
                self.sha256.insert(k.clone(), s(Some(v)).to_lowercase());
            }
        }
    }

    /// Whether [e] can be installed on [platform].
    pub fn available(&self, e: &Engine, platform: &str) -> bool {
        let Some(asset) = e.files.get(platform) else { return false };
        if asset.starts_with("http://") || asset.starts_with("https://") {
            return true;
        }
        match &self.built {
            Some(b) => b.contains(asset),
            None => true,
        }
    }

    pub fn find(&self, id: &str) -> Option<&Engine> {
        self.engines.iter().find(|e| e.id == id)
    }
}

/// The platform key of this computer in the catalogue.
pub fn platform_key() -> Option<&'static str> {
    if cfg!(all(target_os = "android", target_arch = "aarch64")) {
        Some("android-arm64")
    } else if cfg!(all(target_os = "android", target_arch = "x86_64")) {
        Some("android-x64")
    } else if cfg!(all(target_os = "linux", target_arch = "x86_64")) {
        Some("linux-x64")
    } else if cfg!(all(target_os = "windows", target_arch = "x86_64")) {
        Some("windows-x64")
    } else if cfg!(all(target_os = "linux", target_arch = "aarch64")) {
        Some("linux-arm64")
    } else if cfg!(all(target_os = "windows", target_arch = "aarch64")) {
        Some("windows-arm64")
    } else if cfg!(all(target_os = "freebsd", target_arch = "x86_64")) {
        Some("freebsd-x64")
    } else if cfg!(all(target_os = "freebsd", target_arch = "aarch64")) {
        Some("freebsd-arm64")
    } else if cfg!(all(target_os = "macos", target_arch = "aarch64")) {
        Some("macos-arm64")
    } else if cfg!(all(target_os = "macos", target_arch = "x86_64")) {
        Some("macos-x64")
    } else {
        None
    }
}
