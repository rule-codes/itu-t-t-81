internal import Fourier

extension ITU.T.T81.Decoder {
    struct Component {
        let frame: ITU.T.T81.Frame.Component
        let width: Int
        let height: Int
        let stride: Int
        var coefficients: [Int16]
        var steps: [UInt16] = []
        var isScanned = false
    }
}

extension ITU.T.T81.Decoder.Component {
    var columns: Int { (width + 7) / 8 }

    var rows: Int { (height + 7) / 8 }

    func plane(precision: UInt8) -> ITU.T.T81.Picture.Plane {
        var samples = [UInt16](repeating: 0, count: width * height)
        let middle = Float(1 << (Int(precision) - 1))
        let largest = Float((1 << Int(precision)) - 1)
        for row in 0..<rows {
            for column in 0..<columns {
                let block = block(at: (row * stride + column) * 64)
                for line in 0..<min(8, height - 8 * row) {
                    let start = (8 * row + line) * width + 8 * column
                    for place in 0..<min(8, width - 8 * column) {
                        let sample = (block[8 * line + place] + middle).rounded()
                        samples[start + place] = UInt16(min(max(sample, 0), largest))
                    }
                }
            }
        }
        return .init(component: frame, width: width, height: height, samples: samples)
    }

    func block(at start: Int) -> InlineArray<64, Float> {
        var spectrum = InlineArray<64, Float>(repeating: 0)
        for index in 0..<64 {
            let coefficient = Float(coefficients[start + index]) * Float(steps[index])
            spectrum[ITU.T.T81.Zigzag.places[index]] = coefficient
        }
        return Fourier.Cosine<Float>.inverse(square: spectrum)
    }
}
