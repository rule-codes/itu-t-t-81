extension ITU.T.T.`81`.Encoder.Writer {
    struct Slot: Hashable {
        let kind: ITU.T.T.`81`.Entropy.Kind
        let destination: UInt8
    }
}

extension ITU.T.T.`81`.Encoder.Writer.Slot {
    var start: Int { (kind == .dc ? 0 : 1024) + Int(destination) * 256 }
}
