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

        struct Held {
            let components: [ITU.T.T.`81`.Frame.Component]
            let picture: ITU.T.T.`81`.Picture
            let coefficients: ITU.T.T.`81`.Coefficients
            let progressive: ITU.T.T.`81`.Encoding
            let sequentialFile: [UInt8]
            let progressiveFile: [UInt8]

            init() throws {
                let component = try ITU.T.T.`81`.Frame.Component(identifier: 1)
                let plane = ITU.T.T.`81`.Picture.Plane(
                    component: component,
                    width: 16,
                    height: 16,
                    samples: (0..<256).map { UInt16($0) }
                )
                components = [component]
                picture = try ITU.T.T.`81`.Picture(precision: 8, width: 16, height: 16, planes: [plane])
                coefficients = try ITU.T.T.`81`.Coefficients(picture, quantization: [.luminance])
                progressive = ITU.T.T.`81`.Encoding(.progressive(ITU.T.T.`81`.Scan.Header.script(for: components)))
                sequentialFile = try coefficients.encoded()
                progressiveFile = try coefficients.encoded(progressive)
            }
        }

        @Test
        func `ITU.T.T.81.Coefficients.init(_:quantization:)`() throws {
            let held = try Held()
            Self.record("ITU.T.T.`81`.Coefficients.init(_:quantization:)", expected: 4) {
                do throws(ITU.T.T.`81`.Encoding.Error) {
                    Benchmark.consume(try ITU.T.T.`81`.Coefficients(held.picture, quantization: [.luminance]))
                } catch {}
            }
        }

        @Test
        func `ITU.T.T.81.Coefficients.picture`() throws {
            let held = try Held()
            Self.record("ITU.T.T.`81`.Coefficients.picture", expected: 2) {
                Benchmark.consume(held.coefficients.picture)
            }
        }

        @Test
        func `ITU.T.T.81.Picture.sampled(_:)`() throws {
            let held = try Held()
            Self.record("ITU.T.T.`81`.Picture.sampled(_:)", expected: 4) {
                do throws(ITU.T.T.`81`.Picture.Error) {
                    Benchmark.consume(try held.picture.sampled(held.components))
                } catch {}
            }
        }

        @Test
        func `ITU.T.T.81.Coefficients.turned(_:)`() throws {
            let held = try Held()
            Self.record("ITU.T.T.`81`.Coefficients.turned(_:)", expected: 3) {
                do throws(ITU.T.T.`81`.Encoding.Error) {
                    Benchmark.consume(try held.coefficients.turned(.right))
                } catch {}
            }
        }

        @Test
        func `ITU.T.T.81.Coefficients.encoded(_:) sequential`() throws {
            let held = try Held()
            Self.record("ITU.T.T.`81`.Coefficients.encoded(_:) sequential", expected: 45) {
                do throws(ITU.T.T.`81`.Encoding.Error) {
                    Benchmark.consume(try held.coefficients.encoded())
                } catch {}
            }
        }

        @Test
        func `ITU.T.T.81.Coefficients.encoded(_:) progressive`() throws {
            let held = try Held()
            Self.record("ITU.T.T.`81`.Coefficients.encoded(_:) progressive", expected: 142) {
                do throws(ITU.T.T.`81`.Encoding.Error) {
                    Benchmark.consume(try held.coefficients.encoded(held.progressive))
                } catch {}
            }
        }

        @Test
        func `ITU.T.T.81.Coefficients.init(decoding:limit:) sequential`() throws {
            let held = try Held()
            Self.record("ITU.T.T.`81`.Coefficients.init(decoding:limit:) sequential", expected: 30) {
                do throws(ITU.T.T.`81`.Error) {
                    Benchmark.consume(try ITU.T.T.`81`.Coefficients(decoding: held.sequentialFile))
                } catch {}
            }
        }

        @Test
        func `ITU.T.T.81.Coefficients.init(decoding:limit:) progressive`() throws {
            let held = try Held()
            Self.record("ITU.T.T.`81`.Coefficients.init(decoding:limit:) progressive", expected: 77) {
                do throws(ITU.T.T.`81`.Error) {
                    Benchmark.consume(try ITU.T.T.`81`.Coefficients(decoding: held.progressiveFile))
                } catch {}
            }
        }
    }
#endif
