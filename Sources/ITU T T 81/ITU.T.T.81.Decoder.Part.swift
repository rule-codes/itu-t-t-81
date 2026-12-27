import Huffman

extension ITU.T.T.`81`.Decoder {
    struct Part {
        let index: Int
        let frame: ITU.T.T.`81`.Frame.Component
        let extent: ITU.T.T.`81`.Extent
        let stride: Int
        let dc: Huffman.Table?
        let ac: Huffman.Table?
        var prediction: Int32 = 0
    }
}
