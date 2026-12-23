import ITU_T_T_81
import Testing

@Suite struct `ITU.T.T81 Tests` {
    @Test func `the old path names the same type as the number under its series`() {
        #expect(ITU.T.T81.self == ITU.T.T.`81`.self)
    }
}
