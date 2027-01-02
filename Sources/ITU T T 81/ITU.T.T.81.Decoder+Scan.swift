import Huffman

extension ITU.T.T.`81`.Decoder {
    mutating func scan(_ segment: ITU.T.T.`81`.Segment) throws(ITU.T.T.`81`.Error) -> Int {
        let header = try ITU.T.T.`81`.Scan.Header(segment)
        guard header.fits(frame.process.mode) else { throw .scan(offset: segment.offset) }
        var parts: [Part] = []
        parts.reserveCapacity(header.components.count)
        for selected in header.components {
            guard let index = place(of: selected.identifier) else {
                throw .scan(offset: segment.offset)
            }
            parts.append(try part(selected, at: index, header: header, segment: segment))
        }
        let isInterleaved = parts.count > 1
        guard !isInterleaved || parts.map({ $0.frame }).areInterleaved else { throw .scan(offset: segment.offset) }

        let first = parts[0].extent
        let columns = isInterleaved ? Int(units.width) : first.columns
        let rows = isInterleaved ? Int(units.height) : first.rows
        var reader = Reader(bytes, at: segment.end)
        var run = 0
        for row in 0..<rows {
            for column in 0..<columns {
                let unit = row * columns + column
                if interval > 0, unit > 0, unit % interval == 0 {
                    try reader.restart(UInt8(truncatingIfNeeded: unit / interval &- 1) & 7)
                    for index in parts.indices { parts[index].prediction = 0 }
                    run = 0
                }
                for index in parts.indices {
                    let part = parts[index]
                    let (across, down) = isInterleaved ? (part.frame.horizontal, part.frame.vertical) : (1, 1)
                    for line in 0..<Int(down) {
                        for place in 0..<Int(across) {
                            let block =
                                (row &* Int(down) &+ line) &* part.stride &+ column &* Int(across) &+ place
                            try self.block(at: block &* 64, part: &parts[index], header: header, run: &run, from: &reader)
                        }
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
        var component = components[index]
        if !component.isScanned {
            guard header.first == 0 else { throw .scan(offset: segment.offset) }
            guard let steps = quantization[component.frame.quantizationTable] else {
                throw .missingTable(component.frame.quantizationTable, offset: segment.offset)
            }
            component.steps = steps
            component.isScanned = true
            components[index] = component
        } else if frame.process.mode != .progressive {
            throw .scan(offset: segment.offset)
        }
        let dc = dc[selected.dc]
        let ac = ac[selected.ac]
        guard dc != nil || header.first > 0 || header.high > 0 else {
            throw .missingTable(selected.dc, offset: segment.offset)
        }
        guard ac != nil || header.last == 0 else { throw .missingTable(selected.ac, offset: segment.offset) }
        return Part(
            index: index,
            frame: component.frame,
            extent: component.extent,
            stride: component.stride,
            dc: dc,
            ac: ac
        )
    }
}
