public import Cardinal

extension ITU.T.T.`81` {
    public struct Coefficients: Hashable, Sendable {
        public let precision: UInt8
        let extent: ITU.T.T.`81`.Extent
        public let planes: [Plane]
    }
}

extension ITU.T.T.`81`.Coefficients {
    public var width: Int { Int(extent.width) }

    public var height: Int { Int(extent.height) }
}

extension ITU.T.T.`81`.Coefficients {
    public init(
        decoding bytes: some Swift.Collection<UInt8>,
        limit: Cardinal = Cardinal(UInt(1) << 28)
    ) throws(ITU.T.T.`81`.Error) {
        var decoder = try ITU.T.T.`81`.Decoder([UInt8](bytes), limit: limit)
        try decoder.run()
        self = decoder.coefficients
    }

    public init(
        _ picture: ITU.T.T.`81`.Picture,
        quantization tables: [ITU.T.T.`81`.Quantization]
    ) throws(ITU.T.T.`81`.Encoding.Error) {
        let tables = Dictionary(tables.map { ($0.destination, $0) }) { first, _ in first }
        let sampling = ITU.T.T.`81`.Sampling(picture.planes.lazy.map({ $0.component }))
        var planes: [Plane] = []
        planes.reserveCapacity(picture.planes.count)
        for plane in picture.planes {
            let destination = plane.component.quantizationTable
            guard let table = tables[destination] else {
                throw .quantization(plane.component.identifier)
            }
            planes.append(
                Plane(
                    plane,
                    extent: picture.extent.part(of: plane.component, in: sampling),
                    precision: picture.precision,
                    steps: table.steps
                )
            )
        }
        self.init(precision: picture.precision, extent: picture.extent, planes: planes)
    }

    public var picture: ITU.T.T.`81`.Picture {
        ITU.T.T.`81`.Picture(
            unchecked: precision,
            extent: extent,
            planes: planes.map { $0.samples(precision: precision) }
        )
    }
}
