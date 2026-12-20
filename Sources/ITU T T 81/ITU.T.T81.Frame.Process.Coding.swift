extension ITU.T.T81.Frame.Process {
    @frozen public enum Coding: Sendable, Hashable, CaseIterable {
        case huffman
        case arithmetic
    }
}
