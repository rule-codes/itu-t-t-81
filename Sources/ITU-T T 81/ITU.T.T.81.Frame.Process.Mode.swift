extension ITU.T.T.`81`.Frame.Process {
    public enum Mode: Sendable, Hashable, CaseIterable {
        /// Baseline DCT, SOF0: 8-bit samples, Huffman coding, at most two tables of each kind.
        case baseline
        /// Extended sequential DCT.
        case sequential
        /// Progressive DCT.
        case progressive
        /// Lossless, by prediction.
        case lossless
    }

}
