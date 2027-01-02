import Huffman

extension ITU.T.T.`81` {
    struct Encoder {
        let coefficients: Coefficients
        let frame: [Frame.Component]
        let planes: [UInt8: Coefficients.Plane]
        let interval: Int
        let units: Extent
        var writer = Writer()
    }
}

extension ITU.T.T.`81`.Encoder {
    init(_ coefficients: ITU.T.T.`81`.Coefficients, restart: ITU.T.T.`81`.Restart?) {
        let frame = coefficients.planes.map({ $0.component })
        self.init(
            coefficients: coefficients,
            frame: frame,
            planes: coefficients.planes.reduce(into: Dictionary(minimumCapacity: frame.count)) { $0[$1.component.identifier] = $1 },
            interval: Int(restart?.interval ?? 0),
            units: coefficients.extent.units(in: ITU.T.T.`81`.Sampling(frame))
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
                let used = Set(frame.map({ $0.destination }))
                use(ITU.T.T.`81`.Entropy.examples.filter { used.contains($0.destination) })

            case .fitted:
                use(try fitted(to: scans))
            }
            for scan in scans { try write(scan) }

        case .progressive(let script):
            try check(script)
            for scan in script {
                use(try fitted(to: [scan]))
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
                marker: .init(unchecked: 0xC0 | number),
                precision: coefficients.precision,
                height: coefficients.extent.height,
                width: coefficients.extent.width,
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
        return ITU.T.T.`81`.Segment(
            marker: .quantizationTables,
            offset: 0,
            parameters: ITU.T.T.`81`.Quantization.parameters(tables)
        )
    }

    func check(_ script: [ITU.T.T.`81`.Scan.Header]) throws(ITU.T.T.`81`.Encoding.Error) {
        var lows: [Place: UInt8] = [:]
        lows.reserveCapacity(frame.count &* 64)
        let positions = frame.enumerated().reduce(
            into: [UInt8: (offset: Int, element: ITU.T.T.`81`.Frame.Component)](minimumCapacity: frame.count)
        ) { $0[$1.element.identifier] = $1 }
        for (place, scan) in script.enumerated() {
            guard scan.fits(.progressive) else { throw .script(place) }
            var selected: [ITU.T.T.`81`.Frame.Component] = []
            selected.reserveCapacity(scan.components.count)
            var last = -1
            for component in scan.components {
                guard let held = positions[component.identifier], held.offset > last else { throw .script(place) }
                last = held.offset
                selected.append(held.element)
            }
            guard selected.areInterleaved else { throw .script(place) }
            for identifier in selected.lazy.map({ $0.identifier }) {
                guard scan.first == 0 || lows[Place(identifier, 0)] != nil else { throw .script(place) }
                for coefficient in stride(from: scan.first, through: scan.last, by: 1) {
                    let low = lows.updateValue(scan.low, forKey: Place(identifier, coefficient))
                    guard scan.high == low ?? 0, scan.high > 0 || low == nil else { throw .script(place) }
                }
            }
        }
        guard lows.count == frame.count &* 64, lows.values.allSatisfy({ $0 == 0 }) else {
            throw .script(script.count)
        }
    }

    func fitted(
        to scans: [ITU.T.T.`81`.Scan.Header]
    ) throws(ITU.T.T.`81`.Encoding.Error) -> [ITU.T.T.`81`.Entropy] {
        var counter = self
        counter.writer = Writer(frequencies: [UInt64](repeating: 0, count: 2048))
        for scan in scans { try counter.write(scan) }
        return try counter.writer.tables()
    }

    mutating func use(_ tables: [ITU.T.T.`81`.Entropy]) {
        guard !tables.isEmpty else { return }
        let parameters = ITU.T.T.`81`.Entropy.parameters(tables)
        writer.append([.init(marker: .huffmanTables, offset: 0, parameters: parameters)])
        writer.use(tables)
    }
}
