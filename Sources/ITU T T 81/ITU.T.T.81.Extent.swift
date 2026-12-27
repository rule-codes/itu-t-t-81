extension ITU.T.T.`81` {
    struct Extent: Hashable, Sendable {
        let width: UInt16
        let height: UInt16
    }
}

extension ITU.T.T.`81`.Extent {
    var columns: Int { (Int(width) + 7) / 8 }

    var rows: Int { (Int(height) + 7) / 8 }

    var transposed: Self { Self(width: height, height: width) }

    func part(of component: ITU.T.T.`81`.Frame.Component, in sampling: ITU.T.T.`81`.Sampling) -> Self {
        Self(
            width: Self.share(of: width, component.horizontal, in: sampling.across),
            height: Self.share(of: height, component.vertical, in: sampling.down)
        )
    }

    func units(in sampling: ITU.T.T.`81`.Sampling) -> Self {
        Self(
            width: Self.share(of: UInt16(columns), 1, in: sampling.across),
            height: Self.share(of: UInt16(rows), 1, in: sampling.down)
        )
    }

    static func share(of size: UInt16, _ factor: UInt8, in whole: UInt8) -> UInt16 {
        UInt16(truncatingIfNeeded: (Int(size) * Int(factor) + Int(whole) - 1) / Int(whole))
    }
}
