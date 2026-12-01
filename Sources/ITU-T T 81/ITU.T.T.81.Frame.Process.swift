extension ITU.T.T.`81`.Frame {
    /// The coding process of a frame, announced by its start-of-frame marker, T.81 table B.1.
    public struct Process: Sendable, Hashable {
        public var mode: Mode
        public var coding: Coding
        /// True for SOF5 to SOF7 and SOF13 to SOF15, the frames of a hierarchical progression that
        /// code differences from a reference.
        public var isDifferential: Bool

        public init(mode: Mode, coding: Coding, isDifferential: Bool) {
            self.mode = mode
            self.coding = coding
            self.isDifferential = isDifferential
        }
    }
}

extension ITU.T.T.`81`.Frame.Process {
    /// True when `precision` is one T.81 table B.2 allows for this process.
    public func allows(precision: UInt8) -> Bool {
        switch mode {
        case .baseline: precision == 8
        case .sequential, .progressive: precision == 8 || precision == 12
        case .lossless: (2...16).contains(precision)
        }
    }
}
