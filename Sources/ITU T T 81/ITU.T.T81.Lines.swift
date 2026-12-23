extension ITU.T.T81 {
    public struct Lines: Hashable, Sendable {
        public let count: UInt16
    }
}

extension ITU.T.T81.Lines {
    public init(_ segment: ITU.T.T81.Segment) throws(ITU.T.T81.Error) {
        let bytes = segment.parameters
        guard bytes.count == 2 else { throw .length(offset: segment.offset) }
        let count = UInt16(bytes[0]) << 8 | UInt16(bytes[1])
        guard count > 0 else { throw .lines(offset: segment.offset) }
        self.init(count: count)
    }
}
