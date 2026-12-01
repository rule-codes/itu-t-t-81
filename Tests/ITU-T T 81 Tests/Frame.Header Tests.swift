import ITU_T_T_81
import Testing

@Suite struct `Frame.Header Tests` {

    func header(
        _ marker: UInt8,
        _ bytes: [UInt8]
    ) throws(ITU.T.T.`81`.Frame.Header.Error)
        -> ITU.T.T.`81`.Frame.Header
    {
        try ITU.T.T.`81`.Frame.Header(marker: ITU.T.T.`81`.Marker(rawValue: marker)!, parameters: bytes)
    }

    @Test func `a height of 0 is left to a DNL segment`() throws {
        let frame = try header(0xC0, [8, 0, 0, 0, 10, 1, 1, 0x11, 0])
        #expect(frame.height == nil)
        #expect(frame.width == 10)
    }

    @Test func `the largest dimensions read as 65535`() throws {
        let frame = try header(0xC1, [12, 0xFF, 0xFF, 0xFF, 0xFF, 1, 7, 0x44, 3])
        #expect(frame.height == 65535 && frame.width == 65535)
        #expect(frame.precision == 12)
        #expect(frame.components[0].horizontal == 4 && frame.components[0].vertical == 4)
    }

    @Test func `precision follows the process`() throws {
        #expect(throws: ITU.T.T.`81`.Frame.Header.Error.precision(12)) {
            try header(0xC0, [12, 0, 1, 0, 1, 1, 1, 0x11, 0])
        }
        #expect(throws: ITU.T.T.`81`.Frame.Header.Error.precision(10)) {
            try header(0xC2, [10, 0, 1, 0, 1, 1, 1, 0x11, 0])
        }
        #expect(throws: ITU.T.T.`81`.Frame.Header.Error.precision(1)) {
            try header(0xC3, [1, 0, 1, 0, 1, 1, 1, 0x11, 0])
        }
        #expect(throws: ITU.T.T.`81`.Frame.Header.Error.precision(17)) {
            try header(0xCB, [17, 0, 1, 0, 1, 1, 1, 0x11, 0])
        }
        #expect(try header(0xC3, [16, 0, 1, 0, 1, 1, 1, 0x11, 0]).precision == 16)
        #expect(try header(0xC7, [2, 0, 1, 0, 1, 1, 1, 0x11, 0]).precision == 2)
    }

    @Test func `the length must match the component count`() {
        #expect(throws: ITU.T.T.`81`.Frame.Header.Error.length(5)) { try header(0xC0, [8, 0, 1, 0, 1]) }
        #expect(throws: ITU.T.T.`81`.Frame.Header.Error.length(8)) {
            try header(0xC0, [8, 0, 1, 0, 1, 1, 1, 0x11])
        }
        #expect(throws: ITU.T.T.`81`.Frame.Header.Error.length(10)) {
            try header(0xC0, [8, 0, 1, 0, 1, 1, 1, 0x11, 0, 0])
        }
    }

    @Test func `a width of 0 is refused`() {
        #expect(throws: ITU.T.T.`81`.Frame.Header.Error.width) {
            try header(0xC0, [8, 0, 1, 0, 0, 1, 1, 0x11, 0])
        }
    }

    @Test func `component counts follow the process`() {
        #expect(throws: ITU.T.T.`81`.Frame.Header.Error.components(0)) { try header(0xC0, [8, 0, 1, 0, 1, 0]) }
        let five: [UInt8] = [8, 0, 1, 0, 1, 5] + (1...5).flatMap { [UInt8($0), 0x11, 0] }
        #expect(throws: ITU.T.T.`81`.Frame.Header.Error.components(5)) { try header(0xC2, five) }
        #expect(throws: Never.self) { try header(0xC1, five) }
    }

    @Test func `components are refused with their identifier`() {
        #expect(throws: ITU.T.T.`81`.Frame.Header.Error.duplicate(1)) {
            try header(0xC0, [8, 0, 1, 0, 1, 2, 1, 0x11, 0, 1, 0x11, 0])
        }
        #expect(throws: ITU.T.T.`81`.Frame.Header.Error.sampling(9)) {
            try header(0xC0, [8, 0, 1, 0, 1, 1, 9, 0x51, 0])
        }
        #expect(throws: ITU.T.T.`81`.Frame.Header.Error.sampling(9)) {
            try header(0xC0, [8, 0, 1, 0, 1, 1, 9, 0x10, 0])
        }
        #expect(throws: ITU.T.T.`81`.Frame.Header.Error.quantizationTable(9)) {
            try header(0xC0, [8, 0, 1, 0, 1, 1, 9, 0x11, 4])
        }
        #expect(throws: ITU.T.T.`81`.Frame.Header.Error.quantizationTable(9)) {
            try header(0xC3, [8, 0, 1, 0, 1, 1, 9, 0x11, 1])
        }
    }

    @Test func `DHT, JPG and DAC give no frame header`() {
        for code: UInt8 in [0xC4, 0xC8, 0xCC] {
            let marker = ITU.T.T.`81`.Marker(rawValue: code)!
            #expect(throws: ITU.T.T.`81`.Frame.Header.Error.marker(marker)) {
                try ITU.T.T.`81`.Frame.Header(marker: marker, parameters: [8, 0, 1, 0, 1, 1, 1, 0x11, 0])
            }
        }
    }
}
