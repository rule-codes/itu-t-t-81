public import Cardinal

extension ITU.T.T.`81`.Picture {
    public struct Plane: Hashable, Sendable {
        public let component: ITU.T.T.`81`.Frame.Component
        public let width: Int
        public let height: Int
        public let samples: [UInt16]

        init(unchecked component: ITU.T.T.`81`.Frame.Component, width: Int, height: Int, samples: [UInt16]) {
            self.component = component
            self.width = width
            self.height = height
            self.samples = samples
        }
    }
}

extension ITU.T.T.`81`.Picture.Plane {
    public init(component: ITU.T.T.`81`.Frame.Component, width: Cardinal, height: Cardinal, samples: [UInt16]) {
        self.init(
            unchecked: component,
            width: Int(clamping: width),
            height: Int(clamping: height),
            samples: samples
        )
    }

    func sample(_ place: Int) -> UInt16 {
        samples[place]
    }

    func stretched(to extent: ITU.T.T.`81`.Extent) -> Self {
        let across = Int(extent.width)
        let down = Int(extent.height)
        guard width != across || height != down else { return self }
        var stretched: [UInt16] = []
        stretched.reserveCapacity(across * down)
        var (line, lines) = (0, 0)
        for _ in 0..<down {
            var (place, places) = (0, 0)
            for _ in 0..<across {
                stretched.append(sample(line &* width &+ place))
                places &+= width
                if places >= across {
                    places &-= across
                    place &+= 1
                }
            }
            lines &+= height
            if lines >= down {
                lines &-= down
                line &+= 1
            }
        }
        return Self(unchecked: component, width: across, height: down, samples: stretched)
    }

    func averaged(
        as component: ITU.T.T.`81`.Frame.Component,
        from extent: ITU.T.T.`81`.Extent,
        in sampling: ITU.T.T.`81`.Sampling
    ) -> Self {
        let part = extent.part(of: component, in: sampling)
        let columns = Int(part.width)
        let rows = Int(part.height)
        guard part != extent else {
            return Self(unchecked: component, width: columns, height: rows, samples: samples)
        }
        var averaged: [UInt16] = []
        averaged.reserveCapacity(columns * rows)
        for row in 0..<rows {
            let lines = ITU.T.T.`81`.Sampling.span(row, sampling.down, by: component.vertical, limit: extent.height)
            for column in 0..<columns {
                let places = ITU.T.T.`81`.Sampling.span(
                    column,
                    sampling.across,
                    by: component.horizontal,
                    limit: extent.width
                )
                var sum = 0
                for line in lines {
                    let start = line &* self.width
                    for place in places { sum &+= Int(sample(start &+ place)) }
                }
                let count = UInt32(truncatingIfNeeded: lines.count &* places.count)
                averaged.append(UInt16(truncatingIfNeeded: (UInt32(truncatingIfNeeded: sum) &+ count / 2) / count))
            }
        }
        return Self(unchecked: component, width: columns, height: rows, samples: averaged)
    }
}
