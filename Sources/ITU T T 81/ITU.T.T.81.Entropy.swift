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
        return try ITU.T.T.`81`.Segment(.huffmanTables, parameters: parameters(tables))
    }

    static func parameters(_ tables: [Self]) -> [UInt8] {
        var parameters: [UInt8] = []
        parameters.reserveCapacity(tables.reduce(0) { $0 &+ 17 &+ $1.code.symbols.count })
        for table in tables {
            parameters.append((table.kind == .dc ? 0 : 0x10) | table.destination)
            for length in 0..<16 {
                parameters.append(length < table.code.counts.count ? UInt8(truncatingIfNeeded: table.code.counts[length]) : 0)
            }
            for symbol in table.code.symbols { parameters.append(UInt8(truncatingIfNeeded: symbol)) }
        }
        return parameters
    }

    public static func tables(_ segment: ITU.T.T.`81`.Segment) throws(ITU.T.T.`81`.Error) -> [Self] {
        var rest = segment.parameters[...]
        var tables: [Self] = []
        repeat {
            guard let head = rest.popFirst(), rest.count >= 16, head >> 4 <= 1, head & 0x0F <= 3 else {
                throw .entropy(offset: segment.offset)
            }
            let counts = rest.prefix(16).map { UInt32($0) }
            let count = Int(counts.reduce(0, &+))
            rest = rest.dropFirst(16)
            guard count <= rest.count else { throw .entropy(offset: segment.offset) }
            let code: Huffman.Code
            do throws(Huffman.Error) {
                code = try Huffman.Code(counts: counts, symbols: rest.prefix(count).map { UInt16($0) })
            } catch {
                throw .entropy(offset: segment.offset)
            }
            tables.append(Self(unchecked: head >> 4 == 0 ? .dc : .ac, destination: head & 0x0F, code: code))
            rest = rest.dropFirst(count)
        } while !rest.isEmpty
        return tables
    }
}
