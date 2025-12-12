import Foundation
import Combine
import simd
import ARKit

final class ScanState: ObservableObject {
    static let shared = ScanState()

    @Published var meshAnchorCount: Int = 0
    @Published var meshVertices: [SIMD3<Float>] = []
    @Published var lastTapClassification: ARMeshClassification? = nil
}

extension ARMeshClassification {
    var displayName: String {
        switch self {
        case .none:     return "None"
        case .wall:     return "Wall"
        case .floor:    return "Floor"
        case .ceiling:  return "Ceiling"
        case .table:    return "Table"
        case .seat:     return "Seat"
        case .window:   return "Window"
        case .door:     return "Door"
        @unknown default: return "Other"
        }
    }
}
