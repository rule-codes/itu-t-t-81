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
        let sampling = ITU.T.T.`81`.Sampling(planes.lazy.map({ $0.component }))
        for plane in planes {
            let component = plane.component
            guard !isWide || extent.width.isWhole(for: component.horizontal, in: sampling.across),
                !isHigh || extent.height.isWhole(for: component.vertical, in: sampling.down)
            else { throw .turn(component.identifier) }
        }
        return Self(
            precision: precision,
            extent: isUpright ? extent : extent.transposed,
            planes: planes.map { $0.turned(turn) }
        )
    }
}

extension UInt16 {
    func isWhole(for factor: UInt8, in whole: UInt8) -> Bool {
        (Int(self) * Int(factor)).isMultiple(of: 8 * Int(whole))
    }
}

extension ITU.T.T.`81`.Coefficients.Plane {
    func turned(_ turn: ITU.T.T.`81`.Coefficients.Turn) -> Self {
        let isUpright = turn == .half
        var sources = InlineArray<64, UInt8>(repeating: 0)
        var signs = InlineArray<64, Int16>(repeating: 1)
        for index in 0..<64 {
            let place = Int(ITU.T.T.`81`.Zigzag.order[index])
            let source = isUpright ? place : place % 8 * 8 &+ place / 8
            let isEven =
                switch turn {
                case .right: (source / 8).isMultiple(of: 2)
                case .half: (source / 8 &+ source % 8).isMultiple(of: 2)
                case .left: (source % 8).isMultiple(of: 2)
                }
            sources[index] = ITU.T.T.`81`.Zigzag.reverse[source & 63]
            signs[index] = isEven ? 1 : -1
        }
        let (across, down) = isUpright ? (columns, rows) : (rows, columns)
        var turned: [Int16] = []
        turned.reserveCapacity(values.count)
        for row in stride(from: 0, to: down, by: 1) {
            for column in stride(from: 0, to: across, by: 1) {
                let block =
                    switch turn {
                    case .right: (rows &- 1 &- column) &* columns &+ row
                    case .half: (rows &- 1 &- row) &* columns &+ columns &- 1 &- column
                    case .left: column &* columns &+ columns &- 1 &- row
                    }
                for index in 0..<64 {
                    turned.append(level(Int(sources[index]), of: block) &* signs[index])
                }
            }
        }
        return Self(
            component: isUpright ? component : component.transposed,
            extent: isUpright ? extent : extent.transposed,
            steps: isUpright ? steps : (0..<64).map { Self.step(Int(sources[$0]), of: steps) },
            values: turned
        )
    }
}
