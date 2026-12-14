// Partyline shell: the window loads the board's served /chat page (see tauri.conf.json),
// so the desktop app stays on par with web /chat without a copied frontend.
#[cfg_attr(mobile, tauri::mobile_entry_point)]
pub fn run() {
    tauri::Builder::default()
        .plugin(tauri_plugin_notification::init())
        .run(tauri::generate_context!())
        .expect("error while running Partyline");
}
