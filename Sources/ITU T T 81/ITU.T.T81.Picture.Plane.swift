extension ITU.T.T81.Picture {
    public struct Plane: Hashable, Sendable {
        public let component: ITU.T.T81.Frame.Component
        public let width: Int
        public let height: Int
        public let samples: [UInt16]
    }
}

extension ITU.T.T81.Picture.Plane {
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
        return Self(component: component, width: width, height: height, samples: stretched)
    }
}
