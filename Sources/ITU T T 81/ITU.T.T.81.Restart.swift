extension ITU.T.T.`81` {
    public struct Restart: Hashable, Sendable {
        public let interval: UInt16

        public init(interval: UInt16) {
            self.interval = interval
        }
    }
}

extension ITU.T.T.`81`.Restart {
    public init(_ segment: ITU.T.T.`81`.Segment) throws(ITU.T.T.`81`.Error) {
        let bytes = segment.parameters
        guard bytes.count == 2 else { throw .length(offset: segment.offset) }
        self.init(interval: UInt16(bytes[0]) << 8 | UInt16(bytes[1]))
    }

    public var segment: ITU.T.T.`81`.Segment {
        ITU.T.T.`81`.Segment(
            marker: .restartInterval,
            offset: 0,
            parameters: [UInt8(interval >> 8), UInt8(interval & 0xFF)]
        )
    }
}
