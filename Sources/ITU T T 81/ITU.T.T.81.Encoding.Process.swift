extension ITU.T.T.`81`.Encoding {
    public enum Process: Hashable, Sendable {
        case sequential(Tables)
        case progressive([ITU.T.T.`81`.Scan.Header])
    }
}
