extension ITU.T.T.`81`.Encoder {
    mutating func write(_ header: ITU.T.T.`81`.Scan.Header) throws(ITU.T.T.`81`.Encoding.Error) {
        if !writer.isCounting { writer.append([header.segment]) }
        var parts: [Part] = []
        parts.reserveCapacity(header.components.count)
        for selected in header.components {
            if let plane = planes[selected.identifier] {
                parts.append(
                    Part(
                        plane: plane,
                        dc: .init(kind: .dc, destination: selected.dc),
                        ac: .init(kind: .ac, destination: selected.ac)
                    )
                )
            }
        }
        let lead = parts[0]
        let isInterleaved = parts.count > 1
        let columns = isInterleaved ? Int(units.width) : lead.plane.columns
        let rows = isInterleaved ? Int(units.height) : lead.plane.rows
        for row in 0..<rows {
            for column in 0..<columns {
                let unit = row * columns + column
                if interval > 0, unit > 0, unit % interval == 0 {
                    try writer.end(from: lead.ac)
                    writer.restart(UInt8(truncatingIfNeeded: unit / interval &- 1) & 7)
                    for index in parts.indices { parts[index].prediction = 0 }
                }
                for index in parts.indices {
                    guard isInterleaved else {
                        try write(row: row, column: column, part: &parts[index], header: header)
                        continue
                    }
                    let component = parts[index].plane.component
                    let across = Int(component.horizontal)
                    let down = Int(component.vertical)
                    for line in 0..<down {
                        for place in 0..<across {
                            try write(
                                row: row &* down &+ line,
                                column: column &* across &+ place,
                                part: &parts[index],
                                header: header
                            )
                        }
                    }
                }
            }
        }
        try writer.end(from: lead.ac)
        writer.align()
    }

    mutating func write(
        row: Int,
        column: Int,
        part: inout Part,
        header: ITU.T.T.`81`.Scan.Header
    ) throws(ITU.T.T.`81`.Encoding.Error) {
        let (columns, rows) = (part.plane.columns, part.plane.rows)
        let block = min(row, rows &- 1) &* columns &+ min(column, columns &- 1)
        let low = Int32(header.low)
        if header.first == 0 {
            let value = Int32(part.plane.level(0, of: block)) >> low
            if header.high > 0 {
                writer.put(UInt32(truncatingIfNeeded: value & 1), 1)
            } else {
                let difference = value &- part.prediction
                part.prediction = value
                let length = try length(of: difference, maximum: 11, in: part)
                try writer.put(length, from: part.dc)
                writer.put(value: difference, length)
            }
        }
        guard header.last > 0 else { return }
        guard row < rows, column < columns else {
            try writer.put(0, from: part.ac)
            return
        }
        if header.high > 0 {
            try refine(block, low: low, part: part, header: header)
        } else {
            try spectrum(block, low: low, part: part, header: header)
        }
    }

    func length(of value: Int32, maximum limit: Int, in part: Part) throws(ITU.T.T.`81`.Encoding.Error) -> Int {
        let length = Int32.bitWidth - value.magnitude.leadingZeroBitCount
        guard length <= (coefficients.precision == 8 ? limit : limit + 4) else {
            throw .coefficient(part.plane.component.identifier)
        }
        return length
    }

    mutating func spectrum(
        _ block: Int,
        low: Int32,
        part: Part,
        header: ITU.T.T.`81`.Scan.Header
    ) throws(ITU.T.T.`81`.Encoding.Error) {
        let plane = part.plane
        var zeros = 0
        for place in stride(from: max(1, Int(header.first)), through: Int(header.last), by: 1) {
            let level = Int32(plane.level(place, of: block))
            let magnitude = Int32(truncatingIfNeeded: level.magnitude >> low)
            guard magnitude != 0 else {
                zeros &+= 1
                continue
            }
            let value = level < 0 ? 0 &- magnitude : magnitude
            try writer.end(from: part.ac)
            while zeros > 15 {
                try writer.put(0xF0, from: part.ac)
                zeros &-= 16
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
        _ block: Int,
        low: Int32,
        part: Part,
        header: ITU.T.T.`81`.Scan.Header
    ) throws(ITU.T.T.`81`.Encoding.Error) {
        let plane = part.plane
        var last = Int(header.last)
        while last > 0, plane.level(last, of: block).magnitude >> low != 1 { last &-= 1 }
        var zeros = 0
        var corrections: [UInt8] = []
        for place in stride(from: max(1, Int(header.first)), through: Int(header.last), by: 1) {
            let level = plane.level(place, of: block)
            let magnitude = level.magnitude >> low
            guard magnitude > 0 else {
                zeros &+= 1
                continue
            }
            while zeros > 15, place <= last {
                try writer.end(from: part.ac)
                try writer.put(0xF0, from: part.ac)
                writer.correct(corrections)
                corrections.removeAll(keepingCapacity: true)
                zeros &-= 16
            }
            guard magnitude == 1 else {
                corrections.append(UInt8(magnitude & 1))
                continue
            }
            try writer.end(from: part.ac)
            try writer.put(zeros << 4 | 1, from: part.ac)
            writer.put(level > 0 ? 1 : 0, 1)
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
