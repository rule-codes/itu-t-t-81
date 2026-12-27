extension ITU.T.T.`81`.Encoder {
    struct Part {
        let plane: ITU.T.T.`81`.Coefficients.Plane
        let dc: ITU.T.T.`81`.Encoder.Writer.Slot
        let ac: ITU.T.T.`81`.Encoder.Writer.Slot
        var prediction: Int32 = 0
    }
}
