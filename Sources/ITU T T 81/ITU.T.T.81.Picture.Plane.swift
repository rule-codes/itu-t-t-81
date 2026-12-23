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

    func stretched(width: Int, height: Int) -> Self {
        guard width != self.width || height != self.height else { return self }
        var stretched: [UInt16] = []
        stretched.reserveCapacity(width * height)
        for row in 0..<height {
            let start = row * self.height / height * self.width
            for column in 0..<width {
                stretched.append(samples[start + column * self.width / width])
            }
        }
        return Self(unchecked: component, width: width, height: height, samples: stretched)
    }

    func averaged(as component: ITU.T.T.`81`.Frame.Component, across: Int, down: Int) -> Self {
        let (horizontal, vertical) = (Int(component.horizontal), Int(component.vertical))
        let columns = component.width(of: width, across: across)
        let rows = component.height(of: height, down: down)
        guard columns != width || rows != height else {
            return Self(unchecked: component, width: width, height: height, samples: samples)
        }
        var averaged: [UInt16] = []
        averaged.reserveCapacity(columns * rows)
        for row in 0..<rows {
            let lines = (row * down / vertical)..<min(((row + 1) * down + vertical - 1) / vertical, height)
            for column in 0..<columns {
                let places =
                    (column * across / horizontal)..<min(((column + 1) * across + horizontal - 1) / horizontal, width)
                var sum = 0
                for line in lines {
                    for place in places { sum += Int(samples[line * width + place]) }
                }
                let count = lines.count * places.count
                averaged.append(UInt16((sum + count / 2) / count))
            }
        }
        return Self(unchecked: component, width: columns, height: rows, samples: averaged)
    }
}
