extension ITU.T.T.`81`.Encoder {
    struct Place: Hashable {
        let component: UInt8
        let coefficient: UInt8
    }
}

extension ITU.T.T.`81`.Encoder.Place {
    init(_ component: UInt8, _ coefficient: UInt8) {
        self.init(component: component, coefficient: coefficient)
    }
}
