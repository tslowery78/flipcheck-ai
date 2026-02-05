//
//  ContentView.swift
//  FlipCheck AI
//

import SwiftUI

struct ContentView: View {
    @EnvironmentObject var scanStore: ScanStore
    @State private var showCamera = false
    @State private var showHistory = false
    @State private var showUpgrade = false
    
    var body: some View {
        NavigationStack {
            ZStack {
                // Gradient background
                LinearGradient(
                    colors: [Color(hex: "1a1a2e"), Color(hex: "16213e")],
                    startPoint: .top,
                    endPoint: .bottom
                )
                .ignoresSafeArea()
                
                VStack(spacing: 32) {
                    // Header
                    VStack(spacing: 8) {
                        Image(systemName: "sparkle.magnifyingglass")
                            .font(.system(size: 64))
                            .foregroundStyle(
                                LinearGradient(
                                    colors: [Color(hex: "00d4ff"), Color(hex: "7b2cbf")],
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                )
                            )
                        
                        Text("FlipCheck AI")
                            .font(.system(size: 36, weight: .bold, design: .rounded))
                            .foregroundColor(.white)
                        
                        Text("Scan → Know → Profit")
                            .font(.subheadline)
                            .foregroundColor(.gray)
                    }
                    .padding(.top, 40)
                    
                    Spacer()
                    
                    // Scan Button
                    Button(action: { 
                        if scanStore.canScan() {
                            showCamera = true
                        } else {
                            showUpgrade = true
                        }
                    }) {
                        ZStack {
                            Circle()
                                .fill(
                                    LinearGradient(
                                        colors: [Color(hex: "00d4ff"), Color(hex: "0077b6")],
                                        startPoint: .top,
                                        endPoint: .bottom
                                    )
                                )
                                .frame(width: 160, height: 160)
                                .shadow(color: Color(hex: "00d4ff").opacity(0.5), radius: 20, x: 0, y: 10)
                            
                            VStack(spacing: 8) {
                                Image(systemName: "camera.viewfinder")
                                    .font(.system(size: 48, weight: .medium))
                                    .foregroundColor(.white)
                                
                                Text("SCAN")
                                    .font(.system(size: 18, weight: .bold))
                                    .foregroundColor(.white)
                            }
                        }
                    }
                    .scaleEffect(1.0)
                    .animation(.spring(response: 0.3), value: showCamera)
                    
                    // Scans remaining indicator
                    if !scanStore.isPro {
                        HStack(spacing: 4) {
                            ForEach(0..<3) { index in
                                Circle()
                                    .fill(index < scanStore.remainingScans ? Color(hex: "00d4ff") : Color.gray.opacity(0.3))
                                    .frame(width: 12, height: 12)
                            }
                        }
                        
                        Text("\(scanStore.remainingScans) free scans remaining")
                            .font(.caption)
                            .foregroundColor(.gray)
                    } else {
                        HStack {
                            Image(systemName: "crown.fill")
                                .foregroundColor(.yellow)
                            Text("Pro • Unlimited Scans")
                                .font(.caption)
                                .foregroundColor(.yellow)
                        }
                    }
                    
                    Spacer()
                    
                    // Recent Scans Preview
                    if !scanStore.scans.isEmpty {
                        VStack(alignment: .leading, spacing: 12) {
                            HStack {
                                Text("Recent Scans")
                                    .font(.headline)
                                    .foregroundColor(.white)
                                
                                Spacer()
                                
                                Button("See All") {
                                    showHistory = true
                                }
                                .font(.subheadline)
                                .foregroundColor(Color(hex: "00d4ff"))
                            }
                            
                            ScrollView(.horizontal, showsIndicators: false) {
                                HStack(spacing: 12) {
                                    ForEach(scanStore.scans.prefix(5)) { scan in
                                        RecentScanCard(scan: scan)
                                    }
                                }
                            }
                        }
                        .padding(.horizontal)
                    }
                    
                    // Bottom nav
                    HStack(spacing: 40) {
                        NavButton(icon: "clock.arrow.circlepath", label: "History") {
                            showHistory = true
                        }
                        
                        NavButton(icon: "crown", label: "Upgrade") {
                            showUpgrade = true
                        }
                    }
                    .padding(.bottom, 20)
                }
            }
            .sheet(isPresented: $showCamera) {
                ScannerView()
            }
            .sheet(isPresented: $showHistory) {
                HistoryView()
            }
            .sheet(isPresented: $showUpgrade) {
                UpgradeView()
            }
        }
    }
}

// MARK: - Components

struct RecentScanCard: View {
    let scan: ScanResult
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(scan.itemName)
                .font(.caption)
                .fontWeight(.medium)
                .foregroundColor(.white)
                .lineLimit(2)
            
            Text("$\(scan.medianPrice, specifier: "%.0f")")
                .font(.title3)
                .fontWeight(.bold)
                .foregroundColor(Color(hex: "00d4ff"))
            
            if let profit = scan.profit {
                HStack(spacing: 4) {
                    Image(systemName: profit >= 0 ? "arrow.up.right" : "arrow.down.right")
                        .font(.caption2)
                    Text(profit >= 0 ? "+$\(profit, specifier: "%.0f")" : "-$\(abs(profit), specifier: "%.0f")")
                        .font(.caption)
                        .fontWeight(.medium)
                }
                .foregroundColor(profit >= 0 ? .green : .red)
            }
        }
        .frame(width: 100)
        .padding()
        .background(Color.white.opacity(0.1))
        .cornerRadius(12)
    }
}

struct NavButton: View {
    let icon: String
    let label: String
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            VStack(spacing: 4) {
                Image(systemName: icon)
                    .font(.title2)
                Text(label)
                    .font(.caption)
            }
            .foregroundColor(.gray)
        }
    }
}

// MARK: - Scanner View

struct ScannerView: View {
    @Environment(\.dismiss) var dismiss
    @EnvironmentObject var scanStore: ScanStore
    @State private var isScanning = false
    @State private var scanComplete = false
    @State private var result: ScanResult?
    @State private var thriftPrice: String = ""
    
    var body: some View {
        NavigationStack {
            ZStack {
                Color.black.ignoresSafeArea()
                
                if !scanComplete {
                    // Camera preview placeholder
                    VStack {
                        Spacer()
                        
                        // Viewfinder
                        ZStack {
                            RoundedRectangle(cornerRadius: 20)
                                .stroke(Color(hex: "00d4ff"), lineWidth: 3)
                                .frame(width: 280, height: 280)
                            
                            if isScanning {
                                // Scanning animation
                                Rectangle()
                                    .fill(Color(hex: "00d4ff").opacity(0.3))
                                    .frame(width: 260, height: 4)
                                    .offset(y: -120)
                                    .animation(
                                        .easeInOut(duration: 1.5).repeatForever(autoreverses: true),
                                        value: isScanning
                                    )
                            }
                        }
                        
                        Spacer()
                        
                        // Capture button
                        Button(action: performScan) {
                            ZStack {
                                Circle()
                                    .stroke(Color.white, lineWidth: 4)
                                    .frame(width: 80, height: 80)
                                
                                Circle()
                                    .fill(isScanning ? Color.gray : Color.white)
                                    .frame(width: 64, height: 64)
                            }
                        }
                        .disabled(isScanning)
                        .padding(.bottom, 40)
                    }
                } else if let scan = result {
                    // Result view
                    ScrollView {
                        VStack(spacing: 24) {
                            // Item identification
                            VStack(spacing: 8) {
                                Image(systemName: "checkmark.circle.fill")
                                    .font(.system(size: 60))
                                    .foregroundColor(.green)
                                
                                Text(scan.itemName)
                                    .font(.title2)
                                    .fontWeight(.bold)
                                    .foregroundColor(.white)
                                    .multilineTextAlignment(.center)
                                
                                Text(scan.category)
                                    .font(.subheadline)
                                    .foregroundColor(.gray)
                            }
                            .padding(.top, 40)
                            
                            // Price card
                            VStack(spacing: 16) {
                                Text("eBay Resale Value")
                                    .font(.subheadline)
                                    .foregroundColor(.gray)
                                
                                Text("$\(scan.medianPrice, specifier: "%.0f")")
                                    .font(.system(size: 64, weight: .bold, design: .rounded))
                                    .foregroundColor(Color(hex: "00d4ff"))
                                
                                Text("Based on \(scan.soldCount) sold listings")
                                    .font(.caption)
                                    .foregroundColor(.gray)
                                
                                HStack {
                                    Text("Range: $\(scan.priceRange.lowerBound, specifier: "%.0f") - $\(scan.priceRange.upperBound, specifier: "%.0f")")
                                        .font(.subheadline)
                                        .foregroundColor(.white.opacity(0.7))
                                }
                            }
                            .padding(24)
                            .background(Color.white.opacity(0.1))
                            .cornerRadius(20)
                            .padding(.horizontal)
                            
                            // Profit calculator
                            VStack(spacing: 16) {
                                Text("Calculate Your Profit")
                                    .font(.headline)
                                    .foregroundColor(.white)
                                
                                HStack {
                                    Text("$")
                                        .foregroundColor(.gray)
                                    TextField("Thrift price", text: $thriftPrice)
                                        .keyboardType(.decimalPad)
                                        .foregroundColor(.white)
                                }
                                .padding()
                                .background(Color.white.opacity(0.1))
                                .cornerRadius(12)
                                
                                if let cost = Double(thriftPrice), cost > 0 {
                                    let profit = scan.medianPrice - cost
                                    let margin = ((scan.medianPrice - cost) / cost) * 100
                                    
                                    HStack(spacing: 24) {
                                        VStack {
                                            Text(profit >= 0 ? "+$\(profit, specifier: "%.0f")" : "-$\(abs(profit), specifier: "%.0f")")
                                                .font(.title)
                                                .fontWeight(.bold)
                                                .foregroundColor(profit >= 0 ? .green : .red)
                                            Text("Profit")
                                                .font(.caption)
                                                .foregroundColor(.gray)
                                        }
                                        
                                        VStack {
                                            Text("\(margin, specifier: "%.0f")%")
                                                .font(.title)
                                                .fontWeight(.bold)
                                                .foregroundColor(margin >= 50 ? .green : (margin >= 20 ? .yellow : .red))
                                            Text("Margin")
                                                .font(.caption)
                                                .foregroundColor(.gray)
                                        }
                                        
                                        VStack {
                                            Image(systemName: profit >= 20 ? "hand.thumbsup.fill" : "hand.thumbsdown.fill")
                                                .font(.title)
                                                .foregroundColor(profit >= 20 ? .green : .red)
                                            Text(profit >= 20 ? "BUY IT" : "PASS")
                                                .font(.caption)
                                                .foregroundColor(.gray)
                                        }
                                    }
                                    .padding()
                                    .background(Color.white.opacity(0.05))
                                    .cornerRadius(12)
                                }
                            }
                            .padding(.horizontal)
                            
                            // Share button
                            Button(action: shareResult) {
                                HStack {
                                    Image(systemName: "square.and.arrow.up")
                                    Text("Share This Find")
                                }
                                .font(.headline)
                                .foregroundColor(.black)
                                .frame(maxWidth: .infinity)
                                .padding()
                                .background(Color(hex: "00d4ff"))
                                .cornerRadius(12)
                            }
                            .padding(.horizontal)
                            
                            // New scan button
                            Button("Scan Another") {
                                scanComplete = false
                                result = nil
                            }
                            .font(.headline)
                            .foregroundColor(Color(hex: "00d4ff"))
                            .padding()
                        }
                    }
                }
            }
            .navigationTitle(scanComplete ? "Result" : "Scan Item")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancel") {
                        dismiss()
                    }
                    .foregroundColor(.white)
                }
            }
        }
    }
    
    private func performScan() {
        isScanning = true
        
        // Simulate AI scan (replace with real Gemini Vision + eBay API)
        DispatchQueue.main.asyncAfter(deadline: .now() + 2.0) {
            // Demo result - in production this calls Gemini Vision API
            let demoItems = [
                ("Vintage Pyrex Mixing Bowl", "Kitchen & Dining", 45.0, 25.0...65.0, 47),
                ("Nintendo 64 Controller", "Video Games", 28.0, 15.0...45.0, 156),
                ("Coach Leather Handbag", "Fashion", 89.0, 50.0...150.0, 234),
                ("Fiesta Dinnerware Plate", "Kitchen & Dining", 18.0, 10.0...30.0, 89),
                ("Vintage Levi's 501 Jeans", "Fashion", 65.0, 35.0...120.0, 312)
            ]
            
            let item = demoItems.randomElement()!
            
            result = ScanResult(
                id: UUID(),
                itemName: item.0,
                category: item.1,
                medianPrice: item.2,
                priceRange: item.3,
                soldCount: item.4,
                imageData: nil,
                thriftPrice: nil,
                timestamp: Date()
            )
            
            if let scan = result {
                scanStore.addScan(scan)
            }
            
            isScanning = false
            scanComplete = true
        }
    }
    
    private func shareResult() {
        guard let scan = result else { return }
        
        let text = """
        🔍 Found with FlipCheck AI!
        
        📦 \(scan.itemName)
        💰 eBay Value: $\(Int(scan.medianPrice))
        📊 Based on \(scan.soldCount) sold listings
        
        Download FlipCheck AI to find your own hidden treasures!
        """
        
        // In production: UIActivityViewController
        print(text)
    }
}

// MARK: - History View

struct HistoryView: View {
    @Environment(\.dismiss) var dismiss
    @EnvironmentObject var scanStore: ScanStore
    
    var body: some View {
        NavigationStack {
            ZStack {
                Color(hex: "1a1a2e").ignoresSafeArea()
                
                if scanStore.scans.isEmpty {
                    VStack(spacing: 16) {
                        Image(systemName: "clock.arrow.circlepath")
                            .font(.system(size: 48))
                            .foregroundColor(.gray)
                        Text("No scans yet")
                            .font(.headline)
                            .foregroundColor(.gray)
                        Text("Start scanning to build your history")
                            .font(.subheadline)
                            .foregroundColor(.gray.opacity(0.7))
                    }
                } else {
                    List {
                        ForEach(scanStore.scans) { scan in
                            HistoryRow(scan: scan)
                                .listRowBackground(Color.white.opacity(0.05))
                        }
                    }
                    .scrollContentBackground(.hidden)
                }
            }
            .navigationTitle("Scan History")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Done") {
                        dismiss()
                    }
                    .foregroundColor(Color(hex: "00d4ff"))
                }
            }
        }
    }
}

struct HistoryRow: View {
    let scan: ScanResult
    
    var body: some View {
        HStack {
            VStack(alignment: .leading, spacing: 4) {
                Text(scan.itemName)
                    .font(.headline)
                    .foregroundColor(.white)
                
                Text(scan.category)
                    .font(.caption)
                    .foregroundColor(.gray)
                
                Text(scan.timestamp, style: .relative)
                    .font(.caption2)
                    .foregroundColor(.gray.opacity(0.7))
            }
            
            Spacer()
            
            VStack(alignment: .trailing, spacing: 4) {
                Text("$\(scan.medianPrice, specifier: "%.0f")")
                    .font(.title3)
                    .fontWeight(.bold)
                    .foregroundColor(Color(hex: "00d4ff"))
                
                if let profit = scan.profit {
                    Text(profit >= 0 ? "+$\(profit, specifier: "%.0f")" : "-$\(abs(profit), specifier: "%.0f")")
                        .font(.caption)
                        .foregroundColor(profit >= 0 ? .green : .red)
                }
            }
        }
        .padding(.vertical, 8)
    }
}

// MARK: - Upgrade View

struct UpgradeView: View {
    @Environment(\.dismiss) var dismiss
    @EnvironmentObject var scanStore: ScanStore
    
    var body: some View {
        NavigationStack {
            ZStack {
                LinearGradient(
                    colors: [Color(hex: "1a1a2e"), Color(hex: "16213e")],
                    startPoint: .top,
                    endPoint: .bottom
                )
                .ignoresSafeArea()
                
                ScrollView {
                    VStack(spacing: 32) {
                        // Crown header
                        VStack(spacing: 16) {
                            Image(systemName: "crown.fill")
                                .font(.system(size: 64))
                                .foregroundStyle(
                                    LinearGradient(
                                        colors: [Color.yellow, Color.orange],
                                        startPoint: .top,
                                        endPoint: .bottom
                                    )
                                )
                            
                            Text("Go Pro")
                                .font(.system(size: 32, weight: .bold))
                                .foregroundColor(.white)
                            
                            Text("Unlock unlimited scans and premium features")
                                .font(.subheadline)
                                .foregroundColor(.gray)
                                .multilineTextAlignment(.center)
                        }
                        .padding(.top, 40)
                        
                        // Features
                        VStack(alignment: .leading, spacing: 16) {
                            FeatureRow(icon: "infinity", text: "Unlimited daily scans")
                            FeatureRow(icon: "chart.line.uptrend.xyaxis", text: "Price history & trends")
                            FeatureRow(icon: "bell.badge", text: "Price drop alerts")
                            FeatureRow(icon: "square.and.arrow.up", text: "Export to spreadsheet")
                            FeatureRow(icon: "sparkles", text: "Early access to new features")
                        }
                        .padding()
                        .background(Color.white.opacity(0.1))
                        .cornerRadius(16)
                        .padding(.horizontal)
                        
                        // Pricing options
                        VStack(spacing: 16) {
                            // Credits option
                            PricingCard(
                                title: "Scan Credits",
                                price: "$0.99",
                                period: "10 scans",
                                highlight: false
                            ) {
                                // Purchase credits
                            }
                            
                            // Pro subscription
                            PricingCard(
                                title: "Pro Monthly",
                                price: "$7.99",
                                period: "/month",
                                highlight: true
                            ) {
                                // Subscribe
                            }
                            
                            // Annual option
                            PricingCard(
                                title: "Pro Annual",
                                price: "$59.99",
                                period: "/year • Save 37%",
                                highlight: false
                            ) {
                                // Subscribe annual
                            }
                        }
                        .padding(.horizontal)
                        
                        Text("Cancel anytime. Restore purchases available.")
                            .font(.caption)
                            .foregroundColor(.gray)
                            .padding(.bottom, 40)
                    }
                }
            }
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Close") {
                        dismiss()
                    }
                    .foregroundColor(.white)
                }
            }
        }
    }
}

struct FeatureRow: View {
    let icon: String
    let text: String
    
    var body: some View {
        HStack(spacing: 16) {
            Image(systemName: icon)
                .font(.title3)
                .foregroundColor(Color(hex: "00d4ff"))
                .frame(width: 24)
            
            Text(text)
                .font(.body)
                .foregroundColor(.white)
        }
    }
}

struct PricingCard: View {
    let title: String
    let price: String
    let period: String
    let highlight: Bool
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text(title)
                        .font(.headline)
                        .foregroundColor(highlight ? .black : .white)
                    
                    HStack(alignment: .firstTextBaseline, spacing: 2) {
                        Text(price)
                            .font(.title2)
                            .fontWeight(.bold)
                        Text(period)
                            .font(.caption)
                    }
                    .foregroundColor(highlight ? .black.opacity(0.8) : .gray)
                }
                
                Spacer()
                
                Image(systemName: "chevron.right")
                    .foregroundColor(highlight ? .black : .gray)
            }
            .padding()
            .background(highlight ? Color(hex: "00d4ff") : Color.white.opacity(0.1))
            .cornerRadius(12)
            .overlay(
                RoundedRectangle(cornerRadius: 12)
                    .stroke(highlight ? Color.clear : Color.white.opacity(0.2), lineWidth: 1)
            )
        }
    }
}

// MARK: - Color Extension

extension Color {
    init(hex: String) {
        let hex = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var int: UInt64 = 0
        Scanner(string: hex).scanHexInt64(&int)
        let a, r, g, b: UInt64
        switch hex.count {
        case 3: // RGB (12-bit)
            (a, r, g, b) = (255, (int >> 8) * 17, (int >> 4 & 0xF) * 17, (int & 0xF) * 17)
        case 6: // RGB (24-bit)
            (a, r, g, b) = (255, int >> 16, int >> 8 & 0xFF, int & 0xFF)
        case 8: // ARGB (32-bit)
            (a, r, g, b) = (int >> 24, int >> 16 & 0xFF, int >> 8 & 0xFF, int & 0xFF)
        default:
            (a, r, g, b) = (1, 1, 1, 0)
        }
        self.init(
            .sRGB,
            red: Double(r) / 255,
            green: Double(g) / 255,
            blue: Double(b) / 255,
            opacity: Double(a) / 255
        )
    }
}

#Preview {
    ContentView()
        .environmentObject(ScanStore())
}
