import SwiftUI
import PhotosUI

struct ContentView: View {
    @EnvironmentObject var scanManager: ScanManager
    @State private var selectedItem: PhotosPickerItem?
    @State private var showCamera = false
    @State private var showHistory = false
    
    var body: some View {
        NavigationStack {
            ZStack {
                // Gradient background
                LinearGradient(
                    colors: [Color(hex: "1a1a2e"), Color(hex: "16213e")],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
                .ignoresSafeArea()
                
                VStack(spacing: 24) {
                    // Header
                    HStack {
                        VStack(alignment: .leading, spacing: 4) {
                            Text("FlipCheck")
                                .font(.system(size: 32, weight: .bold))
                                .foregroundStyle(
                                    LinearGradient(
                                        colors: [Color(hex: "00d4ff"), Color(hex: "7c3aed")],
                                        startPoint: .leading,
                                        endPoint: .trailing
                                    )
                                )
                            Text("Scan. Value. Flip.")
                                .font(.subheadline)
                                .foregroundColor(.gray)
                        }
                        Spacer()
                        
                        // Credits indicator
                        HStack(spacing: 6) {
                            Image(systemName: "bolt.fill")
                                .foregroundColor(.yellow)
                            Text("\(scanManager.remainingScans)")
                                .font(.headline)
                                .foregroundColor(.white)
                        }
                        .padding(.horizontal, 12)
                        .padding(.vertical, 8)
                        .background(Color.white.opacity(0.1))
                        .clipShape(Capsule())
                    }
                    .padding(.horizontal)
                    
                    Spacer()
                    
                    // Main scan result or prompt
                    if let result = scanManager.currentResult {
                        ScanResultCard(result: result)
                            .transition(.scale.combined(with: .opacity))
                    } else if scanManager.isScanning {
                        ScanningView()
                    } else {
                        EmptyStateView()
                    }
                    
                    Spacer()
                    
                    // Action buttons
                    HStack(spacing: 20) {
                        // Gallery picker
                        PhotosPicker(selection: $selectedItem, matching: .images) {
                            VStack(spacing: 8) {
                                Image(systemName: "photo.on.rectangle")
                                    .font(.title2)
                                Text("Gallery")
                                    .font(.caption)
                            }
                            .foregroundColor(.white)
                            .frame(width: 80, height: 80)
                            .background(Color.white.opacity(0.1))
                            .clipShape(RoundedRectangle(cornerRadius: 16))
                        }
                        .onChange(of: selectedItem) { _, newItem in
                            Task {
                                if let data = try? await newItem?.loadTransferable(type: Data.self) {
                                    await scanManager.scanImage(data: data)
                                }
                            }
                        }
                        
                        // Camera button (main CTA)
                        Button {
                            showCamera = true
                        } label: {
                            ZStack {
                                Circle()
                                    .fill(
                                        LinearGradient(
                                            colors: [Color(hex: "00d4ff"), Color(hex: "7c3aed")],
                                            startPoint: .topLeading,
                                            endPoint: .bottomTrailing
                                        )
                                    )
                                    .frame(width: 80, height: 80)
                                    .shadow(color: Color(hex: "00d4ff").opacity(0.5), radius: 20)
                                
                                Image(systemName: "camera.fill")
                                    .font(.title)
                                    .foregroundColor(.white)
                            }
                        }
                        
                        // History button
                        Button {
                            showHistory = true
                        } label: {
                            VStack(spacing: 8) {
                                Image(systemName: "clock.arrow.circlepath")
                                    .font(.title2)
                                Text("History")
                                    .font(.caption)
                            }
                            .foregroundColor(.white)
                            .frame(width: 80, height: 80)
                            .background(Color.white.opacity(0.1))
                            .clipShape(RoundedRectangle(cornerRadius: 16))
                        }
                    }
                    .padding(.bottom, 32)
                }
            }
            .sheet(isPresented: $showCamera) {
                CameraView { imageData in
                    Task {
                        await scanManager.scanImage(data: imageData)
                    }
                }
            }
            .sheet(isPresented: $showHistory) {
                HistoryView()
            }
        }
    }
}

// MARK: - Supporting Views

struct EmptyStateView: View {
    var body: some View {
        VStack(spacing: 16) {
            Image(systemName: "sparkle.magnifyingglass")
                .font(.system(size: 64))
                .foregroundStyle(
                    LinearGradient(
                        colors: [Color(hex: "00d4ff"), Color(hex: "7c3aed")],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
            
            Text("Snap a thrift find")
                .font(.title2)
                .fontWeight(.semibold)
                .foregroundColor(.white)
            
            Text("Get instant eBay resale value")
                .font(.subheadline)
                .foregroundColor(.gray)
        }
        .padding(40)
        .background(Color.white.opacity(0.05))
        .clipShape(RoundedRectangle(cornerRadius: 24))
    }
}

struct ScanningView: View {
    @State private var rotation: Double = 0
    
    var body: some View {
        VStack(spacing: 20) {
            ZStack {
                Circle()
                    .stroke(Color.white.opacity(0.1), lineWidth: 4)
                    .frame(width: 80, height: 80)
                
                Circle()
                    .trim(from: 0, to: 0.3)
                    .stroke(
                        LinearGradient(
                            colors: [Color(hex: "00d4ff"), Color(hex: "7c3aed")],
                            startPoint: .leading,
                            endPoint: .trailing
                        ),
                        style: StrokeStyle(lineWidth: 4, lineCap: .round)
                    )
                    .frame(width: 80, height: 80)
                    .rotationEffect(.degrees(rotation))
            }
            .onAppear {
                withAnimation(.linear(duration: 1).repeatForever(autoreverses: false)) {
                    rotation = 360
                }
            }
            
            Text("Analyzing...")
                .font(.headline)
                .foregroundColor(.white)
            
            Text("Checking eBay sold listings")
                .font(.caption)
                .foregroundColor(.gray)
        }
        .padding(40)
        .background(Color.white.opacity(0.05))
        .clipShape(RoundedRectangle(cornerRadius: 24))
    }
}

struct ScanResultCard: View {
    let result: ScanResult
    
    var flipScoreColor: Color {
        switch result.flipScore {
        case 8...10: return .green
        case 5...7: return .yellow
        default: return .red
        }
    }
    
    var body: some View {
        VStack(spacing: 16) {
            // Item image thumbnail
            if let imageData = result.imageData,
               let uiImage = UIImage(data: imageData) {
                Image(uiImage: uiImage)
                    .resizable()
                    .aspectRatio(contentMode: .fill)
                    .frame(width: 120, height: 120)
                    .clipShape(RoundedRectangle(cornerRadius: 16))
            }
            
            // Item name
            Text(result.itemName)
                .font(.title2)
                .fontWeight(.bold)
                .foregroundColor(.white)
                .multilineTextAlignment(.center)
            
            // Flip Score badge
            HStack {
                Image(systemName: "flame.fill")
                Text("Flip Score: \(result.flipScore)/10")
                    .fontWeight(.semibold)
            }
            .foregroundColor(flipScoreColor)
            .padding(.horizontal, 16)
            .padding(.vertical, 8)
            .background(flipScoreColor.opacity(0.2))
            .clipShape(Capsule())
            
            // Price breakdown
            HStack(spacing: 24) {
                VStack(spacing: 4) {
                    Text("Avg Sold")
                        .font(.caption)
                        .foregroundColor(.gray)
                    Text("$\(result.avgSoldPrice, specifier: "%.2f")")
                        .font(.title3)
                        .fontWeight(.bold)
                        .foregroundColor(.white)
                }
                
                Rectangle()
                    .fill(Color.white.opacity(0.2))
                    .frame(width: 1, height: 40)
                
                VStack(spacing: 4) {
                    Text("After Fees")
                        .font(.caption)
                        .foregroundColor(.gray)
                    Text("$\(result.netProfit, specifier: "%.2f")")
                        .font(.title3)
                        .fontWeight(.bold)
                        .foregroundColor(.green)
                }
                
                Rectangle()
                    .fill(Color.white.opacity(0.2))
                    .frame(width: 1, height: 40)
                
                VStack(spacing: 4) {
                    Text("Sold/Mo")
                        .font(.caption)
                        .foregroundColor(.gray)
                    Text("\(result.soldPerMonth)")
                        .font(.title3)
                        .fontWeight(.bold)
                        .foregroundColor(.white)
                }
            }
            
            // Action buttons
            HStack(spacing: 12) {
                Button {
                    // Save to collection
                } label: {
                    Label("Save", systemImage: "bookmark")
                        .font(.subheadline)
                        .fontWeight(.medium)
                        .foregroundColor(.white)
                        .padding(.horizontal, 20)
                        .padding(.vertical, 12)
                        .background(Color.white.opacity(0.1))
                        .clipShape(Capsule())
                }
                
                Button {
                    // Share result
                } label: {
                    Label("Share", systemImage: "square.and.arrow.up")
                        .font(.subheadline)
                        .fontWeight(.medium)
                        .foregroundColor(.white)
                        .padding(.horizontal, 20)
                        .padding(.vertical, 12)
                        .background(
                            LinearGradient(
                                colors: [Color(hex: "00d4ff"), Color(hex: "7c3aed")],
                                startPoint: .leading,
                                endPoint: .trailing
                            )
                        )
                        .clipShape(Capsule())
                }
            }
        }
        .padding(24)
        .background(Color.white.opacity(0.08))
        .clipShape(RoundedRectangle(cornerRadius: 24))
        .padding(.horizontal)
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
        case 3:
            (a, r, g, b) = (255, (int >> 8) * 17, (int >> 4 & 0xF) * 17, (int & 0xF) * 17)
        case 6:
            (a, r, g, b) = (255, int >> 16, int >> 8 & 0xFF, int & 0xFF)
        case 8:
            (a, r, g, b) = (int >> 24, int >> 16 & 0xFF, int >> 8 & 0xFF, int & 0xFF)
        default:
            (a, r, g, b) = (255, 0, 0, 0)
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
        .environmentObject(ScanManager())
}
