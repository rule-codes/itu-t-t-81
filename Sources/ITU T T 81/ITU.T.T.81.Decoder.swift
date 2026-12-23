import Bit_Pattern
import Cardinal
import Huffman

extension ITU.T.T.`81` {
    struct Decoder {
        let bytes: [UInt8]
        let structure: Structure
        let frame: Frame.Header
        let height: Int
        var components: [Component]
        var quantization = [[UInt16]?](repeating: nil, count: 4)
        var dc = [Huffman.Table?](repeating: nil, count: 4)
        var ac = [Huffman.Table?](repeating: nil, count: 4)
        var interval = 0
    }
}

extension ITU.T.T.`81`.Decoder {
    init(_ bytes: [UInt8], limit: Cardinal) throws(ITU.T.T.`81`.Error) {
        let structure = try ITU.T.T.`81`.Structure(parsing: bytes)
        for segment in structure.segments { try Self.check(segment) }
        guard let frame = structure.frame else { throw .missingFrameHeader }
        let height = if let height = frame.height { Int(height) } else { try Self.lines(bytes, after: structure) }
        let across = frame.components.reduce(1) { max($0, Int($1.horizontal)) }
        let down = frame.components.reduce(1) { max($0, Int($1.vertical)) }
        let units = (
            across: (Int(frame.width) + 8 * across - 1) / (8 * across),
            down: (height + 8 * down - 1) / (8 * down)
        )
        let blocks = frame.components.reduce(0) { $0 + Int($1.horizontal) * Int($1.vertical) }
        let samples = Int64(units.across) * Int64(units.down) * Int64(blocks) * 64
        guard Cardinal(UInt(clamping: samples)) <= limit else { throw .size(Int(clamping: samples)) }
        self.init(
            bytes: bytes,
            structure: structure,
            frame: frame,
            height: height,
            components: frame.components.map { component in
                let (horizontal, vertical) = (Int(component.horizontal), Int(component.vertical))
                let stride = units.across * horizontal
                return Component(
                    frame: component,
                    width: component.width(of: Int(frame.width), across: across),
                    height: component.height(of: height, down: down),
                    stride: stride,
                    coefficients: [Int16](repeating: 0, count: stride * units.down * vertical * 64)
                )
            }
        )
    }

    static func check(_ segment: ITU.T.T.`81`.Segment) throws(ITU.T.T.`81`.Error) {
        let marker = segment.marker
        let isRefused = marker.process.map { $0.mode == .lossless || $0.coding == .arithmetic || $0.isDifferential }
        guard !(isRefused ?? false), marker != .arithmeticConditioning, marker != .hierarchicalProgression,
            marker != .expandReference
        else { throw .unsupported(marker, offset: segment.offset) }
    }

    static func lines(_ bytes: [UInt8], after structure: ITU.T.T.`81`.Structure) throws(ITU.T.T.`81`.Error) -> Int {
        guard let start = structure.scan else { throw .missingScan(structure.frame?.components.first?.identifier ?? 0) }
        var position = start
        while position + 1 < bytes.count {
            if bytes[position] == 0xFF, bytes[position + 1] == 0xFF {
                position += 1
            } else if bytes[position] == 0xFF, bytes[position + 1] != 0, !(0xD0...0xD7).contains(bytes[position + 1]) {
                break
            } else {
                position += bytes[position] == 0xFF ? 2 : 1
            }
        }
        var cursor = ITU.T.T.`81`.Structure.Cursor(bytes)
        cursor.seek(to: position)
        let segment = try cursor.segment()
        guard segment.marker == .numberOfLines else { throw .lines(offset: segment.offset) }
        return Int(try ITU.T.T.`81`.Lines(segment).count)
    }
}

extension ITU.T.T.`81`.Decoder {
    mutating func run() throws(ITU.T.T.`81`.Error) {
        var cursor = ITU.T.T.`81`.Structure.Cursor(bytes)
        for segment in structure.segments {
            if let end = try take(segment) { cursor.seek(to: end) }
        }
        while structure.scan != nil {
            let segment = try cursor.segment()
            try Self.check(segment)
            guard segment.marker.startOfFrame == nil else {
                throw .unexpectedMarker(segment.marker, offset: segment.offset)
            }
            if segment.marker == .endOfImage { break }
            if let end = try take(segment) { cursor.seek(to: end) }
        }
        for component in components where !component.isScanned {
            throw .missingScan(component.frame.identifier)
        }
    }

    mutating func take(_ segment: ITU.T.T.`81`.Segment) throws(ITU.T.T.`81`.Error) -> Int? {
        switch segment.marker {
        case .quantizationTables:
            for table in try ITU.T.T.`81`.Quantization.tables(segment) {
                quantization[Int(table.destination)] = table.steps
            }

        case .huffmanTables:
            for table in try ITU.T.T.`81`.Entropy.tables(segment) {
                let lookup = Huffman.Table(table.code, order: .msb)
                switch table.kind {
                case .dc: dc[Int(table.destination)] = lookup
                case .ac: ac[Int(table.destination)] = lookup
                }
            }

        case .restartInterval:
            interval = Int(try ITU.T.T.`81`.Restart(segment).interval)

        case .numberOfLines:
            guard try Int(ITU.T.T.`81`.Lines(segment).count) == height else { throw .lines(offset: segment.offset) }

        case .startOfScan:
            return try scan(segment)

        default:
            break
        }
        return nil
    }

    var coefficients: ITU.T.T.`81`.Coefficients {
        ITU.T.T.`81`.Coefficients(
            precision: frame.precision,
            width: Int(frame.width),
            height: height,
            planes: components.map(\.plane)
        )
    }
}
