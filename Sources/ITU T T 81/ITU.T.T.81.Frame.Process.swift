extension ITU.T.T.`81`.Frame {
    @frozen public struct Process: Sendable, Hashable {
        public var mode: Mode
        public var coding: Coding
        public var isDifferential: Bool

        public init(mode: Mode, coding: Coding, isDifferential: Bool) {
            self.mode = mode
            self.coding = coding
            self.isDifferential = isDifferential
        }
    }
}

extension ITU.T.T.`81`.Frame.Process {
    public func allows(precision: UInt8) -> Bool {
        switch mode {
        case .baseline: precision == 8
        case .sequential, .progressive: precision == 8 || precision == 12
        case .lossless: (2...16).contains(precision)
        }
    }
}
