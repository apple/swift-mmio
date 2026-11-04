//===----------------------------------------------------------------------===//
//
// This source file is part of the Swift MMIO open source project
//
// Copyright (c) 2023 Apple Inc. and the Swift project authors
// Licensed under Apache License v2.0 with Runtime Library Exception
//
// See https://swift.org/LICENSE.txt for license information
//
//===----------------------------------------------------------------------===//

import SwiftSyntax
import SwiftSyntaxBuilder

struct BitFieldDescription {
  var attribute: AttributeSyntax
  var accessLevel: DeclModifierSyntax?
  var bitWidth: Int
  var type: any BitFieldMacro.Type
  var fieldName: IdentifierPatternSyntax
  var fieldType: TypeSyntax
  var bitRanges: [BitRange]
  var bitRangeExpressions: [ExprSyntax]
  var projectedType: ExprSyntax?
}

extension BitFieldDescription {
  // FIXME: compute this once
  func storageType() -> TypeSyntax {
    "Swift::UInt\(raw: self.bitWidth)"
  }

  func clampedRange(_ bitRange: BitRange) -> ClosedRange<Int> {
    bitRange.canonicalizedClosedRange.clamped(to: 0...(self.bitWidth - 1))
  }

  /// The number of bits in the field.
  ///
  /// This is the sum of the widths of the ranges in the expansion, so it is
  /// equal to the `bitWidth` of the bit field type at runtime.
  var fieldBitWidth: Int {
    var fieldBitWidth = 0
    for bitRange in self.bitRanges {
      fieldBitWidth += self.clampedRange(bitRange).count
    }
    return fieldBitWidth
  }

  /// The type of the field in the `Read` and `Write` views.
  ///
  /// This is the `as:` type of the macro. If the macro has no `as:` argument,
  /// it is a `BitVector` of the width of the field.
  var projection: ExprSyntax {
    if let projectedType = self.projectedType {
      return projectedType.trimmed
    }
    return "BitVector<\(raw: self.fieldBitWidth)>"
  }
}

extension BitFieldDescription {
  func declarations() -> [DeclSyntax] {
    precondition(!self.bitRanges.isEmpty)
    let bitRanges = self.bitRanges.reversed().reduce("_MMIOBitFieldRangeEnd") {
      // Clamp to the storage width; a partial range has an open bound.
      let range = Range(self.clampedRange($1))
      let (lowerBound, upperBound) = (range.lowerBound, range.upperBound)
      return "_MMIOBitFieldRange<\(lowerBound), \(upperBound), \($0)>"
    }
    return [
      """
      \(self.accessLevel)typealias \(self.fieldType) = _MMIOBitField<Self, \
      \(self.storageType()), \(self.projection), \(raw: bitRanges)>
      """
    ]
  }
}

extension BitFieldDescription {
  func rawVariableDeclaration() -> DeclSyntax {
    """
    @export(implementation) @inline(__always)
    \(self.accessLevel)var \(self.fieldName): \(self.storageType()) {
      @export(implementation) @inline(__always) get {
        \(self.fieldType).extractBits(from: self.storage)
      }
      @export(implementation) @inline(__always) set {
        \(self.fieldType).insertBits(newValue, into: &self.storage)
      }
    }
    """
  }

  func readWriteVariableDeclaration() -> DeclSyntax? {
    guard self.type.isReadable, self.type.isWriteable else { return nil }

    return """
      @export(implementation) @inline(__always)
      \(self.accessLevel)var \(self.fieldName): \(self.projection) {
        @export(implementation) @inline(__always) get {
          \(self.fieldType).extract(from: self.storage)
        }
        @export(implementation) @inline(__always) set {
          \(self.fieldType).insert(newValue, into: &self.storage)
        }
      }
      """
  }

  func readVariableDeclaration() -> DeclSyntax? {
    guard self.type.isReadable else { return nil }

    return """
      @export(implementation) @inline(__always)
      \(self.accessLevel)var \(self.fieldName): \(self.projection) {
        @export(implementation) @inline(__always) get {
          \(self.fieldType).extract(from: self.storage)
        }
      }
      """
  }

  func writeVariableDeclaration() -> DeclSyntax? {
    guard self.type.isWriteable else { return nil }

    // FIXME: improve warning message
    // blocked-by: rdar://116130327 (Customizable deprecation messages)

    return """
      @export(implementation) @inline(__always)
      \(self.accessLevel)var \(self.fieldName): \(self.projection) {
        @available(*, deprecated, message: "API misuse; read from write view returns the value to be written, not the value initially read.")
        @export(implementation) @inline(__always) get {
          \(self.fieldType).extract(from: self.storage)
        }
        @export(implementation) @inline(__always) set {
          \(self.fieldType).insert(newValue, into: &self.storage)
        }
      }
      """
  }
}
