import SwiftUI

enum AudioQuality: String, CaseIterable, Identifiable {
    // allCases is used by the player and download pickers. Keep the order
    // highest-to-lowest so the best declared source tier appears first.
    case master
    case atmos
    case dolby
    case surround
    case hires
    case lossless
    case exhigh
    case higher
    case standard

    var id: String { rawValue }

    var displayName: String {
        switch self {
        case .master: return "母带"
        case .atmos: return "全景声"
        case .dolby: return "杜比全景声"
        case .surround: return "环绕声"
        case .hires: return "Hi-Res"
        case .lossless: return "无损"
        case .exhigh: return "极高"
        case .higher: return "较高"
        case .standard: return "标准"
        }
    }

    var badge: String {
        switch self {
        case .master: return "母带"
        case .atmos: return "全景声"
        case .dolby: return "杜比全景声"
        case .surround: return "环绕声"
        case .hires: return "高解析"
        case .lossless: return "无损"
        case .exhigh: return "极高"
        case .higher: return "较高"
        case .standard: return "标准"
        }
    }

    var lxType: String {
        switch self {
        case .master: return "jymaster"
        case .atmos: return "atmos"
        case .dolby: return "dolby"
        case .surround: return "surround"
        case .hires: return "flac24bit"
        case .lossless: return "flac"
        case .exhigh, .higher: return "320k"
        case .standard: return "128k"
        }
    }

    /// Technical label shown in the picker. It never claims a tier that the
    /// active source did not advertise.
    var sourceDisplayName: String {
        switch self {
        case .master: return "母带 / Master"
        case .atmos: return "全景声 / Atmos"
        case .dolby: return "杜比全景声 / Dolby"
        case .surround: return "环绕声 / Surround"
        case .hires: return "Hi-Res / FLAC 24-bit"
        case .lossless: return "无损 FLAC"
        case .exhigh, .higher: return "320 kbps"
        case .standard: return "128 kbps"
        }
    }

    /// Short format tag for the player timeline, like the system "Lossless"
    /// badge. Use `sourceDisplayName` wherever a full description fits.
    var badgeName: String {
        switch self {
        case .master: return "Master"
        case .atmos, .dolby: return "Dolby Atmos"
        case .surround: return "环绕声"
        case .hires: return "Hi-Res 无损"
        case .lossless: return "无损"
        case .exhigh, .higher: return "320K"
        case .standard: return "128K"
        }
    }

    init?(lxType: String) {
        switch lxType.lowercased().trimmingCharacters(in: .whitespacesAndNewlines) {
        case "master", "jymaster", "master_quality", "master-quality": self = .master
        case "atmos", "immersive": self = .atmos
        case "dolby", "dolby-atmos", "dolbyatmos": self = .dolby
        case "surround", "spatial", "spatial-audio": self = .surround
        case "128", "128k", "m4a", "mp3": self = .standard
        case "320", "320k": self = .exhigh
        case "flac", "lossless", "ape": self = .lossless
        case "flac24bit", "flac24", "hires", "highres": self = .hires
        default: return nil
        }
    }

    var isPlatformSpecific: Bool {
        switch self {
        case .master, .atmos, .dolby, .surround: return true
        default: return false
        }
    }

    /// NetEase's official account endpoint uses different level names from
    /// LX User API. Keep this mapping in one place so the player can request
    /// an account URL without changing the third-party source protocol.
    var neteaseLevel: String {
        switch self {
        case .master: return "jymaster"
        case .atmos: return "jyeffect"
        case .dolby: return "dolby"
        case .surround: return "sky"
        case .hires: return "hires"
        case .lossless: return "lossless"
        case .exhigh, .higher: return "exhigh"
        case .standard: return "standard"
        }
    }

    init?(neteaseLevel: String) {
        switch neteaseLevel.lowercased().trimmingCharacters(in: .whitespacesAndNewlines) {
        case "jymaster", "master": self = .master
        case "jyeffect", "atmos", "immersive": self = .atmos
        case "dolby", "dolby_atmos": self = .dolby
        case "sky", "surround", "spatial": self = .surround
        case "hires", "highres": self = .hires
        case "lossless", "flac": self = .lossless
        case "exhigh", "higher": self = .exhigh
        case "standard", "128k": self = .standard
        default: return nil
        }
    }
}

/// Selects which authorized playback route is attempted first on iOS.
/// `automatic` is the safe default: prefer a logged-in account source for the
/// matching catalogue, then fall back to enabled LX sources when it cannot
/// provide a full-length URL.
enum PlaybackSourceMode: String, CaseIterable, Identifiable {
    case thirdParty

    var id: String { rawValue }

    var displayName: String {
        String(localized: "第三方音源")
    }

    var explanation: String {
        String(localized: "只使用已导入并启用的 LX 音源")
    }
}

enum AppAppearance: String, CaseIterable, Identifiable {
    case auto, light, dark

    var id: String { rawValue }

    var displayName: String {
        switch self {
        case .auto: return String(localized: "跟随系统")
        case .light: return String(localized: "浅色")
        case .dark: return String(localized: "深色")
        }
    }

    var colorScheme: ColorScheme? {
        switch self {
        case .auto: return nil
        case .light: return .light
        case .dark: return .dark
        }
    }
}

/// Japanese lyric annotation mode. The legacy boolean is migrated below so
/// existing installations keep their previous romaji preference.
enum LyricsAnnotation: String, CaseIterable, Identifiable {
    case off
    case romaji
    case furigana

    var id: String { rawValue }

    var displayName: String {
        switch self {
        case .off: return String(localized: "关闭")
        case .romaji: return String(localized: "罗马音")
        case .furigana: return String(localized: "汉字读音")
        }
    }
}

/// One fixed Apple Music-style lyric presentation.
enum LyricsDisplayStyle: String {
    case amll
}

/// The home page has one recommendation family at a time. The platform used
/// by LX recommendations is configured separately so aggregate search never
/// accidentally becomes the home page provider.
enum HomeRecommendationMode: String, CaseIterable, Identifiable {
    case lx
    case netease

    var id: String { rawValue }

    var displayName: String {
        switch self {
        case .lx: return "LX 推荐"
        case .netease: return "网易云推荐"
        }
    }
}

@MainActor
final class SettingsManager: ObservableObject {
    static let shared = SettingsManager()

    private enum Keys {
        static let quality = "settings.audioQuality"
        static let playbackSourceMode = "settings.playbackSourceMode"
        static let appearance = "settings.appearance"
        static let showTranslation = "settings.showLyricsTranslation"
        static let showRomaji = "settings.showLyricsRomaji"
        static let lyricsAnnotation = "settings.lyricsAnnotation"
        static let lyricsDisplayStyle = "settings.lyricsDisplayStyle"
        static let volume = "settings.volume"
        static let fmMode = "settings.fmMode"
        static let unblock = "settings.enableUnblock"
        static let autoCheckUpdates = "settings.autoCheckUpdates"
        static let desktopLyrics = "settings.showDesktopLyrics"
        static let desktopLyricsCentered = "settings.desktopLyricsCentered"
        static let homeRecommendationMode = "settings.homeRecommendationMode"
        static let homeRecommendationPlatform = "settings.homeRecommendationPlatform"
        static let sourcePlatformFallback = "settings.sourcePlatformFallback"
        #if os(iOS)
        static let stereoSpatialization = "settings.allowStereoSpatialization"
        #endif
    }

    @Published var audioQuality: AudioQuality {
        didSet { UserDefaults.standard.set(audioQuality.rawValue, forKey: Keys.quality) }
    }

    @Published var playbackSourceMode: PlaybackSourceMode {
        didSet { UserDefaults.standard.set(playbackSourceMode.rawValue, forKey: Keys.playbackSourceMode) }
    }

    @Published var appearance: AppAppearance {
        didSet { UserDefaults.standard.set(appearance.rawValue, forKey: Keys.appearance) }
    }

    @Published var showLyricsTranslation: Bool {
        didSet { UserDefaults.standard.set(showLyricsTranslation, forKey: Keys.showTranslation) }
    }

    /// Check for updates on launch. When off, no update sheet appears
    /// automatically; the user can still check manually (#42).
    @Published var autoCheckUpdates: Bool {
        didSet {
            UserDefaults.standard.set(autoCheckUpdates, forKey: Keys.autoCheckUpdates)
            #if os(macOS)
            UpdaterManager.shared.setAutomaticChecks(autoCheckUpdates)
            #endif
        }
    }

    /// Romaji line above Japanese lyrics.
    @Published var showLyricsRomaji: Bool {
        didSet { UserDefaults.standard.set(showLyricsRomaji, forKey: Keys.showRomaji) }
    }

    @Published var lyricsAnnotation: LyricsAnnotation {
        didSet { UserDefaults.standard.set(lyricsAnnotation.rawValue, forKey: Keys.lyricsAnnotation) }
    }

    @Published var lyricsDisplayStyle: LyricsDisplayStyle {
        didSet { UserDefaults.standard.set(lyricsDisplayStyle.rawValue, forKey: Keys.lyricsDisplayStyle) }
    }

    /// Resolve gray tracks from third-party sources (UnblockNeteaseMusic-style).
    @Published var enableUnblock: Bool {
        didSet { UserDefaults.standard.set(enableUnblock, forKey: Keys.unblock) }
    }

    /// Floating desktop lyrics window (LyricsX-style).
    @Published var showDesktopLyrics: Bool {
        didSet { UserDefaults.standard.set(showDesktopLyrics, forKey: Keys.desktopLyrics) }
    }

    /// Keep desktop lyrics horizontally centered while retaining the saved
    /// vertical position. When disabled, the user can freely place the box.
    @Published var desktopLyricsCentered: Bool {
        didSet { UserDefaults.standard.set(desktopLyricsCentered, forKey: Keys.desktopLyricsCentered) }
    }

    @Published var homeRecommendationMode: HomeRecommendationMode {
        didSet { UserDefaults.standard.set(homeRecommendationMode.rawValue, forKey: Keys.homeRecommendationMode) }
    }

    /// A single LX catalogue provider for the home page. `.aggregate` is
    /// deliberately not a valid value here; it belongs to Search only.
    @Published var homeRecommendationPlatform: LXCatalogPlatform {
        didSet { UserDefaults.standard.set(homeRecommendationPlatform.rawValue, forKey: Keys.homeRecommendationPlatform) }
    }

    /// Try other LX platform adapters when the selected playback source cannot
    /// resolve a track. This is enabled by default for uninterrupted playback.
    @Published var enableSourcePlatformFallback: Bool {
        didSet { UserDefaults.standard.set(enableSourcePlatformFallback, forKey: Keys.sourcePlatformFallback) }
    }

#if os(iOS)
    @Published var allowStereoSpatialization: Bool {
        didSet { UserDefaults.standard.set(allowStereoSpatialization, forKey: Keys.stereoSpatialization) }
    }
#endif

    private init() {
        let defaults = UserDefaults.standard
#if os(iOS)
        allowStereoSpatialization = defaults.bool(forKey: Keys.stereoSpatialization)
#endif
        defaults.removeObject(forKey: "settings.nowPlayingMode")
        defaults.removeObject(forKey: "settings.lyricsDisplayStyle")
        if !defaults.bool(forKey: "migration.removedBilibiliFeature.v1") {
            let didRemoveCredential = ProviderSessionSupport.deleteCookie(
                service: "com.moumusic.bilibili.session"
            )
            defaults.removeObject(forKey: "settings.bilibiliContentEnabled")
            if didRemoveCredential {
                defaults.set(true, forKey: "migration.removedBilibiliFeature.v1")
            }
        }
        audioQuality = defaults.string(forKey: Keys.quality).flatMap(AudioQuality.init(rawValue:)) ?? .exhigh
        // Platform-account audio was removed from the product flow. Migrate
        // older installs to the only supported route so stored preferences
        // cannot silently keep requesting an official stream.
        playbackSourceMode = .thirdParty
        defaults.set(PlaybackSourceMode.thirdParty.rawValue, forKey: Keys.playbackSourceMode)
        appearance = defaults.string(forKey: Keys.appearance).flatMap(AppAppearance.init) ?? .auto
        showLyricsTranslation = defaults.object(forKey: Keys.showTranslation) as? Bool ?? true
        showLyricsRomaji = defaults.object(forKey: Keys.showRomaji) as? Bool ?? false
        let legacyRomaji = defaults.object(forKey: Keys.showRomaji) as? Bool ?? false
        lyricsAnnotation = defaults.string(forKey: Keys.lyricsAnnotation)
            .flatMap(LyricsAnnotation.init) ?? (legacyRomaji ? .romaji : .off)
        lyricsDisplayStyle = .amll
        defaults.removeObject(forKey: "settings.verbatimLyrics")
        defaults.removeObject(forKey: "settings.lyricsOffset")
        enableUnblock = defaults.object(forKey: Keys.unblock) as? Bool ?? false
        autoCheckUpdates = defaults.object(forKey: Keys.autoCheckUpdates) as? Bool ?? true
        showDesktopLyrics = defaults.object(forKey: Keys.desktopLyrics) as? Bool ?? false
        desktopLyricsCentered = defaults.object(forKey: Keys.desktopLyricsCentered) as? Bool ?? false
        homeRecommendationMode = defaults.string(forKey: Keys.homeRecommendationMode)
            .flatMap(HomeRecommendationMode.init) ?? .lx
        let storedPlatform = defaults.string(forKey: Keys.homeRecommendationPlatform)
            .flatMap(LXCatalogPlatform.init)
        homeRecommendationPlatform = storedPlatform.flatMap {
            LXCatalogPlatform.discoveryCases.contains($0) ? $0 : nil
        } ?? .wy
        enableSourcePlatformFallback = defaults.object(forKey: Keys.sourcePlatformFallback) as? Bool ?? true
    }
}
