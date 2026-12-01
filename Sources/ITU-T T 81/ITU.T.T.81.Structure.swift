extension ITU.T.T.`81` {
    /// The structure of a JPEG file up to its entropy-coded data, T.81 annex B.
    ///
    /// `segments` runs from SOI up to and including the first SOS, or up to and including EOI in a
    /// file that has no scan, such as the abbreviated format for table-specification data of B.5.
    public struct Structure: Sendable, Hashable {
        public let segments: [Segment]
        /// The frame header of the start-of-frame segment among `segments`, if there is one.
        public let frame: Frame.Header?
    }
}

extension ITU.T.T.`81`.Structure {
    /// The offset of the first byte of entropy-coded data, after the SOS segment; nil without a scan.
    public var scan: Int? {
        guard let last = segments.last, last.marker == .startOfScan else { return nil }
        return last.end
    }

    /// Walks the marker segments of `bytes` from SOI up to the first SOS or EOI, T.81 B.1.1.
    ///
    /// Fill bytes, X'FF', before a marker are skipped.
    public init(parsing bytes: some Swift.Collection<UInt8>) throws(ITU.T.T.`81`.Error) {
        var cursor = Cursor(bytes)
        guard cursor.next() == 0xFF, cursor.next() == 0xD8 else { throw .missingStartOfImage }
        var segments = [ITU.T.T.`81`.Segment(marker: .startOfImage, offset: 1, parameters: [])]
        var frame: ITU.T.T.`81`.Frame.Header?
        while true {
            let start = cursor.offset
            guard let first = cursor.next() else { throw .truncated(offset: start) }
            guard first == 0xFF else { throw .expectedMarker(offset: start) }
            var code: UInt8 = 0xFF
            while code == 0xFF {
                guard let byte = cursor.next() else { throw .truncated(offset: cursor.offset) }
                code = byte
            }
            let offset = cursor.offset - 1
            guard let marker = ITU.T.T.`81`.Marker(rawValue: code) else {
                throw .expectedMarker(offset: start)
            }
            if marker == .startOfImage || marker.restart != nil {
                throw .unexpectedMarker(marker, offset: offset)
            }
            var parameters: [UInt8] = []
            if !marker.isStandalone {
                guard let high = cursor.next(), let low = cursor.next() else {
                    throw .truncated(offset: cursor.offset)
                }
                let length = Int(high) << 8 | Int(low)
                guard length >= 2 else { throw .length(offset: offset) }
                parameters = cursor.take(length - 2)
                guard parameters.count == length - 2 else { throw .truncated(offset: cursor.offset) }
            }
            if marker.startOfFrame != nil {
                guard frame == nil else { throw .unexpectedMarker(marker, offset: offset) }
                do throws(ITU.T.T.`81`.Frame.Header.Error) {
                    frame = try ITU.T.T.`81`.Frame.Header(marker: marker, parameters: parameters)
                } catch {
                    throw .frame(error, offset: offset)
                }
            }
            segments.append(.init(marker: marker, offset: offset, parameters: parameters))
            if marker == .startOfScan || marker == .endOfImage { break }
        }
        self.segments = segments
        self.frame = frame
    }
}
