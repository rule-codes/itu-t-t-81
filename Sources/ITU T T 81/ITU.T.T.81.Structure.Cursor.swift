extension ITU.T.T.`81`.Structure {
    struct Cursor {
        let bytes: [UInt8]
        var offset = 0

        init(_ bytes: [UInt8]) {
            self.bytes = bytes
        }
    }
}

extension ITU.T.T.`81`.Structure.Cursor {
    mutating func next() -> UInt8? {
        guard let byte = bytes.byte(at: offset) else { return nil }
        offset &+= 1
        return byte
    }

    mutating func take(_ count: Int) -> [UInt8] {
        let taken = Array(bytes.dropFirst(offset).prefix(count))
        offset &+= taken.count
        return taken
    }

    mutating func seek(to place: Int) {
        offset = place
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
        let place = offset &- 1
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

extension [UInt8] {
    func byte(at place: Int) -> UInt8? {
        place < count ? self[place] : nil
    }
}
