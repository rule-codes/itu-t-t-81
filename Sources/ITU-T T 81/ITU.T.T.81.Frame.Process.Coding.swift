extension ITU.T.T.`81`.Frame.Process {
    @frozen public enum Coding: Sendable, Hashable, CaseIterable {
        case huffman
        case arithmetic
    }
}
