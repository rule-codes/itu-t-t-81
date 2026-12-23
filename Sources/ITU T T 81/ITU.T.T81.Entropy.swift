public import Huffman

extension ITU.T.T81 {
    public struct Entropy: Hashable, Sendable {
        public let kind: Kind
        public let destination: UInt8
        public let code: Huffman.Code
    }
}

extension ITU.T.T81.Entropy {
    public static func tables(_ segment: ITU.T.T81.Segment) throws(ITU.T.T81.Error) -> [Self] {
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
            tables.append(Self(kind: bytes[start] >> 4 == 0 ? .dc : .ac, destination: bytes[start] & 0x0F, code: code))
            start = end
        } while start < bytes.count
        return tables
    }
}
