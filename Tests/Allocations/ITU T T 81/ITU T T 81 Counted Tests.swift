#if (os(macOS) || os(Linux)) && !DEBUG
    import Benchmark
    import ITU_T_T_81
    import Testing

    extension Allocations {
        static let image: [UInt8] = [
            0xFF, 0xD8,
            0xFF, 0xC0, 0x00, 0x0B, 0x08, 0x00, 0x01, 0x00, 0x01, 0x01, 0x01, 0x11, 0x00,
            0xFF, 0xDA, 0x00, 0x08, 0x01, 0x01, 0x00, 0x00, 0x3F, 0x00,
        ]
        static let baseline = ITU.T.T.`81`.Marker(rawValue: 0xC0)!
        static let frame: [UInt8] = [0x08, 0x00, 0x01, 0x00, 0x01, 0x01, 0x01, 0x11, 0x00]
        static let structure: ITU.T.T.`81`.Structure? = {
            do throws(ITU.T.T.`81`.Error) {
                return try ITU.T.T.`81`.Structure(parsing: Self.image)
            } catch {
                return nil
            }
        }()

        @Test
        func `ITU.T.T.81.Structure.init(parsing:)`() {
            Self.record("ITU.T.T.`81`.Structure.init(parsing:)", expected: 4) {
                do throws(ITU.T.T.`81`.Error) {
                    Benchmark.consume(try ITU.T.T.`81`.Structure(parsing: Self.image))
                } catch {}
            }
        }

        @Test
        func `ITU.T.T.81.Frame.Header.init(parsing:)`() {
            Self.record("ITU.T.T.`81`.Frame.Header.init(parsing:)", expected: 4) {
                do throws(ITU.T.T.`81`.Error) {
                    Benchmark.consume(try ITU.T.T.`81`.Frame.Header(parsing: Self.image))
                } catch {}
            }
        }

        @Test
        func `ITU.T.T.81.Frame.Header.init(marker:parameters:)`() {
            Self.record("ITU.T.T.`81`.Frame.Header.init(marker:parameters:)", expected: 1) {
                do throws(ITU.T.T.`81`.Frame.Header.Error) {
                    Benchmark.consume(try ITU.T.T.`81`.Frame.Header(marker: Self.baseline, parameters: Self.frame))
                } catch {}
            }
        }

        @Test
        func `ITU.T.T.81.Structure.scan`() {
            let structure = Self.structure
            Self.record("ITU.T.T.`81`.Structure.scan", expected: 0) {
                Benchmark.consume(structure?.scan)
            }
        }

        @Test
        func `ITU.T.T.81.Segment.end`() {
            let segment = Self.structure?.segments.last
            Self.record("ITU.T.T.`81`.Segment.end", expected: 0) {
                Benchmark.consume(segment?.end)
            }
        }
    }
#endif
