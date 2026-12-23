extension ITU.T.T81 {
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

extension ITU.T.T81.Coefficients {
    public func encoded(
        _ encoding: ITU.T.T81.Encoding = ITU.T.T81.Encoding()
    ) throws(ITU.T.T81.Encoding.Error) -> [UInt8] {
        var encoder = ITU.T.T81.Encoder(self, restart: encoding.restart)
        try encoder.encode(encoding)
        return encoder.writer.bytes
    }
}
