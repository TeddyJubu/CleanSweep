import Foundation
import AppKit

class AudioFeedback: ObservableObject {
    static let shared = AudioFeedback()
    
    private init() {
        // No setup needed for macOS NSSound
    }
    
    func playDropSound() {
        playSystemSound(.dropSound)
    }
    
    func playScanCompleteSound() {
        playSystemSound(.scanComplete)
    }
    
    func playDeleteCompleteSound() {
        playSystemSound(.deleteComplete)
    }
    
    func playErrorSound() {
        playSystemSound(.error)
    }
    
    private func playSystemSound(_ soundType: SoundType) {
        // Use system sounds for better integration
        NSSound(named: soundType.systemSoundName)?.play()
    }
}

enum SoundType {
    case dropSound
    case scanComplete
    case deleteComplete
    case error
    
    var systemSoundName: NSSound.Name {
        switch self {
        case .dropSound:
            return .init("Blow")
        case .scanComplete:
            return .init("Glass")
        case .deleteComplete:
            return .init("Purr")
        case .error:
            return .init("Sosumi")
        }
    }
}
