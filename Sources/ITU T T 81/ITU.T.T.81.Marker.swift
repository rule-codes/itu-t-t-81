extension ITU.T.T.`81` {
    @frozen public struct Marker: RawRepresentable, Hashable {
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
    public static let temporary = Self(unchecked: 0x01)
    public static let huffmanTables = Self(unchecked: 0xC4)
    public static let extensions = Self(unchecked: 0xC8)
    public static let arithmeticConditioning = Self(unchecked: 0xCC)
    public static let startOfImage = Self(unchecked: 0xD8)
    public static let endOfImage = Self(unchecked: 0xD9)
    public static let startOfScan = Self(unchecked: 0xDA)
    public static let quantizationTables = Self(unchecked: 0xDB)
    public static let numberOfLines = Self(unchecked: 0xDC)
    public static let restartInterval = Self(unchecked: 0xDD)
    public static let hierarchicalProgression = Self(unchecked: 0xDE)
    public static let expandReference = Self(unchecked: 0xDF)
    public static let comment = Self(unchecked: 0xFE)

    public static func startOfFrame(_ n: UInt8) -> Self? {
        guard n <= 15, n % 4 != 0 || n == 0 else { return nil }
        return Self(unchecked: 0xC0 + n)
    }

    public static func restart(_ m: UInt8) -> Self? {
        guard m <= 7 else { return nil }
        return Self(unchecked: 0xD0 + m)
    }

    public static func application(_ n: UInt8) -> Self? {
        guard n <= 15 else { return nil }
        return Self(unchecked: 0xE0 + n)
    }
}

extension ITU.T.T.`81`.Marker {
    public var startOfFrame: UInt8? {
        guard (0xC0...0xCF).contains(rawValue), rawValue % 4 != 0 || rawValue == 0xC0 else {
            return nil
        }
        return rawValue - 0xC0
    }

    public var restart: UInt8? {
        (0xD0...0xD7).contains(rawValue) ? rawValue - 0xD0 : nil
    }

    public var application: UInt8? {
        (0xE0...0xEF).contains(rawValue) ? rawValue - 0xE0 : nil
    }

    public var isStandalone: Bool {
        self == .startOfImage || self == .endOfImage || self == .temporary || restart != nil
    }

    public var isReserved: Bool {
        self == .extensions || (0x02...0xBF).contains(rawValue) || (0xF0...0xFD).contains(rawValue)
    }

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

extension ITU.T.T.`81`.Marker {
    public func serialize(into bytes: inout [UInt8]) {
        bytes.append(0xFF)
        bytes.append(rawValue)
    }
}

extension ITU.T.T.`81`.Marker: CustomStringConvertible {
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
