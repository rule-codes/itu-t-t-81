extension ITU.T.T.`81` {
    public struct Lines: Hashable, Sendable {
        public let count: UInt16

        init(unchecked count: UInt16) {
            self.count = count
        }
    }
}

extension ITU.T.T.`81`.Lines {
    public init(_ segment: ITU.T.T.`81`.Segment) throws(ITU.T.T.`81`.Error) {
        let bytes = segment.parameters
        guard bytes.count == 2 else { throw .length(offset: segment.offset) }
        let count = UInt16(bytes[0]) << 8 | UInt16(bytes[1])
        guard count > 0 else { throw .lines(offset: segment.offset) }
        self.init(unchecked: count)
    }

    public init(count: UInt16) throws(ITU.T.T.`81`.Error) {
        guard count > 0 else { throw .lines(offset: 0) }
        self.init(unchecked: count)
    }

    public var segment: ITU.T.T.`81`.Segment {
        ITU.T.T.`81`.Segment(marker: .numberOfLines, offset: 0, parameters: [UInt8(count >> 8), UInt8(count & 0xFF)])
    }
}
