extension ITU.T.T81.Encoder {
    struct Part {
        let index: Int
        let across: Int
        let down: Int
        let dc: ITU.T.T81.Encoder.Writer.Slot
        let ac: ITU.T.T81.Encoder.Writer.Slot
        var prediction: Int32 = 0
    }
}
