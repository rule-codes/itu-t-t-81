extension ITU.T.T.`81`.Coefficients {
    public enum Turn: Hashable, Sendable, CaseIterable {
        case right
        case half
        case left
    }
}

extension ITU.T.T.`81`.Coefficients {
    public func turned(_ turn: Turn) throws(ITU.T.T.`81`.Encoding.Error) -> Self {
        let isUpright = turn == .half
        let isWide = turn != .right
        let isHigh = turn != .left
        for plane in planes {
            guard !isWide || plane.isWhole(width, by: \.horizontal, among: planes),
                !isHigh || plane.isWhole(height, by: \.vertical, among: planes)
            else { throw .turn(plane.component.identifier) }
        }
        return Self(
            precision: precision,
            width: isUpright ? width : height,
            height: isUpright ? height : width,
            planes: planes.map { $0.turned(turn) }
        )
    }
}

extension ITU.T.T.`81`.Coefficients.Plane {
    func isWhole(_ size: Int, by factor: KeyPath<ITU.T.T.`81`.Frame.Component, UInt8>, among planes: [Self]) -> Bool {
        let largest = planes.reduce(1) { max($0, Int($1.component[keyPath: factor])) }
        return (size * Int(component[keyPath: factor])).isMultiple(of: 8 * largest)
    }

    func turned(_ turn: ITU.T.T.`81`.Coefficients.Turn) -> Self {
        let isUpright = turn == .half
        let sources = (0..<64).map { index in
            let place = ITU.T.T.`81`.Zigzag.places[index]
            let source = isUpright ? place : place % 8 * 8 + place / 8
            let isNegated =
                switch turn {
                case .right: !(source / 8).isMultiple(of: 2)
                case .half: !(source / 8 + source % 8).isMultiple(of: 2)
                case .left: !(source % 8).isMultiple(of: 2)
                }
            return (index: ITU.T.T.`81`.Zigzag.indices[source], isNegated: isNegated)
        }
        let (across, down) = isUpright ? (columns, rows) : (rows, columns)
        var turned: [Int16] = []
        turned.reserveCapacity(values.count)
        for row in 0..<down {
            for column in 0..<across {
                let block =
                    switch turn {
                    case .right: (rows - 1 - column) * columns + row
                    case .half: (rows - 1 - row) * columns + columns - 1 - column
                    case .left: column * columns + columns - 1 - row
                    }
                for source in sources {
                    let value = values[block * 64 + source.index]
                    turned.append(source.isNegated ? 0 &- value : value)
                }
            }
        }
        return Self(
            component: isUpright ? component : component.transposed,
            width: isUpright ? width : height,
            height: isUpright ? height : width,
            steps: isUpright ? steps : sources.map { steps[$0.index] },
            values: turned
        )
    }
}
