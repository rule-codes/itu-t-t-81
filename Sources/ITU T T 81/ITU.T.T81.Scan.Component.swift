extension ITU.T.T81.Scan {
    public struct Component: Hashable, Sendable {
        public let identifier: UInt8
        public let dc: UInt8
        public let ac: UInt8
    }
}
