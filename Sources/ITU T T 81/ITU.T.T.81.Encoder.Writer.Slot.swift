extension ITU.T.T.`81`.Encoder.Writer {
    struct Slot: Hashable {
        let kind: ITU.T.T.`81`.Entropy.Kind
        let destination: UInt8
    }
}

extension ITU.T.T.`81`.Encoder.Writer.Slot {
    var start: Int {
        switch kind {
        case .dc: Int(destination) * 256
        case .ac: 1024 + Int(destination) * 256
        }
    }

    func place(of symbol: Int) -> Int { start &+ symbol }
}
