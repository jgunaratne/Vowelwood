import SwiftUI

struct CloseButton: ToolbarContent {
  @Environment(\.dismiss) private var dismiss

  var body: some ToolbarContent {
    ToolbarItem(placement: .cancellationAction) {
      Button(role: .close) { dismiss() }
    }
  }
}
