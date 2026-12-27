import ITU_T_T_81
import Testing

@Suite struct `ITU.T.T.81.Picture Tests` {

    static func smoothed(_ plane: ITU.T.T.`81`.Picture.Plane, width: Int, height: Int, down: Int) -> [Int] {
        let samples = plane.samples.map(Int.init)
        let bias = down == 1 ? (even: 4, odd: 8) : (even: 8, odd: 7)
        var output: [Int] = []
        for row in 0..<height {
            let line = row / down
            let near = down == 1 ? line : min(max(row % 2 == 0 ? line - 1 : line + 1, 0), plane.height - 1)
            let sums = (0..<plane.width).map { column in
                3 * samples[line * plane.width + column] + samples[near * plane.width + column]
            }
            for column in 0..<width {
                let place = column / 2
                let side = min(max(column % 2 == 0 ? place - 1 : place + 1, 0), plane.width - 1)
                output.append((3 * sums[place] + sums[side] + (column % 2 == 0 ? bias.even : bias.odd)) >> 4)
            }
        }
        return output
    }

    @Test(arguments: Reference.allCases)
    func `every sample is within one step of the output of libjpeg`(reference: Reference) throws {
        let picture = try ITU.T.T.`81`.Picture(decoding: reference.file)
        let output = reference.output
        let count = picture.planes.count

        #expect(output.count == picture.width * picture.height * count)
        for (index, plane) in picture.planes.enumerated() {
            let expected = stride(from: index, to: output.count, by: count).map { Int(output[$0]) }
            let down = Int((picture.height + plane.height - 1) / plane.height)
            let samples =
                plane.width == picture.width
                ? plane.samples.map(Int.init)
                : Self.smoothed(plane, width: picture.width, height: picture.height, down: down)
            let furthest = zip(samples, expected).map { abs($0 - $1) }.max()
            #expect(samples.count == expected.count)
            #expect(try #require(furthest) <= 1)
        }
    }

    @Test func `planes keep the size their sampling gives them`() throws {
        let wide = try ITU.T.T.`81`.Picture(decoding: Reference.wide.file)
        let quarter = try ITU.T.T.`81`.Picture(decoding: Reference.quarter.file)

        #expect(wide.planes.map(\.width) == [19, 10, 10])
        #expect(wide.planes.map(\.height) == [9, 9, 9])
        #expect(quarter.planes.map(\.width) == [35, 18, 18])
        #expect(quarter.planes.map(\.height) == [21, 11, 11])
        #expect(quarter.planes.map(\.component.identifier) == [1, 2, 3])
    }

    @Test func `the planes brought to one size repeat each sample`() throws {
        let picture = try ITU.T.T.`81`.Picture(decoding: Reference.quarter.file)
        let level = picture.level

        #expect(level.planes.allSatisfy { $0.width == 35 && $0.height == 21 && $0.samples.count == 35 * 21 })
        #expect(level.planes[0] == picture.planes[0])
        for place in 0..<(35 * 21) {
            let (row, column) = place.quotientAndRemainder(dividingBy: 35)
            let sample = picture.planes[1].samples[row * 11 / 21 * 18 + column * 18 / 35]
            #expect(level.planes[1].samples[place] == sample)
        }
    }

    @Test(arguments: [(2, 1), (1, 2)] as [(UInt8, UInt8)])
    func `a plane that is short on one edge only is stretched along it`(horizontal: UInt8, vertical: UInt8) throws {
        let picture = try `ITU.T.T.81.Encoding Tests`.picture(width: 5, height: 7, sampling: [(horizontal, vertical), (1, 1)])
        let plane = picture.planes[1]
        let expected = (0..<35).map { place in
            plane.samples[place / 5 * plane.height / 7 * plane.width + place % 5 * plane.width / 5]
        }

        #expect(plane.samples.count < 35)
        #expect(picture.level.planes[1].samples == expected)
    }

    @Test func `restart intervals change nothing of the picture`() throws {
        let plain = try ITU.T.T.`81`.Picture(decoding: Reference.quarter.file)
        let restarting = try ITU.T.T.`81`.Picture(decoding: Reference.restarting.file)

        #expect(Fixture.place(of: 0xD0, in: Reference.restarting.file) != nil)
        #expect(restarting.planes.map(\.width) == plain.planes.map(\.width))
    }
}

extension `ITU.T.T.81.Picture Tests` {
    static func extended(_ file: [UInt8]) throws -> [UInt8] {
        var file = file
        let place = try #require(Fixture.place(of: 0xC0, in: file))
        file[place + 1] = 0xC1
        file[place + 4] = 12
        return file
    }

    @Test func `twelve bits stand around their own middle`() throws {
        let eight = try ITU.T.T.`81`.Picture(decoding: Reference.grey.file)
        let twelve = try ITU.T.T.`81`.Picture(decoding: Self.extended(Reference.grey.file))

        #expect(twelve.precision == 12)
        for (low, high) in zip(eight.planes[0].samples, twelve.planes[0].samples) where (1...254).contains(low) {
            #expect(Int(high) - 2048 == Int(low) - 128)
        }
        #expect(twelve.planes[0].samples.contains { $0 > 255 })
    }

    @Test func `a height given after the first scan is read`() throws {
        var file = Reference.grey.file
        let place = try #require(Fixture.place(of: 0xC0, in: file))
        file[place + 5] = 0
        file[place + 6] = 0
        file.replaceSubrange((file.count - 2)..., with: Fixture.segment(0xDC, [0, 13]) + Fixture.endOfImage)

        #expect(try ITU.T.T.`81`.Picture(decoding: file) == ITU.T.T.`81`.Picture(decoding: Reference.grey.file))

        file.replaceSubrange((file.count - 8)..., with: Fixture.endOfImage)
        let end = try #require(Fixture.place(of: 0xD9, in: file))
        #expect(throws: ITU.T.T.`81`.Error.lines(offset: end + 1)) { try ITU.T.T.`81`.Picture(decoding: file) }
    }

    @Test func `the number of lines is found behind stuffed bytes and restart markers`() throws {
        let picture = try `ITU.T.T.81.Encoding Tests`.picture(width: 64, height: 48)
        let coefficients = try ITU.T.T.`81`.Coefficients(picture, quantization: `ITU.T.T.81.Encoding Tests`.quality(100))
        var file = try coefficients.encoded(ITU.T.T.`81`.Encoding(restart: ITU.T.T.`81`.Restart(interval: 1)))
        let place = try #require(Fixture.place(of: 0xC0, in: file))
        file.replaceSubrange((place + 5)...(place + 6), with: [0, 0])
        file.replaceSubrange((file.count - 2)..., with: Fixture.segment(0xDC, [0, 48]) + Fixture.endOfImage)
        file.insert(0xFF, at: try #require(Fixture.place(of: 0xD3, in: file)))

        #expect(Fixture.place(of: 0x00, in: file) != nil && Fixture.place(of: 0xD7, in: file) != nil)
        #expect(try ITU.T.T.`81`.Coefficients(decoding: file) == coefficients)
    }

    @Test func `a file without a scan and without a height misses the scan`() {
        let file = Fixture.startOfImage + Fixture.frame(0xC0, height: 0, width: 8, components: [(7, 0x11, 0)]) + Fixture.endOfImage

        #expect(throws: ITU.T.T.`81`.Error.missingScan(7)) { try ITU.T.T.`81`.Picture(decoding: file) }
    }

    @Test(arguments: [3, 5, 6, 7, 9, 10, 11, 13, 14, 15] as [UInt8])
    func `lossless hierarchical and arithmetic processes are named as unsupported`(code: UInt8) throws {
        let marker = try #require(ITU.T.T.`81`.Marker.startOfFrame(code))
        let file =
            Fixture.startOfImage
            + Fixture.frame(0xC0 + code, height: 8, width: 8, components: [(1, 0x11, 0)])
            + Fixture.scan([1]) + Fixture.endOfImage

        #expect(throws: ITU.T.T.`81`.Error.unsupported(marker, offset: 3)) { try ITU.T.T.`81`.Picture(decoding: file) }
    }

    @Test(arguments: [ITU.T.T.`81`.Marker.arithmeticConditioning, .hierarchicalProgression, .expandReference])
    func `their segments are named as unsupported too`(marker: ITU.T.T.`81`.Marker) {
        let file = Fixture.startOfImage + Fixture.segment(marker.rawValue, [0, 0]) + Fixture.endOfImage

        #expect(throws: ITU.T.T.`81`.Error.unsupported(marker, offset: 3)) { try ITU.T.T.`81`.Picture(decoding: file) }
    }
}

extension `ITU.T.T.81.Picture Tests` {
    @Test func `a small file cannot ask for more samples than the limit`() {
        let file =
            Fixture.startOfImage + Fixture.quantization
            + Fixture.frame(0xC0, height: 65_535, width: 65_535, components: [(1, 0x44, 0), (2, 0x44, 0)])
            + Fixture.huffman + Fixture.scan([1]) + Fixture.endOfImage

        #expect(throws: ITU.T.T.`81`.Error.size(65_536 * 65_536 * 2)) { try ITU.T.T.`81`.Picture(decoding: file) }
        #expect(throws: ITU.T.T.`81`.Error.size(24 * 16)) { try ITU.T.T.`81`.Picture(decoding: Reference.grey.file, limit: 383) }
        #expect(throws: Never.self) { try ITU.T.T.`81`.Picture(decoding: Reference.grey.file, limit: 384) }
    }

    @Test func `a table a scan names and a scan a component needs must be there`() throws {
        let frame = Fixture.frame(0xC0, height: 8, width: 8, components: [(1, 0x11, 0), (2, 0x11, 0)])
        let bare = Fixture.startOfImage + frame + Fixture.scan([1]) + Fixture.endOfImage
        let quantized = Fixture.startOfImage + Fixture.quantization + frame + Fixture.scan([1]) + Fixture.endOfImage
        let direct = Fixture.segment(0xC4, [0x00, 1] + [UInt8](repeating: 0, count: 15) + [0])
        let alternating = Fixture.segment(0xC4, [0x10, 1] + [UInt8](repeating: 0, count: 15) + [0])
        let half =
            Fixture.startOfImage + Fixture.quantization + frame + direct + alternating + Fixture.scan([1])
            + [0x3F] + Fixture.endOfImage

        #expect(throws: ITU.T.T.`81`.Error.missingTable(0, offset: bare.count - 11)) { try ITU.T.T.`81`.Picture(decoding: bare) }
        #expect(throws: ITU.T.T.`81`.Error.missingTable(0, offset: quantized.count - 11)) { try ITU.T.T.`81`.Picture(decoding: quantized) }
        #expect(throws: ITU.T.T.`81`.Error.missingScan(2)) { try ITU.T.T.`81`.Picture(decoding: half) }

        let whole = [UInt8](half.prefix(half.count - 2)) + Fixture.scan([2]) + [0x3F] + Fixture.endOfImage
        #expect(try ITU.T.T.`81`.Picture(decoding: whole).planes.map(\.samples) == [[UInt16]](repeating: .init(repeating: 128, count: 64), count: 2))
    }

    @Test func `a restart marker that is missing or out of turn is refused`() throws {
        var file = Reference.restarting.file
        let place = try #require(Fixture.place(of: 0xD1, in: file))
        file[place + 1] = 0xD3

        #expect(throws: ITU.T.T.`81`.Error.restart(1, offset: place)) { try ITU.T.T.`81`.Picture(decoding: file) }
    }

    @Test(arguments: Reference.allCases)
    func `a file cut anywhere is refused`(reference: Reference) {
        let file = reference.file
        for length in stride(from: 0, to: file.count, by: file.count > 1000 ? 3 : 1) {
            #expect(throws: ITU.T.T.`81`.Error.self) { try ITU.T.T.`81`.Picture(decoding: file.prefix(length)) }
        }
    }

    @Test(arguments: Reference.allCases)
    func `bytes changed at random give a picture or an error`(reference: Reference) {
        let file = reference.file
        var state: UInt64 = 0x9E37_79B9_7F4A_7C15
        func next(_ bound: Int) -> Int {
            state ^= state << 13
            state ^= state >> 7
            state ^= state << 17
            return Int(state % UInt64(bound))
        }
        var (pictures, errors) = (0, 0)
        for _ in 0..<300 {
            var damaged = file
            for _ in 0...next(3) { damaged[next(file.count)] = UInt8(next(256)) }
            do throws(ITU.T.T.`81`.Error) {
                let picture = try ITU.T.T.`81`.Picture(decoding: damaged, limit: 65_536)
                pictures += picture.level.planes.isEmpty ? 0 : 1
            } catch {
                errors += 1
            }
        }
        #expect(pictures + errors == 300)
        #expect(errors > 0)
    }
}

extension `ITU.T.T.81.Picture Tests` {
    static let codes = [UInt8](repeating: 0, count: 15)

    static let empty =
        Fixture.quantization + Fixture.segment(0xC4, [0x00, 1] + codes + [0]) + Fixture.segment(0xC4, [0x10, 1] + codes + [0])

    static func grey(_ components: [(UInt8, UInt8, UInt8)] = [(1, 0x11, 0)], side: UInt16 = 8) -> [UInt8] {
        Fixture.startOfImage + empty + Fixture.frame(0xC0, height: side, width: side, components: components)
    }

    @Test func `fill bytes before a restart marker and before the number of lines are skipped`() throws {
        var restarting = Reference.restarting.file
        restarting.insert(0xFF, at: try #require(Fixture.place(of: 0xD1, in: restarting)))
        #expect(try ITU.T.T.`81`.Picture(decoding: restarting) == ITU.T.T.`81`.Picture(decoding: Reference.restarting.file))

        let frame = Fixture.frame(0xC0, height: 0, width: 8, components: [(1, 0x11, 0)])
        let file =
            Fixture.startOfImage + Self.empty + frame + Fixture.scan([1]) + [0x3F, 0xFF]
            + Fixture.segment(0xDC, [0, 5]) + Fixture.endOfImage
        #expect(try ITU.T.T.`81`.Picture(decoding: file).height == 5)
    }

    @Test func `a number of lines that contradicts the frame is refused`() {
        let start = Self.grey() + Fixture.scan([1]) + [0x3F]

        #expect(throws: Never.self) { try ITU.T.T.`81`.Picture(decoding: start + Fixture.segment(0xDC, [0, 8]) + Fixture.endOfImage) }
        #expect(throws: ITU.T.T.`81`.Error.lines(offset: start.count + 1)) {
            try ITU.T.T.`81`.Picture(decoding: start + Fixture.segment(0xDC, [0, 9]) + Fixture.endOfImage)
        }
    }

    @Test func `after a scan a frame header and arithmetic coding are still refused`() throws {
        let start = Self.grey() + Fixture.scan([1]) + [0x3F]
        let frame = Fixture.frame(0xC0, height: 8, width: 8, components: [(1, 0x11, 0)])
        let first = try #require(ITU.T.T.`81`.Marker.startOfFrame(0))

        #expect(throws: ITU.T.T.`81`.Error.unexpectedMarker(first, offset: start.count + 1)) {
            try ITU.T.T.`81`.Picture(decoding: start + frame + Fixture.endOfImage)
        }
        #expect(throws: ITU.T.T.`81`.Error.unsupported(.arithmeticConditioning, offset: start.count + 1)) {
            try ITU.T.T.`81`.Picture(decoding: start + Fixture.segment(0xCC, [0, 0]) + Fixture.endOfImage)
        }
    }

    @Test func `a sequential component is scanned once and only if the frame has it`() {
        let start = Self.grey()
        let once = start + Fixture.scan([1]) + [0x3F]

        #expect(throws: ITU.T.T.`81`.Error.scan(offset: start.count + 1)) {
            try ITU.T.T.`81`.Picture(decoding: start + Fixture.scan([9]) + [0x3F] + Fixture.endOfImage)
        }
        #expect(throws: ITU.T.T.`81`.Error.scan(offset: once.count + 1)) {
            try ITU.T.T.`81`.Picture(decoding: once + Fixture.scan([1]) + [0x3F] + Fixture.endOfImage)
        }
        #expect(throws: ITU.T.T.`81`.Error.scan(offset: start.count + 1)) {
            try ITU.T.T.`81`.Picture(decoding: start + Fixture.scan([1], spectral: (0, 62)) + [0x3F] + Fixture.endOfImage)
        }
    }

    @Test func `an interleaved unit holds at most ten blocks`() throws {
        let ten = Self.grey([(1, 0x22, 0), (2, 0x22, 0), (3, 0x12, 0)], side: 16)
        let eleven = Self.grey([(1, 0x22, 0), (2, 0x22, 0), (3, 0x31, 0)], side: 16)
        let data: [UInt8] = [0x00, 0x00, 0x0F]

        let picture = try ITU.T.T.`81`.Picture(decoding: ten + Fixture.scan([1, 2, 3]) + data + Fixture.endOfImage)
        #expect(picture.planes.map(\.width) == [16, 16, 8])
        #expect(picture.planes.allSatisfy { $0.height == 16 && $0.samples.allSatisfy { $0 == 128 } })
        #expect(throws: ITU.T.T.`81`.Error.scan(offset: eleven.count + 1)) {
            try ITU.T.T.`81`.Picture(decoding: eleven + Fixture.scan([1, 2, 3]) + data + Fixture.endOfImage)
        }
    }

    @Test func `whole bytes left over after a scan are refused`() {
        let start = Self.grey() + Fixture.scan([1]) + [0x3F]

        #expect(throws: ITU.T.T.`81`.Error.expectedMarker(offset: start.count)) {
            try ITU.T.T.`81`.Picture(decoding: start + [0x3F] + Fixture.endOfImage)
        }
    }
}

extension `ITU.T.T.81.Picture Tests` {
    static func table(_ head: UInt8, _ symbol: UInt8) -> [UInt8] {
        Fixture.segment(0xC4, [head, 1] + codes + [symbol])
    }

    static func scan(_ first: UInt8, _ last: UInt8, _ bits: UInt8) -> [UInt8] {
        Fixture.segment(0xDA, [1, 1, 0x00, first, last, bits])
    }

    static let progressive =
        Fixture.startOfImage + empty + Fixture.frame(0xC2, height: 8, width: 8, components: [(1, 0x11, 0)])

    @Test func `a component is first scanned for its mean`() {
        let file = Self.progressive + Self.scan(1, 63, 0) + [0x7F] + Fixture.endOfImage

        #expect(throws: ITU.T.T.`81`.Error.scan(offset: Self.progressive.count + 1)) {
            try ITU.T.T.`81`.Picture(decoding: file)
        }
    }

    @Test func `a refinement that runs past its band is refused`() {
        let start =
            Self.progressive + Self.scan(0, 0, 0) + [0x7F] + Self.scan(1, 63, 0x01) + [0x7F] + Self.table(0x10, 0xF1)
            + Self.scan(1, 63, 0x10)

        #expect(throws: ITU.T.T.`81`.Error.code(offset: start.count + 1)) {
            try ITU.T.T.`81`.Picture(decoding: start + [0x55] + Fixture.endOfImage)
        }
    }

    @Test func `a mean differs by at most fifteen bits`() throws {
        let frame = Fixture.frame(0xC1, precision: 12, height: 8, width: 8, components: [(1, 0x11, 0)])
        let data: [UInt8] = [0x40, 0x00, 0x7F]
        func start(_ length: UInt8) -> [UInt8] {
            Fixture.startOfImage + Self.empty + Self.table(0x00, length) + frame + Fixture.scan([1])
        }

        let coefficients = try ITU.T.T.`81`.Coefficients(decoding: start(15) + data + Fixture.endOfImage)
        #expect(coefficients.planes[0].values[0] == 16_384)
        #expect(throws: ITU.T.T.`81`.Error.code(offset: start(16).count + 3)) {
            try ITU.T.T.`81`.Coefficients(decoding: start(16) + data + Fixture.endOfImage)
        }
    }

    @Test func `sixteen bits that are no code are refused as such`() {
        let start = Self.grey() + Fixture.scan([1])

        #expect(throws: ITU.T.T.`81`.Error.code(offset: start.count + 4)) {
            try ITU.T.T.`81`.Picture(decoding: start + [0xFF, 0x00, 0xFF, 0x00] + Fixture.endOfImage)
        }
    }

    @Test func `one whole byte left over before a marker is refused`() throws {
        let frame = Fixture.frame(0xC0, height: 8, width: 16, components: [(1, 0x11, 0)])
        let start = Fixture.startOfImage + Self.empty + Self.table(0x00, 6) + Fixture.segment(0xDD, [0, 1]) + frame + Fixture.scan([1])

        #expect(throws: Never.self) {
            try ITU.T.T.`81`.Picture(decoding: start + [0x40, 0xFF, 0xD0, 0x40] + Fixture.endOfImage)
        }
        #expect(throws: ITU.T.T.`81`.Error.restart(0, offset: start.count + 1)) {
            try ITU.T.T.`81`.Picture(decoding: start + [0x40, 0x3F, 0xFF, 0xD0, 0x40] + Fixture.endOfImage)
        }
        #expect(throws: ITU.T.T.`81`.Error.expectedMarker(offset: start.count + 4)) {
            try ITU.T.T.`81`.Picture(decoding: start + [0x40, 0xFF, 0xD0, 0x40, 0x3F] + Fixture.endOfImage)
        }
    }
}
