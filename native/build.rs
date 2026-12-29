fn main() {
    // Without this, cargo reuses an old build-script result and the exe still needs VCRUNTIME140.dll (BUG-139).
    println!("cargo:rerun-if-env-changed=STATIC_VCRUNTIME");
    tauri_build::build()
}
