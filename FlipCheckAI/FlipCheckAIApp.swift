import SwiftUI

@main
struct FlipCheckAIApp: App {
    @StateObject private var scanManager = ScanManager()
    
    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(scanManager)
        }
    }
}
