import ITU_T_T_81
import Testing

@Suite struct `ITU.T.T.81.Coefficients Tests` {
    typealias Encoding = `ITU.T.T.81.Encoding Tests`

    static func turned(_ plane: ITU.T.T.`81`.Picture.Plane, _ turn: ITU.T.T.`81`.Coefficients.Turn) -> [UInt16] {
        let (width, height) = (plane.width, plane.height)
        let (across, down) = turn == .half ? (width, height) : (height, width)
        return (0..<(across * down)).map { place in
            let (row, column) = place.quotientAndRemainder(dividingBy: across)
            return switch turn {
            case .right: plane.samples[(height - 1 - column) * width + row]
            case .half: plane.samples[(height - 1 - row) * width + width - 1 - column]
            case .left: plane.samples[column * width + width - 1 - row]
            }
        }
    }

    @Test(arguments: ITU.T.T.`81`.Coefficients.Turn.allCases, [0, 2, 3, 4, 5, 6, 7])
    func `a quarter turn moves the samples and nothing else`(turn: ITU.T.T.`81`.Coefficients.Turn, index: Int) throws {
        let picture = try Encoding.picture(width: 96, height: 48, sampling: Encoding.samplings[index])
        let coefficients = try ITU.T.T.`81`.Coefficients(picture, quantization: Encoding.quality(90))
        let turned = try coefficients.turned(turn)
        let file = try turned.encoded()

        #expect(turned.width == (turn == .half ? 96 : 48))
        #expect(try ITU.T.T.`81`.Coefficients(decoding: file) == turned)
        for (before, after) in zip(coefficients.picture.planes, turned.picture.planes) {
            let furthest = zip(Self.turned(before, turn), after.samples).map { abs(Int($0) - Int($1)) }.max()
            #expect(try #require(furthest) <= 1)
        }
    }

    @Test func `turns add up without loss`() throws {
        let picture = try Encoding.picture(width: 32, height: 16, sampling: [(2, 1), (1, 1), (1, 1)])
        let coefficients = try ITU.T.T.`81`.Coefficients(picture, quantization: Encoding.quality(80))

        #expect(try coefficients.turned(.right).turned(.left) == coefficients)
        #expect(try coefficients.turned(.right).turned(.right) == coefficients.turned(.half))
        #expect(try coefficients.turned(.half).turned(.half) == coefficients)
        #expect(try coefficients.turned(.half) != coefficients)
    }

    @Test func `a turn needs whole blocks only on the edge it moves`() throws {
        let tall = try ITU.T.T.`81`.Coefficients(Encoding.picture(width: 13, height: 16), quantization: [.luminance])
        let wide = try ITU.T.T.`81`.Coefficients(Encoding.picture(width: 16, height: 13), quantization: [.luminance])
        let quarter = try ITU.T.T.`81`.Coefficients(
            Encoding.picture(width: 24, height: 24, sampling: [(2, 2), (1, 1), (1, 1)]),
            quantization: [.luminance, .chrominance]
        )

        #expect(try tall.turned(.right).width == 16)
        #expect(try wide.turned(.left).height == 16)
        #expect(throws: ITU.T.T.`81`.Encoding.Error.turn(1)) { try tall.turned(.left) }
        #expect(throws: ITU.T.T.`81`.Encoding.Error.turn(1)) { try tall.turned(.half) }
        #expect(throws: ITU.T.T.`81`.Encoding.Error.turn(1)) { try wide.turned(.right) }
        #expect(throws: ITU.T.T.`81`.Encoding.Error.turn(2)) { try quarter.turned(.right) }
    }

    @Test func `of two tables for one destination the first is used`() throws {
        let picture = try Encoding.picture(width: 8, height: 8, sampling: [(1, 1)])
        let other = try ITU.T.T.`81`.Quantization(destination: 0, steps: [UInt16](repeating: 2, count: 64))
        let first = try ITU.T.T.`81`.Coefficients(picture, quantization: [.luminance])
        let both = try ITU.T.T.`81`.Coefficients(picture, quantization: [.luminance, other])
        let reversed = try ITU.T.T.`81`.Coefficients(picture, quantization: [other, .luminance])

        #expect(both == first)
        #expect(reversed != first)
    }

    @Test func `planes are averaged down to their sampling`() throws {
        let components = try Encoding.components([(2, 2), (1, 1)])
        let samples: [UInt16] = [10, 20, 31, 30, 41, 50, 7, 9, 100]
        let planes = try [1, 2].map { identifier in
            ITU.T.T.`81`.Picture.Plane(component: try ITU.T.T.`81`.Frame.Component(identifier: identifier), width: 3, height: 3, samples: samples)
        }
        let picture = try ITU.T.T.`81`.Picture(precision: 8, width: 3, height: 3, planes: planes).sampled(components)

        #expect(picture.planes[0].samples == samples)
        #expect(picture.planes[1].samples == [25, 41, 8, 100])
        #expect(picture.planes.map(\.component) == components)
        #expect(throws: ITU.T.T.`81`.Picture.Error.components) { try picture.sampled([components[0]]) }
    }

    @Test func `a picture that contradicts itself is refused`() throws {
        let component = try ITU.T.T.`81`.Frame.Component(identifier: 7)
        func picture(_ precision: UInt8 = 8, _ width: Cardinal = 2, _ samples: [UInt16] = [1, 2], count: Int = 1) throws(ITU.T.T.`81`.Picture.Error) {
            let plane = ITU.T.T.`81`.Picture.Plane(component: component, width: 2, height: 1, samples: samples)
            _ = try ITU.T.T.`81`.Picture(precision: precision, width: width, height: 1, planes: .init(repeating: plane, count: count))
        }

        #expect(throws: Never.self) { try picture() }
        #expect(throws: Never.self) { try picture(12, 2, [1, 4095]) }
        #expect(throws: ITU.T.T.`81`.Picture.Error.precision(9)) { try picture(9) }
        #expect(throws: ITU.T.T.`81`.Picture.Error.size) { try picture(8, 0) }
        #expect(throws: ITU.T.T.`81`.Picture.Error.size) { try picture(8, 65_536) }
        #expect(throws: ITU.T.T.`81`.Picture.Error.components) { try picture(count: 0) }
        #expect(throws: ITU.T.T.`81`.Picture.Error.components) { try picture(count: 2) }
        #expect(throws: ITU.T.T.`81`.Picture.Error.plane(7)) { try picture(8, 3) }
        #expect(throws: ITU.T.T.`81`.Picture.Error.plane(7)) { try picture(8, 2, [1]) }
        #expect(throws: ITU.T.T.`81`.Picture.Error.plane(7)) { try picture(8, 2, [1, 256]) }
    }
}
