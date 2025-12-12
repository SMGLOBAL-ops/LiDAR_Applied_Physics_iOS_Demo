import ARKit
import simd
import Metal

extension ARMeshGeometry {
    /// Return the classification for a given face index
    func classificationOf(faceWithIndex index: Int) -> ARMeshClassification {
        guard let classification = classification else { return .none }
        precondition(classification.format == .uchar)

        let basePtr = classification.buffer.contents()
        let offset = classification.offset + classification.stride * index
        let ptr = basePtr.advanced(by: offset)
        let raw = ptr.assumingMemoryBound(to: UInt8.self).pointee

        return ARMeshClassification(rawValue: Int(raw)) ?? .none
    }

    /// Return the vertex indices for a given face
    func vertexIndicesOf(faceWithIndex index: Int) -> [UInt32] {
        let indicesPerFace = faces.indexCountPerPrimitive
        let basePtr = faces.buffer.contents()
        var out: [UInt32] = []
        out.reserveCapacity(indicesPerFace)

        for vertexOffset in 0..<indicesPerFace {
            let byteOffset = (index * indicesPerFace + vertexOffset) * MemoryLayout<UInt32>.size
            let ptr = basePtr.advanced(by: byteOffset)
            let idx = ptr.assumingMemoryBound(to: UInt32.self).pointee
            out.append(idx)
        }

        return out
    }

    /// Read a vertex from the vertex buffer
    func vertex(at index: UInt32) -> SIMD3<Float> {
        precondition(vertices.format == .float3)
        let basePtr = vertices.buffer.contents()
        let byteOffset = vertices.offset + vertices.stride * Int(index)
        let ptr = basePtr.advanced(by: byteOffset)
        let v = ptr.assumingMemoryBound(to: SIMD3<Float>.self).pointee
        return v
    }

    /// Geometric center of a face in the mesh’s local coordinates
    func centerOf(faceWithIndex index: Int) -> SIMD3<Float> {
        let indices = vertexIndicesOf(faceWithIndex: index)
        let verts = indices.map { vertex(at: $0) }

        let sum = verts.reduce(SIMD3<Float>(repeating: 0)) { $0 + $1 }
        return sum / Float(verts.count)
    }
}

extension simd_float4x4 {
    var position: SIMD3<Float> {
        let c = columns.3
        return SIMD3<Float>(c.x, c.y, c.z)
    }
}
