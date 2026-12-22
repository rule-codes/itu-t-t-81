extension ITU.T.T81.Frame.Process {
    @frozen public enum Mode: Hashable, CaseIterable {
        case baseline
        case sequential
        case progressive
        case lossless
    }
}
