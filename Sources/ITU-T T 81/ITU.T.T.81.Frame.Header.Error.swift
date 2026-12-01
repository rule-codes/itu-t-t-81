extension ITU.T.T.`81`.Frame.Header {
    /// Why parameters are no frame header, T.81 B.2.2 and table B.2.
    public enum Error: Swift.Error, Sendable, Hashable {
        /// The marker is no SOFn.
        case marker(ITU.T.T.`81`.Marker)
        /// The parameters are not 6 + 3 × Nf bytes long; the value is their count.
        case length(Int)
        /// P is not allowed for the process.
        case precision(UInt8)
        /// X is 0.
        case width
        /// Nf is 0, or more than 4 in a progressive frame.
        case components(Int)
        /// Two components share the identifier.
        case duplicate(UInt8)
        /// A sampling factor of the component is outside 1 to 4.
        case sampling(UInt8)
        /// The quantization table destination of the component is outside 0 to 3, or not 0 in a lossless frame.
        case quantizationTable(UInt8)
    }
}
