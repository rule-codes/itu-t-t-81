extension ITU.T.T.`81` {
    @frozen public struct Segment: Hashable {
        public let marker: Marker
        public let offset: Int
        public let parameters: [UInt8]
    }
}

extension ITU.T.T.`81`.Segment {
    public init(_ marker: ITU.T.T.`81`.Marker, parameters: [UInt8] = []) throws(ITU.T.T.`81`.Error) {
        guard parameters.count <= (marker.isStandalone ? 0 : 65_533) else { throw .length(offset: 0) }
        self.init(marker: marker, offset: 0, parameters: parameters)
    }

    public func serialize(into bytes: inout [UInt8]) {
        marker.serialize(into: &bytes)
        guard !marker.isStandalone else { return }
        let length = parameters.count + 2
        bytes.append(UInt8(truncatingIfNeeded: length >> 8))
        bytes.append(UInt8(length & 0xFF))
        bytes += parameters
    }

    public var end: Int {
        marker.isStandalone ? offset &+ 1 : offset &+ 3 &+ parameters.count
    }
}
