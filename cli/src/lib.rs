//! BoardCraft Engines from the command line.
//!
//! The same catalogue, folder and registry as the BoardCraft Engines app
//! (<https://github.com/kotan-tech/boardcraft-engines>): engines installed
//! here are found by BoardCraft and by the app, and the other way round.

pub mod catalog;
pub mod pathlink;
pub mod store;

pub use catalog::{platform_key, Catalog, Engine};
pub use store::{default_root, Store, VERSION};
