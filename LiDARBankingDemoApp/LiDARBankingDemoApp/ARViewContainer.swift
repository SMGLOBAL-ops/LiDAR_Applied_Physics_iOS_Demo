import SwiftUI
import RealityKit
import ARKit

struct ARViewContainer: UIViewRepresentable {
    
    func makeCoordinator() -> Coordinator {
        Coordinator()
    }

    func makeUIView(context: Context) -> ARView {
        let arView = ARView(frame: .zero)
        
        // Configure AR session
        let configuration = ARWorldTrackingConfiguration()
        configuration.planeDetection = [.horizontal, .vertical]
        
        // Enable scene reconstruction (requires LiDAR)
        if ARWorldTrackingConfiguration.supportsSceneReconstruction(.meshWithClassification) {
            configuration.sceneReconstruction = .meshWithClassification
        } else if ARWorldTrackingConfiguration.supportsSceneReconstruction(.mesh) {
            configuration.sceneReconstruction = .mesh
        }

        arView.session.run(configuration)

        // show mesh / scene understanding
        #if DEBUG
        arView.debugOptions.insert(.showSceneUnderstanding)
        #endif

        // Set up taps
        arView.setupGestureRecognizers()

        // Attach session delegate
        context.coordinator.arView = arView
        arView.session.delegate = context.coordinator
        
        return arView
    }

    func updateUIView(_ uiView: ARView, context: Context) {
        // No-op for now
    }

    class Coordinator: NSObject, ARSessionDelegate {
        weak var arView: ARView?
        private let scanState = ScanState.shared
        
        func session(_ session: ARSession, didAdd anchors: [ARAnchor]) {
            updateMesh(from: anchors)
        }
        
        func session(_ session: ARSession, didUpdate anchors: [ARAnchor]) {
            updateMesh(from: anchors)
        }

        private func updateMesh(from anchors: [ARAnchor]) {
            let meshAnchors = anchors.compactMap { $0 as? ARMeshAnchor }
            guard !meshAnchors.isEmpty else { return }

            var allVertices: [SIMD3<Float>] = []

            let totalVertexCount = meshAnchors.reduce(0) { $0 + $1.geometry.vertices.count }
            allVertices.reserveCapacity(totalVertexCount)

            for anchor in meshAnchors {
                let geometry = anchor.geometry

                // Safety: only handle float3 vertex buffers with at least one vertex
                guard geometry.vertices.count > 0,
                      geometry.vertices.format == .float3 else {
                    continue
                }

                let vertexCount = geometry.vertices.count

                for i in 0..<vertexCount {
                    // Anchor-local vertex
                    let localPosition = geometry.vertex(at: UInt32(i))

                    // Transform to world space
                    let worldPosition4 = anchor.transform * SIMD4<Float>(
                        localPosition.x,
                        localPosition.y,
                        localPosition.z,
                        1.0
                    )
                    let worldPosition = SIMD3<Float>(
                        worldPosition4.x,
                        worldPosition4.y,
                        worldPosition4.z
                    )

                    allVertices.append(worldPosition)
                }
            }

            DispatchQueue.main.async { [weak self] in
                guard let self else { return }
                self.scanState.meshAnchorCount = meshAnchors.count
                self.scanState.meshVertices = allVertices
            }
        }
    }
}

// MARK: - Gesture handling & raycasting

func classification(
    near worldLocation: SIMD3<Float>,
    in meshAnchors: [ARMeshAnchor],
    maxDistance: Float = 0.05   // 5 cm radius
) -> ARMeshClassification? {
    
    var bestClassification: ARMeshClassification?
    var bestDistance = maxDistance
    
    for anchor in meshAnchors {
        let geometry = anchor.geometry
        let faceCount = geometry.faces.count
        
        for faceIndex in 0..<faceCount {
            // Face center in anchor-local space
            let localCenter = geometry.centerOf(faceWithIndex: faceIndex)
            
            // Transform to world space
            var localTransform = matrix_identity_float4x4
            localTransform.columns.3 = SIMD4<Float>(localCenter.x, localCenter.y, localCenter.z, 1.0)
            let worldCenter = (anchor.transform * localTransform).position
            
            let d = simd_distance(worldCenter, worldLocation)
            if d <= bestDistance {
                bestDistance = d
                bestClassification = geometry.classificationOf(faceWithIndex: faceIndex)
            }
        }
    }
    
    return bestClassification
}

extension ARView {
    func setupGestureRecognizers() {
        let tap = UITapGestureRecognizer(target: self, action: #selector(handleTap(_:)))
        addGestureRecognizer(tap)
    }

    @objc
    private func handleTap(_ gesture: UITapGestureRecognizer) {
        let location = gesture.location(in: self)

        let results = raycast(from: location,
                              allowing: .estimatedPlane,
                              alignment: .any)

        guard let firstResult = results.first else { return }

        let transform = firstResult.worldTransform
        let position = SIMD3<Float>(
            transform.columns.3.x,
            transform.columns.3.y,
            transform.columns.3.z
        )

        // distance / measurement logic
        MeasurementController.shared.addPoint(position)

        // NEW: classification lookup
        if let frame = session.currentFrame {
            let meshAnchors = frame.anchors.compactMap { $0 as? ARMeshAnchor }
            if let classification = classification(near: position, in: meshAnchors) {
                DispatchQueue.main.async {
                    ScanState.shared.lastTapClassification = classification
                }
                print("Tapped surface classification: \(classification.displayName)")
            }
        }
    }
}
