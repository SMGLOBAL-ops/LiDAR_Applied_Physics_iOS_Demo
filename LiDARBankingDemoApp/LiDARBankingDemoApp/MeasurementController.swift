import Foundation
import simd
import Combine

final class MeasurementController: ObservableObject {
    static let shared = MeasurementController()

    @Published var lastDistanceMeters: Float? = nil

    // For simplicity, we treat last two points as a "segment"
    private var points: [SIMD3<Float>] = []

    func addPoint(_ point: SIMD3<Float>) {
        points.append(point)
        if points.count >= 2 {
            let p1 = points[points.count - 2]
            let p2 = points[points.count - 1]
            let distance = simd_distance(p1, p2)
            lastDistanceMeters = distance
        }
    }

    func clear() {
        points.removeAll()
        lastDistanceMeters = nil
    }
}
