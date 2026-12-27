import ITU_T_T_81
import Testing

@Suite struct `Structure Tests` {

    @Test func `a baseline file walks from SOI to the first SOS`() throws {
        let structure = try ITU.T.T.`81`.Structure(parsing: Fixture.baseline)
        #expect(
            structure.segments.map(\.marker.description) == ["SOI", "APP0", "DQT", "SOF0", "DHT", "SOS"]
        )
        #expect(Array(structure.segments[1].parameters.prefix(5)) == [0x4A, 0x46, 0x49, 0x46, 0x00])
        #expect(structure.segments[0].offset == 1)
        #expect(structure.segments[1].offset == 3)
        let headerLength = Fixture.baseline.count - Fixture.data.count - Fixture.endOfImage.count
        #expect(structure.scan == headerLength)
        #expect(structure.frame?.width == 32)
    }

    @Test func `a baseline file has its frame header`() throws {
        let frame = try ITU.T.T.`81`.Frame.Header(parsing: Fixture.baseline)
        #expect(frame.marker == .startOfFrame(0)!)
        #expect(frame.process == .init(mode: .baseline, coding: .huffman, isDifferential: false))
        #expect(frame.precision == 8)
        #expect(frame.height == 16)
        #expect(frame.width == 32)
        #expect(frame.components.map(\.identifier) == [1, 2, 3])
        #expect(frame.components.map(\.horizontal) == [2, 1, 1])
        #expect(frame.components.map(\.vertical) == [2, 1, 1])
        #expect(frame.components.map(\.quantizationTable) == [0, 1, 1])
    }

    @Test func `a progressive file has its frame header and stops at its first scan`() throws {
        let structure = try ITU.T.T.`81`.Structure(parsing: Fixture.progressive)
        #expect(structure.segments.map(\.marker.description) == ["SOI", "DQT", "SOF2", "DHT", "SOS"])
        let frame = try #require(structure.frame)
        #expect(frame.process.mode == .progressive)
        #expect(frame.height == 8 && frame.width == 8)
        #expect(
            frame.components.map(\.identifier) == [1]
        )
        #expect(frame.components.map(\.horizontal) == [1] && frame.components.map(\.quantizationTable) == [0])
    }

    @Test func `fill bytes before a marker are skipped`() throws {
        let bytes =
            Fixture.startOfImage + [0xFF, 0xFF, 0xFF] + Fixture.baselineFrame + Fixture.scan([1, 2, 3])
        let structure = try ITU.T.T.`81`.Structure(parsing: bytes)
        #expect(structure.segments.map(\.marker) == [.startOfImage, .startOfFrame(0)!, .startOfScan])
        #expect(structure.segments[1].offset == 6)
    }

    @Test func `a file read from a slice counts offsets from the slice`() throws {
        let bytes = [0x00, 0x00] + Fixture.baseline
        let frame = try ITU.T.T.`81`.Frame.Header(parsing: bytes[2...])
        #expect(frame.width == 32)
        let structure = try ITU.T.T.`81`.Structure(parsing: bytes[2...])
        #expect(structure.segments.map(\.offset).prefix(2) == [1, 3])
    }

    @Test func `a table-specification file ends at EOI without a frame`() throws {
        let bytes = Fixture.startOfImage + Fixture.quantization + Fixture.huffman + Fixture.endOfImage
        let structure = try ITU.T.T.`81`.Structure(parsing: bytes)
        #expect(structure.segments.last?.marker == .endOfImage)
        #expect(structure.frame == nil)
        #expect(structure.scan == nil)
        #expect(structure.segments.first?.end == 2)
        #expect(structure.segments.last?.end == bytes.count)
        #expect(throws: ITU.T.T.`81`.Error.missingFrameHeader) { try ITU.T.T.`81`.Frame.Header(parsing: bytes) }
    }

    @Test func `a file with a scan and no frame header has no frame header`() {
        let bytes =
            Fixture.startOfImage + Fixture.quantization + Fixture.huffman + Fixture.scan([1])
            + Fixture.data
        #expect(throws: ITU.T.T.`81`.Error.missingFrameHeader) { try ITU.T.T.`81`.Frame.Header(parsing: bytes) }
    }

    @Test func `a truncated file is truncated at the offset where its bytes end`() {
        let cut = Fixture.startOfImage.count + Fixture.jfif.count + 9
        let bytes = Array(Fixture.baseline.prefix(cut))
        #expect(throws: ITU.T.T.`81`.Error.truncated(offset: cut)) { try ITU.T.T.`81`.Frame.Header(parsing: bytes) }
        let header = Fixture.startOfImage + Fixture.jfif
        #expect(throws: ITU.T.T.`81`.Error.truncated(offset: header.count)) {
            try ITU.T.T.`81`.Structure(parsing: header)
        }
        #expect(throws: ITU.T.T.`81`.Error.truncated(offset: header.count + 1)) {
            try ITU.T.T.`81`.Structure(parsing: header + [0xFF])
        }
        #expect(throws: ITU.T.T.`81`.Error.truncated(offset: header.count + 3)) {
            try ITU.T.T.`81`.Structure(parsing: header + [0xFF, 0xDB, 0x00])
        }
    }

    @Test func `bytes that do not start with SOI are refused`() {
        #expect(throws: ITU.T.T.`81`.Error.missingStartOfImage) { try ITU.T.T.`81`.Structure(parsing: [UInt8]()) }
        #expect(throws: ITU.T.T.`81`.Error.missingStartOfImage) {
            try ITU.T.T.`81`.Structure(parsing: Array("\u{89}PNG".utf8))
        }
        #expect(throws: ITU.T.T.`81`.Error.missingStartOfImage) { try ITU.T.T.`81`.Structure(parsing: [0xFF, 0xD9]) }
    }

    @Test func `a byte other than a marker between segments is refused`() {
        #expect(throws: ITU.T.T.`81`.Error.expectedMarker(offset: 2)) {
            try ITU.T.T.`81`.Structure(parsing: Fixture.startOfImage + [0x00] + Fixture.baseline)
        }
        #expect(throws: ITU.T.T.`81`.Error.expectedMarker(offset: 2)) {
            try ITU.T.T.`81`.Structure(parsing: Fixture.startOfImage + [0xFF, 0x00])
        }
    }

    @Test func `a length below 2 is refused`() {
        #expect(throws: ITU.T.T.`81`.Error.length(offset: 3)) {
            try ITU.T.T.`81`.Structure(parsing: Fixture.startOfImage + [0xFF, 0xFE, 0x00, 0x01])
        }
    }

    @Test func `markers that cannot come before the first scan are refused`() {
        #expect(throws: ITU.T.T.`81`.Error.unexpectedMarker(.startOfImage, offset: 3)) {
            try ITU.T.T.`81`.Structure(parsing: Fixture.startOfImage + Fixture.startOfImage)
        }
        #expect(throws: ITU.T.T.`81`.Error.unexpectedMarker(.restart(3)!, offset: 3)) {
            try ITU.T.T.`81`.Structure(parsing: Fixture.startOfImage + [0xFF, 0xD3])
        }
        let second = Fixture.startOfImage.count + Fixture.baselineFrame.count + 1
        #expect(throws: ITU.T.T.`81`.Error.unexpectedMarker(.startOfFrame(1)!, offset: second)) {
            try ITU.T.T.`81`.Structure(
                parsing: Fixture.startOfImage + Fixture.baselineFrame
                    + Fixture.frame(0xC1, height: 1, width: 1, components: [(1, 0x11, 0)])
            )
        }
    }

    @Test func `a malformed frame header is refused with its reason and offset`() {
        let frame = Fixture.frame(0xC0, precision: 12, height: 1, width: 1, components: [(1, 0x11, 0)])
        #expect(throws: ITU.T.T.`81`.Error.frame(.precision(12), offset: 3)) {
            try ITU.T.T.`81`.Structure(parsing: Fixture.startOfImage + frame + Fixture.endOfImage)
        }
    }

    @Test func `APPn, COM and TEM segments are walked`() throws {
        let bytes =
            Fixture.startOfImage + Fixture.segment(0xE1, Array("Exif".utf8))
            + Fixture.segment(0xFE, Array("hi".utf8))
            + [0xFF, 0x01] + Fixture.segment(0x02, [0xAB]) + Fixture.progressiveFrame + Fixture.scan([1])
        let structure = try ITU.T.T.`81`.Structure(parsing: bytes)
        #expect(
            structure.segments.map(\.marker.description) == ["SOI", "APP1", "COM", "TEM", "RES", "SOF2", "SOS"]
        )
        #expect(structure.segments[4].parameters == [0xAB])
        #expect(structure.segments[2].parameters == Array("hi".utf8))
        #expect(structure.segments[3].parameters.isEmpty)
    }

    @Test func `a hierarchical file's frame header is the first frame after DHP`() throws {
        let hierarchy = Fixture.frame(0xDE, height: 8, width: 8, components: [(1, 0x11, 0)])
        let differential = Fixture.frame(0xC5, height: 8, width: 8, components: [(1, 0x11, 0)])
        let bytes = Fixture.startOfImage + hierarchy + differential + Fixture.huffman + Fixture.scan([1]) + Fixture.data
        let frame = try ITU.T.T.`81`.Frame.Header(parsing: bytes)
        #expect(frame.marker == .startOfFrame(5)!)
        #expect(frame.process.isDifferential)
    }
}
