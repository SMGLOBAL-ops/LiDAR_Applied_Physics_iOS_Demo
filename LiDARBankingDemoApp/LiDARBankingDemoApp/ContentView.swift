import SwiftUI

struct ContentView: View {
    var body: some View {
        ZStack(alignment: .bottom) {
            ARViewContainer()
                .edgesIgnoringSafeArea(.all)

            VStack {
                HStack(alignment: .top) {
                    ScanStatsView()
                    Spacer()
                    // TODO: Uncomment once component updated
//                    RoomModelPreview()
//                        .frame(width: 200)
                }
                .padding()

                MeasurementOverlayView()
            }
        }
    }
}
