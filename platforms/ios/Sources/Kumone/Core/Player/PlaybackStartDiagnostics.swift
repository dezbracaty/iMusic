#if os(iOS)
import AVFoundation
import Foundation
import OSLog

/// Local, process-scoped timing. Only transport state and system route fields are logged.
struct PlaybackStartDiagnostics {
    enum Source: String {
        case local
        case network
        case retainedItem
    }

    private static let logger = Logger(subsystem: "com.jiajia2222.imusic.ios", category: "PlaybackDiagnostics")
    private let attempt: Int
    private let start = ProcessInfo.processInfo.systemUptime
    private var requestedItem: ObjectIdentifier?
    private var loggedWaiting = false

    init(attempt: Int) {
        self.attempt = attempt
        Self.logger.info("playback_requested attempt=\(attempt, privacy: .public) elapsed_ms=0")
    }

    func sourceReady(_ source: Source) {
        Self.logger.info("source_ready attempt=\(attempt, privacy: .public) elapsed_ms=\(elapsed, privacy: .public) source=\(source.rawValue, privacy: .public)")
    }

    mutating func playRequested(item: AVPlayerItem) {
        guard requestedItem == nil else { return }
        requestedItem = ObjectIdentifier(item)
        let attempt = attempt
        let elapsed = elapsed
        Self.logger.info("player_play_requested attempt=\(attempt, privacy: .public) elapsed_ms=\(elapsed, privacy: .public)")
    }

    /// Returns true once the requested item reaches the player's playing state.
    @MainActor
    mutating func observe(_ player: AVPlayer) -> Bool {
        guard let item = player.currentItem, requestedItem == ObjectIdentifier(item) else { return false }
        let attempt = attempt
        let elapsed = elapsed
        switch player.timeControlStatus {
        case .playing:
            let session = AVAudioSession.sharedInstance()
            let outputs = session.currentRoute.outputs
            let ports = outputs.map(\.portType.rawValue).joined(separator: ",")
            let spatial = SpatialAudioRouteStatus(outputs: outputs).rawValue
            let channels = session.outputNumberOfChannels
            let latency = session.outputLatency
            Self.logger.info("player_playing attempt=\(attempt, privacy: .public) elapsed_ms=\(elapsed, privacy: .public) ports=\(ports, privacy: .public) output_channels=\(channels, privacy: .public) route_spatial_status=\(spatial, privacy: .public) output_latency_estimate_ms=\(latency * 1000, privacy: .public)")
            return true
        case .waitingToPlayAtSpecifiedRate:
            if !loggedWaiting {
                loggedWaiting = true
                let reason = player.reasonForWaitingToPlay?.rawValue ?? "unknown"
                Self.logger.info("player_waiting attempt=\(attempt, privacy: .public) elapsed_ms=\(elapsed, privacy: .public) reason=\(reason, privacy: .public)")
            }
        default:
            break
        }
        return false
    }

    private var elapsed: Int {
        Int((ProcessInfo.processInfo.systemUptime - start) * 1000)
    }
}
#endif
