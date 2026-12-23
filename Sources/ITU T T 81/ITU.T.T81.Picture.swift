public import Cardinal

extension ITU.T.T81 {
    public struct Picture: Hashable, Sendable {
        public let precision: UInt8
        public let width: Int
        public let height: Int
        public let planes: [Plane]
    }
}

extension ITU.T.T81.Picture {
    public init(
        decoding bytes: some Swift.Collection<UInt8>,
        limit: Cardinal = Cardinal(UInt(1) << 28)
    ) throws(ITU.T.T81.Error) {
        var decoder = try ITU.T.T81.Decoder([UInt8](bytes), limit: limit)
        try decoder.run()
        self = decoder.picture
    }

    public var level: Self {
        Self(
            precision: precision,
            width: width,
            height: height,
            planes: planes.map { $0.stretched(width: width, height: height) }
        )
    }
}
