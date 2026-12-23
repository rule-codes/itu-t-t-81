extension ITU.T.T.`81`.Encoder {
    mutating func write(_ header: ITU.T.T.`81`.Scan.Header) throws(ITU.T.T.`81`.Encoding.Error) {
        if !writer.isCounting { writer.append([header.segment]) }
        var parts: [Part] = []
        parts.reserveCapacity(header.components.count)
        for selected in header.components {
            guard let index = indices[selected.identifier] else { continue }
            parts.append(
                Part(
                    index: index,
                    across: Int(frame[index].horizontal),
                    down: Int(frame[index].vertical),
                    dc: .init(kind: .dc, destination: selected.dc),
                    ac: .init(kind: .ac, destination: selected.ac)
                )
            )
        }
        let first = coefficients.planes[parts[0].index]
        let isInterleaved = parts.count > 1
        let (columns, rows) = isInterleaved ? units : (first.columns, first.rows)
        for unit in 0..<(columns * rows) {
            if interval > 0, unit > 0, unit % interval == 0 {
                try writer.end(from: parts[0].ac)
                writer.restart(UInt8((unit / interval - 1) % 8))
                for index in parts.indices { parts[index].prediction = 0 }
            }
            let (row, column) = unit.quotientAndRemainder(dividingBy: columns)
            for index in parts.indices {
                let part = parts[index]
                guard isInterleaved else {
                    try write(row: row, column: column, part: &parts[index], header: header)
                    continue
                }
                for down in 0..<part.down {
                    for across in 0..<part.across {
                        try write(
                            row: row * part.down + down,
                            column: column * part.across + across,
                            part: &parts[index],
                            header: header
                        )
                    }
                }
            }
        }
        try writer.end(from: parts[0].ac)
        writer.align()
    }

    mutating func write(
        row: Int,
        column: Int,
        part: inout Part,
        header: ITU.T.T.`81`.Scan.Header
    ) throws(ITU.T.T.`81`.Encoding.Error) {
        let plane = coefficients.planes[part.index]
        let start = (min(row, plane.rows - 1) * plane.columns + min(column, plane.columns - 1)) * 64
        let low = Int32(header.low)
        if header.first == 0 {
            let value = Int32(plane.values[start]) >> low
            if header.high > 0 {
                writer.put(UInt32(value & 1), 1)
            } else {
                let difference = value - part.prediction
                part.prediction = value
                let length = try length(of: difference, maximum: 11, in: part)
                try writer.put(length, from: part.dc)
                writer.put(value: difference, length)
            }
        }
        guard header.last > 0 else { return }
        let band = max(1, Int(header.first))...Int(header.last)
        guard row < plane.rows, column < plane.columns else {
            try writer.put(0, from: part.ac)
            return
        }
        if header.high > 0 {
            try refine(plane.values, at: start, band: band, low: low, part: part)
        } else {
            try spectrum(plane.values, at: start, band: band, low: low, part: part, header: header)
        }
    }

    func length(of value: Int32, maximum limit: Int, in part: Part) throws(ITU.T.T.`81`.Encoding.Error) -> Int {
        let length = Int32.bitWidth - value.magnitude.leadingZeroBitCount
        guard length <= (coefficients.precision == 8 ? limit : limit + 4) else {
            throw .coefficient(frame[part.index].identifier)
        }
        return length
    }

    mutating func spectrum(
        _ values: [Int16],
        at start: Int,
        band: ClosedRange<Int>,
        low: Int32,
        part: Part,
        header: ITU.T.T.`81`.Scan.Header
    ) throws(ITU.T.T.`81`.Encoding.Error) {
        var zeros = 0
        for place in band {
            let value = Int32(values[start + place]) / (1 << low)
            guard value != 0 else {
                zeros += 1
                continue
            }
            try writer.end(from: part.ac)
            while zeros > 15 {
                try writer.put(0xF0, from: part.ac)
                zeros -= 16
            }
            let length = try length(of: value, maximum: 10, in: part)
            try writer.put(zeros << 4 | length, from: part.ac)
            writer.put(value: value, length)
            zeros = 0
        }
        guard zeros > 0 else { return }
        guard header.first > 0 else { return try writer.put(0, from: part.ac) }
        writer.run += 1
        if writer.run == 0x7FFF { try writer.end(from: part.ac) }
    }

    mutating func refine(
        _ values: [Int16],
        at start: Int,
        band: ClosedRange<Int>,
        low: Int32,
        part: Part
    ) throws(ITU.T.T.`81`.Encoding.Error) {
        let last = band.last { values[start + $0].magnitude >> UInt16(low) == 1 } ?? 0
        var zeros = 0
        var corrections: [UInt8] = []
        for place in band {
            let value = values[start + place]
            let magnitude = value.magnitude >> UInt16(low)
            guard magnitude > 0 else {
                zeros += 1
                continue
            }
            while zeros > 15, place <= last {
                try writer.end(from: part.ac)
                try writer.put(0xF0, from: part.ac)
                writer.correct(corrections)
                corrections.removeAll(keepingCapacity: true)
                zeros -= 16
            }
            guard magnitude == 1 else {
                corrections.append(UInt8(magnitude & 1))
                continue
            }
            try writer.end(from: part.ac)
            try writer.put(zeros << 4 | 1, from: part.ac)
            writer.put(value > 0 ? 1 : 0, 1)
            writer.correct(corrections)
            corrections.removeAll(keepingCapacity: true)
            zeros = 0
        }
        guard zeros > 0 || !corrections.isEmpty else { return }
        writer.run += 1
        writer.corrections += corrections
        if writer.run == 0x7FFF { try writer.end(from: part.ac) }
    }
}
