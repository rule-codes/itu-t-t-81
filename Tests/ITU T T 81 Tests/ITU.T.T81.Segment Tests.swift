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
