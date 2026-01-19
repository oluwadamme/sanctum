import Foundation
import FamilyControls
import ManagedSettings
import DeviceActivity
import Combine

@available(iOS 15.0, *)
class ScreenTimeManager: ObservableObject {
    static let shared = ScreenTimeManager()
    
    private let store = ManagedSettingsStore()
    private let userDefaultsKey = "sanctum_blocked_apps"
    
    @Published var selection = FamilyActivitySelection() {
        didSet {
            saveSelection()
        }
    }
    
    init() {
        loadSelection()
    }
    
    /// Save the selection to UserDefaults
    func saveSelection() {
        let encoder = JSONEncoder()
        if let encoded = try? encoder.encode(selection) {
            UserDefaults.standard.set(encoded, forKey: userDefaultsKey)
        }
    }
    
    /// Load the selection from UserDefaults
    func loadSelection() {
        if let data = UserDefaults.standard.data(forKey: userDefaultsKey) {
            let decoder = JSONDecoder()
            if let decoded = try? decoder.decode(FamilyActivitySelection.self, from: data) {
                self.selection = decoded
            }
        }
    }
    
    /// Apply shields to the selected apps
    func applyShields() {
        let applications = selection.applicationTokens
        let categories = selection.categoryTokens
        
        if applications.isEmpty && categories.isEmpty {
            store.shield.applications = nil
            store.shield.applicationCategories = nil
        } else {
            store.shield.applications = applications
            store.shield.applicationCategories = .specific(categories)
        }
    }
    
    /// Remove all shields
    func clearShields() {
        store.shield.applications = nil
        store.shield.applicationCategories = nil
    }
    
    /// Check if shielding is currently active
    func isShieldingActive() -> Bool {
        return store.shield.applications != nil || store.shield.applicationCategories != nil
    }
}
