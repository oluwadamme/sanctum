import SwiftUI
import FamilyControls

@available(iOS 15.0, *)
struct AppPickerView: View {
    @ObservedObject var manager = ScreenTimeManager.shared
    @Environment(\.presentationMode) var presentationMode
    
    var body: some View {
        NavigationView {
            FamilyActivityPicker(selection: $manager.selection)
                .navigationTitle("Select Restricted Apps")
                .toolbar {
                    ToolbarItem(placement: .confirmationAction) {
                        Button("Done") {
                            manager.saveSelection()
                            presentationMode.wrappedValue.dismiss()
                        }
                    }
                }
        }
    }
}
