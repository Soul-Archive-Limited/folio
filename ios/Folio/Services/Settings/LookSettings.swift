import Foundation

/// How Folio looks — design, theme colour, season effect, celebrations, to-dos — following the account
/// (owner request, 18 Dec 2026): sign in anywhere, iPhone or web, and it looks the way you left
/// it. Each stays in `UserDefaults` where its views read it, and travels inside the encrypted
/// settings record. A missing field means "leave this device as it is", so older builds, which
/// drop the fields when they save settings, never reset anyone's look.
nonisolated struct LookSettings: Codable, Equatable, Sendable {
    var design: String?
    var themeColor: String?
    var themeCustomColor: String?
    var seasonEffect: String?
    var celebrations: Bool?
    var showsTodo: Bool?

    static let keys = [AppDesign.key, ThemeStore.choiceKey, ThemeStore.customKey, SeasonEffectSetting.key, Celebration.settingKey,
                       TodoSetting.key]

    static func current(in defaults: UserDefaults = .standard) -> LookSettings {
        LookSettings(design: defaults.string(forKey: AppDesign.key),
                     themeColor: defaults.string(forKey: ThemeStore.choiceKey),
                     themeCustomColor: defaults.string(forKey: ThemeStore.customKey),
                     seasonEffect: defaults.string(forKey: SeasonEffectSetting.key),
                     celebrations: defaults.object(forKey: Celebration.settingKey) as? Bool,
                     showsTodo: defaults.object(forKey: TodoSetting.key) as? Bool)
    }

    /// Writes the fields that are set; the rest stay as they are on this device.
    func apply(to defaults: UserDefaults = .standard) {
        if let design { defaults.set(design, forKey: AppDesign.key) }
        if let themeColor { defaults.set(themeColor, forKey: ThemeStore.choiceKey) }
        if let themeCustomColor { defaults.set(themeCustomColor, forKey: ThemeStore.customKey) }
        if let seasonEffect { defaults.set(seasonEffect, forKey: SeasonEffectSetting.key) }
        if let celebrations { defaults.set(celebrations, forKey: Celebration.settingKey) }
        if let showsTodo { defaults.set(showsTodo, forKey: TodoSetting.key) }
    }

    /// Signing out leaves the iPhone like new.
    static func remove(from defaults: UserDefaults = .standard) {
        for key in keys { defaults.removeObject(forKey: key) }
    }
}
