extension ITU.T.T.`81`.Quantization {
    public struct Quality: RawRepresentable, Hashable, Sendable {
        public let rawValue: UInt8

        public init?(rawValue: UInt8) {
            guard (1...100).contains(rawValue) else { return nil }
            self.rawValue = rawValue
        }
    }
}

extension ITU.T.T.`81`.Quantization.Quality {
    var percent: Int {
        let value = Int(rawValue)
        return value < 50 ? 5000 / value : 200 - 2 * value
    }
}

extension ITU.T.T.`81`.Quantization {
    public func scaled(to quality: Quality) -> Self {
        let percent = quality.percent
        return Self(
            destination: destination,
            precision: 8,
            steps: steps.map { UInt16(min(max((Int($0) &* percent &+ 50) / 100, 1), 255)) }
        )
    }
}
