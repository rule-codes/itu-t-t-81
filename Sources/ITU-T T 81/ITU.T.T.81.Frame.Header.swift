extension ITU.T.T.`81`.Frame {
    /// A frame header, T.81 B.2.2: the parameters of a start-of-frame marker segment.
    public struct Header: Sendable, Hashable {
        /// The SOFn marker that starts the segment.
        public let marker: ITU.T.T.`81`.Marker
        /// The coding process the marker announces.
        public let process: ITU.T.T.`81`.Frame.Process
        /// P, the bits of each sample.
        public let precision: UInt8
        /// Y, the number of lines; nil when Y is 0 and a DNL segment after the first scan defines it.
        public let height: UInt16?
        /// X, the number of samples per line, at least 1.
        public let width: UInt16
        /// The component specifications, in the order the header writes them.
        public let components: [Component]
    }
}

extension ITU.T.T.`81`.Frame.Header {
    /// Reads the parameters of a start-of-frame marker segment: the bytes after its length field.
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

    /// Reads the frame header of a JPEG file: that of the start-of-frame segment before its first scan.
    ///
    /// Throws `ITU.T.T.`81`.Error.missingFrameHeader` when the file reaches its first scan, or its end
    /// of image, without one.
    public init(parsing bytes: some Swift.Collection<UInt8>) throws(ITU.T.T.`81`.Error) {
        let structure = try ITU.T.T.`81`.Structure(parsing: bytes)
        guard let frame = structure.frame else { throw .missingFrameHeader }
        self = frame
    }
}
