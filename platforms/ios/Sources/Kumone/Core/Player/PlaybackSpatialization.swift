#if os(iOS)
import AVFoundation

struct PlaybackSpatialization {
    private let systemFormats: AVAudioSpatializationFormats

    init(item: AVPlayerItem) {
        systemFormats = item.allowedAudioSpatializationFormats
    }

    func apply(to item: AVPlayerItem, allowStereo: Bool) {
        let formats = allowStereo ? systemFormats.union(.monoAndStereo) : systemFormats
        if item.allowedAudioSpatializationFormats != formats {
            item.allowedAudioSpatializationFormats = formats
        }
    }
}

enum SpatialAudioRouteStatus: String {
    case unknown
    case enabled
    case notEnabled

    init(outputs: [AVAudioSessionPortDescription]) {
        guard !outputs.isEmpty else {
            self = .unknown
            return
        }
        self = outputs.contains(where: \.isSpatialAudioEnabled) ? .enabled : .notEnabled
    }
}
#endif
