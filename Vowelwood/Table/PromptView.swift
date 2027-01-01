import SwiftUI
import VowelwoodCore

/// A question in the middle of the table, turned toward the player it's for. System alerts would always face
/// the bottom of the screen.
struct PromptView: View {
  @Environment(GameModel.self) private var model

  var body: some View {
    ZStack {
      if let prompt = model.prompt {
        Color.black.opacity(0.45)
          .ignoresSafeArea()
          .onTapGesture { if prompt != .handOver { dismiss() } }
          .accessibilityHidden(true)
          .transition(.opacity)
        content(prompt)
          .padding(22)
          .frame(maxWidth: 360)
          .glassEffect(.regular.tint(.black.opacity(0.4)), in: .rect(cornerRadius: 32, style: .continuous))
          .padding(24)
          .rotationEffect(.degrees(model.promptIsAcross ? 180 : 0))
          .accessibilityAddTraits(.isModal)
          .transition(.scale(scale: 0.94).combined(with: .opacity))
      }
    }
    .foregroundStyle(.white)
    .animation(.snappy(duration: 0.25), value: model.prompt)
  }

  @ViewBuilder private func content(_ prompt: GameModel.Prompt) -> some View {
    switch prompt {
    case .chooseLetter: letters
    case .confirmPass:
      question("Pass your turn?", "You won’t score any points.") {
        Button("Keep Playing", action: dismiss).buttonStyle(PromptButtonStyle())
        Button("Pass") { withAnimation(.snappy) { model.confirmPass() } }
          .buttonStyle(PromptButtonStyle(isProminent: true))
          .accessibilityIdentifier("confirm-pass")
      }
    case .handOver:
      question("\(model.currentPlayer.name), you’re up", "Take the device, then show your tiles.") {
        Button("Show My Tiles", action: dismiss).buttonStyle(PromptButtonStyle(isProminent: true))
      }
    }
  }

  private func question(
    _ title: String, _ message: String, @ViewBuilder buttons: () -> some View
  ) -> some View {
    VStack(spacing: 20) {
      VStack(spacing: 6) {
        Text(title).font(.title3.weight(.semibold))
        Text(message).font(.subheadline).foregroundStyle(.white.opacity(0.85))
      }
      .multilineTextAlignment(.center)
      HStack(spacing: 10) { buttons() }
    }
  }

  private var letters: some View {
    VStack(spacing: 16) {
      Text("Choose a letter").font(.title3.weight(.semibold))
      LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 6), count: 6), spacing: 6) {
        ForEach(Letter.all, id: \.self) { letter in
          Button {
            withAnimation(.snappy) { model.chooseLetter(letter) }
          } label: {
            Text(letter.text)
              .font(.system(.title3, design: .rounded, weight: .bold))
              .frame(maxWidth: .infinity, minHeight: 44)
              .background(.white.opacity(0.14), in: .rect(cornerRadius: 11, style: .continuous))
              .contentShape(.rect)
          }
          .buttonStyle(.plain)
        }
      }
      .dynamicTypeSize(...DynamicTypeSize.xxLarge)
      Button("Cancel", action: dismiss).buttonStyle(PromptButtonStyle())
    }
  }

  private func dismiss() {
    model.dismissPrompt()
  }
}

/// Solid buttons, because glass shouldn't sit on glass.
private struct PromptButtonStyle: ButtonStyle {
  var isProminent = false

  func makeBody(configuration: Configuration) -> some View {
    configuration.label
      .fontWeight(.semibold)
      .foregroundStyle(isProminent ? Theme.ink : .white)
      .frame(maxWidth: .infinity, minHeight: 48)
      .background(.white.opacity(isProminent ? 0.94 : 0.14), in: .capsule)
      .contentShape(.capsule)
      .opacity(configuration.isPressed ? 0.7 : 1)
  }
}
