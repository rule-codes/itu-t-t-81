# itu-t-t-81

Use this package when you need the structure of a JPEG file without decoding it: its marker segments up to the first scan, and the frame header that gives its sample precision, height, width and components. Read a file's frame header with `ITU.T.T.`81`.Frame.Header(parsing:)`, or every segment before the entropy-coded data with `ITU.T.T.`81`.Structure(parsing:)`. Both throw a typed error that names the offset. The package does not decode image data and does not read the contents of APPn segments such as JFIF or Exif. The package declares the series namespace `ITU.T.T` itself because swift-itu does not declare it yet; that declaration moves to swift-itu when swift-itu declares it.

## Laws

- Input is any collection of bytes, and offsets count from its first byte. A segment's `offset` is the offset of its marker byte, the byte after X'FF'.
- The bytes must start with X'FFD8', SOI, or they are refused as `missingStartOfImage`.
- The walk stops after the first SOS segment, or after EOI in a file that has no scan, such as the abbreviated format for table-specification data. `Structure.scan` is the offset of the first byte of entropy-coded data, or nil without a scan.
- Any number of fill bytes, X'FF', can come before a marker. Any other byte where a marker starts, or X'FF00', is refused as `expectedMarker`.
- SOI, EOI, RSTm and TEM have no length and no parameters. All other markers, reserved markers included, have a two-byte length of at least 2, or the segment is refused as `length`.
- Bytes that end before SOS or EOI, or inside a segment, are refused as `truncated` with the offset where they end.
- A second SOI, a restart marker, or a second start of frame before the first scan is refused as `unexpectedMarker`.
- The start-of-frame markers are SOF0 to SOF15 except X'FFC4' DHT, X'FFC8' JPG and X'FFCC' DAC. Each one announces a `Frame.Process` of table B.1: a mode (baseline, sequential, progressive or lossless), Huffman or arithmetic coding, and whether the frame is differential.
- A frame header is checked against B.2.2 and table B.2. Its length must be 6 + 3 × Nf bytes. The precision must be 8 for baseline, 8 or 12 for the other DCT processes, and 2 to 16 for lossless. The width must not be 0. Nf must be at least 1, and at most 4 in a progressive frame. Component identifiers must be unique. Sampling factors must be 1 to 4. Quantization table destinations must be 0 to 3, and 0 in a lossless frame. A frame header that breaks one of these rules is refused with a `Frame.Header.Error` that names it, wrapped in `frame` with the offset when it comes from a walk.
- A height of 0 means that a DNL segment after the first scan gives the number of lines, so `height` is nil. This package does not read that segment.
- `Frame.Header(parsing:)` reads the frame header of the start-of-frame segment before the first scan. A file without one is refused as `missingFrameHeader`. In a hierarchical file that is the first frame after DHP. The later frames come after entropy-coded data, which the walk does not cross.
