extension ITU.T.T81.Frame.Process {
    @frozen public enum Coding: Hashable, CaseIterable {
        case huffman
        case arithmetic
    }
}
