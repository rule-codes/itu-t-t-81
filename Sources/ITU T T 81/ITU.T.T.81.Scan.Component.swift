extension ITU.T.T.`81`.Scan {
    public struct Component: Hashable, Sendable {
        public let identifier: UInt8
        public let dc: UInt8
        public let ac: UInt8

        public init(identifier: UInt8, dc: UInt8, ac: UInt8) {
            self.identifier = identifier
            self.dc = dc
            self.ac = ac
        }
    }
}
