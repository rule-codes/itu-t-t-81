import Fourier

extension ITU.T.T.`81`.Coefficients {
    public struct Plane: Hashable, Sendable {
        public let component: ITU.T.T.`81`.Frame.Component
        let extent: ITU.T.T.`81`.Extent
        public let steps: [UInt16]
        public let values: [Int16]
    }
}

extension ITU.T.T.`81`.Coefficients.Plane {
    public var width: Int { Int(extent.width) }

    public var height: Int { Int(extent.height) }

    public var columns: Int { extent.columns }

    public var rows: Int { extent.rows }
}

extension ITU.T.T.`81`.Coefficients.Plane {
    init(
        _ plane: ITU.T.T.`81`.Picture.Plane,
        extent: ITU.T.T.`81`.Extent,
        precision: UInt8,
        steps: [UInt16]
    ) {
        let columns = extent.columns
        let rows = extent.rows
        let middle = Float(1 << (Int(precision) - 1))
        let order = ITU.T.T.`81`.Zigzag.order
        let right = Int(extent.width) - 1
        let bottom = Int(extent.height) - 1
        var values = [Int16](repeating: 0, count: columns * rows * 64)
        for row in 0..<rows {
            for column in 0..<columns {
                var block = InlineArray<64, Float>(repeating: 0)
                for line in 0..<8 {
                    let held = min(8 * row &+ line, bottom) &* plane.width
                    for place in 0..<8 {
                        block[8 * line + place] = Float(plane.sample(held &+ min(8 * column &+ place, right))) - middle
                    }
                }
                let spectrum = Fourier.Cosine<Float>.forward(square: block)
                let start = (row * columns + column) * 64
                for index in 0..<64 {
                    let level = spectrum[Int(order[index]) & 63] / Float(Self.step(index, of: steps))
                    values[start &+ index] = Int16(min(max(-32_768, level.rounded()), 32_767))
                }
            }
        }
        self.init(component: plane.component, extent: extent, steps: steps, values: values)
    }

    func samples(precision: UInt8) -> ITU.T.T.`81`.Picture.Plane {
        var samples = [UInt16](repeating: 0, count: width * height)
        let middle = Float(1 << (Int(precision) - 1))
        let largest = Float((1 << Int(precision)) &- 1)
        for row in 0..<rows {
            for column in 0..<columns {
                let block = block(row * columns + column)
                for line in stride(from: 0, to: min(8, height - 8 * row), by: 1) {
                    let start = (8 * row &+ line) &* width &+ 8 * column
                    for place in stride(from: 0, to: min(8, width - 8 * column), by: 1) {
                        let sample = (block[(8 &* line &+ place) & 63] + middle).rounded()
                        samples[start &+ place] = UInt16(min(max(0, sample), largest))
                    }
                }
            }
        }
        return .init(unchecked: component, width: width, height: height, samples: samples)
    }

    func block(_ block: Int) -> InlineArray<64, Float> {
        var spectrum = InlineArray<64, Float>(repeating: 0)
        for index in 0..<64 {
            let coefficient = Float(level(index, of: block)) * Float(Self.step(index, of: steps))
            spectrum[Int(ITU.T.T.`81`.Zigzag.order[index]) & 63] = coefficient
        }
        return Fourier.Cosine<Float>.inverse(square: spectrum)
    }

    func level(_ index: Int, of block: Int) -> Int16 {
        values[block &* 64 &+ index]
    }

    static func step(_ index: Int, of steps: [UInt16]) -> UInt16 {
        steps[index]
    }
}
