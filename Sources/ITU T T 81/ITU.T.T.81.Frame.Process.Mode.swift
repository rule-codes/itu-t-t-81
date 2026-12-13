extension ITU.T.T.`81`.Frame.Process {
    @frozen public enum Mode: Sendable, Hashable, CaseIterable {
        case baseline
        case sequential
        case progressive
        case lossless
    }
}
