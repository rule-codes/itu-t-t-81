import Huffman

extension ITU.T.T.`81`.Decoder {
    mutating func scan(_ segment: ITU.T.T.`81`.Segment) throws(ITU.T.T.`81`.Error) -> Int {
        let header = try ITU.T.T.`81`.Scan.Header(segment)
        guard header.fits(frame.process.mode) else { throw .scan(offset: segment.offset) }
        var parts: [Part] = []
        for selected in header.components {
            guard let index = place(of: selected.identifier) else {
                throw .scan(offset: segment.offset)
            }
            parts.append(try part(selected, at: index, header: header, segment: segment))
        }
        let isInterleaved = parts.count > 1
        let blocks = parts.reduce(0) { $0 + $1.across * $1.down }
        guard !isInterleaved || blocks <= 10 else { throw .scan(offset: segment.offset) }

        let first = components[parts[0].index]
        let units = isInterleaved ? first.stride / parts[0].across : first.columns
        let lines = isInterleaved ? first.coefficients.count / 64 / first.stride / parts[0].down : first.rows
        var reader = Reader(bytes, at: segment.end)
        var run = 0
        for unit in 0..<(units * lines) {
            if interval > 0, unit > 0, unit % interval == 0 {
                try reader.restart(UInt8((unit / interval - 1) % 8))
                for index in parts.indices { parts[index].prediction = 0 }
                run = 0
            }
            let (line, column) = unit.quotientAndRemainder(dividingBy: units)
            for index in parts.indices {
                let part = parts[index]
                let stride = components[part.index].stride
                for down in 0..<(isInterleaved ? part.down : 1) {
                    for across in 0..<(isInterleaved ? part.across : 1) {
                        let place =
                            isInterleaved
                            ? (line * part.down + down) * stride + column * part.across + across
                            : line * stride + column
                        try block(at: place * 64, part: &parts[index], header: header, run: &run, from: &reader)
                    }
                }
            }
        }
        return try reader.end()
    }

    func place(of identifier: UInt8) -> Int? {
        components.firstIndex { $0.frame.identifier == identifier }
    }

    mutating func part(
        _ selected: ITU.T.T.`81`.Scan.Component,
        at index: Int,
        header: ITU.T.T.`81`.Scan.Header,
        segment: ITU.T.T.`81`.Segment
    ) throws(ITU.T.T.`81`.Error) -> Part {
        let component = components[index].frame
        if !components[index].isScanned {
            guard header.first == 0 else { throw .scan(offset: segment.offset) }
            guard let steps = quantization[Int(component.quantizationTable)] else {
                throw .missingTable(component.quantizationTable, offset: segment.offset)
            }
            components[index].steps = steps
            components[index].isScanned = true
        } else if frame.process.mode != .progressive {
            throw .scan(offset: segment.offset)
        }
        let dc = dc[Int(selected.dc)]
        let ac = ac[Int(selected.ac)]
        guard dc != nil || header.first > 0 || header.high > 0 else {
            throw .missingTable(selected.dc, offset: segment.offset)
        }
        guard ac != nil || header.last == 0 else { throw .missingTable(selected.ac, offset: segment.offset) }
        return Part(
            index: index,
            across: Int(component.horizontal),
            down: Int(component.vertical),
            dc: dc,
            ac: ac
        )
    }
}
