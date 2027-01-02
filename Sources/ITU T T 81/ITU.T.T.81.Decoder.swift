import Bit_Pattern
import Cardinal
import Huffman

extension ITU.T.T.`81` {
    struct Decoder {
        let bytes: [UInt8]
        let structure: Structure
        let frame: Frame.Header
        let extent: ITU.T.T.`81`.Extent
        let units: ITU.T.T.`81`.Extent
        var components: [Component]
        var quantization = [UInt8: [UInt16]](minimumCapacity: 4)
        var dc = [UInt8: Huffman.Table](minimumCapacity: 4)
        var ac = [UInt8: Huffman.Table](minimumCapacity: 4)
        var interval = 0
    }
}

extension ITU.T.T.`81`.Decoder {
    init(_ bytes: [UInt8], limit: Cardinal) throws(ITU.T.T.`81`.Error) {
        let structure = try ITU.T.T.`81`.Structure(parsing: bytes)
        for segment in structure.segments { try Self.check(segment) }
        guard let frame = structure.frame else { throw .missingFrameHeader }
        let height = if let height = frame.height { height } else { try Self.lines(bytes, after: structure, in: frame) }
        let extent = ITU.T.T.`81`.Extent(width: frame.width, height: height)
        let sampling = ITU.T.T.`81`.Sampling(frame.components)
        let units = extent.units(in: sampling)
        let blocks = frame.components.reduce(0) { $0 &+ $1.blocks }
        let samples = Int64(units.width) * Int64(units.height) &* Int64(blocks) &* 64
        guard Int(exactly: samples) != nil, Cardinal(UInt(clamping: samples)) <= limit else {
            throw .size(Int(clamping: samples))
        }
        self.init(
            bytes: bytes,
            structure: structure,
            frame: frame,
            extent: extent,
            units: units,
            components: frame.components.map { component in
                let count =
                    Int(units.width) * Int(component.horizontal) * Int(units.height) * Int(component.vertical) * 64
                return Component(
                    frame: component,
                    extent: extent.part(of: component, in: sampling),
                    units: units.width,
                    coefficients: [Int16](repeating: 0, count: count)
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

    static func lines(
        _ bytes: [UInt8],
        after structure: ITU.T.T.`81`.Structure,
        in frame: ITU.T.T.`81`.Frame.Header
    ) throws(ITU.T.T.`81`.Error) -> UInt16 {
        guard let start = structure.scan else { throw .missingScan(frame.components.first?.identifier ?? 0) }
        var position = start
        while let byte = bytes.byte(at: position), let next = bytes.byte(at: position &+ 1) {
            if byte == 0xFF, next == 0xFF {
                position &+= 1
            } else if byte == 0xFF, next != 0, !(0xD0...0xD7).contains(next) {
                break
            } else {
                position &+= byte == 0xFF ? 2 : 1
            }
        }
        var cursor = ITU.T.T.`81`.Structure.Cursor(bytes)
        cursor.seek(to: position)
        let segment = try cursor.segment()
        guard segment.marker == .numberOfLines else { throw .lines(offset: segment.offset) }
        return try ITU.T.T.`81`.Lines(segment).count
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
                quantization[table.destination] = table.steps
            }

        case .huffmanTables:
            for table in try ITU.T.T.`81`.Entropy.tables(segment) {
                let lookup = Huffman.Table(table.code, order: .msb)
                switch table.kind {
                case .dc: dc[table.destination] = lookup
                case .ac: ac[table.destination] = lookup
                }
            }

        case .restartInterval:
            interval = Int(try ITU.T.T.`81`.Restart(segment).interval)

        case .numberOfLines:
            guard try ITU.T.T.`81`.Lines(segment).count == extent.height else { throw .lines(offset: segment.offset) }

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
            extent: extent,
            planes: components.map({ $0.plane })
        )
    }
}
