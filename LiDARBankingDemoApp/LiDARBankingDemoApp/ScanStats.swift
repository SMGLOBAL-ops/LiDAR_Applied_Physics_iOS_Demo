import SwiftUI

struct ScanStatsView: View {
    @StateObject private var scanState = ScanState.shared
    
    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text("LiDAR LBG Demo Scan")
                .font(.headline)
            
            Text("Mesh anchors: \(scanState.meshAnchorCount)")
                .font(.subheadline)
            
            if let classification = scanState.lastTapClassification {
                Text("Last surface detected: \(classification.displayName)")
                    .font(.caption)
            } else {
                Text("Tap a surface to classify")
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
        }
        .padding(8)
        .background(.thinMaterial)
        .cornerRadius(10)
    }
}
