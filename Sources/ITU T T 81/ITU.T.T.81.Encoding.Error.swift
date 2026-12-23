extension ITU.T.T.`81`.Encoding {
    public enum Error: Swift.Error, Hashable {
        case frame(ITU.T.T.`81`.Frame.Header.Error)
        case segment(ITU.T.T.`81`.Marker)
        case quantization(UInt8)
        case entropy(ITU.T.T.`81`.Entropy.Kind, UInt8)
        case coefficient(UInt8)
        case script(Int)
        case turn(UInt8)
    }
}
