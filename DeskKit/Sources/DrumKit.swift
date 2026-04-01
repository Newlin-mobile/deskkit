import AVFoundation

/// Maps impact intensity to drum sounds and plays them.
class DrumKit {

    enum Kit: String, CaseIterable, Identifiable {
        case rock = "Rock"
        case jazz = "Jazz"
        case electronic = "Electronic"
        var id: String { rawValue }
    }

    private var players: [String: AVAudioPlayer] = [:]
    var currentKit: Kit = .rock

    func load(kit: Kit) {
        currentKit = kit
        players.removeAll()

        // Sound files expected in Resources/Sounds/{kit}/
        // kick.wav, snare.wav, hihat.wav, tom.wav
        let sounds = ["kick", "snare", "hihat", "tom"]
        for sound in sounds {
            if let url = Bundle.main.url(
                forResource: sound,
                withExtension: "wav",
                subdirectory: "Sounds/\(kit.rawValue)"
            ) {
                players[sound] = try? AVAudioPlayer(contentsOf: url)
                players[sound]?.prepareToPlay()
            }
        }
    }

    /// Trigger the appropriate drum sound based on intensity (0.0 – 1.0)
    func trigger(intensity: Float) {
        let sound: String
        switch intensity {
        case 0.75...:   sound = "kick"
        case 0.45...:   sound = "snare"
        case 0.20...:   sound = "tom"
        default:        sound = "hihat"
        }

        let player = players[sound]
        player?.volume = 0.5 + intensity * 0.5  // scale volume with intensity
        player?.currentTime = 0
        player?.play()
    }
}
