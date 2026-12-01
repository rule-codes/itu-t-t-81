extension ITU.T.T.`81` {
    /// A marker, T.81 table B.1: the byte that follows X'FF'.
    ///
    /// Every byte value from X'01' to X'FE' is a marker. X'00' and X'FF' are not: after X'FF', X'00'
    /// stuffs a data byte and X'FF' is a fill byte.
    public struct Marker: RawRepresentable, Sendable, Hashable {
        public let rawValue: UInt8

        public init?(rawValue: UInt8) {
            guard rawValue != 0x00, rawValue != 0xFF else { return nil }
            self.rawValue = rawValue
        }

        init(unchecked rawValue: UInt8) {
            self.rawValue = rawValue
        }
    }
}

extension ITU.T.T.`81`.Marker {
    /// TEM, for temporary private use in arithmetic coding. It has no parameters.
    public static let temporary = Self(unchecked: 0x01)
    /// DHT, define Huffman tables.
    public static let huffmanTables = Self(unchecked: 0xC4)
    /// JPG, reserved for JPEG extensions.
    public static let extensions = Self(unchecked: 0xC8)
    /// DAC, define arithmetic coding conditioning.
    public static let arithmeticConditioning = Self(unchecked: 0xCC)
    /// SOI, start of image. It has no parameters.
    public static let startOfImage = Self(unchecked: 0xD8)
    /// EOI, end of image. It has no parameters.
    public static let endOfImage = Self(unchecked: 0xD9)
    /// SOS, start of scan. Entropy-coded data follows its segment.
    public static let startOfScan = Self(unchecked: 0xDA)
    /// DQT, define quantization tables.
    public static let quantizationTables = Self(unchecked: 0xDB)
    /// DNL, define number of lines.
    public static let numberOfLines = Self(unchecked: 0xDC)
    /// DRI, define restart interval.
    public static let restartInterval = Self(unchecked: 0xDD)
    /// DHP, define hierarchical progression.
    public static let hierarchicalProgression = Self(unchecked: 0xDE)
    /// EXP, expand reference components.
    public static let expandReference = Self(unchecked: 0xDF)
    /// COM, comment.
    public static let comment = Self(unchecked: 0xFE)

    /// SOFn, start of frame `n`, for `n` from 0 to 15 except 4, 8 and 12. Nil for any other `n`.
    public static func startOfFrame(_ n: UInt8) -> Self? {
        guard n <= 15, n % 4 != 0 || n == 0 else { return nil }
        return Self(unchecked: 0xC0 + n)
    }

    /// RSTm, restart with modulo 8 count `m`, for `m` from 0 to 7. It has no parameters.
    public static func restart(_ m: UInt8) -> Self? {
        guard m <= 7 else { return nil }
        return Self(unchecked: 0xD0 + m)
    }

    /// APPn, reserved for application segments, for `n` from 0 to 15.
    public static func application(_ n: UInt8) -> Self? {
        guard n <= 15 else { return nil }
        return Self(unchecked: 0xE0 + n)
    }
}

extension ITU.T.T.`81`.Marker {
    /// The `n` of SOFn, or nil when this marker is no start of frame.
    public var startOfFrame: UInt8? {
        guard (0xC0...0xCF).contains(rawValue), rawValue % 4 != 0 || rawValue == 0xC0 else {
            return nil
        }
        return rawValue - 0xC0
    }

    /// The `m` of RSTm, or nil when this marker is no restart.
    public var restart: UInt8? {
        (0xD0...0xD7).contains(rawValue) ? rawValue - 0xD0 : nil
    }

    /// The `n` of APPn, or nil when this marker is no application segment.
    public var application: UInt8? {
        (0xE0...0xEF).contains(rawValue) ? rawValue - 0xE0 : nil
    }

    /// True for the markers T.81 B.1.1.3 lists without a length and parameters: SOI, EOI, RSTm and TEM.
    public var isStandalone: Bool {
        self == .startOfImage || self == .endOfImage || self == .temporary || restart != nil
    }

    /// True for the markers T.81 reserves: JPG, JPGn (X'F0' to X'FD') and RES (X'02' to X'BF').
    public var isReserved: Bool {
        self == .extensions || (0x02...0xBF).contains(rawValue) || (0xF0...0xFD).contains(rawValue)
    }

    /// The coding process this start-of-frame marker announces, T.81 table B.1; nil for any other marker.
    public var process: ITU.T.T.`81`.Frame.Process? {
        guard let n = startOfFrame else { return nil }
        let mode: ITU.T.T.`81`.Frame.Process.Mode
        switch n % 4 {
        case 0: mode = .baseline
        case 1: mode = .sequential
        case 2: mode = .progressive
        default: mode = .lossless
        }
        return .init(
            mode: mode,
            coding: n < 8 ? .huffman : .arithmetic,
            isDifferential: n % 8 >= 5
        )
    }
}

extension ITU.T.T.`81`.Marker: CustomStringConvertible {
    /// The symbol T.81 table B.1 gives the marker, such as `SOF2`, `RST7`, `APP0` or `RES`.
    public var description: String {
        if let n = startOfFrame { return "SOF\(n)" }
        if let m = restart { return "RST\(m)" }
        if let n = application { return "APP\(n)" }
        switch rawValue {
        case 0x01: return "TEM"
        case 0xC4: return "DHT"
        case 0xC8: return "JPG"
        case 0xCC: return "DAC"
        case 0xD8: return "SOI"
        case 0xD9: return "EOI"
        case 0xDA: return "SOS"
        case 0xDB: return "DQT"
        case 0xDC: return "DNL"
        case 0xDD: return "DRI"
        case 0xDE: return "DHP"
        case 0xDF: return "EXP"
        case 0xFE: return "COM"
        case 0xF0...0xFD: return "JPG\(rawValue - 0xF0)"
        default: return "RES"
        }
    }
}
