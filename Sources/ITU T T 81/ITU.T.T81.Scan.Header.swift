extension ITU.T.T81.Scan {
    public struct Header: Hashable, Sendable {
        public let components: [Component]
        public let first: UInt8
        public let last: UInt8
        public let high: UInt8
        public let low: UInt8
    }
}

extension ITU.T.T81.Scan.Header {
    public init(_ segment: ITU.T.T81.Segment) throws(ITU.T.T81.Error) {
        let bytes = segment.parameters
        guard let count = bytes.first, (1...4).contains(count), bytes.count == 4 + 2 * Int(count) else {
            throw .scan(offset: segment.offset)
        }
        let components = (0..<Int(count)).map { index in
            ITU.T.T81.Scan.Component(
                identifier: bytes[1 + 2 * index],
                dc: bytes[2 + 2 * index] >> 4,
                ac: bytes[2 + 2 * index] & 0x0F
            )
        }
        guard Set(components.map(\.identifier)).count == components.count,
            components.allSatisfy({ $0.dc <= 3 && $0.ac <= 3 })
        else { throw .scan(offset: segment.offset) }
        let end = 1 + 2 * Int(count)
        self.init(
            components: components,
            first: bytes[end],
            last: bytes[end + 1],
            high: bytes[end + 2] >> 4,
            low: bytes[end + 2] & 0x0F
        )
    }
}

extension ITU.T.T81.Scan.Header {
    func fits(_ mode: ITU.T.T81.Frame.Process.Mode) -> Bool {
        guard mode == .progressive else { return first == 0 && last == 63 && high == 0 && low == 0 }
        guard first <= last, last <= 63, low <= 13, high == 0 || high == low + 1 else { return false }
        return first == 0 ? last == 0 : components.count == 1
    }
}
