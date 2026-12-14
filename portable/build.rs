// The app's icon and name on the portable program (Windows only).
fn main() {
    println!("cargo:rerun-if-env-changed=BCE_PORTABLE_ZIP");
    println!("cargo:rerun-if-changed=portable.rc");
    if std::env::var("CARGO_CFG_TARGET_OS").as_deref() == Ok("windows") {
        embed_resource::compile("portable.rc", embed_resource::NONE);
    }
}
