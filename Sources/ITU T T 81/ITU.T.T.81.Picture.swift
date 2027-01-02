public import Cardinal

extension ITU.T.T.`81` {
    public struct Picture: Hashable, Sendable {
        public let precision: UInt8
        let extent: ITU.T.T.`81`.Extent
        public let planes: [Plane]

        init(unchecked precision: UInt8, extent: ITU.T.T.`81`.Extent, planes: [Plane]) {
            self.precision = precision
            self.extent = extent
            self.planes = planes
        }
    }
}

extension ITU.T.T.`81`.Picture {
    public var width: Int { Int(extent.width) }

    public var height: Int { Int(extent.height) }
}

extension ITU.T.T.`81`.Picture {
    public init(
        decoding bytes: some Swift.Collection<UInt8>,
        limit: Cardinal = Cardinal(UInt(1) << 28)
    ) throws(ITU.T.T.`81`.Error) {
        self = try ITU.T.T.`81`.Coefficients(decoding: bytes, limit: limit).picture
    }

    public init(precision: UInt8, width: Cardinal, height: Cardinal, planes: [Plane]) throws(Error) {
        guard precision == 8 || precision == 12 else { throw .precision(precision) }
        guard let width = UInt16(exactly: Int(clamping: width)), width > 0,
            let height = UInt16(exactly: Int(clamping: height)), height > 0
        else { throw .size }
        guard (1...255).contains(planes.count), Set(planes.map({ $0.component.identifier })).count == planes.count else {
            throw .components
        }
        let extent = ITU.T.T.`81`.Extent(width: width, height: height)
        let sampling = ITU.T.T.`81`.Sampling(planes.lazy.map({ $0.component }))
        for plane in planes {
            let component = plane.component
            let part = extent.part(of: component, in: sampling)
            guard plane.width == Int(part.width), plane.height == Int(part.height),
                Int64(plane.samples.count) == Int64(part.width) * Int64(part.height),
                plane.samples.allSatisfy({ $0 >> UInt16(precision) == 0 })
            else { throw .plane(component.identifier) }
        }
        self.init(unchecked: precision, extent: extent, planes: planes)
    }

    public func sampled(_ components: [ITU.T.T.`81`.Frame.Component]) throws(Error) -> Self {
        guard components.count == planes.count else { throw .components }
        let sampling = ITU.T.T.`81`.Sampling(components)
        let planes = zip(level.planes, components).map { $0.averaged(as: $1, from: extent, in: sampling) }
        return try Self(
            precision: precision,
            width: Cardinal(UInt(extent.width)),
            height: Cardinal(UInt(extent.height)),
            planes: planes
        )
    }

    public var level: Self {
        Self(unchecked: precision, extent: extent, planes: planes.map { $0.stretched(to: extent) })
    }
}
