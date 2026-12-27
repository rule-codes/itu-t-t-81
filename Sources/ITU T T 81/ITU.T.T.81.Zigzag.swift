extension ITU.T.T.`81` {
    public enum Zigzag {}
}

extension ITU.T.T.`81`.Zigzag {
    static let order: InlineArray<64, UInt8> = [
        0, 1, 8, 16, 9, 2, 3, 10, 17, 24, 32, 25, 18, 11, 4, 5,
        12, 19, 26, 33, 40, 48, 41, 34, 27, 20, 13, 6, 7, 14, 21, 28,
        35, 42, 49, 56, 57, 50, 43, 36, 29, 22, 15, 23, 30, 37, 44, 51,
        58, 59, 52, 45, 38, 31, 39, 46, 53, 60, 61, 54, 47, 55, 62, 63,
    ]

    static let reverse: InlineArray<64, UInt8> = {
        var reverse = InlineArray<64, UInt8>(repeating: 0)
        for index in 0..<64 { reverse[Int(order[index]) & 63] = UInt8(index) }
        return reverse
    }()
}

extension ITU.T.T.`81`.Zigzag {
    public static let places: [Int] = (0..<64).map { Int(order[$0]) }

    public static let indices: [Int] = (0..<64).map { Int(reverse[$0]) }
}
