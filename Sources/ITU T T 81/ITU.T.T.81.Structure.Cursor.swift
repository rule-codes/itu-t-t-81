extension ITU.T.T.`81`.Structure {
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

extension ITU.T.T.`81`.Structure.Cursor {
    mutating func segment() throws(ITU.T.T.`81`.Error) -> ITU.T.T.`81`.Segment {
        let start = offset
        guard let first = next() else { throw .truncated(offset: start) }
        guard first == 0xFF else { throw .expectedMarker(offset: start) }
        var code: UInt8 = 0xFF
        while code == 0xFF {
            guard let byte = next() else { throw .truncated(offset: offset) }
            code = byte
        }
        let place = offset - 1
        guard let marker = ITU.T.T.`81`.Marker(rawValue: code) else {
            throw .expectedMarker(offset: start)
        }
        if marker == .startOfImage || marker.restart != nil {
            throw .unexpectedMarker(marker, offset: place)
        }
        guard !marker.isStandalone else { return .init(marker: marker, offset: place, parameters: []) }
        guard let high = next(), let low = next() else { throw .truncated(offset: offset) }
        let length = Int(high) << 8 | Int(low)
        guard length >= 2 else { throw .length(offset: place) }
        let parameters = take(length - 2)
        guard parameters.count == length - 2 else { throw .truncated(offset: offset) }
        return .init(marker: marker, offset: place, parameters: parameters)
    }
}

extension ITU.T.T.`81`.Structure.Cursor where Bytes == [UInt8] {
    mutating func seek(to place: Int) {
        index = place
        offset = place
    }
}
