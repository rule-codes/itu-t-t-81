public import Cardinal

extension ITU.T.T.`81` {
    public struct Coefficients: Hashable, Sendable {
        public let precision: UInt8
        public let width: Int
        public let height: Int
        public let planes: [Plane]
    }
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
        var planes: [Plane] = []
        planes.reserveCapacity(picture.planes.count)
        for plane in picture.planes {
            let destination = plane.component.quantizationTable
            guard let table = tables[destination] else {
                throw .quantization(plane.component.identifier)
            }
            planes.append(Plane(plane, precision: picture.precision, steps: table.steps))
        }
        self.init(precision: picture.precision, width: picture.width, height: picture.height, planes: planes)
    }

    public var picture: ITU.T.T.`81`.Picture {
        ITU.T.T.`81`.Picture(
            unchecked: precision,
            width: width,
            height: height,
            planes: planes.map { $0.samples(precision: precision) }
        )
    }
}
