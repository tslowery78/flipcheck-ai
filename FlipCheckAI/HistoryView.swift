import SwiftUI

struct HistoryView: View {
    @EnvironmentObject var scanManager: ScanManager
    @Environment(\.dismiss) private var dismiss
    
    var body: some View {
        NavigationStack {
            ZStack {
                Color(hex: "1a1a2e")
                    .ignoresSafeArea()
                
                if scanManager.scanHistory.isEmpty {
                    VStack(spacing: 16) {
                        Image(systemName: "clock.badge.questionmark")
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
                    ScrollView {
                        LazyVStack(spacing: 12) {
                            ForEach(scanManager.scanHistory) { result in
                                HistoryRow(result: result)
                            }
                        }
                        .padding()
                    }
                }
            }
            .navigationTitle("Scan History")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Done") {
                        dismiss()
                    }
                    .foregroundColor(Color(hex: "00d4ff"))
                }
            }
            .toolbarBackground(Color(hex: "1a1a2e"), for: .navigationBar)
            .toolbarBackground(.visible, for: .navigationBar)
        }
    }
}

struct HistoryRow: View {
    let result: ScanResult
    
    var flipScoreColor: Color {
        switch result.flipScore {
        case 8...10: return .green
        case 5...7: return .yellow
        default: return .red
        }
    }
    
    var body: some View {
        HStack(spacing: 16) {
            // Thumbnail
            if let imageData = result.imageData,
               let uiImage = UIImage(data: imageData) {
                Image(uiImage: uiImage)
                    .resizable()
                    .aspectRatio(contentMode: .fill)
                    .frame(width: 60, height: 60)
                    .clipShape(RoundedRectangle(cornerRadius: 12))
            } else {
                RoundedRectangle(cornerRadius: 12)
                    .fill(Color.white.opacity(0.1))
                    .frame(width: 60, height: 60)
                    .overlay(
                        Image(systemName: "photo")
                            .foregroundColor(.gray)
                    )
            }
            
            VStack(alignment: .leading, spacing: 4) {
                Text(result.itemName)
                    .font(.headline)
                    .foregroundColor(.white)
                    .lineLimit(1)
                
                Text(result.scannedAt.formatted(date: .abbreviated, time: .shortened))
                    .font(.caption)
                    .foregroundColor(.gray)
            }
            
            Spacer()
            
            VStack(alignment: .trailing, spacing: 4) {
                Text("$\(result.avgSoldPrice, specifier: "%.0f")")
                    .font(.headline)
                    .foregroundColor(.white)
                
                HStack(spacing: 4) {
                    Image(systemName: "flame.fill")
                        .font(.caption2)
                    Text("\(result.flipScore)")
                        .font(.caption)
                        .fontWeight(.semibold)
                }
                .foregroundColor(flipScoreColor)
            }
        }
        .padding()
        .background(Color.white.opacity(0.05))
        .clipShape(RoundedRectangle(cornerRadius: 16))
    }
}

#Preview {
    HistoryView()
        .environmentObject(ScanManager())
}
