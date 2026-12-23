enum Fixture {
    static func segment(_ marker: UInt8, _ parameters: [UInt8]) -> [UInt8] {
        let length = parameters.count + 2
        return [0xFF, marker, UInt8(length >> 8), UInt8(length & 0xFF)] + parameters
    }

    static let startOfImage: [UInt8] = [0xFF, 0xD8]
    static let endOfImage: [UInt8] = [0xFF, 0xD9]

    static let jfif = segment(
        0xE0,
        Array("JFIF".utf8) + [0x00, 0x01, 0x01, 0x00, 0x00, 0x01, 0x00, 0x01, 0x00, 0x00]
    )

    static let quantization = segment(0xDB, [0x00] + Array(repeating: 1, count: 64))

    static let huffman = segment(0xC4, [0x00, 0x01] + Array(repeating: 0, count: 15) + [0x00])

    static func frame(
        _ marker: UInt8,
        precision: UInt8 = 8,
        height: UInt16,
        width: UInt16,
        components: [(UInt8, UInt8, UInt8)]
    ) -> [UInt8] {
        var parameters: [UInt8] = [
            precision, UInt8(height >> 8), UInt8(height & 0xFF), UInt8(width >> 8), UInt8(width & 0xFF),
            UInt8(components.count),
        ]
        for (identifier, sampling, table) in components {
            parameters += [identifier, sampling, table]
        }
        return segment(marker, parameters)
    }

    static func scan(_ components: [UInt8], spectral: (UInt8, UInt8) = (0, 63)) -> [UInt8] {
        var parameters: [UInt8] = [UInt8(components.count)]
        for component in components {
            parameters += [component, 0x00]
        }
        parameters += [spectral.0, spectral.1, 0x00]
        return segment(0xDA, parameters)
    }

    static let data: [UInt8] = [0x12, 0xFF, 0x00, 0x34, 0xFF, 0xD0, 0x56]

    static let baselineFrame = frame(
        0xC0,
        height: 16,
        width: 32,
        components: [(1, 0x22, 0), (2, 0x11, 1), (3, 0x11, 1)]
    )
    static let baseline: [UInt8] =
        startOfImage + jfif + quantization + baselineFrame + huffman + scan([1, 2, 3]) + data
        + endOfImage

    static let progressiveFrame = frame(0xC2, height: 8, width: 8, components: [(1, 0x11, 0)])
    static let progressive: [UInt8] =
        startOfImage + quantization + progressiveFrame + huffman + scan([1], spectral: (0, 0)) + data
        + scan([1], spectral: (1, 63)) + data + endOfImage
}

func decoded(_ text: String) -> [UInt8] {
    var bytes: [UInt8] = []
    var (bits, count): (UInt32, Int) = (0, 0)
    for character in text.utf8 where character != 0x3D {
        let value: UInt8 =
            switch character {
            case 0x41...0x5A: character - 0x41
            case 0x61...0x7A: character - 0x61 + 26
            case 0x30...0x39: character - 0x30 + 52
            case 0x2B: 62
            default: 63
            }
        bits = bits << 6 | UInt32(value)
        count += 6
        if count >= 8 {
            count -= 8
            bytes.append(UInt8(truncatingIfNeeded: bits >> UInt32(count)))
        }
    }
    return bytes
}

extension Fixture {
    static func place(of marker: UInt8, in bytes: [UInt8]) -> Int? {
        bytes.indices.dropLast().first { bytes[$0] == 0xFF && bytes[$0 + 1] == marker }
    }
}
