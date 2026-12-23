import Fourier

extension ITU.T.T.`81`.Coefficients {
    public struct Plane: Hashable, Sendable {
        public let component: ITU.T.T.`81`.Frame.Component
        public let width: Int
        public let height: Int
        public let steps: [UInt16]
        public let values: [Int16]
    }
}

extension ITU.T.T.`81`.Coefficients.Plane {
    public var columns: Int { (width + 7) / 8 }

    public var rows: Int { (height + 7) / 8 }
}

extension ITU.T.T.`81`.Coefficients.Plane {
    init(_ plane: ITU.T.T.`81`.Picture.Plane, precision: UInt8, steps: [UInt16]) {
        let (columns, rows) = ((plane.width + 7) / 8, (plane.height + 7) / 8)
        let middle = Float(1 << (Int(precision) - 1))
        var values = [Int16](repeating: 0, count: columns * rows * 64)
        for row in 0..<rows {
            for column in 0..<columns {
                let block = InlineArray<64, Float> { place in
                    let line = min(8 * row + place / 8, plane.height - 1)
                    let sample = min(8 * column + place % 8, plane.width - 1)
                    return Float(plane.samples[line * plane.width + sample]) - middle
                }
                let spectrum = Fourier.Cosine<Float>.forward(square: block)
                let start = (row * columns + column) * 64
                for index in 0..<64 {
                    let level = spectrum[ITU.T.T.`81`.Zigzag.places[index]] / Float(steps[index])
                    values[start + index] = Int16(level.rounded())
                }
            }
        }
        self.init(component: plane.component, width: plane.width, height: plane.height, steps: steps, values: values)
    }

    func samples(precision: UInt8) -> ITU.T.T.`81`.Picture.Plane {
        var samples = [UInt16](repeating: 0, count: width * height)
        let middle = Float(1 << (Int(precision) - 1))
        let largest = Float((1 << Int(precision)) - 1)
        for row in 0..<rows {
            for column in 0..<columns {
                let block = block(at: (row * columns + column) * 64)
                for line in 0..<min(8, height - 8 * row) {
                    let start = (8 * row + line) * width + 8 * column
                    for place in 0..<min(8, width - 8 * column) {
                        let sample = (block[8 * line + place] + middle).rounded()
                        samples[start + place] = UInt16(min(max(sample, 0), largest))
                    }
                }
            }
        }
        return .init(unchecked: component, width: width, height: height, samples: samples)
    }

    func block(at start: Int) -> InlineArray<64, Float> {
        var spectrum = InlineArray<64, Float>(repeating: 0)
        for index in 0..<64 {
            let coefficient = Float(values[start + index]) * Float(steps[index])
            spectrum[ITU.T.T.`81`.Zigzag.places[index]] = coefficient
        }
        return Fourier.Cosine<Float>.inverse(square: spectrum)
    }
}
