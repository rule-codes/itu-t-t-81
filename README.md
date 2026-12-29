# itu-t-t-81

An independent implementation of ITU T T 81. Not affiliated with, endorsed by or certified by the ITU.

Use this package when you need the structure of a JPEG file without decoding it: its marker segments up to the first scan, and the frame header that gives its sample precision, height, width and components.

Class: standard.

Licence: AGPL 3.0 only, or the [commercial licence](https://rule.codes/licence), from €2,000 a year.

## Install

- `.package(url: "https://github.com/rule-codes/itu-t-t-81", branch: "main")`
- `.product(name: "ITU T T 81", package: "itu-t-t-81")`

Module `Tagged` here has the same name as the one of pointfreeco/swift-tagged; to use both, write:

`.product(name: "Tagged", package: "swift-tagged", moduleAliases: ["Tagged": "PointFreeTagged"])`

## Products

- `ITU T T 81` (library)

## Platforms

- macOS 27
- iOS 27
- tvOS 27
- watchOS 27
- visionOS 27

## Interface

### ITU_T_T_81

- `ITU.T.T.81` (enum)
- `ITU.T.T.81.Coefficients` (struct)
- `ITU.T.T.81.Coefficients.Plane` (struct)
- `ITU.T.T.81.Coefficients.Turn` (enum)
- `ITU.T.T.81.Encoding` (struct)
- `ITU.T.T.81.Encoding.Error` (enum)
- `ITU.T.T.81.Encoding.Process` (enum)
- `ITU.T.T.81.Encoding.Tables` (enum)
- `ITU.T.T.81.Entropy` (struct)
- `ITU.T.T.81.Entropy.Kind` (enum)
- `ITU.T.T.81.Error` (enum)
- `ITU.T.T.81.Frame` (enum)
- `ITU.T.T.81.Frame.Component` (struct)
- `ITU.T.T.81.Frame.Header` (struct)
- `ITU.T.T.81.Frame.Header.Error` (enum)
- `ITU.T.T.81.Frame.Process` (struct)
- `ITU.T.T.81.Frame.Process.Coding` (enum)
- `ITU.T.T.81.Frame.Process.Mode` (enum)
- `ITU.T.T.81.Lines` (struct)
- `ITU.T.T.81.Marker` (struct)
- `ITU.T.T.81.Picture` (struct)
- `ITU.T.T.81.Picture.Error` (enum)
- `ITU.T.T.81.Picture.Plane` (struct)
- `ITU.T.T.81.Quantization` (struct)
- `ITU.T.T.81.Quantization.Quality` (struct)
- `ITU.T.T.81.Restart` (struct)
- `ITU.T.T.81.Scan` (enum)
- `ITU.T.T.81.Scan.Component` (struct)
- `ITU.T.T.81.Scan.Header` (struct)
- `ITU.T.T.81.Segment` (struct)
- `ITU.T.T.81.Structure` (struct)
- `ITU.T.T.81.Zigzag` (enum)
