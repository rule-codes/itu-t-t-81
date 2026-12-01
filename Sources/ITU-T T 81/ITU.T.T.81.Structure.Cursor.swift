extension ITU.T.T.`81`.Structure {
    /// Reads bytes one at a time and counts how many it has read.
    struct Cursor<Bytes: Swift.Collection<UInt8>> {
        let bytes: Bytes
        var index: Bytes.Index
        var offset: Int

        init(_ bytes: Bytes) {
            self.bytes = bytes
            self.index = bytes.startIndex
            self.offset = 0
        }
    }
}

extension ITU.T.T.`81`.Structure.Cursor {
    mutating func next() -> UInt8? {
        guard index != bytes.endIndex else { return nil }
        defer {
            index = bytes.index(after: index)
            offset += 1
        }
        return bytes[index]
    }

    mutating func take(_ count: Int) -> [UInt8] {
        let end = bytes.index(index, offsetBy: count, limitedBy: bytes.endIndex) ?? bytes.endIndex
        let taken = Array(bytes[index..<end])
        index = end
        offset += taken.count
        return taken
    }
}
