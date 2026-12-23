import Huffman

extension ITU.T.T.`81` {
    struct Encoder {
        let coefficients: Coefficients
        let frame: [Frame.Component]
        let indices: [UInt8: Int]
        let interval: Int
        let units: (across: Int, down: Int)
        var writer = Writer()
    }
}

extension ITU.T.T.`81`.Encoder {
    init(_ coefficients: ITU.T.T.`81`.Coefficients, restart: ITU.T.T.`81`.Restart?) {
        let frame = coefficients.planes.map(\.component)
        let across = 8 * frame.reduce(1) { max($0, Int($1.horizontal)) }
        let down = 8 * frame.reduce(1) { max($0, Int($1.vertical)) }
        self.init(
            coefficients: coefficients,
            frame: frame,
            indices: Dictionary(uniqueKeysWithValues: zip(frame.map(\.identifier), frame.indices)),
            interval: Int(restart?.interval ?? 0),
            units: (
                across: (coefficients.width + across - 1) / across,
                down: (coefficients.height + down - 1) / down
            )
        )
    }

    mutating func encode(_ encoding: ITU.T.T.`81`.Encoding) throws(ITU.T.T.`81`.Encoding.Error) {
        for segment in encoding.segments where segment.marker.application == nil && segment.marker != .comment {
            throw .segment(segment.marker)
        }
        let header = try header(for: encoding.process)
        let quantization = try quantization()
        writer.append([.init(marker: .startOfImage, offset: 0, parameters: [])] + encoding.segments)
        writer.append([quantization, header.segment])
        if interval > 0, let restart = encoding.restart { writer.append([restart.segment]) }
        switch encoding.process {
        case .sequential(let tables):
            let scans = ITU.T.T.`81`.Scan.Header.sequence(for: frame)
            switch tables {
            case .example:
                let used = Set(frame.map(\.destination))
                try use(ITU.T.T.`81`.Entropy.examples.filter { used.contains($0.destination) })

            case .fitted:
                try use(fitted(to: scans))
            }
            for scan in scans { try write(scan) }

        case .progressive(let script):
            try check(script)
            for scan in script {
                try use(fitted(to: [scan]))
                try write(scan)
            }
        }
        writer.append([.init(marker: .endOfImage, offset: 0, parameters: [])])
    }

    func header(
        for process: ITU.T.T.`81`.Encoding.Process
    ) throws(ITU.T.T.`81`.Encoding.Error) -> ITU.T.T.`81`.Frame.Header {
        let number: UInt8 =
            switch process {
            case .sequential: coefficients.precision == 8 ? 0 : 1
            case .progressive: 2
            }
        do throws(ITU.T.T.`81`.Frame.Header.Error) {
            return try ITU.T.T.`81`.Frame.Header(
                marker: .init(unchecked: 0xC0 + number),
                precision: coefficients.precision,
                height: UInt16(coefficients.height),
                width: UInt16(coefficients.width),
                components: frame
            )
        } catch {
            throw .frame(error)
        }
    }

    func quantization() throws(ITU.T.T.`81`.Encoding.Error) -> ITU.T.T.`81`.Segment {
        var tables: [ITU.T.T.`81`.Quantization] = []
        var held: [UInt8: ITU.T.T.`81`.Quantization] = [:]
        for plane in coefficients.planes {
            let component = plane.component
            do throws(ITU.T.T.`81`.Error) {
                let table = try ITU.T.T.`81`.Quantization(destination: component.quantizationTable, steps: plane.steps)
                guard table.precision == 8 || coefficients.precision > 8 else { throw .quantization(offset: 0) }
                guard held[table.destination] ?? table == table else { throw .quantization(offset: 0) }
                if held.updateValue(table, forKey: table.destination) == nil { tables.append(table) }
            } catch {
                throw .quantization(component.identifier)
            }
        }
        do throws(ITU.T.T.`81`.Error) {
            return try ITU.T.T.`81`.Quantization.segment(tables)
        } catch {
            throw .frame(.components(0))
        }
    }

    func check(_ script: [ITU.T.T.`81`.Scan.Header]) throws(ITU.T.T.`81`.Encoding.Error) {
        var lows = [[UInt8?]](repeating: .init(repeating: nil, count: 64), count: frame.count)
        for (place, scan) in script.enumerated() {
            guard scan.fits(.progressive) else { throw .script(place) }
            let indices = scan.components.compactMap { indices[$0.identifier] }
            guard indices.count == scan.components.count, indices == indices.sorted(),
                indices.map({ frame[$0] }).areInterleaved
            else { throw .script(place) }
            for index in indices {
                guard scan.first == 0 || lows[index][0] != nil else { throw .script(place) }
                for coefficient in Int(scan.first)...Int(scan.last) {
                    guard scan.high == lows[index][coefficient] ?? 0, scan.high > 0 || lows[index][coefficient] == nil
                    else { throw .script(place) }
                    lows[index][coefficient] = scan.low
                }
            }
        }
        guard lows.allSatisfy({ $0.allSatisfy { $0 == 0 } }) else { throw .script(script.count) }
    }

    func fitted(
        to scans: [ITU.T.T.`81`.Scan.Header]
    ) throws(ITU.T.T.`81`.Encoding.Error) -> [ITU.T.T.`81`.Entropy] {
        var counter = self
        counter.writer = Writer(counting: true)
        for scan in scans { try counter.write(scan) }
        return try counter.writer.tables()
    }

    mutating func use(_ tables: [ITU.T.T.`81`.Entropy]) throws(ITU.T.T.`81`.Encoding.Error) {
        guard let first = tables.first else { return }
        do throws(ITU.T.T.`81`.Error) {
            writer.append([try ITU.T.T.`81`.Entropy.segment(tables)])
        } catch {
            throw .entropy(first.kind, first.destination)
        }
        writer.use(tables)
    }
}
