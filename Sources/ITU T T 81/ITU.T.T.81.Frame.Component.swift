extension ITU.T.T.`81`.Frame {
    @frozen public struct Component: Hashable {
        public let identifier: UInt8
        public let horizontal: UInt8
        public let vertical: UInt8
        public let quantizationTable: UInt8

        init(unchecked identifier: UInt8, horizontal: UInt8, vertical: UInt8, quantizationTable: UInt8) {
            self.identifier = identifier
            self.horizontal = horizontal
            self.vertical = vertical
            self.quantizationTable = quantizationTable
        }
    }
}

extension ITU.T.T.`81`.Frame.Component {
    public init(
        identifier: UInt8,
        horizontal: UInt8 = 1,
        vertical: UInt8 = 1,
        quantizationTable: UInt8 = 0
    ) throws(ITU.T.T.`81`.Frame.Header.Error) {
        guard (1...4).contains(horizontal), (1...4).contains(vertical) else { throw .sampling(identifier) }
        guard quantizationTable <= 3 else { throw .quantizationTable(identifier) }
        self.init(
            unchecked: identifier,
            horizontal: horizontal,
            vertical: vertical,
            quantizationTable: quantizationTable
        )
    }

    var transposed: Self {
        Self(unchecked: identifier, horizontal: vertical, vertical: horizontal, quantizationTable: quantizationTable)
    }

    func width(of width: Int, across: Int) -> Int { (width * Int(horizontal) + across - 1) / across }

    func height(of height: Int, down: Int) -> Int { (height * Int(vertical) + down - 1) / down }

    var destination: UInt8 { min(quantizationTable, 1) }

    var blocks: Int { Int(horizontal) * Int(vertical) }
}
