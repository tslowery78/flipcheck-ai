import SwiftUI
import Foundation

// MARK: - Models

struct ScanResult: Identifiable, Codable {
    let id: UUID
    let itemName: String
    let avgSoldPrice: Double
    let netProfit: Double
    let flipScore: Int
    let soldPerMonth: Int
    let imageData: Data?
    let scannedAt: Date
    
    init(
        id: UUID = UUID(),
        itemName: String,
        avgSoldPrice: Double,
        netProfit: Double,
        flipScore: Int,
        soldPerMonth: Int,
        imageData: Data? = nil,
        scannedAt: Date = Date()
    ) {
        self.id = id
        self.itemName = itemName
        self.avgSoldPrice = avgSoldPrice
        self.netProfit = netProfit
        self.flipScore = flipScore
        self.soldPerMonth = soldPerMonth
        self.imageData = imageData
        self.scannedAt = scannedAt
    }
}

// MARK: - Scan Manager

@MainActor
class ScanManager: ObservableObject {
    @Published var currentResult: ScanResult?
    @Published var isScanning = false
    @Published var remainingScans = 3
    @Published var scanHistory: [ScanResult] = []
    @Published var error: String?
    
    private let geminiAPIKey = ProcessInfo.processInfo.environment["GEMINI_API_KEY"] ?? ""
    
    func scanImage(data: Data) async {
        guard remainingScans > 0 else {
            error = "No scans remaining. Purchase more credits!"
            return
        }
        
        isScanning = true
        currentResult = nil
        error = nil
        
        do {
            // Step 1: Identify item with Gemini Vision
            let itemInfo = try await identifyItem(imageData: data)
            
            // Step 2: Get eBay pricing (simulated for MVP)
            let pricing = await getEbayPricing(itemName: itemInfo.name)
            
            // Step 3: Calculate flip score
            let flipScore = calculateFlipScore(
                avgPrice: pricing.avgPrice,
                soldPerMonth: pricing.soldCount,
                demandLevel: pricing.demandLevel
            )
            
            // Calculate net profit (eBay ~13% fees + shipping estimate)
            let fees = pricing.avgPrice * 0.13
            let shippingCost = 8.0 // Average shipping estimate
            let netProfit = pricing.avgPrice - fees - shippingCost
            
            let result = ScanResult(
                itemName: itemInfo.name,
                avgSoldPrice: pricing.avgPrice,
                netProfit: max(0, netProfit),
                flipScore: flipScore,
                soldPerMonth: pricing.soldCount,
                imageData: data
            )
            
            currentResult = result
            scanHistory.insert(result, at: 0)
            remainingScans -= 1
            
        } catch {
            self.error = "Scan failed: \(error.localizedDescription)"
        }
        
        isScanning = false
    }
    
    private func identifyItem(imageData: Data) async throws -> (name: String, category: String) {
        let base64Image = imageData.base64EncodedString()
        
        let prompt = """
        Identify this item for resale purposes. Respond in JSON format:
        {
            "name": "specific item name with brand if visible",
            "category": "category like electronics, clothing, collectibles, etc"
        }
        Be specific - include brand, model, era if identifiable. If you can't identify, make your best guess.
        """
        
        // Gemini API call structure
        let requestBody: [String: Any] = [
            "contents": [
                [
                    "parts": [
                        ["text": prompt],
                        [
                            "inline_data": [
                                "mime_type": "image/jpeg",
                                "data": base64Image
                            ]
                        ]
                    ]
                ]
            ],
            "generationConfig": [
                "temperature": 0.1,
                "maxOutputTokens": 256
            ]
        ]
        
        guard let url = URL(string: "https://generativelanguage.googleapis.com/v1beta/models/gemini-2.0-flash:generateContent?key=\(geminiAPIKey)") else {
            throw ScanError.invalidURL
        }
        
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.httpBody = try JSONSerialization.data(withJSONObject: requestBody)
        
        let (data, response) = try await URLSession.shared.data(for: request)
        
        guard let httpResponse = response as? HTTPURLResponse, httpResponse.statusCode == 200 else {
            // Fallback for demo
            return ("Vintage Item", "Collectibles")
        }
        
        // Parse response
        if let json = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
           let candidates = json["candidates"] as? [[String: Any]],
           let content = candidates.first?["content"] as? [String: Any],
           let parts = content["parts"] as? [[String: Any]],
           let text = parts.first?["text"] as? String {
            
            // Extract JSON from response
            if let jsonStart = text.firstIndex(of: "{"),
               let jsonEnd = text.lastIndex(of: "}") {
                let jsonString = String(text[jsonStart...jsonEnd])
                if let jsonData = jsonString.data(using: .utf8),
                   let parsed = try? JSONSerialization.jsonObject(with: jsonData) as? [String: String] {
                    return (parsed["name"] ?? "Unknown Item", parsed["category"] ?? "General")
                }
            }
        }
        
        return ("Vintage Item", "Collectibles")
    }
    
    private func getEbayPricing(itemName: String) async -> (avgPrice: Double, soldCount: Int, demandLevel: String) {
        // In production, this would call eBay Browse API
        // For MVP, we simulate based on item category keywords
        
        let searchTerms = itemName.lowercased()
        
        // Simulate pricing based on keywords
        if searchTerms.contains("nintendo") || searchTerms.contains("playstation") || searchTerms.contains("xbox") {
            return (Double.random(in: 45...150), Int.random(in: 20...100), "high")
        } else if searchTerms.contains("vintage") || searchTerms.contains("antique") {
            return (Double.random(in: 25...200), Int.random(in: 5...30), "medium")
        } else if searchTerms.contains("nike") || searchTerms.contains("jordan") || searchTerms.contains("supreme") {
            return (Double.random(in: 80...300), Int.random(in: 30...150), "high")
        } else if searchTerms.contains("pyrex") || searchTerms.contains("le creuset") {
            return (Double.random(in: 30...120), Int.random(in: 10...50), "medium")
        } else if searchTerms.contains("lego") {
            return (Double.random(in: 20...500), Int.random(in: 15...80), "high")
        } else {
            return (Double.random(in: 10...50), Int.random(in: 5...25), "low")
        }
    }
    
    private func calculateFlipScore(avgPrice: Double, soldPerMonth: Int, demandLevel: String) -> Int {
        var score = 5 // Base score
        
        // Price factor (higher price = potentially better flip)
        if avgPrice > 100 { score += 2 }
        else if avgPrice > 50 { score += 1 }
        
        // Demand factor
        switch demandLevel {
        case "high": score += 2
        case "medium": score += 1
        default: break
        }
        
        // Volume factor
        if soldPerMonth > 50 { score += 1 }
        
        return min(10, max(1, score))
    }
}

enum ScanError: Error {
    case invalidURL
    case apiError(String)
    case parseError
}
