import Huffman

extension ITU.T.T.`81`.Entropy {
    public static let examples: [Self] = [
        Self(.dc, destination: 0, counts: [0, 1, 5, 1, 1, 1, 1, 1, 1], symbols: [UInt16](0...11)),
        Self(.dc, destination: 1, counts: [0, 3, 1, 1, 1, 1, 1, 1, 1, 1, 1], symbols: [UInt16](0...11)),
        Self(
            .ac,
            destination: 0,
            counts: [0, 2, 1, 3, 3, 2, 4, 3, 5, 5, 4, 4, 0, 0, 1, 125],
            first: [
                0x01, 0x02, 0x03, 0x00, 0x04, 0x11, 0x05, 0x12, 0x21, 0x31, 0x41, 0x06, 0x13, 0x51, 0x61, 0x07, 0x22,
                0x71, 0x14, 0x32, 0x81, 0x91, 0xA1, 0x08, 0x23, 0x42, 0xB1, 0xC1, 0x15, 0x52, 0xD1, 0xF0, 0x24, 0x33,
                0x62, 0x72, 0x82,
            ]
        ),
        Self(
            .ac,
            destination: 1,
            counts: [0, 2, 1, 2, 4, 4, 3, 4, 7, 5, 4, 4, 0, 1, 2, 119],
            first: [
                0x00, 0x01, 0x02, 0x03, 0x11, 0x04, 0x05, 0x21, 0x31, 0x06, 0x12, 0x41, 0x51, 0x07, 0x61, 0x71, 0x13,
                0x22, 0x32, 0x81, 0x08, 0x14, 0x42, 0x91, 0xA1, 0xB1, 0xC1, 0x09, 0x23, 0x33, 0x52, 0xF0, 0x15, 0x62,
                0x72, 0xD1, 0x0A, 0x16, 0x24, 0x34, 0xE1, 0x25, 0xF1,
            ]
        ),
    ]

    init(_ kind: Kind, destination: UInt8, counts: [UInt32], first: [UInt16]) {
        let rest = (0x00...0xFA).filter { (1...10).contains($0 & 0x0F) && !first.contains($0) }
        self.init(kind, destination: destination, counts: counts, symbols: first + rest)
    }

    init(_ kind: Kind, destination: UInt8, counts: [UInt32], symbols: [UInt16]) {
        do throws(Huffman.Error) {
            self.init(unchecked: kind, destination: destination, code: try Huffman.Code(counts: counts, symbols: symbols))
        } catch {
            preconditionFailure("the tables of annex K are codes, which the tests check")
        }
    }
}
