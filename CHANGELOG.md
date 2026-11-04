# CHANGELOG

All notable changes to this project will be documented in this file.

This changelog's format is based on
[Keep a Changelog](https://keepachangelog.com/en/1.0.0/).

> Important: See [source stability](https://github.com/apple/swift-mmio#source-stability) for details on major version "0".

## [Unreleased]

### Additions

- Adds support for integer bit indices in bit field macros. Each index
  describes a single-bit range, so `@ReadWrite(bits: 12)` is equivalent to
  `@ReadWrite(bits: 12..<13)` and `@ReadWrite(bits: 0, 3)` is equivalent to
  `@ReadWrite(bits: 0..<1, 3..<4)`. Indices and ranges can be mixed in a single
  macro application, e.g. `@ReadWrite(bits: 0, 4..<6)`.
- Adds `BitVector<width>`, a fixed-width sequence of bits with no sign. It
  converts from an integer if the value fits in `width` bits as a signed or
  an unsigned value, e.g. `BitVector<4>(exactly: -1)` is `0b1111`.
  Conversions to integers and to other bit vectors state how to fill or
  discard bits: `zeroExtending:`, `signExtending:`, or `truncating:`.
  It has bitwise operators, and prints as a binary literal, e.g. `0b0101`.
- Adds support for 64-bit registers on arm64_32, which has 64-bit general
  purpose registers.
- Adds an `Interrupt` enum to the code that `SVD2Swift` generates for a
  device, with a case for each interrupt that the SVD file describes. An
  interrupt that has the same number as another interrupt is a `static let`
  alias.

### Changes

- Projects bit fields without an `as:` argument as a `BitVector` of the
  width of the field. These fields are now available in the `Read` and
  `Write` views, e.g. `value.count = 2` in place of `value.raw.count = 2`.
- Updates to Swift 6.4 as minimum required version.
- Raises minimum deployment targets to macOS 26, iOS 26, tvOS 26, watchOS 26,
  Mac Catalyst 26, and visionOS 26, the oldest versions that support integer
  generic parameters.
- Enables strict memory safety checking for all targets and treats strict
  memory safety warnings as errors.
- Makes `@Register` types and their `Raw`, `Read`, and `Write` views
  `Sendable`. `RegisterValue`, `RegisterValueRaw`, `RegisterValueRead`, and
  `RegisterValueWrite` now refine `Sendable`.
- Changes the `bits` parameter of the bit field macros to
  `any BitRangeExpression...`, so different kinds of ranges can be mixed in a
  single macro application, e.g. `@ReadWrite(bits: 0..<2, 4...5)`. Negative
  range bounds are now diagnosed as outside the register's bounds, and empty
  ranges as requiring a non-empty range.
- Updates `SVD2Swift` to export fields which are exactly one bit wide using a
  bit index instead of a range, e.g. `@ReadWrite(bits: 12)` instead of
  `@ReadWrite(bits: 12..<13)`.
- Improves SVD decoding performance about 2x. Integers are parsed without
  parser combinators, and expat no longer scans the data a second time to
  track line positions.
- Changes the bit field macros to declare each field type as a typealias to the
  shared generic type `_MMIOBitField`, in place of a new enum for each field. A
  register block with 256 registers now compiles about 1.5x faster and makes
  object files about 2x smaller. Discontiguous bit fields now compile to
  straight-line code in optimized builds; before, each access looped over an
  array of bit ranges.
- Deprecates `BitField`, `ContiguousBitField`, and `DiscontiguousBitField`.
  The bit field macros no longer generate types that conform to them.
- Makes `Register` and `RegisterArray` explicitly not `Sendable`, so a
  register is used from one isolation domain unless the code shares it
  through an actor or a lock.
- Makes `@RegisterBlock` types explicitly not `Sendable`, like `Register`.
  `SVD2Swift` now exports global and static peripherals as computed
  properties. Use `--instance-member-peripherals` to make the compiler check
  how tasks share peripherals.
- Updates the `swift-syntax` dependency to 603.0.1.
- Changes MMIO, and the code that its macros and `SVD2Swift` generate, to use
  `@export(implementation)` in place of `@inlinable`. Clients get the
  definitions, and the defining module no longer has symbols for them.
  `SVD2Swift` now generates enumerated values, patterns, and `bitWidth` as
  computed properties.
- Makes the macros expand faster. On top of the bit field change above, a
  release build of 128 registers takes about 15% less time.
- Changes the bit field macros to mark the getter of each bit field property
  as unavailable, in place of `@Register` marking the property. A use of a bit
  field property now reports that its getter is unavailable. `@Register` no
  longer has a member attribute role, which makes macro expansion faster.

### Fixes

- Fixes integer parsing in `svd2lldb` and the macros to reject negative values
  for unsigned types instead of trapping, and to accept the minimum value of
  signed types, e.g. `-9223372036854775808` for `Int`.
- Fixes SVD decoding to throw an error instead of trapping when a scaled
  integer, e.g. `20000000000000000k`, overflows.
- Fixes SVD decoding to throw an error instead of trapping when a boolean
  value is not `true`, `false`, `1`, or `0`.
- Fixes SVD decoding of `<writeConstraint>` elements that contain
  `<writeAsRead>`. Before, these elements caused the decode to fail.
- Fixes SVD decoding to keep all of the text of an element. Before, text
  was lost before a newline, an entity reference, a character reference,
  or a comment, e.g. `<name>F &amp; G</name>` decoded as `" G"`.
- Fixes bit fields projected as `Int8`, `Int16`, `Int32`, or `Int64` to read
  and write negative values as two's complement bits instead of trapping, e.g.
  an 8-bit field with bits `0xff` now reads as `-1` when projected as `Int8`.
- Fixes release builds of `SVD2LLDB`, which removed the plugin's
  initialization symbol.
- Fixes SVD decoding of derived peripherals, clusters, and registers to
  inherit the register properties, e.g. the size, of the element that they
  derive from.
- Fixes `SVD2Swift` to escape enumerated value names that are reserved Swift
  keywords, e.g. `while`.
- Fixes `SVD2Swift` pattern factories for enumerated values with don't-care
  bits, which did not compile, and stores pattern values in the raw value type
  of the field.

<!--
Add new items at the end of the relevant section under **Unreleased**.
-->

---

## [0.1.1] - 2025-11-08

- Minor documentation improvements.

The 0.1.1 release includes contributions from [rauhul]. Thank you!

## [0.1.0] - 2025-09-05

- Major feature release with new SVD tooling and API enhancements

### Additions

- Introduces `svd2swift` tool and SVD2SwiftPlugin for generating Swift MMIO
  interfaces from CMSIS System View Description (SVD) files. Supports manual
  command-line usage and automatic build-time generation via SwiftPM
  plugin. [#74]
- Adds SVD2LLDB plugin for improved debugging of MMIO registers using LLDB.
  Enables interaction with device registers by name rather than raw memory
  addresses, with visual decoding support. [#98]
- Adds support for SVD enumerated values, automatically generating bit field
  projections from SVD enumerations. Fully closed enumerations become Swift
  enums, others become structs with safer API access. [#119]
- Adds support for `as:` parameter in `@Reserved` bit field macro. [#147]
- Always exposes interposer API (previously hidden behind compilation flag) with
  deprecation warnings when not using `FEATURE_INTERPOSABLE`. [#164]
- Adds `Projection` associated type to `BitField` protocol, requiring
  conformance to `BitFieldProjectable`. Renames existing `insert`/`extract`
  methods to `insertBits`/`extractBits` and adds new typed variants. [#130]
- Conforms all standard integer types (`UInt8`, `UInt16`, `UInt32`, `UInt64`,
  `Int8`, `Int16`, `Int32`, `Int64`) to `BitFieldProjectable`. [#129]

### Changes

- Renames `@RegisterBank` macro to `@RegisterBlock` to avoid confusion with ARM
  register banking terminology. [#68]
- Updates to Swift 6.1 as minimum required version, with Swift 6.2 prerelease
  swift-syntax for macro expansion fixes. [#163]
- Major XML parsing performance improvements by replacing FoundationXML with
  libexpat, avoiding objc bridging allocations and using non-copyable array
  types. [#167]
- Generates SVD bit fields in LSB to MSB order for consistent Swift interfaces
  regardless of XML ordering. [#169]
- Reduces use of dynamic arrays to improve compatibility with Embedded Swift's
  no-allocations mode. [#172]
- Updates SVD2Swift to generate RegisterArrays and adds support for exporting
  clusters. [#116] [#114]
- Adds support for common protocols with SVD types. [#109]

### Fixes

- Fixes bug in `@ReadOnly(bits: ...)` macro which caused it to use the write
  only expansion. [#120]
- Fixes use of interpolated strings in Embedded Swift. [#124]
- Fixes handling of access levels in generated `.storage` properties. [#153]
- Prevents generation of empty projected types. [#148]
- Adds diagnostics for invalid bit field ranges. [#140] [#171]

The 0.1.0 release includes contributions from [ahoppen], [kubamracek],
[Kyle-Ye], [MaxDesiatov], [rauhul], [ShenghaiWang], and [ugurkoltuk]. Thank you!

---

## [0.0.2] - 2024-02-07

- Quality of life improvements

### Additions

- Adds a variant of the `@RegisterBank` macro with offset, stride, and count
  arguments. This allows you to declare a logical vector of registers with a
  user-defined stride between them, e.g.
  `@RegisterBank(offset: 0x100, stride: 0x10, count: 0x8)`. [#65]
- Adds a variant of `Register.write` taking a builder closure:
  `write<T>(_: (inout Value.Write) -> (T)) -> T`. This method allows you to form
  a write value without needing to create a named temporary value. [#75]
- Adds conditional extension to `RawRepresentable` types conforming to
  `FixedWidthInteger` for easier adoption of `BitFieldProjectable`. Conforming
  types only need to provide an implementation for `bitWidth`. [#81]

### Changes

- Updates bit-field macros bits parameter to be generic over `BinaryInteger`
  `RangeExpression`s. You can now specify bit ranges using any Swift range
  syntax, e.g. `0..<1`, `0...1`, `0...`, `...1`, or `...`. [#43]
- Updates the MMIOVolatile bridge to eliminate the dependency on `stdint.h`,
  allowing you to build needing a copy of libc headers. [#52]
- Removes restrictions on computed properties for `@RegisterBank` and
  `@Register` macros. [#59]
- Updates error messages for members missing a macro annotation to include
  fix-its. [#64]

### Fixes

- Replaces the use of `hasFeature(Embedded)` with `$Embedded` for proper
  compilation condition checking. [#60]
- Corrects the generation of placeholder attributes for Macros with multiple
  arguments, ensuring proper commas between the arguments. [#63]
- Resolves build issues for 32-bit platforms, ensuring compatibility with
  watchOS. The use of 64-bit wide integers is now conditionally compiled based
  on target architecture. [#79]

The 0.0.2 release includes contributions from [rauhul] and [SamHastings1066].
Thank you!

## [0.0.1] - 2023-11-17

- **Swift MMIO** initial release.

### Additions

- Introduces `@RegisterBank` and `@RegisterBank(offset:)` macros, enabling you
  to define register groups directly in Swift code. [#2]
- Introduces `@Register` macro and bit field macros (`@Reserved`, `@ReadWrite`,
  `@ReadOnly`, `@WriteOnly`) for declaring registers composed of bit fields. Bit
  field macros take a range parameter which describes the subset of bits they
  reference (e.g., `@ReadWrite(bits: 3..<7)`). [#4]
- Enhances bit field macros to support discontiguous bit fields. They now accept
  a variadic list of bit ranges and automatically handle scattering/gathering
  from the relevant bits (e.g., `@ReadWrite(bits: 3..<7, 10..<12)`). [#10]
- Enhances bit field macros with type projections via a new `as:` parameter.
  Projections allow you to operation on bit fields using strong types instead of
  raw integers (e.g. `@ReadWrite(bits: 3..<7, as: A.self)`) [#27]
- Enhances registers with support for interposing reads and writes when
  compiling with `FEATURE_INTERPOSABLE`. You can use interposers to unit test
  drivers. This feature is enabled when building with the
  `SWIFT_MMIO_FEATURE_INTERPOSABLE` environment variable defined. [#31]

The 0.0.1 release includes contributions from [rauhul]. Thank you!

<!-- Link references for releases -->

[Unreleased]: https://github.com/apple/swift-mmio/compare/0.1.1...HEAD
[0.1.1]: https://github.com/apple/swift-mmio/releases/tag/0.1.1
[0.1.0]: https://github.com/apple/swift-mmio/releases/tag/0.1.0
[0.0.2]: https://github.com/apple/swift-mmio/releases/tag/0.0.2
[0.0.1]: https://github.com/apple/swift-mmio/releases/tag/0.0.1

<!-- Link references for pull requests -->

[#2]: https://github.com/apple/swift-mmio/pull/2
[#4]: https://github.com/apple/swift-mmio/pull/4
[#10]: https://github.com/apple/swift-mmio/pull/10
[#27]: https://github.com/apple/swift-mmio/pull/27
[#31]: https://github.com/apple/swift-mmio/pull/31
[#43]: https://github.com/apple/swift-mmio/pull/43
[#52]: https://github.com/apple/swift-mmio/pull/52
[#59]: https://github.com/apple/swift-mmio/pull/59
[#60]: https://github.com/apple/swift-mmio/pull/60
[#63]: https://github.com/apple/swift-mmio/pull/63
[#64]: https://github.com/apple/swift-mmio/pull/64
[#65]: https://github.com/apple/swift-mmio/pull/65
[#68]: https://github.com/apple/swift-mmio/pull/68
[#74]: https://github.com/apple/swift-mmio/pull/74
[#75]: https://github.com/apple/swift-mmio/pull/75
[#79]: https://github.com/apple/swift-mmio/pull/79
[#81]: https://github.com/apple/swift-mmio/pull/81
[#98]: https://github.com/apple/swift-mmio/pull/98
[#109]: https://github.com/apple/swift-mmio/pull/109
[#114]: https://github.com/apple/swift-mmio/pull/114
[#116]: https://github.com/apple/swift-mmio/pull/116
[#119]: https://github.com/apple/swift-mmio/pull/119
[#120]: https://github.com/apple/swift-mmio/pull/120
[#124]: https://github.com/apple/swift-mmio/pull/124
[#129]: https://github.com/apple/swift-mmio/pull/129
[#130]: https://github.com/apple/swift-mmio/pull/130
[#140]: https://github.com/apple/swift-mmio/pull/140
[#147]: https://github.com/apple/swift-mmio/pull/147
[#148]: https://github.com/apple/swift-mmio/pull/148
[#153]: https://github.com/apple/swift-mmio/pull/153
[#163]: https://github.com/apple/swift-mmio/pull/163
[#164]: https://github.com/apple/swift-mmio/pull/164
[#165]: https://github.com/apple/swift-mmio/pull/165
[#167]: https://github.com/apple/swift-mmio/pull/167
[#169]: https://github.com/apple/swift-mmio/pull/169
[#171]: https://github.com/apple/swift-mmio/pull/171
[#172]: https://github.com/apple/swift-mmio/pull/172

<!-- Link references for contributors -->

[ahoppen]: https://github.com/apple/swift-mmio/commits?author=ahoppen
[kubamracek]: https://github.com/apple/swift-mmio/commits?author=kubamracek
[Kyle-Ye]: https://github.com/apple/swift-mmio/commits?author=Kyle-Ye
[MaxDesiatov]: https://github.com/apple/swift-mmio/commits?author=MaxDesiatov
[rauhul]: https://github.com/apple/swift-mmio/commits?author=rauhul
[SamHastings1066]: https://github.com/apple/swift-mmio/commits?author=SamHastings1066
[ShenghaiWang]: https://github.com/apple/swift-mmio/commits?author=ShenghaiWang
[ugurkoltuk]: https://github.com/apple/swift-mmio/commits?author=ugurkoltuk
