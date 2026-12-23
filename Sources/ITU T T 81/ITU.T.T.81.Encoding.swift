extension ITU.T.T.`81` {
    public struct Encoding: Hashable, Sendable {
        public var process: Process
        public var restart: Restart?
        public var segments: [Segment]

        public init(
            _ process: Process = .sequential(.fitted),
            restart: Restart? = nil,
            segments: [Segment] = []
        ) {
            self.process = process
            self.restart = restart
            self.segments = segments
        }
    }
}

extension ITU.T.T.`81`.Coefficients {
    public func encoded(
        _ encoding: ITU.T.T.`81`.Encoding = ITU.T.T.`81`.Encoding()
    ) throws(ITU.T.T.`81`.Encoding.Error) -> [UInt8] {
        var encoder = ITU.T.T.`81`.Encoder(self, restart: encoding.restart)
        try encoder.encode(encoding)
        return encoder.writer.bytes
    }
}
