extension ITU.T.T.`81` {
    struct Sampling {
        let across: UInt8
        let down: UInt8
    }
}

extension ITU.T.T.`81`.Sampling {
    init(_ components: some Swift.Collection<ITU.T.T.`81`.Frame.Component>) {
        self.init(
            across: components.reduce(1) { max($0, $1.horizontal) },
            down: components.reduce(1) { max($0, $1.vertical) }
        )
    }

    static func span(_ place: Int, _ whole: UInt8, by factor: UInt8, limit: UInt16) -> Range<Int> {
        let (scale, whole) = (UInt32(factor), UInt32(whole))
        let start = UInt32(truncatingIfNeeded: place) &* whole
        let end = (start &+ whole &+ scale &- 1) / scale
        return Int(start / scale)..<Int(min(end, UInt32(limit)))
    }
}
