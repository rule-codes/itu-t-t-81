extension ITU.T.T.`81`.Frame {
    @frozen public struct Component: Sendable, Hashable {
        public let identifier: UInt8
        public let horizontal: UInt8
        public let vertical: UInt8
        public let quantizationTable: UInt8
    }
}
