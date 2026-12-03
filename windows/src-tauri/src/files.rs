//! Where Kay keeps things: `%APPDATA%\Kay` for what is yours (history, recent audio, vocabulary, settings), the
//! counterpart of `~/Library/Application Support/Kay` on the Mac, and `%LOCALAPPDATA%\Kay` for logs.

use std::{env, path::PathBuf};

fn under(variable: &str, fallback: &[&str]) -> PathBuf {
    let base = env::var_os(variable).map(PathBuf::from).unwrap_or_else(|| {
        let mut path = env::var_os("USERPROFILE").map(PathBuf::from).unwrap_or_default();
        for part in fallback {
            path.push(part);
        }
        path
    });
    base.join("Kay")
}

pub fn data() -> PathBuf {
    under("APPDATA", &["AppData", "Roaming"])
}

pub fn logs() -> PathBuf {
    under("LOCALAPPDATA", &["AppData", "Local"]).join("Logs")
}
