import AudioToolbox
import UIKit

/// Short sounds and taps for things that happen on the table.
@MainActor
struct Feedback {
  enum Event {
    case lift, place, play, error, finish
  }

  let settings: GameSettings

  func play(_ event: Event) {
    vibrate(for: event)
    if settings.playsSounds, let sound = sound(for: event) {
      AudioServicesPlaySystemSound(sound)
    }
  }

  private func vibrate(for event: Event) {
    switch event {
    case .lift: UIImpactFeedbackGenerator(style: .soft).impactOccurred(intensity: 0.6)
    case .place: UIImpactFeedbackGenerator(style: .rigid).impactOccurred(intensity: 0.7)
    case .play, .finish: UINotificationFeedbackGenerator().notificationOccurred(.success)
    case .error: UINotificationFeedbackGenerator().notificationOccurred(.error)
    }
  }

  /// System sounds: a key press and a modifier key press.
  private func sound(for event: Event) -> SystemSoundID? {
    switch event {
    case .place: 1104
    case .play, .finish: 1105
    case .lift, .error: nil
    }
  }
}
