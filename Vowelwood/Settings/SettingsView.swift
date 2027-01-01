import SwiftUI

struct SettingsView: View {
  @Environment(GameModel.self) private var model
  @Environment(GameSettings.self) private var settings

  var body: some View {
    @Bindable var settings = settings
    Form {
      Section {
        Toggle("Sounds", isOn: $settings.playsSounds).tint(Theme.switchOn)
        Toggle("Hint Button", isOn: $settings.showsHintButton).tint(Theme.switchOn)
      } footer: {
        Text("A hint shows a word you can play as see-through tiles on the board.")
      }
      Section {
        Picker("Dictionary", selection: $settings.dictionary) {
          ForEach(DictionaryChoice.allCases) { Text($0.name).tag($0) }
        }
        .pickerStyle(.segmented)
        .labelsHidden()
        .onChange(of: settings.dictionary) { model.dictionaryChanged() }
      } header: {
        Text("Dictionary")
      } footer: {
        Text(settings.dictionary.summary)
      }
      Section {
        Toggle("Hide Waiting Player’s Tiles", isOn: $settings.hidesWaitingRack).tint(Theme.switchOn)
        Toggle("Turn Board Each Turn", isOn: $settings.turnsBoard).tint(Theme.switchOn)
      } header: {
        Text("Face to Face")
      } footer: {
        Text("Turning the board lets the player across read it the right way up.")
      }
    }
    .navigationTitle("Settings")
    .navigationBarTitleDisplayMode(.inline)
    .toolbar { CloseButton() }
  }
}
