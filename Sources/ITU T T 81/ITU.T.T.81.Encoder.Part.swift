extension ITU.T.T.`81`.Encoder {
    struct Part {
        let index: Int
        let across: Int
        let down: Int
        let dc: ITU.T.T.`81`.Encoder.Writer.Slot
        let ac: ITU.T.T.`81`.Encoder.Writer.Slot
        var prediction: Int32 = 0
    }
}
