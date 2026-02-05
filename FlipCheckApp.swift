//
//  FlipCheckApp.swift
//  FlipCheck AI
//
//  Midnight App Factory — SideQuest Forge
//  "Shazam for Side Hustlers"
//

import SwiftUI

@main
struct FlipCheckApp: App {
    @StateObject private var scanStore = ScanStore()
    
    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(scanStore)
        }
    }
}

// MARK: - Models

struct ScanResult: Identifiable, Codable {
    let id: UUID
    let itemName: String
    let category: String
    let medianPrice: Double
    let priceRange: ClosedRange<Double>
    let soldCount: Int
    let imageData: Data?
    let thriftPrice: Double?
    let timestamp: Date
    
    var profit: Double? {
        guard let cost = thriftPrice else { return nil }
        return medianPrice - cost
    }
    
    var profitMargin: Double? {
        guard let cost = thriftPrice, cost > 0 else { return nil }
        return ((medianPrice - cost) / cost) * 100
    }
}

// MARK: - Store

class ScanStore: ObservableObject {
    @Published var scans: [ScanResult] = []
    @Published var remainingScans: Int = 3
    @Published var isPro: Bool = false
    
    private let userDefaultsKey = "flipcheck_scans"
    
    init() {
        loadScans()
    }
    
    func addScan(_ scan: ScanResult) {
        scans.insert(scan, at: 0)
        if !isPro {
            remainingScans = max(0, remainingScans - 1)
        }
        saveScans()
    }
    
    func canScan() -> Bool {
        return isPro || remainingScans > 0
    }
    
    private func saveScans() {
        if let encoded = try? JSONEncoder().encode(scans) {
            UserDefaults.standard.set(encoded, forKey: userDefaultsKey)
        }
    }
    
    private func loadScans() {
        if let data = UserDefaults.standard.data(forKey: userDefaultsKey),
           let decoded = try? JSONDecoder().decode([ScanResult].self, from: data) {
            scans = decoded
        }
    }
}
