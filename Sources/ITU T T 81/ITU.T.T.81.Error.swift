extension ITU.T.T.`81` {
    @frozen public enum Error: Swift.Error, Hashable {
        case missingStartOfImage
        case truncated(offset: Int)
        case expectedMarker(offset: Int)
        case length(offset: Int)
        case unexpectedMarker(Marker, offset: Int)
        case frame(Frame.Header.Error, offset: Int)
        case missingFrameHeader
        case unsupported(Marker, offset: Int)
        case quantization(offset: Int)
        case entropy(offset: Int)
        case scan(offset: Int)
        case lines(offset: Int)
        case missingTable(UInt8, offset: Int)
        case code(offset: Int)
        case restart(UInt8, offset: Int)
        case missingScan(UInt8)
        case size(Int)
    }
}
