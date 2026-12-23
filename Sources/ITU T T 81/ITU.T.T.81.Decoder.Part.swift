import Huffman

extension ITU.T.T.`81`.Decoder {
    struct Part {
        let index: Int
        let across: Int
        let down: Int
        let dc: Huffman.Table?
        let ac: Huffman.Table?
        var prediction: Int32 = 0
    }
}
