extension ITU.T.T.`81` {
    /// Why bytes are no JPEG file up to its first scan, T.81 annex B. Offsets count from the start of the bytes.
    public enum Error: Swift.Error, Sendable, Hashable {
        /// The bytes do not start with X'FFD8', SOI.
        case missingStartOfImage
        /// The bytes end at the offset before a start of scan or end of image, or inside a segment.
        case truncated(offset: Int)
        /// A byte other than X'FF' is at the offset where a marker should start, or X'FF' is followed by X'00'.
        case expectedMarker(offset: Int)
        /// The length field of the segment whose marker byte is at the offset is less than 2.
        case length(offset: Int)
        /// The marker cannot come at the offset: a second SOI, a restart outside entropy-coded data, or
        /// a second start of frame before the first scan.
        case unexpectedMarker(Marker, offset: Int)
        /// The start-of-frame segment whose marker byte is at the offset is no frame header.
        case frame(Frame.Header.Error, offset: Int)
        /// The file reaches its first scan, or its end of image, without a start-of-frame segment.
        case missingFrameHeader
    }
}
