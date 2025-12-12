import SwiftUI

struct MeasurementOverlayView: View {
    @StateObject private var controller = MeasurementController.shared
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            if let distance = controller.lastDistanceMeters {
                let metres = Double(distance)
                
                Text(String(format: "Last distance: %.2f m", metres))
                    .font(.headline)
                
                // Very naive example: treat a square with side = distance
                let sqmEstimate = metres * metres
                Text(String(format: "Naive area estimate: %.2f m²", sqmEstimate))
                    .font(.subheadline)

                // Mock banking logic: flooring cost estimate
                let costPerSqm = 35.0 // pretend £35/m²
                let estimatedCost = sqmEstimate * costPerSqm
                
                Text(String(format: "Flooring cost estimate: £%.0f", estimatedCost))
                    .font(.subheadline)
                    .bold()
            } else {
                Text("Tap two points on the floor to measure.")
                    .font(.subheadline)
            }
            
            HStack {
                Button("Clear") {
                    controller.clear()
                }
                .buttonStyle(.borderedProminent)
            }
        }
        .padding()
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(.thinMaterial)
        .cornerRadius(16)
        .padding()
    }
}
