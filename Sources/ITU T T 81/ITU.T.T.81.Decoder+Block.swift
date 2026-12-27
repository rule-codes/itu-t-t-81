import Huffman

extension ITU.T.T.`81`.Decoder {
    mutating func block(
        at start: Int,
        part: inout Part,
        header: ITU.T.T.`81`.Scan.Header,
        run: inout Int,
        from reader: inout Reader
    ) throws(ITU.T.T.`81`.Error) {
        let low = Int32(header.low)
        if header.first == 0 {
            if header.high > 0 {
                let bit = try reader.bits(1)
                set(level(part.index, start) | Int16(truncatingIfNeeded: bit << low), part.index, start)
            } else if let table = part.dc {
                let length = try reader.symbol(table)
                guard length <= 15 else { throw .code(offset: reader.position) }
                part.prediction &+= try reader.value(length)
                set(Int16(truncatingIfNeeded: part.prediction << low), part.index, start)
            }
        }
        guard header.last > 0, let table = part.ac else { return }
        let (first, last) = (max(1, Int(header.first)), Int(header.last))
        if header.high == 0 {
            try spectrum(at: start, of: part.index, first: first, last: last, low: low, table: table, run: &run, from: &reader)
        } else {
            try refinement(at: start, of: part.index, first: first, last: last, low: low, table: table, run: &run, from: &reader)
        }
    }

    mutating func spectrum(
        at start: Int,
        of index: Int,
        first: Int,
        last: Int,
        low: Int32,
        table: Huffman.Table,
        run: inout Int,
        from reader: inout Reader
    ) throws(ITU.T.T.`81`.Error) {
        guard run == 0 else {
            run &-= 1
            return
        }
        var place = first
        while place <= last {
            let symbol = try reader.symbol(table)
            let (zeros, length) = (symbol >> 4, symbol & 0x0F)
            guard length > 0 else {
                if zeros == 15 {
                    place &+= 16
                    continue
                }
                guard zeros == 0 || frame.process.mode == .progressive else { throw .code(offset: reader.position) }
                run = (1 << zeros) &- 1 &+ Int(try reader.bits(zeros))
                return
            }
            place &+= zeros
            guard place <= last else { throw .code(offset: reader.position) }
            let value = try reader.value(length)
            set(Int16(truncatingIfNeeded: value << low), index, start &+ place)
            place &+= 1
        }
    }

    mutating func refinement(
        at start: Int,
        of index: Int,
        first: Int,
        last: Int,
        low: Int32,
        table: Huffman.Table,
        run: inout Int,
        from reader: inout Reader
    ) throws(ITU.T.T.`81`.Error) {
        var place = first
        if run == 0 {
            while place <= last {
                let symbol = try reader.symbol(table)
                let (zeros, length) = (symbol >> 4, symbol & 0x0F)
                guard length <= 1 else { throw .code(offset: reader.position) }
                if length == 0, zeros < 15 {
                    run = (1 << zeros) &+ Int(try reader.bits(zeros))
                    break
                }
                let sign: Int32 = length == 0 ? 0 : try reader.bits(1) == 1 ? 1 : -1
                place = try passed(zeros, from: place, at: start, of: index, last: last, low: low, reader: &reader)
                if sign != 0 {
                    guard place <= last else { throw .code(offset: reader.position) }
                    set(Int16(truncatingIfNeeded: sign << low), index, start &+ place)
                }
                place &+= 1
            }
        }
        guard run > 0 else { return }
        _ = try passed(64, from: place, at: start, of: index, last: last, low: low, reader: &reader)
        run &-= 1
    }

    mutating func passed(
        _ zeros: Int,
        from first: Int,
        at start: Int,
        of index: Int,
        last: Int,
        low: Int32,
        reader: inout Reader
    ) throws(ITU.T.T.`81`.Error) -> Int {
        var remaining = zeros
        var place = first
        while place <= last {
            let held = level(index, start &+ place)
            if held == 0 {
                guard remaining > 0 else { return place }
                remaining &-= 1
            } else if try reader.bits(1) == 1, held.magnitude >> UInt16(low) & 1 == 0 {
                let step = Int16(truncatingIfNeeded: (held > 0 ? 1 : -1) << low)
                set(held &+ step, index, start &+ place)
            }
            place &+= 1
        }
        return place
    }

    func level(_ component: Int, _ place: Int) -> Int16 {
        components[component].coefficients[place]
    }

    mutating func set(_ level: Int16, _ component: Int, _ place: Int) {
        components[component].coefficients[place] = level
    }
}
