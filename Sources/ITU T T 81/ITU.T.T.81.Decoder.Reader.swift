import Huffman

extension ITU.T.T.`81`.Decoder {
    struct Reader {
        let bytes: [UInt8]
        var position: Int
        var buffer: UInt64 = 0
        var count = 0

        init(_ bytes: [UInt8], at position: Int) {
            self.bytes = bytes
            self.position = position
        }
    }
}

extension ITU.T.T.`81`.Decoder.Reader {
    mutating func fill() {
        while count <= 56, position < bytes.count {
            let byte = bytes[position]
            if byte == 0xFF {
                guard position + 1 < bytes.count, bytes[position + 1] == 0 else { return }
                position += 1
            }
            position += 1
            buffer |= UInt64(byte) << UInt64(56 - count)
            count += 8
        }
    }

    mutating func drop(_ length: Int) throws(ITU.T.T.`81`.Error) {
        guard length <= count else { throw .truncated(offset: position) }
        buffer <<= UInt64(length)
        count -= length
    }

    mutating func bits(_ length: Int) throws(ITU.T.T.`81`.Error) -> Int32 {
        guard length > 0 else { return 0 }
        if count < length { fill() }
        let value = Int32(truncatingIfNeeded: buffer >> UInt64(64 - length))
        try drop(length)
        return value
    }

    mutating func value(_ length: Int) throws(ITU.T.T.`81`.Error) -> Int32 {
        let magnitude = try bits(length)
        guard length > 0, magnitude < 1 << Int32(length - 1) else { return magnitude }
        return magnitude - (1 << Int32(length)) + 1
    }

    mutating func symbol(_ table: Huffman.Table) throws(ITU.T.T.`81`.Error) -> Int {
        if count < 16 { fill() }
        guard let match = table[UInt32(truncatingIfNeeded: buffer >> 32)] else {
            guard count >= 16 else { throw .truncated(offset: position) }
            throw .code(offset: position)
        }
        try drop(Int(match.length))
        return Int(match.symbol)
    }

    mutating func restart(_ expected: UInt8) throws(ITU.T.T.`81`.Error) {
        guard count < 8 else { throw .restart(expected, offset: position - count / 8) }
        buffer = 0
        count = 0
        while position + 1 < bytes.count, bytes[position] == 0xFF, bytes[position + 1] == 0xFF { position += 1 }
        guard position + 1 < bytes.count else { throw .truncated(offset: position) }
        guard bytes[position] == 0xFF, bytes[position + 1] == 0xD0 + expected else {
            throw .restart(expected, offset: position)
        }
        position += 2
    }

    mutating func end() throws(ITU.T.T.`81`.Error) -> Int {
        guard count < 8 else { throw .expectedMarker(offset: position - count / 8) }
        return position
    }
}
