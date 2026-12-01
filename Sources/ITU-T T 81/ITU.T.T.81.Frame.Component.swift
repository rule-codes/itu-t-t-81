extension ITU.T.T.`81`.Frame {
    /// A component specification of a frame header, T.81 B.2.2.
    public struct Component: Sendable, Hashable {
        /// Ci, the label scans use to name the component. It is unique within the frame.
        public let identifier: UInt8
        /// Hi, the horizontal sampling factor, from 1 to 4.
        public let horizontal: UInt8
        /// Vi, the vertical sampling factor, from 1 to 4.
        public let vertical: UInt8
        /// Tqi, the quantization table destination, from 0 to 3; always 0 in a lossless frame.
        public let quantizationTable: UInt8
    }
}
