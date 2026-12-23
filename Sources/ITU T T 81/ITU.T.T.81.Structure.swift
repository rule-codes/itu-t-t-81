extension ITU.T.T.`81` {
    @frozen public struct Structure: Hashable {
        public let segments: [Segment]
        public let frame: Frame.Header?
    }
}

extension ITU.T.T.`81`.Structure {
    public var scan: Int? {
        guard let last = segments.last, last.marker == .startOfScan else { return nil }
        return last.end
    }

    public init(parsing bytes: some Swift.Collection<UInt8>) throws(ITU.T.T.`81`.Error) {
        var cursor = Cursor(Array(bytes))
        guard cursor.next() == 0xFF, cursor.next() == 0xD8 else { throw .missingStartOfImage }
        var segments: [ITU.T.T.`81`.Segment] = []
        segments.reserveCapacity(8)
        segments.append(.init(marker: .startOfImage, offset: 1, parameters: []))
        var frame: ITU.T.T.`81`.Frame.Header?
        while true {
            let segment = try cursor.segment()
            let marker = segment.marker
            if marker.startOfFrame != nil {
                guard frame == nil else { throw .unexpectedMarker(marker, offset: segment.offset) }
                do throws(ITU.T.T.`81`.Frame.Header.Error) {
                    frame = try ITU.T.T.`81`.Frame.Header(marker: marker, parameters: segment.parameters)
                } catch {
                    throw .frame(error, offset: segment.offset)
                }
            }
            segments.append(segment)
            if marker == .startOfScan || marker == .endOfImage { break }
        }
        self.segments = segments
        self.frame = frame
    }
}
