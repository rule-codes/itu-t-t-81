extension ITU.T.T.`81` {
    @frozen public enum Error: Swift.Error, Sendable, Hashable {
        case missingStartOfImage
        case truncated(offset: Int)
        case expectedMarker(offset: Int)
        case length(offset: Int)
        case unexpectedMarker(Marker, offset: Int)
        case frame(Frame.Header.Error, offset: Int)
        case missingFrameHeader
    }
}
