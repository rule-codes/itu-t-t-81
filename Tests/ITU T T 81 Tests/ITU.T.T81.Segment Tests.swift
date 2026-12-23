import ITU_T_T_81
import Testing

@Suite struct `ITU.T.T81.Segment Tests` {
    typealias T81 = ITU.T.T81

    static func segment(_ marker: T81.Marker, _ parameters: [UInt8]) throws -> T81.Segment {
        let bytes = Fixture.startOfImage + Fixture.segment(marker.rawValue, parameters) + Fixture.endOfImage
        return try T81.Structure(parsing: bytes).segments[1]
    }

    @Test func `one segment holds several quantization tables of either precision`() throws {
        let wide = (0..<64).flatMap { [UInt8(1), UInt8($0)] }
        let segment = try Self.segment(.quantizationTables, [0x02] + [UInt8](1...64) + [0x13] + wide)
        let tables = try T81.Quantization.tables(segment)

        #expect(tables.map(\.destination) == [2, 3])
        #expect(tables.map(\.precision) == [8, 16])
        #expect(tables[0].steps == [UInt16](1...64))
        #expect(tables[1].steps == [UInt16](256..<320))
    }

    @Test func `a quantization table that is cut or has a step of zero is refused`() throws {
        for parameters in [[], [0x04] + [UInt8](1...64), [0x20] + [UInt8](1...64), [0x00] + [UInt8](1...63), [0x00] + [UInt8](0...63)] {
            let segment = try Self.segment(.quantizationTables, parameters)
            #expect(throws: T81.Error.quantization(offset: 3)) { try T81.Quantization.tables(segment) }
        }
    }

    @Test func `one segment holds several huffman tables`() throws {
        let none = [UInt8](repeating: 0, count: 14)
        let segment = try Self.segment(.huffmanTables, [0x01, 1, 1] + none + [5, 6] + [0x10, 0, 2] + none + [7, 8])
        let tables = try T81.Entropy.tables(segment)

        #expect(tables.map(\.kind) == [.dc, .ac])
        #expect(tables.map(\.destination) == [1, 0])
        #expect(tables.map(\.code.symbols) == [[5, 6], [7, 8]])
        #expect(tables[0].code[6]?.bits == 0b10 && tables[0].code[6]?.length == 2)
    }

    @Test func `a huffman table that is cut or has too many codes is refused`() throws {
        let none = [UInt8](repeating: 0, count: 15)
        for parameters in [[], [0x00, 1] + none, [0x00, 3] + none + [1, 2, 3], [0x20, 1] + none + [1], [0x04, 1] + none + [1]] {
            let segment = try Self.segment(.huffmanTables, parameters)
            #expect(throws: T81.Error.entropy(offset: 3)) { try T81.Entropy.tables(segment) }
        }
    }

    @Test func `a scan header names its components their tables and its band`() throws {
        let header = try T81.Scan.Header(Self.segment(.startOfScan, [2, 7, 0x12, 9, 0x30, 1, 5, 0x21]))

        #expect(header.components.map(\.identifier) == [7, 9])
        #expect(header.components.map(\.dc) == [1, 3])
        #expect(header.components.map(\.ac) == [2, 0])
        #expect((header.first, header.last, header.high, header.low) == (1, 5, 2, 1))
    }

    @Test func `a scan header that does not add up is refused`() throws {
        for parameters in [[], [0, 0, 63, 0], [1, 1, 0x00, 0, 63], [2, 1, 0, 1, 0, 0, 63, 0], [1, 1, 0x40, 0, 63, 0], [1, 1, 0x04, 0, 63, 0]] as [[UInt8]] {
            let segment = try Self.segment(.startOfScan, parameters)
            #expect(throws: T81.Error.scan(offset: 3)) { try T81.Scan.Header(segment) }
        }
    }

    @Test func `the restart interval and the number of lines are two bytes`() throws {
        #expect(try T81.Restart(Self.segment(.restartInterval, [1, 2])).interval == 258)
        #expect(try T81.Lines(Self.segment(.numberOfLines, [1, 2])).count == 258)

        let (restart, lines) = (try Self.segment(.restartInterval, [1]), try Self.segment(.numberOfLines, [1, 2, 3]))
        let none = try Self.segment(.numberOfLines, [0, 0])
        #expect(throws: T81.Error.length(offset: 3)) { try T81.Restart(restart) }
        #expect(throws: T81.Error.length(offset: 3)) { try T81.Lines(lines) }
        #expect(throws: T81.Error.lines(offset: 3)) { try T81.Lines(none) }
    }

    @Test func `the zigzag order goes through a block along its diagonals`() {
        let places = T81.Zigzag.places

        #expect(places.sorted() == [Int](0..<64))
        for (previous, next) in zip(places, places.dropFirst()) {
            let (before, after) = (previous / 8 + previous % 8, next / 8 + next % 8)
            #expect(after == before || after == before + 1)
            #expect(abs(previous / 8 - next / 8) <= 1 && abs(previous % 8 - next % 8) <= 1)
        }
    }
}

extension `ITU.T.T81.Segment Tests` {
    static func written(_ segment: T81.Segment) throws -> T81.Segment {
        var file = Fixture.startOfImage
        segment.serialize(into: &file)
        return try T81.Structure(parsing: file + Fixture.endOfImage).segments[1]
    }

    @Test func `quantization tables are written as they are read`() throws {
        let tables = try [
            T81.Quantization(destination: 2, steps: [UInt16](1...64)),
            T81.Quantization(destination: 3, steps: [UInt16](256..<320)),
        ]
        #expect(tables.map(\.precision) == [8, 16])
        #expect(try T81.Quantization.tables(Self.written(T81.Quantization.segment(tables))) == tables)
        #expect(throws: T81.Error.quantization(offset: 0)) { try T81.Quantization.segment([]) }
        for (destination, steps) in [(4, [UInt16](1...64)), (0, [UInt16](1...63)), (0, [UInt16](0...63))] as [(UInt8, [UInt16])] {
            #expect(throws: T81.Error.quantization(offset: 0)) { try T81.Quantization(destination: destination, steps: steps) }
        }
    }

    @Test func `huffman tables are written as they are read`() throws {
        let code = try Huffman.Code(counts: [0, 2, 1], symbols: [5, 6, 0xF0])
        let tables = try [T81.Entropy(kind: .dc, destination: 1, code: code), T81.Entropy(kind: .ac, destination: 3, code: code)]
        #expect(try T81.Entropy.tables(Self.written(T81.Entropy.segment(tables))) == tables)
        #expect(throws: T81.Error.entropy(offset: 0)) { try T81.Entropy.segment([]) }
        #expect(throws: T81.Error.entropy(offset: 0)) { try T81.Entropy(kind: .dc, destination: 4, code: code) }
        let large = try Huffman.Code(counts: [1], symbols: [256])
        let largest = try Huffman.Code(counts: [1], symbols: [255])
        #expect(throws: Never.self) { try T81.Entropy(kind: .dc, destination: 0, code: largest) }
        let long = try Huffman.Code(counts: [UInt32](repeating: 0, count: 16) + [1], symbols: [1])
        #expect(throws: T81.Error.entropy(offset: 0)) { try T81.Entropy(kind: .dc, destination: 0, code: large) }
        #expect(throws: T81.Error.entropy(offset: 0)) { try T81.Entropy(kind: .dc, destination: 0, code: long) }
    }

    @Test func `the example tables are those of annex K as libjpeg writes them`() throws {
        let segments = try T81.Structure(parsing: Reference.full.file).segments
        let entropy = try segments.filter { $0.marker == .huffmanTables }.flatMap { try T81.Entropy.tables($0) }
        let quantization = try segments.filter { $0.marker == .quantizationTables }.flatMap { try T81.Quantization.tables($0) }
        let scaled = (1...100).compactMap(T81.Quantization.Quality.init(rawValue:)).filter { quality in
            quantization == [T81.Quantization.luminance, .chrominance].map { $0.scaled(to: quality) }
        }

        #expect(Set(entropy) == Set(T81.Entropy.examples))
        #expect(T81.Entropy.examples.count == 4)
        #expect(scaled.count == 1)
        #expect(T81.Quantization.Quality(rawValue: 0) == nil)
        #expect(T81.Quantization.Quality(rawValue: 101) == nil)
    }

    @Test func `the frame and scan headers are written as they are read`() throws {
        let components = try [
            T81.Frame.Component(identifier: 1, horizontal: 2, vertical: 1), T81.Frame.Component(identifier: 9, quantizationTable: 3),
        ]
        let marker = try #require(T81.Marker.startOfFrame(2))
        for height in [nil, 300] as [UInt16?] {
            let frame = try T81.Frame.Header(marker: marker, precision: 12, height: height, width: 513, components: components)
            let segment = try Self.written(frame.segment)
            #expect(try T81.Frame.Header(marker: segment.marker, parameters: segment.parameters) == frame)
        }
        let selected = [T81.Scan.Component(identifier: 1, dc: 2, ac: 3), T81.Scan.Component(identifier: 9, dc: 0, ac: 1)]
        let scan = try #require(T81.Scan.Header(components: selected, first: 1, last: 63, high: 2, low: 1))

        #expect(try T81.Scan.Header(Self.written(scan.segment)) == scan)
        #expect(T81.Scan.Header(components: [], first: 0, last: 63, high: 0, low: 0) == nil)
        #expect(T81.Scan.Header(components: selected, first: 0, last: 63, high: 16, low: 0) == nil)
        #expect(T81.Scan.Header(components: selected + selected, first: 0, last: 63, high: 0, low: 0) == nil)
        #expect(throws: T81.Frame.Header.Error.sampling(1)) { try T81.Frame.Component(identifier: 1, horizontal: 5) }
        #expect(throws: T81.Frame.Header.Error.quantizationTable(1)) { try T81.Frame.Component(identifier: 1, quantizationTable: 4) }
        let many = try (0..<255).map { try T81.Frame.Component(identifier: UInt8($0)) }
        let first = try #require(T81.Marker.startOfFrame(0))
        #expect(try T81.Frame.Header(marker: first, precision: 8, height: 1, width: 1, components: many).components == many)
        #expect(throws: T81.Frame.Header.Error.components(256)) {
            try T81.Frame.Header(
                marker: marker,
                precision: 8,
                height: 1,
                width: 1,
                components: .init(repeating: components[0], count: 256)
            )
        }
    }

    @Test func `the restart interval and the number of lines are written as they are read`() throws {
        let restart = T81.Restart(interval: 0x1234)
        let lines = try T81.Lines(count: 0xABCD)

        #expect(try T81.Restart(Self.written(restart.segment)) == restart)
        #expect(try T81.Lines(Self.written(lines.segment)) == lines)
        #expect(throws: T81.Error.lines(offset: 0)) { try T81.Lines(count: 0) }
    }

    @Test func `a file put together from segments is the file`() throws {
        let structure = try T81.Structure(parsing: Reference.grey.file)
        var file: [UInt8] = []
        for segment in structure.segments { segment.serialize(into: &file) }

        #expect(file == Array(Reference.grey.file.prefix(try #require(structure.scan))))
        #expect(throws: T81.Error.length(offset: 0)) { try T81.Segment(.comment, parameters: .init(repeating: 0, count: 65_534)) }
        #expect(throws: T81.Error.length(offset: 0)) { try T81.Segment(.endOfImage, parameters: [0]) }
        #expect(try T81.Segment(.comment, parameters: .init(repeating: 0, count: 65_533)).parameters.count == 65_533)
    }
}
