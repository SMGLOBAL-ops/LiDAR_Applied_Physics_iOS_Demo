import SwiftUI
import simd

// WIP

struct RoomModelPreview: View {
    @ObservedObject var scanState = ScanState.shared

    var body: some View {
        GeometryReader { geo in
            Canvas { context, size in
                let vertices = scanState.meshVertices
                guard vertices.count > 1 else { return }

                // Use X/Z as a top-down footprint
                let xs = vertices.map { $0.x }
                let zs = vertices.map { $0.z }

                guard let minX = xs.min(),
                      let maxX = xs.max(),
                      let minZ = zs.min(),
                      let maxZ = zs.max(),
                      maxX > minX,
                      maxZ > minZ else { return }

                let scaleX = size.width  / CGFloat(maxX - minX)
                let scaleZ = size.height / CGFloat(maxZ - minZ)

                for v in vertices {
                    let x = CGFloat(v.x - minX) * scaleX
                    let y = CGFloat(v.z - minZ) * scaleZ

                    let dotRect = CGRect(x: x, y: y, width: 2, height: 2)
                    context.fill(
                        Path(ellipseIn: dotRect),
                        with: .color(.cyan)
                    )
                }
            }
            .background(Color.black.opacity(0.6))
        }
    }
}
