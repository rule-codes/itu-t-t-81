extension ITU.T.T.`81` {
    @frozen public struct Segment: Sendable, Hashable {
        public let marker: Marker
        public let offset: Int
        public let parameters: [UInt8]
    }
}

extension ITU.T.T.`81`.Segment {
    public var end: Int {
        marker.isStandalone ? offset + 1 : offset + 3 + parameters.count
    }
}
