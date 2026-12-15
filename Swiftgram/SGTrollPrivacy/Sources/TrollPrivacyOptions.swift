import Foundation

/// Privacy toggles shown in the TrollGram settings screen.
///
/// Storage is the local `app.trollgram.ios.privacy` suite and every protection
/// ships enabled. `TrollPrivacyBootstrap` mirrors the values into TelegramCore.
public enum TrollPrivacyOptions {
    public static var defaults: UserDefaults {
        return UserDefaults(suiteName: "app.trollgram.ios.privacy") ?? .standard
    }

    public static func flag(_ key: String) -> Bool {
        if defaults.object(forKey: key) == nil {
            // Everything ships enabled except Ghost Mode, which the user enters explicitly.
            return key != "tg_privacy_ghost_mode"
        }
        return defaults.bool(forKey: key)
    }

    /// Key of the row the user just flipped; consumed by the settings controller.
    public static var pendingKey: String?

    public static func setFlag(_ key: String, _ value: Bool) {
        defaults.set(value, forKey: key)
        defaults.synchronize()
    }

    private static func antiDeleteKey(peerId: Int64) -> String {
        return "tg_privacy_antidelete_peer_\(peerId)"
    }

    /// Per-chat "keep deleted messages"; follows the global flag until set.
    public static func antiDelete(peerId: Int64) -> Bool {
        let key = antiDeleteKey(peerId: peerId)
        if defaults.object(forKey: key) == nil {
            return flag("tg_privacy_anti_delete")
        }
        return defaults.bool(forKey: key)
    }

    public static func setAntiDelete(peerId: Int64, _ value: Bool) {
        setFlag(antiDeleteKey(peerId: peerId), value)
    }

    public static var rows: [(key: String, title: String)] {
        return [
            ("tg_privacy_anti_delete", "Anti-Delete Messages"),
            ("tg_privacy_edit_history", "Edit History"),
            ("tg_privacy_ghost_mode", "Ghost Mode"),
            ("tg_privacy_ghost_hide_online", "Hide Online Status"),
            ("tg_privacy_ghost_hide_read", "Hide Read Receipts"),
            ("tg_privacy_ghost_hide_typing", "Hide Typing Status"),
            ("tg_privacy_ghost_hide_upload", "Hide Uploading Status"),
            ("tg_privacy_view_once", "View Once Media"),
            ("tg_privacy_allow_copy", "Copy Protected Content"),
            ("tg_privacy_remove_sponsored", "Remove Sponsored Messages")
        ]
    }
}
