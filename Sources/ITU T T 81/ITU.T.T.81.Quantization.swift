extension ITU.T.T.`81` {
    public struct Quantization: Hashable, Sendable {
        public let destination: UInt8
        public let precision: UInt8
        public let steps: [UInt16]
    }
}

extension ITU.T.T.`81`.Quantization {
    public init(destination: UInt8, steps: [UInt16]) throws(ITU.T.T.`81`.Error) {
        guard destination <= 3, steps.count == 64, !steps.contains(0) else { throw .quantization(offset: 0) }
        self.init(destination: destination, precision: steps.allSatisfy { $0 <= 255 } ? 8 : 16, steps: steps)
    }

    public static func segment(_ tables: [Self]) throws(ITU.T.T.`81`.Error) -> ITU.T.T.`81`.Segment {
        guard !tables.isEmpty else { throw .quantization(offset: 0) }
        var parameters: [UInt8] = []
        parameters.reserveCapacity(tables.count * 129)
        for table in tables {
            parameters.append((table.precision == 8 ? 0 : 0x10) | table.destination)
            for step in table.steps {
                if table.precision != 8 { parameters.append(UInt8(step >> 8)) }
                parameters.append(UInt8(step & 0xFF))
            }
        }
        return try ITU.T.T.`81`.Segment(.quantizationTables, parameters: parameters)
    }

    public static func tables(_ segment: ITU.T.T.`81`.Segment) throws(ITU.T.T.`81`.Error) -> [Self] {
        let bytes = segment.parameters
        var tables: [Self] = []
        var start = 0
        repeat {
            guard start < bytes.count, bytes[start] >> 4 <= 1, bytes[start] & 0x0F <= 3 else {
                throw .quantization(offset: segment.offset)
            }
            let width = bytes[start] >> 4 == 0 ? 1 : 2
            let end = start + 1 + 64 * width
            guard end <= bytes.count else { throw .quantization(offset: segment.offset) }
            let steps = (0..<64).map { index in
                bytes[(start + 1 + index * width)..<(start + 1 + (index + 1) * width)]
                    .reduce(UInt16(0)) { $0 << 8 | UInt16($1) }
            }
            guard !steps.contains(0) else { throw .quantization(offset: segment.offset) }
            tables.append(Self(destination: bytes[start] & 0x0F, precision: UInt8(8 * width), steps: steps))
            start = end
        } while start < bytes.count
        return tables
    }
}
