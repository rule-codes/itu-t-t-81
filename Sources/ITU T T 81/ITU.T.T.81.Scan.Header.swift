extension ITU.T.T.`81`.Scan {
    public struct Header: Hashable, Sendable {
        public let components: [Component]
        public let first: UInt8
        public let last: UInt8
        public let high: UInt8
        public let low: UInt8

        init(unchecked components: [Component], first: UInt8, last: UInt8, high: UInt8, low: UInt8) {
            self.components = components
            self.first = first
            self.last = last
            self.high = high
            self.low = low
        }
    }
}

extension ITU.T.T.`81`.Scan.Header {
    public init(_ segment: ITU.T.T.`81`.Segment) throws(ITU.T.T.`81`.Error) {
        let bytes = segment.parameters
        guard let count = bytes.first, (1...4).contains(count), bytes.count == 4 + 2 * Int(count) else {
            throw .scan(offset: segment.offset)
        }
        let components = (0..<Int(count)).map { index in
            ITU.T.T.`81`.Scan.Component(
                identifier: bytes[1 + 2 * index],
                dc: bytes[2 + 2 * index] >> 4,
                ac: bytes[2 + 2 * index] & 0x0F
            )
        }
        let end = 1 + 2 * Int(count)
        guard
            let header = Self(
                components: components,
                first: bytes[end],
                last: bytes[end + 1],
                high: bytes[end + 2] >> 4,
                low: bytes[end + 2] & 0x0F
            )
        else { throw .scan(offset: segment.offset) }
        self = header
    }

    public init?(components: [ITU.T.T.`81`.Scan.Component], first: UInt8, last: UInt8, high: UInt8, low: UInt8) {
        guard (1...4).contains(components.count), Set(components.map(\.identifier)).count == components.count,
            components.allSatisfy({ $0.dc <= 3 && $0.ac <= 3 }), high <= 15, low <= 15
        else { return nil }
        self.init(unchecked: components, first: first, last: last, high: high, low: low)
    }

    public var segment: ITU.T.T.`81`.Segment {
        ITU.T.T.`81`.Segment(
            marker: .startOfScan,
            offset: 0,
            parameters: [UInt8(components.count)] + components.flatMap { [$0.identifier, $0.dc << 4 | $0.ac] }
                + [first, last, high << 4 | low]
        )
    }
}

extension ITU.T.T.`81`.Scan.Header {
    func fits(_ mode: ITU.T.T.`81`.Frame.Process.Mode) -> Bool {
        guard mode == .progressive else { return first == 0 && last == 63 && high == 0 && low == 0 }
        guard first <= last, last <= 63, low <= 13, high == 0 || high == low + 1 else { return false }
        return first == 0 ? last == 0 : components.count == 1
    }
}
