// The commands on a database of its own folder.

use bc_db::cli::Ctx;
use serde_json::Value;

struct Dir(std::path::PathBuf);

impl Drop for Dir {
    fn drop(&mut self) {
        let _ = std::fs::remove_dir_all(&self.0);
    }
}

const GAMES: &str = r#"[Event "Tal Memorial"]
[Date "2012.06.??"]
[White "Carlsen, Magnus"]
[Black "Aronian, Levon"]
[Result "1-0"]
[WhiteElo "2835"]
[BlackElo "2825"]

1. e4 {[%clk 1:59:00] best} e5 2. Nf3 Nc6 (2... Nf6) 3. Bb5! a6 4. Ba4 1-0

[Event "Open"]
[Date "2020.01.02"]
[White "Şahin, Ömer"]
[Black "Magnus Carlsen"]
[Result "1/2-1/2"]

1. Nf3 Nc6 2. e4 e5 3. Bb5 1/2-1/2

[Event "Broken"]
[White "A"]
[Black "B"]
[Result "0-1"]

1. e4 e5 2. Ke3 0-1
"#;

#[test]
fn a_database_from_start_to_end() {
    let dir = Dir(std::env::temp_dir().join(format!("bc-db-test-{}", std::process::id())));
    std::fs::create_dir_all(&dir.0).unwrap();
    let file = dir.0.join("a.pgn");
    std::fs::write(&file, GAMES).unwrap();
    let file = file.to_str().unwrap().to_string();
    let mut c = Ctx::new(Some(dir.0.clone()));
    let mut run = |a: &[&str]| -> Result<Value, String> {
        c.run(&a.iter().map(|x| x.to_string()).collect::<Vec<_>>()).map(|o| o.json)
    };
    let r = run(&["import", "t", &file]).unwrap();
    assert_eq!((&r["added"], &r["refused"]), (&2.into(), &1.into()));
    let total = |v: Result<Value, String>| v.unwrap()["total"].as_u64().unwrap();
    // The same position by two orders of moves.
    assert_eq!(total(run(&["search", "t", "--moves", "e4 e5 Nf3 Nc6 Bb5"])), 2);
    assert_eq!(total(run(&["search", "t", "--moves", "e4 e5 Nf3 Nc6 Bb5", "--exact"])), 1);
    assert_eq!(total(run(&["search", "t", "--player", "magnus carlsen"])), 2);
    assert_eq!(total(run(&["search", "t", "--player", "omer sahin"])), 1);
    assert_eq!(total(run(&["search", "t", "--player", "carlsen", "--won"])), 1);
    assert_eq!(total(run(&["search", "t", "--from", "2013"])), 1);
    assert_eq!(total(run(&["search", "t", "--to", "2012"])), 1);
    assert_eq!(total(run(&["search", "t", "--eco", "C60-C99", "--elo", "2800", "--both"])), 1);
    let t = run(&["tree", "t", "--moves", "e4 e5 Nf3 Nc6 Bb5"]).unwrap();
    assert_eq!((&t["total"], &t["moves"][0]["move"]), (&1.into(), &"a6".into()));
    let g = run(&["show", "t", "1"]).unwrap();
    assert!(g["notes"].as_str().unwrap().contains("{best}") && g["moves"].as_array().unwrap().len() == 7);
    // Changes keep the index right.
    run(&["edit", "t", "1", "--result", "draw", "--moves", "d4 d5 c4"]).unwrap();
    assert_eq!(total(run(&["search", "t", "--moves", "d4 d5 c4"])), 1);
    assert_eq!(total(run(&["search", "t", "--moves", "e4"])), 0);
    run(&["delete", "t", "1"]).unwrap();
    assert_eq!(total(run(&["ls", "t"])), 1);
    run(&["restore", "t"]).unwrap();
    assert!(run(&["edit", "t", "1", "--moves", "d4 d4"]).is_err());
    run(&["import", "t", &file]).unwrap();
    assert_eq!(run(&["dedupe", "t", "--yes"]).unwrap()["deleted"], 1);
    run(&["add", "t", "--moves", "1. e4 c5", "--first", "X", "--second", "Y", "--result", "0-1"]).unwrap();
    run(&["copy", "t", "u", "--player", "carlsen"]).unwrap();
    assert_eq!(run(&["merge", "t", "u"]).unwrap()["from"][0]["added"], 0);
    for k in ["check", "compact", "check", "reindex", "check"] {
        let r = run(&[k, "t"]).unwrap();
        assert!(k != "check" || r["problems"].as_array().unwrap().is_empty(), "{r}");
    }
    // Shallow index, deep search.
    run(&["reindex", "t", "--depth", "1"]).unwrap();
    assert_eq!(total(run(&["search", "t", "--moves", "d4 d5 c4"])), 0);
    assert_eq!(total(run(&["search", "t", "--moves", "d4 d5 c4", "--deep"])), 1);
    let out = dir.0.join("x.pgn").to_str().unwrap().to_string();
    let n = run(&["export", "t", &out]).unwrap()["games"].as_u64().unwrap();
    assert_eq!(run(&["import", "v", &out]).unwrap()["added"].as_u64().unwrap(), n);
    assert!(run(&["remove", "t"]).is_err());
    run(&["remove", "t", "--yes"]).unwrap();
    assert!(run(&["ls", "t"]).is_err());
}

#[test]
fn a_position_needs_no_database() {
    let mut c = Ctx::new(Some(std::env::temp_dir().join("bc-db-no-such-folder")));
    let mut ask = |a: &[&str]| -> Value { c.run(&a.iter().map(|x| x.to_string()).collect::<Vec<_>>()).unwrap().json };
    for g in bc_db::rules::GAMES.iter() {
        for r in g.rules {
            let j = ask(&["board", "--rules", r.id(), "--legal"]);
            assert!(!j["legal"].as_array().unwrap().is_empty(), "{}", r.id());
            // The position it gives is one it reads.
            let fen = j["position"].as_str().unwrap().to_string();
            assert_eq!(ask(&["board", "--rules", r.id(), "--position", &fen])["code"], j["code"], "{}", r.id());
            // A move played, and the position after it read again.
            let m = j["legal"][0]["move"].as_str().unwrap().to_string();
            let after = ask(&["board", "--rules", r.id(), "--moves", &m]);
            assert_eq!(after["moves"].as_array().unwrap().len(), 1, "{}", r.id());
            assert_ne!(after["code"], j["code"], "{}", r.id());
        }
    }
}
