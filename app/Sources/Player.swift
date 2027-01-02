import AtlasCore
import AVFoundation
import MediaPlayer
import Observation
import SwiftUI

/// Plays the recorded narration, also with the screen locked, and remembers the place.
@MainActor
@Observable
final class NarrationPlayer {
    private(set) var section: NarrationSection?
    private(set) var isPlaying = false
    private(set) var isLoading = false
    private(set) var failed = false
    private(set) var elapsed = 0.0
    private(set) var duration = 0.0
    var rate: Float = 1 {
        didSet {
            player.defaultRate = rate
            guard isPlaying else { return }
            player.rate = rate
            // The lock screen keeps its own clock, so tell it the new speed and position.
            let now = player.currentTime().seconds
            if now.isFinite { elapsed = now }
            updateNowPlaying()
        }
    }

    @ObservationIgnored private let player = AVPlayer()
    @ObservationIgnored private var statusWatch: NSKeyValueObservation?
    @ObservationIgnored private var itemWatch: NSKeyValueObservation?
    @ObservationIgnored private var timeWatch: Any?
    @ObservationIgnored private var commandsReady = false
    @ObservationIgnored private var wantsToPlay = false
    @ObservationIgnored private var lastSaved = 0.0

    /// The part heard last, for "Continue listening".
    var lastHeard: NarrationSection? {
        let id = UserDefaults.standard.integer(forKey: "narrationSection")
        return NarrationSection.all.first { $0.id == id }
    }

    init() {
        statusWatch = player.observe(\.timeControlStatus) { [weak self] player, _ in
            let status = player.timeControlStatus
            guard let self else { return }
            Task { @MainActor in self.statusChanged(status) }
        }
        // The token must be kept, or the updates can stop.
        timeWatch = player.addPeriodicTimeObserver(forInterval: CMTime(seconds: 0.5, preferredTimescale: 600), queue: .main) { [weak self] time in
            let seconds = time.seconds
            guard let self else { return }
            Task { @MainActor in self.tick(seconds) }
        }
        _ = NotificationCenter.default.addObserver(forName: .AVPlayerItemDidPlayToEndTime, object: nil, queue: .main) { [weak self] note in
            let finished = (note.object as? AVPlayerItem).map(ObjectIdentifier.init)
            guard let self else { return }
            Task { @MainActor in self.finished(finished) }
        }
        _ = NotificationCenter.default.addObserver(forName: AVAudioSession.interruptionNotification, object: nil, queue: .main) { [weak self] note in
            let type = note.userInfo?[AVAudioSessionInterruptionTypeKey] as? UInt
            let options = note.userInfo?[AVAudioSessionInterruptionOptionKey] as? UInt ?? 0
            let resume = type == AVAudioSession.InterruptionType.ended.rawValue
                && AVAudioSession.InterruptionOptions(rawValue: options).contains(.shouldResume)
            guard resume, let self else { return }
            Task { @MainActor in if self.wantsToPlay { self.player.play() } }
        }
        // Unplugged headphones or a lost car connection: stop, and stay stopped.
        _ = NotificationCenter.default.addObserver(forName: AVAudioSession.routeChangeNotification, object: nil, queue: .main) { [weak self] note in
            let reason = note.userInfo?[AVAudioSessionRouteChangeReasonKey] as? UInt
            guard reason == AVAudioSession.RouteChangeReason.oldDeviceUnavailable.rawValue, let self else { return }
            Task { @MainActor in self.pause() }
        }
    }

    func play(_ next: NarrationSection, autoplay: Bool = true) {
        if next != section || failed {
            let resumeAt = lastHeard == next ? UserDefaults.standard.double(forKey: "narrationSeconds") : 0
            section = next
            failed = false
            elapsed = 0
            lastSaved = 0
            duration = Double(next.seconds)
            let item = AVPlayerItem(url: next.url)
            itemWatch = item.observe(\.status) { [weak self] item, _ in
                guard item.status == .failed, let self else { return }
                Task { @MainActor in
                    self.failed = true
                    self.isLoading = false
                }
            }
            player.replaceCurrentItem(with: item)
            if resumeAt > 5, resumeAt < duration - 5 { seek(to: resumeAt) }
        }
        if autoplay { resume() }
    }

    func toggle() { isPlaying || isLoading ? pause() : resume() }

    func resume() {
        guard let section else { return }
        if failed { play(section, autoplay: false) }
        let session = AVAudioSession.sharedInstance()
        try? session.setCategory(.playback, mode: .spokenAudio)
        try? session.setActive(true)
        wantsToPlay = true
        player.defaultRate = rate
        player.play()
        setUpRemoteControls()
    }

    func pause() {
        wantsToPlay = false
        player.pause()
        save()
    }

    func stop() {
        pause()
        player.replaceCurrentItem(with: nil)
        section = nil
        MPNowPlayingInfoCenter.default().nowPlayingInfo = nil
        try? AVAudioSession.sharedInstance().setActive(false, options: .notifyOthersOnDeactivation)
    }

    func seek(to seconds: Double) {
        elapsed = min(max(seconds, 0), duration)
        player.seek(to: CMTime(seconds: elapsed, preferredTimescale: 600))
        updateNowPlaying()
    }

    func skip(_ seconds: Double) { seek(to: elapsed + seconds) }

    func move(_ step: Int) {
        guard let section, let next = NarrationSection.all.first(where: { $0.id == section.id + step }) else { return }
        play(next)
    }

    private func finished(_ item: ObjectIdentifier?) {
        guard item == player.currentItem.map(ObjectIdentifier.init), let section else { return }
        if section.id == NarrationSection.all.last?.id {
            // Rewind, so Play starts the last part again.
            pause()
            seek(to: 0)
            remember(section.id, at: 0)
        } else {
            remember(section.id + 1, at: 0)
            move(1)
        }
    }

    private func statusChanged(_ status: AVPlayer.TimeControlStatus) {
        isPlaying = status == .playing
        isLoading = status == .waitingToPlayAtSpecifiedRate && !failed
        updateNowPlaying()
    }

    private func tick(_ seconds: Double) {
        guard seconds.isFinite, isPlaying else { return }
        elapsed = seconds
        if let total = player.currentItem?.duration.seconds, total.isFinite, total > 0 { duration = total }
        if abs(seconds - lastSaved) > 5 { save() }
    }

    private func save() {
        guard let section, elapsed > 0 else { return }
        lastSaved = elapsed
        remember(section.id, at: elapsed)
    }

    private func remember(_ id: Int, at seconds: Double) {
        UserDefaults.standard.set(id, forKey: "narrationSection")
        UserDefaults.standard.set(seconds, forKey: "narrationSeconds")
    }

    private func setUpRemoteControls() {
        guard !commandsReady else { return }
        commandsReady = true
        let center = MPRemoteCommandCenter.shared()
        center.playCommand.addTarget { [weak self] _ in
            Task { @MainActor in self?.resume() }
            return .success
        }
        center.pauseCommand.addTarget { [weak self] _ in
            Task { @MainActor in self?.pause() }
            return .success
        }
        // Headset buttons and many cars send a single play/pause command.
        center.togglePlayPauseCommand.addTarget { [weak self] _ in
            Task { @MainActor in self?.toggle() }
            return .success
        }
        center.skipForwardCommand.preferredIntervals = [15]
        center.skipForwardCommand.addTarget { [weak self] _ in
            Task { @MainActor in self?.skip(15) }
            return .success
        }
        center.skipBackwardCommand.preferredIntervals = [15]
        center.skipBackwardCommand.addTarget { [weak self] _ in
            Task { @MainActor in self?.skip(-15) }
            return .success
        }
    }

    private func updateNowPlaying() {
        guard let section else { return }
        var info: [String: Any] = [
            MPMediaItemPropertyTitle: section.title,
            MPMediaItemPropertyArtist: "LibriVox",
            MPMediaItemPropertyPlaybackDuration: duration,
            MPNowPlayingInfoPropertyElapsedPlaybackTime: elapsed,
            MPNowPlayingInfoPropertyPlaybackRate: isPlaying ? Double(rate) : 0
        ]
        if let image = UIImage(named: "hall") {
            info[MPMediaItemPropertyArtwork] = MPMediaItemArtwork(boundsSize: image.size) { @Sendable _ in image }
        }
        MPNowPlayingInfoCenter.default().nowPlayingInfo = info
    }
}

/// A small bar above the tabs while a recording is loaded.
struct MiniPlayer: View {
    @Environment(NarrationPlayer.self) private var player
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var expanded = false

    var body: some View {
        Group {
            if let section = player.section {
                HStack(spacing: 12) {
                    Button { expanded = true } label: {
                        HStack(spacing: 10) {
                            Painting(name: "hall").frame(width: 34, height: 44).clipShape(Arch())
                            VStack(alignment: .leading, spacing: 2) {
                                Text(section.title).font(.system(.subheadline, design: .serif).weight(.semibold)).lineLimit(1)
                                if player.failed {
                                    Text("Could not load. Check your connection.").font(.caption2).foregroundStyle(Theme.copper)
                                } else {
                                    Text("Read by LibriVox volunteers").font(.caption2).foregroundStyle(Theme.muted)
                                }
                            }
                            Spacer(minLength: 0)
                        }
                    }
                    .buttonStyle(.plain)
                    if player.isLoading { ProgressView() }
                    Button { player.toggle() } label: {
                        Image(systemName: player.isPlaying || player.isLoading ? "pause.fill" : "play.fill")
                            .font(.title3).frame(width: 44, height: 44)
                            .contentTransition(.symbolEffect(.replace))
                    }
                    .accessibilityLabel(player.isPlaying ? "Pause" : "Play")
                    Button { player.stop() } label: { Image(systemName: "xmark").frame(width: 32, height: 44) }
                        .accessibilityLabel("Close")
                }
                .foregroundStyle(Theme.text)
                .padding(.horizontal, 12).padding(.vertical, 4)
                .background(Theme.surface, in: RoundedRectangle(cornerRadius: 18))
                .overlay(RoundedRectangle(cornerRadius: 18).stroke(Theme.gold.opacity(0.4)))
                .padding(.horizontal, 12).padding(.bottom, 6)
                .transition(reduceMotion ? .opacity : .move(edge: .bottom).combined(with: .opacity))
            }
        }
        .animation(Motion.medium, value: player.section)
        .sheet(isPresented: $expanded) { PlayerScreen() }
    }
}

extension View {
    /// A real row under the page, not an inset: navigation stacks do not reliably pass insets
    /// on to their scroll views, which would leave the last lines hidden behind the bar.
    func miniPlayer() -> some View {
        VStack(spacing: 0) {
            self
            MiniPlayer()
        }
        .background(Theme.background)
    }
}

struct PlayerScreen: View {
    @Environment(NarrationPlayer.self) private var player
    @Environment(\.dismiss) private var dismiss
    @State private var scrub: Double?

    var body: some View {
        ScrollView {
            VStack(spacing: 16) {
                Painting(name: "hall")
                    .frame(width: 270, height: 340)
                    .clipShape(Arch())
                    .overlay(Arch().stroke(Theme.gold, lineWidth: 2))
                    .padding(.top, 36)
                Text(player.section?.title ?? "")
                    .font(Theme.title(24)).foregroundStyle(Theme.heading)
                    .multilineTextAlignment(.center)
                Ornament(width: 160)
                // Playback controls are not mirrored in right-to-left languages.
                VStack(spacing: 16) {
                    Slider(value: Binding(get: { scrub ?? player.elapsed }, set: { scrub = $0 }),
                           in: 0...max(player.duration, 1)) { editing in
                        if !editing, let target = scrub {
                            player.seek(to: target)
                            scrub = nil
                        }
                    }
                    HStack {
                        Text(clock(scrub ?? player.elapsed))
                        Spacer()
                        Text(clock(player.duration))
                    }
                    .font(.caption.monospacedDigit()).foregroundStyle(Theme.muted)
                    HStack(spacing: 30) {
                        control("backward.end.fill", "Previous part") { player.move(-1) }
                        control("gobackward.15", "Back 15 seconds") { player.skip(-15) }
                        Button { player.toggle() } label: {
                            Image(systemName: player.isPlaying || player.isLoading ? "pause.circle.fill" : "play.circle.fill")
                                .font(.system(size: 68)).foregroundStyle(Theme.gold)
                                .contentTransition(.symbolEffect(.replace))
                        }
                        .accessibilityLabel(player.isPlaying ? "Pause" : "Play")
                        control("goforward.15", "Forward 15 seconds") { player.skip(15) }
                        control("forward.end.fill", "Next part") { player.move(1) }
                    }
                }
                .environment(\.layoutDirection, .leftToRight)
                Picker("Speed", selection: Binding(get: { player.rate }, set: { player.rate = $0 })) {
                    ForEach([Float(0.75), 1, 1.25, 1.5], id: \.self) { Text("\($0.formatted())×").tag($0) }
                }
                .pickerStyle(.segmented)
                if player.failed {
                    Text("Could not load. Check your connection.").font(.footnote).foregroundStyle(Theme.copper)
                }
                Text("Real volunteer readers, in English. The LibriVox recording is public domain and streams from the Internet Archive. Readers change between parts.")
                    .font(.caption).foregroundStyle(Theme.muted).multilineTextAlignment(.center)
            }
            .padding(24)
        }
        .background(Theme.background)
        .presentationDragIndicator(.visible)
    }

    private func control(_ symbol: String, _ label: LocalizedStringKey, action: @escaping () -> Void) -> some View {
        Button(action: action) { Image(systemName: symbol).font(.title3).foregroundStyle(Theme.text) }
            .accessibilityLabel(label)
    }

    private func clock(_ seconds: Double) -> String {
        let total = Int(seconds)
        let s = total % 60
        return "\(total / 60):\(s < 10 ? "0" : "")\(s)"
    }
}

/// All sixty parts of the recording.
struct NarrationList: View {
    @Environment(NarrationPlayer.self) private var player

    var body: some View {
        List(NarrationSection.all) { section in
            Button {
                player.section == section ? player.toggle() : player.play(section)
            } label: {
                HStack {
                    VStack(alignment: .leading, spacing: 2) {
                        Text(section.title).font(.system(.headline, design: .serif)).foregroundStyle(Theme.text)
                        Text("\(section.seconds / 60) min").font(.caption).foregroundStyle(Theme.muted)
                    }
                    Spacer()
                    if player.section == section {
                        Image(systemName: "waveform")
                            .foregroundStyle(Theme.gold)
                            .symbolEffect(.variableColor.iterative, isActive: player.isPlaying)
                    }
                }
            }
        }
        .scrollContentBackground(.hidden)
        .background(Theme.background)
        .navigationTitle("Narration")
    }
}
