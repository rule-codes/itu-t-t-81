extension ITU.T.T81.Encoding {
    public enum Process: Hashable, Sendable {
        case sequential(Tables)
        case progressive([ITU.T.T81.Scan.Header])
    }
}
