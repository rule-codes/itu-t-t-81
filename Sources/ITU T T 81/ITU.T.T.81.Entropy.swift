public import Huffman

extension ITU.T.T.`81` {
    public struct Entropy: Hashable, Sendable {
        public let kind: Kind
        public let destination: UInt8
        public let code: Huffman.Code

        init(unchecked kind: Kind, destination: UInt8, code: Huffman.Code) {
            self.kind = kind
            self.destination = destination
            self.code = code
        }
    }
}

extension ITU.T.T.`81`.Entropy {
    public init(kind: Kind, destination: UInt8, code: Huffman.Code) throws(ITU.T.T.`81`.Error) {
        guard destination <= 3, !code.symbols.isEmpty, code.counts.count <= 16,
            code.symbols.allSatisfy({ $0 <= 255 }), code.counts.allSatisfy({ $0 <= 255 })
        else { throw .entropy(offset: 0) }
        self.init(unchecked: kind, destination: destination, code: code)
    }

    public static func segment(_ tables: [Self]) throws(ITU.T.T.`81`.Error) -> ITU.T.T.`81`.Segment {
        guard !tables.isEmpty else { throw .entropy(offset: 0) }
        var parameters: [UInt8] = []
        parameters.reserveCapacity(tables.reduce(0) { $0 + 17 + $1.code.symbols.count })
        for table in tables {
            parameters.append((table.kind == .dc ? 0 : 0x10) | table.destination)
            for length in 0..<16 {
                parameters.append(length < table.code.counts.count ? UInt8(table.code.counts[length]) : 0)
            }
            for symbol in table.code.symbols { parameters.append(UInt8(symbol)) }
        }
        return try ITU.T.T.`81`.Segment(.huffmanTables, parameters: parameters)
    }

    public static func tables(_ segment: ITU.T.T.`81`.Segment) throws(ITU.T.T.`81`.Error) -> [Self] {
        let bytes = segment.parameters
        var tables: [Self] = []
        var start = 0
        repeat {
            guard start + 17 <= bytes.count, bytes[start] >> 4 <= 1, bytes[start] & 0x0F <= 3 else {
                throw .entropy(offset: segment.offset)
            }
            let counts = bytes[(start + 1)..<(start + 17)].map { UInt32($0) }
            let end = start + 17 + Int(counts.reduce(0, +))
            guard end <= bytes.count else { throw .entropy(offset: segment.offset) }
            let code: Huffman.Code
            do throws(Huffman.Error) {
                code = try Huffman.Code(counts: counts, symbols: bytes[(start + 17)..<end].map { UInt16($0) })
            } catch {
                throw .entropy(offset: segment.offset)
            }
            tables.append(Self(unchecked: bytes[start] >> 4 == 0 ? .dc : .ac, destination: bytes[start] & 0x0F, code: code))
            start = end
        } while start < bytes.count
        return tables
    }
}
