extension ITU.T.T.`81`.Picture {
    public enum Error: Swift.Error, Hashable {
        case precision(UInt8)
        case size
        case components
        case plane(UInt8)
    }
}
