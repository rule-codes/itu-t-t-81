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
        return try ITU.T.T.`81`.Segment(.quantizationTables, parameters: parameters(tables))
    }

    static func parameters(_ tables: [Self]) -> [UInt8] {
        var parameters: [UInt8] = []
        parameters.reserveCapacity(tables.count &* 129)
        for table in tables {
            parameters.append((table.precision == 8 ? 0 : 0x10) | table.destination)
            for step in table.steps {
                if table.precision != 8 { parameters.append(UInt8(step >> 8)) }
                parameters.append(UInt8(step & 0xFF))
            }
        }
        return parameters
    }

    public static func tables(_ segment: ITU.T.T.`81`.Segment) throws(ITU.T.T.`81`.Error) -> [Self] {
        var rest = segment.parameters[...]
        var tables: [Self] = []
        repeat {
            guard let head = rest.popFirst(), head >> 4 <= 1, head & 0x0F <= 3 else {
                throw .quantization(offset: segment.offset)
            }
            let isWide = head >> 4 == 1
            var steps: [UInt16] = []
            steps.reserveCapacity(64)
            while steps.count < 64, let byte = rest.popFirst() {
                if isWide {
                    guard let low = rest.popFirst() else { break }
                    steps.append(UInt16(byte) << 8 | UInt16(low))
                } else {
                    steps.append(UInt16(byte))
                }
            }
            guard steps.count == 64, !steps.contains(0) else { throw .quantization(offset: segment.offset) }
            tables.append(Self(destination: head & 0x0F, precision: isWide ? 16 : 8, steps: steps))
        } while !rest.isEmpty
        return tables
    }
}
