import Huffman

extension ITU.T.T.`81`.Encoder {
    struct Writer {
        var bytes: [UInt8] = []
        var buffer: UInt64 = 0
        var count = 0
        var words = [Huffman.Word?](repeating: nil, count: 2048)
        var frequencies: [UInt64] = []
        var run = 0
        var corrections: [UInt8] = []
    }
}

extension ITU.T.T.`81`.Encoder.Writer {
    init(counting: Bool) {
        self.init(frequencies: [UInt64](repeating: 0, count: counting ? 2048 : 0))
    }

    var isCounting: Bool { !frequencies.isEmpty }

    mutating func append(_ segments: [ITU.T.T.`81`.Segment]) {
        for segment in segments { segment.serialize(into: &bytes) }
    }

    mutating func use(_ tables: [ITU.T.T.`81`.Entropy]) {
        for table in tables {
            let start = Slot(kind: table.kind, destination: table.destination).start
            for symbol in 0..<256 { words[start + symbol] = table.code[UInt16(symbol)] }
        }
    }

    func tables() throws(ITU.T.T.`81`.Encoding.Error) -> [ITU.T.T.`81`.Entropy] {
        var tables: [ITU.T.T.`81`.Entropy] = []
        tables.reserveCapacity(8)
        for kind in ITU.T.T.`81`.Entropy.Kind.allCases {
            for destination in 0..<UInt8(4) {
                let start = Slot(kind: kind, destination: destination).start
                let counted = frequencies[start..<(start + 256)]
                guard counted.contains(where: { $0 > 0 }) else { continue }
                do throws(Huffman.Error) {
                    let lengths = try Huffman.Lengths(frequencies: counted, limit: 16, ones: .reserved)
                    tables.append(.init(unchecked: kind, destination: destination, code: try Huffman.Code(lengths)))
                } catch {
                    throw .entropy(kind, destination)
                }
            }
        }
        return tables
    }
}

extension ITU.T.T.`81`.Encoder.Writer {
    mutating func put(_ bits: UInt32, _ length: Int) {
        guard !isCounting else { return }
        buffer = buffer << UInt64(length) | UInt64(bits)
        count += length
        while count >= 8 {
            count -= 8
            let byte = UInt8(truncatingIfNeeded: buffer >> UInt64(count))
            bytes.append(byte)
            if byte == 0xFF { bytes.append(0) }
        }
    }

    mutating func put(_ symbol: Int, from slot: Slot) throws(ITU.T.T.`81`.Encoding.Error) {
        guard !isCounting else {
            frequencies[slot.start + symbol] += 1
            return
        }
        guard let word = words[slot.start + symbol] else { throw .entropy(slot.kind, slot.destination) }
        put(word.bits, Int(word.length))
    }

    mutating func put(value: Int32, _ length: Int) {
        put(UInt32(value < 0 ? value + (1 << Int32(length)) - 1 : value), length)
    }

    mutating func correct(_ bits: [UInt8]) {
        for bit in bits { put(UInt32(bit), 1) }
    }

    mutating func end(from slot: Slot) throws(ITU.T.T.`81`.Encoding.Error) {
        guard run > 0 else { return }
        let length = Int.bitWidth - 1 - run.leadingZeroBitCount
        try put(length << 4, from: slot)
        put(UInt32(run - 1 << length), length)
        correct(corrections)
        run = 0
        corrections.removeAll(keepingCapacity: true)
    }

    mutating func align() {
        guard count > 0 else { return }
        put(0xFF >> UInt32(count), 8 - count)
    }

    mutating func restart(_ number: UInt8) {
        align()
        guard !isCounting else { return }
        bytes.append(0xFF)
        bytes.append(0xD0 + number)
    }
}
