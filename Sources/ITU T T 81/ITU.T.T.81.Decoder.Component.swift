extension ITU.T.T.`81`.Decoder {
    struct Component {
        let frame: ITU.T.T.`81`.Frame.Component
        let extent: ITU.T.T.`81`.Extent
        let units: UInt16
        var coefficients: [Int16]
        var steps: [UInt16] = []
        var isScanned = false
    }
}

extension ITU.T.T.`81`.Decoder.Component {
    var stride: Int { Int(units) * Int(frame.horizontal) }

    var plane: ITU.T.T.`81`.Coefficients.Plane {
        .init(component: frame, extent: extent, steps: steps, values: values)
    }

    var values: [Int16] {
        let columns = extent.columns
        let rows = extent.rows
        let count = columns * rows * 64
        guard stride != columns else {
            return count == coefficients.count ? coefficients : [Int16](coefficients.prefix(count))
        }
        var values: [Int16] = []
        values.reserveCapacity(count)
        var rest = coefficients[...]
        for _ in 0..<rows {
            values += rest.prefix(columns * 64)
            rest = rest.dropFirst(stride * 64)
        }
        return values
    }
}
