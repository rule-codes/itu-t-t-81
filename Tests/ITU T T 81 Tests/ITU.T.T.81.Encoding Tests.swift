import ITU_T_T_81
import Testing

@Suite struct `ITU.T.T.81.Encoding Tests` {

    static func components(_ sampling: [(UInt8, UInt8)]) throws -> [ITU.T.T.`81`.Frame.Component] {
        try sampling.enumerated().map { place, factors in
            try ITU.T.T.`81`.Frame.Component(
                identifier: UInt8(place + 1),
                horizontal: factors.0,
                vertical: factors.1,
                quantizationTable: place == 0 ? 0 : 1
            )
        }
    }

    static func picture(
        width: Int,
        height: Int,
        precision: UInt8 = 8,
        sampling: [(UInt8, UInt8)] = [(1, 1)]
    ) throws -> ITU.T.T.`81`.Picture {
        let planes = try (0..<sampling.count).map { index in
            ITU.T.T.`81`.Picture.Plane(
                component: try ITU.T.T.`81`.Frame.Component(identifier: UInt8(index + 1)),
                width: Cardinal(UInt(width)),
                height: Cardinal(UInt(height)),
                samples: (0..<(width * height)).map { place in
                    let (row, column) = place.quotientAndRemainder(dividingBy: width)
                    let wave = (column * column / 5 + row * (3 + index) + row * column / 7) % 256
                    return UInt16(wave) << UInt16(precision - 8)
                }
            )
        }
        return try ITU.T.T.`81`.Picture(
            precision: precision,
            width: Cardinal(UInt(width)),
            height: Cardinal(UInt(height)),
            planes: planes
        )
        .sampled(try components(sampling))
    }

    static func quality(_ value: UInt8) throws -> [ITU.T.T.`81`.Quantization] {
        let quality = try #require(ITU.T.T.`81`.Quantization.Quality(rawValue: value))
        return [ITU.T.T.`81`.Quantization.luminance, .chrominance].map { $0.scaled(to: quality) }
    }

    static func processes(for coefficients: ITU.T.T.`81`.Coefficients) -> [ITU.T.T.`81`.Encoding.Process] {
        let script = ITU.T.T.`81`.Scan.Header.script(for: coefficients.planes.map(\.component))
        return [.sequential(.example), .sequential(.fitted), .progressive(script)]
    }

    static let samplings: [[(UInt8, UInt8)]] = [
        [(1, 1)], [(2, 2)], [(1, 1), (1, 1), (1, 1)], [(2, 1), (1, 1), (1, 1)], [(1, 2), (1, 1), (1, 1)],
        [(2, 2), (1, 1), (1, 1)], [(4, 1), (1, 1), (1, 1)], [(3, 1), (2, 1), (1, 1)], [(2, 2), (2, 2), (2, 2)],
        [(1, 1), (1, 1), (1, 1), (1, 1)], [(1, 1), (1, 1), (1, 1), (1, 1), (1, 1)],
    ]

    @Test(arguments: samplings.indices, [(1, 1), (17, 1), (1, 17), (16, 16), (35, 21)])
    func `every size and sampling is read back to the same coefficients`(index: Int, size: (Int, Int)) throws {
        let sampling = Self.samplings[index]
        let picture = try Self.picture(width: size.0, height: size.1, sampling: sampling)
        let coefficients = try ITU.T.T.`81`.Coefficients(picture, quantization: Self.quality(90))
        for process in Self.processes(for: coefficients).prefix(sampling.count > 4 ? 2 : 3) {
            for restart in [nil, ITU.T.T.`81`.Restart(interval: 1), ITU.T.T.`81`.Restart(interval: 3)] {
                let file = try coefficients.encoded(ITU.T.T.`81`.Encoding(process, restart: restart))
                #expect(try ITU.T.T.`81`.Coefficients(decoding: file) == coefficients)
            }
        }
    }

    @Test(arguments: Reference.allCases)
    func `a file of libjpeg keeps its coefficients in every form`(reference: Reference) throws {
        let coefficients = try ITU.T.T.`81`.Coefficients(decoding: reference.file)
        for process in Self.processes(for: coefficients) {
            let file = try coefficients.encoded(ITU.T.T.`81`.Encoding(process, restart: ITU.T.T.`81`.Restart(interval: 2)))
            #expect(try ITU.T.T.`81`.Coefficients(decoding: file) == coefficients)
            #expect(try ITU.T.T.`81`.Picture(decoding: file) == ITU.T.T.`81`.Picture(decoding: reference.file))
        }
    }

    @Test func `the bytes are those that libjpeg was seen to read`() throws {
        let quarter = try ITU.T.T.`81`.Coefficients(decoding: Reference.quarter.file)
        let grey = try ITU.T.T.`81`.Coefficients(decoding: Reference.grey.file)

        #expect(try quarter.encoded(ITU.T.T.`81`.Encoding(restart: ITU.T.T.`81`.Restart(interval: 2))) == Written.restarting)
        #expect(try quarter.encoded(ITU.T.T.`81`.Encoding(Self.processes(for: quarter)[2])) == Written.progressive)
        #expect(try grey.encoded(ITU.T.T.`81`.Encoding(.sequential(.example))) == Written.example)
    }

    @Test(arguments: samplings.indices)
    func `tables made for the picture are never larger than the example ones`(index: Int) throws {
        for size in [1, 8, 40] {
            for quality in [10, 50, 100] as [UInt8] {
                let picture = try Self.picture(width: size, height: size, sampling: Self.samplings[index])
                let coefficients = try ITU.T.T.`81`.Coefficients(picture, quantization: Self.quality(quality))
                let example = try coefficients.encoded(ITU.T.T.`81`.Encoding(.sequential(.example)))
                let fitted = try coefficients.encoded(ITU.T.T.`81`.Encoding(.sequential(.fitted)))
                #expect(fitted.count <= example.count)
            }
        }
    }

    @Test func `the quality orders the size and the error`() throws {
        let picture = try Self.picture(width: 64, height: 48)
        let results = try ([5, 25, 50, 75, 95, 100] as [UInt8]).map { quality in
            let coefficients = try ITU.T.T.`81`.Coefficients(picture, quantization: Self.quality(quality))
            let error = zip(coefficients.picture.planes[0].samples, picture.planes[0].samples)
                .reduce(0) { $0 + (Int($1.0) - Int($1.1)) * (Int($1.0) - Int($1.1)) }
            return (size: try coefficients.encoded().count, error: error)
        }

        for (lower, higher) in zip(results, results.dropFirst()) {
            #expect(lower.size < higher.size)
            #expect(lower.error > higher.error)
        }
        #expect(try #require(results.last).error <= picture.planes[0].samples.count)
    }

    @Test func `twelve bits are written as extended and as progressive`() throws {
        let picture = try Self.picture(width: 19, height: 9, precision: 12)
        let ones = try ITU.T.T.`81`.Quantization(destination: 0, steps: [UInt16](repeating: 1, count: 64))
        let coefficients = try ITU.T.T.`81`.Coefficients(picture, quantization: [ones])
        for (process, marker) in zip(Self.processes(for: coefficients).dropFirst(), [0xC1, 0xC2] as [UInt8]) {
            let file = try coefficients.encoded(ITU.T.T.`81`.Encoding(process))
            #expect(Fixture.place(of: marker, in: file) != nil)
            #expect(try ITU.T.T.`81`.Coefficients(decoding: file) == coefficients)
        }
        #expect(throws: ITU.T.T.`81`.Encoding.Error.entropy(.dc, 0)) {
            try coefficients.encoded(ITU.T.T.`81`.Encoding(.sequential(.example)))
        }
        #expect(zip(coefficients.picture.planes[0].samples, picture.planes[0].samples).allSatisfy { abs(Int($0) - Int($1)) <= 2 })
    }

    @Test func `segments are kept in front and others are refused`() throws {
        let coefficients = try ITU.T.T.`81`.Coefficients(decoding: Reference.grey.file)
        let kept = try ITU.T.T.`81`.Structure(parsing: Reference.grey.file).segments.filter { $0.marker.application != nil }
        let comment = try ITU.T.T.`81`.Segment(.comment, parameters: Array("made here".utf8))
        let file = try coefficients.encoded(ITU.T.T.`81`.Encoding(segments: kept + [comment]))
        let segments = try ITU.T.T.`81`.Structure(parsing: file).segments

        #expect(kept.count == 1)
        #expect(segments[1...2].map(\.parameters) == [kept[0].parameters, comment.parameters])
        #expect(throws: ITU.T.T.`81`.Encoding.Error.segment(.huffmanTables)) {
            try coefficients.encoded(ITU.T.T.`81`.Encoding(segments: [ITU.T.T.`81`.Segment(.huffmanTables)]))
        }
    }

    @Test func `a restart interval of zero writes none`() throws {
        let coefficients = try ITU.T.T.`81`.Coefficients(decoding: Reference.quarter.file)

        #expect(try coefficients.encoded(ITU.T.T.`81`.Encoding(restart: ITU.T.T.`81`.Restart(interval: 0))) == coefficients.encoded())
        #expect(Fixture.place(of: 0xD0, in: try coefficients.encoded()) == nil)
    }
}

extension `ITU.T.T.81.Encoding Tests` {
    static func scan(_ band: (UInt8, UInt8), _ high: UInt8, _ low: UInt8, of identifiers: [UInt8] = [1]) throws -> ITU.T.T.`81`.Scan.Header {
        let components = identifiers.map { ITU.T.T.`81`.Scan.Component(identifier: $0, dc: 0, ac: 0) }
        return try #require(ITU.T.T.`81`.Scan.Header(components: components, first: band.0, last: band.1, high: high, low: low))
    }

    @Test func `a script of the caller is followed`() throws {
        let coefficients = try ITU.T.T.`81`.Coefficients(Self.picture(width: 35, height: 21), quantization: Self.quality(95))
        let script = try [
            Self.scan((0, 0), 0, 0), Self.scan((1, 20), 0, 3), Self.scan((21, 63), 0, 0), Self.scan((1, 20), 3, 2),
            Self.scan((1, 9), 2, 1), Self.scan((10, 20), 2, 1), Self.scan((1, 20), 1, 0),
        ]
        let file = try coefficients.encoded(ITU.T.T.`81`.Encoding(.progressive(script)))

        #expect(try ITU.T.T.`81`.Coefficients(decoding: file) == coefficients)
        #expect(file.indices.dropLast().count { file[$0] == 0xFF && file[$0 + 1] == 0xDA } == script.count)
    }

    @Test func `a script that loses or repeats something is refused at its scan`() throws {
        let coefficients = try ITU.T.T.`81`.Coefficients(Self.picture(width: 8, height: 8), quantization: Self.quality(95))
        let start = try Self.scan((0, 0), 0, 0)
        let rest = try Self.scan((1, 63), 0, 0)
        let cases: [([ITU.T.T.`81`.Scan.Header], Int)] = try [
            ([], 0),
            ([start], 1),
            ([rest, start], 0),
            ([start, rest, rest], 2),
            ([start, Self.scan((1, 63), 0, 1)], 2),
            ([start, Self.scan((1, 63), 0, 2), Self.scan((1, 63), 1, 0)], 2),
            ([start, Self.scan((1, 63), 1, 0)], 1),
            ([Self.scan((0, 63), 0, 0)], 0),
            ([Self.scan((0, 0), 0, 0, of: [9])], 0),
        ]
        for (script, place) in cases {
            #expect(throws: ITU.T.T.`81`.Encoding.Error.script(place)) {
                try coefficients.encoded(ITU.T.T.`81`.Encoding(.progressive(script)))
            }
        }
    }

    @Test func `components stand in a scan in the order of the frame`() throws {
        let picture = try Self.picture(width: 8, height: 8, sampling: [(1, 1), (1, 1)])
        let coefficients = try ITU.T.T.`81`.Coefficients(picture, quantization: Self.quality(95))
        let rest = try [1, 2].map { try Self.scan((1, 63), 0, 0, of: [$0]) }

        #expect(throws: Never.self) {
            try coefficients.encoded(ITU.T.T.`81`.Encoding(.progressive([Self.scan((0, 0), 0, 0, of: [1, 2])] + rest)))
        }
        #expect(throws: ITU.T.T.`81`.Encoding.Error.script(0)) {
            try coefficients.encoded(ITU.T.T.`81`.Encoding(.progressive([Self.scan((0, 0), 0, 0, of: [2, 1])] + rest)))
        }
    }

    @Test func `a scan of a script holds at most ten blocks a unit`() throws {
        func written(_ sampling: [(UInt8, UInt8)]) throws -> [UInt8] {
            let picture = try Self.picture(width: 32, height: 16, sampling: sampling)
            let coefficients = try ITU.T.T.`81`.Coefficients(picture, quantization: Self.quality(95))
            let rest = try [1, 2].map { try Self.scan((1, 63), 0, 0, of: [$0]) }
            return try coefficients.encoded(
                ITU.T.T.`81`.Encoding(.progressive([Self.scan((0, 0), 0, 0, of: [1, 2])] + rest))
            )
        }

        #expect(throws: Never.self) { try written([(4, 2), (2, 1)]) }
        #expect(throws: ITU.T.T.`81`.Encoding.Error.script(0)) { try written([(4, 2), (3, 1)]) }
    }

    @Test func `a component named twice in a scan is refused`() throws {
        let coefficients = try ITU.T.T.`81`.Coefficients(Self.picture(width: 8, height: 8), quantization: Self.quality(95))
        let component = coefficients.planes[0].component
        let script = ITU.T.T.`81`.Scan.Header.script(for: [component, component])

        #expect(throws: ITU.T.T.`81`.Encoding.Error.script(0)) {
            try coefficients.encoded(ITU.T.T.`81`.Encoding(.progressive(script)))
        }
    }

    @Test func `a script for no components has no scans`() throws {
        let coefficients = try ITU.T.T.`81`.Coefficients(Self.picture(width: 8, height: 8), quantization: Self.quality(95))
        let script = ITU.T.T.`81`.Scan.Header.script(for: coefficients.planes.map(\.component))
        let none = ITU.T.T.`81`.Scan.Header.script(for: [])

        #expect(none.isEmpty)
        #expect(
            try coefficients.encoded(ITU.T.T.`81`.Encoding(.progressive(script + none)))
                == coefficients.encoded(ITU.T.T.`81`.Encoding(.progressive(script)))
        )
    }

    @Test(arguments: [(65_535, 1), (1, 65_535)])
    func `the longest edges are sampled written and read back`(width: Int, height: Int) throws {
        for sampling in [[(1, 1)], [(4, 1), (1, 4)], [(3, 3), (1, 1)]] as [[(UInt8, UInt8)]] {
            let picture = try Self.picture(width: width, height: height, sampling: sampling)
            let coefficients = try ITU.T.T.`81`.Coefficients(picture, quantization: Self.quality(90))
            for process in Self.processes(for: coefficients) {
                let file = try coefficients.encoded(ITU.T.T.`81`.Encoding(process, restart: ITU.T.T.`81`.Restart(interval: 5)))
                #expect(try ITU.T.T.`81`.Coefficients(decoding: file) == coefficients)
            }
            for (level, plane) in zip(picture.level.planes, picture.planes) {
                let expected = (0..<65_535).map { plane.samples[$0 * plane.samples.count / 65_535] }
                #expect(level.samples == expected)
            }
        }
    }

    @Test func `a long run of empty blocks is counted in one code`() throws {
        let plane = ITU.T.T.`81`.Picture.Plane(
            component: try ITU.T.T.`81`.Frame.Component(identifier: 1),
            width: 1600,
            height: 1320,
            samples: [UInt16](repeating: 77, count: 1600 * 1320)
        )
        let picture = try ITU.T.T.`81`.Picture(precision: 8, width: 1600, height: 1320, planes: [plane])
        let coefficients = try ITU.T.T.`81`.Coefficients(picture, quantization: [.luminance])
        let whole = try [Self.scan((0, 0), 0, 0), Self.scan((1, 63), 0, 0)]
        let refined = try [Self.scan((0, 0), 0, 0), Self.scan((1, 63), 0, 1), Self.scan((1, 63), 1, 0)]

        #expect(coefficients.planes[0].columns * coefficients.planes[0].rows > 0x7FFF)
        for script in [whole, refined] {
            let file = try coefficients.encoded(ITU.T.T.`81`.Encoding(.progressive(script)))
            #expect(try ITU.T.T.`81`.Coefficients(decoding: file) == coefficients)
        }
    }

    @Test func `a progressive picture has at most four components`() throws {
        let picture = try Self.picture(width: 8, height: 8, sampling: Self.samplings[10])
        let coefficients = try ITU.T.T.`81`.Coefficients(picture, quantization: Self.quality(90))

        #expect(throws: ITU.T.T.`81`.Encoding.Error.frame(.components(5))) {
            try coefficients.encoded(ITU.T.T.`81`.Encoding(Self.processes(for: coefficients)[2]))
        }
    }

    @Test func `a quantization table must be there fit the precision and be one per destination`() throws {
        let picture = try Self.picture(width: 8, height: 8, sampling: [(1, 1), (1, 1)])
        let wide = try ITU.T.T.`81`.Quantization(destination: 1, steps: [UInt16](repeating: 256, count: 64))

        #expect(throws: ITU.T.T.`81`.Encoding.Error.quantization(2)) { try ITU.T.T.`81`.Coefficients(picture, quantization: [.luminance]) }
        #expect(throws: ITU.T.T.`81`.Encoding.Error.quantization(2)) {
            try ITU.T.T.`81`.Coefficients(picture, quantization: [.luminance, wide]).encoded()
        }
    }

    @Test func `components whose table changed between their scans cannot share it again`() throws {
        let start = `ITU.T.T.81.Picture Tests`.grey([(1, 0x11, 0), (2, 0x11, 0)])
        let table = Fixture.segment(0xDB, [0x00] + [UInt8](repeating: 2, count: 64))
        let file = start + Fixture.scan([1]) + [0x3F] + table + Fixture.scan([2]) + [0x3F] + Fixture.endOfImage
        let coefficients = try ITU.T.T.`81`.Coefficients(decoding: file)

        #expect(coefficients.planes.map(\.steps) == [1, 2].map { [UInt16](repeating: $0, count: 64) })
        #expect(throws: ITU.T.T.`81`.Encoding.Error.quantization(2)) { try coefficients.encoded() }
    }

    @Test func `a coefficient too large for eight bits is refused`() throws {
        var file = try ITU.T.T.`81`.Coefficients(
            Self.picture(width: 8, height: 8, precision: 12),
            quantization: [ITU.T.T.`81`.Quantization(destination: 0, steps: [UInt16](repeating: 1, count: 64))]
        ).encoded()
        let place = try #require(Fixture.place(of: 0xC1, in: file))
        file[place + 4] = 8
        let coefficients = try ITU.T.T.`81`.Coefficients(decoding: file)

        #expect(throws: ITU.T.T.`81`.Encoding.Error.coefficient(1)) { try coefficients.encoded() }
    }
}
