extension ITU.T.T.`81`.Decoder {
    struct Component {
        let frame: ITU.T.T.`81`.Frame.Component
        let width: Int
        let height: Int
        let stride: Int
        var coefficients: [Int16]
        var steps: [UInt16] = []
        var isScanned = false
    }
}

extension ITU.T.T.`81`.Decoder.Component {
    var columns: Int { (width + 7) / 8 }

    var rows: Int { (height + 7) / 8 }

    var plane: ITU.T.T.`81`.Coefficients.Plane {
        .init(component: frame, width: width, height: height, steps: steps, values: values)
    }

    var values: [Int16] {
        let count = columns * rows * 64
        guard stride != columns else { return count == coefficients.count ? coefficients : [Int16](coefficients[..<count]) }
        var values: [Int16] = []
        values.reserveCapacity(count)
        for row in 0..<rows {
            let start = row * stride * 64
            values += coefficients[start..<(start + columns * 64)]
        }
        return values
    }
}
