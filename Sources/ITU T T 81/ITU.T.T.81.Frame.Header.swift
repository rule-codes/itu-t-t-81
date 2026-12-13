extension ITU.T.T.`81`.Frame {
    @frozen public struct Header: Sendable, Hashable {
        public let marker: ITU.T.T.`81`.Marker
        public let process: ITU.T.T.`81`.Frame.Process
        public let precision: UInt8
        public let height: UInt16?
        public let width: UInt16
        public let components: [Component]
    }
}

extension ITU.T.T.`81`.Frame.Header {
    public init(marker: ITU.T.T.`81`.Marker, parameters: some Swift.Collection<UInt8>) throws(Error) {
        guard let process = marker.process else { throw .marker(marker) }
        let bytes = Array(parameters)
        guard bytes.count >= 6 else { throw .length(bytes.count) }
        let count = Int(bytes[5])
        guard bytes.count == 6 + 3 * count else { throw .length(bytes.count) }
        let precision = bytes[0]
        guard process.allows(precision: precision) else { throw .precision(precision) }
        let height = UInt16(bytes[1]) << 8 | UInt16(bytes[2])
        let width = UInt16(bytes[3]) << 8 | UInt16(bytes[4])
        guard width != 0 else { throw .width }
        guard count >= 1, process.mode != .progressive || count <= 4 else { throw .components(count) }
        var components: [ITU.T.T.`81`.Frame.Component] = []
        components.reserveCapacity(count)
        for start in stride(from: 6, to: bytes.count, by: 3) {
            let identifier = bytes[start]
            let sampling = bytes[start + 1]
            let table = bytes[start + 2]
            guard !components.contains(where: { $0.identifier == identifier }) else {
                throw .duplicate(identifier)
            }
            let horizontal = sampling >> 4
            let vertical = sampling & 0x0F
            guard (1...4).contains(horizontal), (1...4).contains(vertical) else {
                throw .sampling(identifier)
            }
            guard table <= (process.mode == .lossless ? 0 : 3) else {
                throw .quantizationTable(identifier)
            }
            components.append(
                .init(
                    identifier: identifier,
                    horizontal: horizontal,
                    vertical: vertical,
                    quantizationTable: table
                )
            )
        }
        self.marker = marker
        self.process = process
        self.precision = precision
        self.height = height == 0 ? nil : height
        self.width = width
        self.components = components
    }

    public init(parsing bytes: some Swift.Collection<UInt8>) throws(ITU.T.T.`81`.Error) {
        let structure = try ITU.T.T.`81`.Structure(parsing: bytes)
        guard let frame = structure.frame else { throw .missingFrameHeader }
        self = frame
    }
}
