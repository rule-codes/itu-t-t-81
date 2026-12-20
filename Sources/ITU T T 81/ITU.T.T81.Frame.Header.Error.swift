extension ITU.T.T81.Frame.Header {
    @frozen public enum Error: Swift.Error, Sendable, Hashable {
        case marker(ITU.T.T81.Marker)
        case length(Int)
        case precision(UInt8)
        case width
        case components(Int)
        case duplicate(UInt8)
        case sampling(UInt8)
        case quantizationTable(UInt8)
    }
}
