import SwiftUI
import VowelwoodCore

struct NewGameView: View {
  @Environment(GameModel.self) private var model
  @State private var setup = GameSetup()

  var body: some View {
    Form {
      Section("Game Mode") {
        Picker("Game Mode", selection: $setup.mode) {
          Text("Pass & Play").tag(GameSetup.Mode.passAndPlay)
          Text("vs. Computer").tag(GameSetup.Mode.computer)
        }
        .pickerStyle(.segmented)
        .labelsHidden()
      }

      if setup.mode == .computer {
        Section {
          Picker("Difficulty", selection: $setup.level) {
            ForEach(Level.allCases) { Text($0.name).tag($0) }
          }
          .pickerStyle(.segmented)
          .labelsHidden()
        } header: {
          Text("Difficulty")
        } footer: {
          Text(setup.level.summary)
        }
      } else {
        Section("Players") {
          Picker("Players", selection: $setup.playerCount) {
            ForEach(2...4, id: \.self) { Text("\($0) Players").tag($0) }
          }
          .pickerStyle(.segmented)
          .labelsHidden()
          ForEach(0..<setup.playerCount, id: \.self) { index in
            HStack(spacing: 12) {
              Circle().fill(Theme.players[index]).frame(width: 12, height: 12)
                .accessibilityHidden(true)
              TextField("Player \(index + 1)", text: $setup.names[index])
                .textInputAutocapitalization(.words)
                .autocorrectionDisabled()
                .submitLabel(.done)
            }
          }
        }
      }

      Section {
        Picker("Player Timer", selection: $setup.clockMinutes) {
          ForEach(GameSetup.clockChoices, id: \.self) {
            Text($0 == 0 ? "Off" : "\($0) min").tag($0)
          }
        }
        .pickerStyle(.segmented)
        .labelsHidden()
      } header: {
        Text("Player Timer")
      } footer: {
        if setup.clockMinutes > 0 {
          Text("Time for the whole game. Each extra minute costs \(Game.overtimePenalty) points.")
        }
      }

      Section {
        if setup.mode == .passAndPlay, setup.playerCount == 2 {
          Toggle("Face to Face", isOn: $setup.isTabletop).tint(Theme.accent)
        }
        Toggle("Strict English Dictionary", isOn: $setup.isStrict).tint(Theme.accent)
      } header: {
        Text("Rules")
      } footer: {
        if setup.usesTabletop {
          Text("Lay the device flat between you. The top rack is upside down for the player across.")
        }
      }
    }
    .animation(.snappy, value: setup.mode)
    .animation(.snappy, value: setup.playerCount)
    .navigationTitle("New Game")
    .navigationBarTitleDisplayMode(.inline)
    .toolbar { CloseButton() }
    .safeAreaInset(edge: .bottom) {
      Button {
        model.startGame(setup)
      } label: {
        Text("Start New Game")
          .fontWeight(.semibold)
          .frame(maxWidth: .infinity, minHeight: 34)
      }
      .buttonStyle(.glassProminent)
      .tint(Theme.action)
      .controlSize(.large)
      .padding(.horizontal, 20)
      .padding(.bottom, 12)
    }
    .onAppear { setup = model.setup }
  }
}
