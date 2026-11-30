import AVFoundation
import XCTest
@testable import KumoneCore

@MainActor
final class PlaybackSpatializationTests: XCTestCase {
    func testPreferencePersistsBothValuesInAppDefaults() {
        let settings = SettingsManager.shared
        let defaults = UserDefaults.standard
        let key = "settings.allowStereoSpatialization"
        let initialValue = settings.allowStereoSpatialization
        let initialStoredValue = defaults.object(forKey: key)
        defer {
            settings.allowStereoSpatialization = initialValue
            defaults.set(initialStoredValue, forKey: key)
        }

        settings.allowStereoSpatialization = true
        XCTAssertEqual(defaults.object(forKey: key) as? Bool, true)
        settings.allowStereoSpatialization = false
        XCTAssertEqual(defaults.object(forKey: key) as? Bool, false)
    }

    func testOptInAndOptOutPreserveEachItemsOriginalPolicy() throws {
        let localURL = try XCTUnwrap(Bundle.module.url(
            forResource: "tone-128", withExtension: "m4a", subdirectory: "AudioFixtures"
        ))
        let streamingURL = try XCTUnwrap(URL(string: "https://example.invalid/stream.m3u8"))
        let items = [AVPlayerItem(url: localURL), AVPlayerItem(url: streamingURL)]

        for item in items {
            let original = item.allowedAudioSpatializationFormats
            let spatialization = PlaybackSpatialization(item: item)

            spatialization.apply(to: item, allowStereo: false)
            XCTAssertEqual(item.allowedAudioSpatializationFormats, original)
            spatialization.apply(to: item, allowStereo: true)
            XCTAssertEqual(item.allowedAudioSpatializationFormats, original.union(.monoAndStereo))
            spatialization.apply(to: item, allowStereo: false)
            XCTAssertEqual(item.allowedAudioSpatializationFormats, original)
        }
    }

    func testAbsentRouteIsUnknown() {
        XCTAssertEqual(SpatialAudioRouteStatus(outputs: []), .unknown)
    }
}
