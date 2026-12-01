/// ITU-T T.81 | ISO/IEC 10918-1: digital compression and coding of continuous-tone still images (JPEG).
///
/// The package reads the structure of the interchange format of annex B: the marker segments from
/// the start of image up to the start of the first scan, and the frame header of the start-of-frame
/// marker among them. It does not decode entropy-coded data.
extension ITU.T.T {
    public enum `81` {}
}
