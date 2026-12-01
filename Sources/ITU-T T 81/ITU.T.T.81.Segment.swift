extension ITU.T.T.`81` {
    /// A marker segment, T.81 B.1.1.4: a marker and, unless it is standalone, its parameters.
    public struct Segment: Sendable, Hashable {
        public let marker: Marker
        /// The offset of the segment's marker byte, the byte after its X'FF', from the start of the file.
        public let offset: Int
        /// The bytes after the two-byte length field; empty for a standalone marker.
        public let parameters: [UInt8]
    }
}

extension ITU.T.T.`81`.Segment {
    /// The offset of the first byte after the segment.
    public var end: Int {
        marker.isStandalone ? offset + 1 : offset + 3 + parameters.count
    }
}
