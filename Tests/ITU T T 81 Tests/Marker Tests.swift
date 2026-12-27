import ITU_T_T_81
import Testing

@Suite struct `Marker Tests` {

    @Test func `X'00' and X'FF' are no markers`() {
        #expect(ITU.T.T.`81`.Marker(rawValue: 0x00) == nil)
        #expect(ITU.T.T.`81`.Marker(rawValue: 0xFF) == nil)
        #expect((1...0xFE).allSatisfy { ITU.T.T.`81`.Marker(rawValue: UInt8($0)) != nil })
    }

    @Test func `the start-of-frame markers are SOF0 to SOF15 without DHT, JPG and DAC`() {
        let all = (1...0xFE).compactMap { ITU.T.T.`81`.Marker(rawValue: UInt8($0)) }
        #expect(
            all.filter { $0.startOfFrame != nil }.map(\.rawValue) == [
                0xC0, 0xC1, 0xC2, 0xC3, 0xC5, 0xC6, 0xC7, 0xC9, 0xCA, 0xCB, 0xCD, 0xCE, 0xCF,
            ]
        )
        #expect(ITU.T.T.`81`.Marker.startOfFrame(4) == nil)
        #expect(ITU.T.T.`81`.Marker.startOfFrame(8) == nil)
        #expect(ITU.T.T.`81`.Marker.startOfFrame(12) == nil)
        #expect(ITU.T.T.`81`.Marker.startOfFrame(16) == nil)
        #expect(ITU.T.T.`81`.Marker.startOfFrame(255) == nil)
        #expect(
            (0...15).compactMap { ITU.T.T.`81`.Marker.startOfFrame(UInt8($0))?.startOfFrame } == [
                0, 1, 2, 3, 5, 6, 7, 9, 10, 11, 13, 14, 15,
            ]
        )
        #expect(ITU.T.T.`81`.Marker.huffmanTables.startOfFrame == nil)
        #expect(ITU.T.T.`81`.Marker.extensions.startOfFrame == nil)
        #expect(ITU.T.T.`81`.Marker.arithmeticConditioning.startOfFrame == nil)
    }

    @Test func `each start-of-frame marker announces the process of table B.1`() {
        let expected: [UInt8: ITU.T.T.`81`.Frame.Process] = [
            0: .init(mode: .baseline, coding: .huffman, isDifferential: false),
            1: .init(mode: .sequential, coding: .huffman, isDifferential: false),
            2: .init(mode: .progressive, coding: .huffman, isDifferential: false),
            3: .init(mode: .lossless, coding: .huffman, isDifferential: false),
            5: .init(mode: .sequential, coding: .huffman, isDifferential: true),
            6: .init(mode: .progressive, coding: .huffman, isDifferential: true),
            7: .init(mode: .lossless, coding: .huffman, isDifferential: true),
            9: .init(mode: .sequential, coding: .arithmetic, isDifferential: false),
            10: .init(mode: .progressive, coding: .arithmetic, isDifferential: false),
            11: .init(mode: .lossless, coding: .arithmetic, isDifferential: false),
            13: .init(mode: .sequential, coding: .arithmetic, isDifferential: true),
            14: .init(mode: .progressive, coding: .arithmetic, isDifferential: true),
            15: .init(mode: .lossless, coding: .arithmetic, isDifferential: true),
        ]
        for (n, process) in expected {
            #expect(ITU.T.T.`81`.Marker.startOfFrame(n)?.process == process)
        }
        #expect(ITU.T.T.`81`.Marker.startOfScan.process == nil)
    }

    @Test func `standalone markers are SOI, EOI, RSTm and TEM`() {
        let all = (1...0xFE).compactMap { ITU.T.T.`81`.Marker(rawValue: UInt8($0)) }
        #expect(all.filter(\.isStandalone).map(\.rawValue) == [0x01] + Array(0xD0...0xD9))
    }

    @Test func `every marker outside the numbered ones has its own symbol`() {
        let symbols: [(UInt8, String)] = [
            (0x01, "TEM"), (0xC4, "DHT"), (0xC8, "JPG"), (0xCC, "DAC"), (0xD8, "SOI"), (0xD9, "EOI"), (0xDA, "SOS"),
            (0xDB, "DQT"), (0xDC, "DNL"), (0xDD, "DRI"), (0xDE, "DHP"), (0xDF, "EXP"), (0xF0, "JPG0"),
            (0xFD, "JPG13"), (0xFE, "COM"), (0xBF, "RES"),
        ]
        for (code, symbol) in symbols {
            #expect(ITU.T.T.`81`.Marker(rawValue: code)?.description == symbol)
        }
    }

    @Test func `markers have the symbols of table B.1`() {
        #expect(ITU.T.T.`81`.Marker.startOfImage.description == "SOI")
        #expect(ITU.T.T.`81`.Marker.startOfFrame(15)?.description == "SOF15")
        #expect(ITU.T.T.`81`.Marker.restart(7)?.description == "RST7")
        #expect(ITU.T.T.`81`.Marker.application(15)?.description == "APP15")
        #expect(ITU.T.T.`81`.Marker(rawValue: 0xF3)?.description == "JPG3")
        #expect(ITU.T.T.`81`.Marker(rawValue: 0x02)?.description == "RES")
        #expect(ITU.T.T.`81`.Marker.restart(8) == nil && ITU.T.T.`81`.Marker.application(16) == nil)
        #expect(ITU.T.T.`81`.Marker(rawValue: 0x02)?.isReserved == true)
        #expect(ITU.T.T.`81`.Marker.extensions.isReserved && !ITU.T.T.`81`.Marker.comment.isReserved)
    }
}
