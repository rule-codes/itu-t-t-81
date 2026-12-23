public import Cardinal

extension ITU.T.T.`81` {
    public struct Picture: Hashable, Sendable {
        public let precision: UInt8
        public let width: Int
        public let height: Int
        public let planes: [Plane]

        init(unchecked precision: UInt8, width: Int, height: Int, planes: [Plane]) {
            self.precision = precision
            self.width = width
            self.height = height
            self.planes = planes
        }
    }
}

extension ITU.T.T.`81`.Picture {
    public init(
        decoding bytes: some Swift.Collection<UInt8>,
        limit: Cardinal = Cardinal(UInt(1) << 28)
    ) throws(ITU.T.T.`81`.Error) {
        self = try ITU.T.T.`81`.Coefficients(decoding: bytes, limit: limit).picture
    }

    public init(precision: UInt8, width: Cardinal, height: Cardinal, planes: [Plane]) throws(Error) {
        let (width, height) = (Int(clamping: width), Int(clamping: height))
        guard precision == 8 || precision == 12 else { throw .precision(precision) }
        guard (1...65_535).contains(width), (1...65_535).contains(height) else { throw .size }
        guard (1...255).contains(planes.count), Set(planes.map(\.component.identifier)).count == planes.count else {
            throw .components
        }
        let across = planes.reduce(1) { max($0, Int($1.component.horizontal)) }
        let down = planes.reduce(1) { max($0, Int($1.component.vertical)) }
        for plane in planes {
            let component = plane.component
            guard plane.width == component.width(of: width, across: across),
                plane.height == component.height(of: height, down: down),
                plane.samples.count == plane.width * plane.height,
                plane.samples.allSatisfy({ $0 >> UInt16(precision) == 0 })
            else { throw .plane(component.identifier) }
        }
        self.init(unchecked: precision, width: width, height: height, planes: planes)
    }

    public func sampled(_ components: [ITU.T.T.`81`.Frame.Component]) throws(Error) -> Self {
        guard components.count == planes.count else { throw .components }
        let across = components.reduce(1) { max($0, Int($1.horizontal)) }
        let down = components.reduce(1) { max($0, Int($1.vertical)) }
        let planes = zip(level.planes, components).map { $0.averaged(as: $1, across: across, down: down) }
        return try Self(
            precision: precision,
            width: Cardinal(UInt(width)),
            height: Cardinal(UInt(height)),
            planes: planes
        )
    }

    public var level: Self {
        Self(
            unchecked: precision,
            width: width,
            height: height,
            planes: planes.map { $0.stretched(width: width, height: height) }
        )
    }
}
