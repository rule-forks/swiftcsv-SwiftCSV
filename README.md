# swiftcsv-SwiftCSV

A fork of [swiftcsv/SwiftCSV](https://github.com/swiftcsv/SwiftCSV) 0.10.0: its API over rule.codes' packages. Not affiliated with swiftcsv.

The original is the work of swiftcsv, under the MIT licence, and is available at the link above. Its code in this fork keeps that licence and its notice (`LICENSE-MIT`). rule.codes' own code is under the AGPL 3.0 only, so the package as a whole is under the AGPL 3.0 (`LICENSE`), or under the [commercial licence](https://rule.codes/licence), which is not on sale yet.

The API of [SwiftCSV](https://github.com/swiftcsv/SwiftCSV) 0.10.0, over rule.codes.

Code that is written against the original builds against this package when its manifest changes the lines below. The module is still `SwiftCSV`, and the original's own tests pass against it.

| The original's name | What gives it here |
|---|---|
| `CSV`, its rows and columns | the original's code over the reader of rule.codes' [ietf-rfc-4180](https://github.com/rule-codes/ietf-rfc-4180), which reads the records |
| what the original reads otherwise than RFC 4180 | the original's own state machine, from the first record that needs it: white space before a field or after a closing quote, a doubled quote in a field without quotes, a quote that stays open, a separator that is not one ASCII character |
| `CSV.serialized`, `CSVDelimiter` | the original's code: it writes any character as the separator, and puts quotes only around a field that holds the separator or a quote |

```swift
// The original
.package(url: "https://github.com/swiftcsv/SwiftCSV.git", from: "0.10.0")
.product(name: "SwiftCSV", package: "SwiftCSV")

// This fork
.package(url: "https://github.com/rule-forks/swiftcsv-SwiftCSV", branch: "main")
.product(name: "SwiftCSV", package: "swiftcsv-SwiftCSV")
```

On Apple platforms the manifest also declares at least version 27 for each platform it builds for, because this package does:

```swift
platforms: [.macOS("27.0"), .iOS("27.0")]
```

SwiftPM names a package by the last part of its URL, so the `package:` name changes in every product the manifest takes from it. A target that takes the original by the name `"SwiftCSV"` alone also changes to `.product(…)` as above: SwiftPM accepts the short name only where the package has the product's name.

Where another dependency still takes the original, the root package also sets a mirror, with the original's URL exactly as that dependency writes it, `.git` included:

```sh
swift package config set-mirror --original https://github.com/swiftcsv/SwiftCSV.git --mirror https://github.com/rule-forks/swiftcsv-SwiftCSV
```

This works for a dependency that writes `.product(name: "SwiftCSV", package: "SwiftCSV")`. It does not work for one that writes `"SwiftCSV"` alone, because SwiftPM then finds no package of that name; that dependency must change its manifest first. Without a mirror SwiftPM refuses two packages with the same module.

On Apple platforms a mirror helps only where the package that takes the original declares version 27 too: SwiftPM refuses a package that depends on one with a higher minimum version than its own. Most libraries declare a lower one, and such a library needs a fork of its own before it can stand beside this one there. Linux has no such limit.

Name the branch `main`: there are no version tags until rule.codes' packages have theirs. It builds with Swift 6.4 for Linux and for macOS, iOS, tvOS, watchOS and visionOS 27.

No rule.codes package depends on this one.

## Notice

The names, the tests and the code marked above as the original's are Naoto Kaneko's and the SwiftCSV contributors', under the MIT licence in `LICENSE-MIT`. Each file that comes from the original keeps its header.

## License

- rule.codes' own code: the AGPL 3.0 only (`LICENSE`), or the [commercial licence](https://rule.codes/licence), which is not on sale yet.
- The original's code: the MIT licence (`LICENSE-MIT`).
