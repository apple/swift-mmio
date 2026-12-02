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

#if canImport(MMIOMacros)
import SwiftSyntax
import SwiftSyntaxBuilder
import Testing

@testable import MMIOMacros

struct SyntaxStringInterpolationTests {
  @Test func appendInterpolationNodes_none() {
    let expected: DeclSyntax = "struct S {}"
    let decls: [DeclSyntax] = []
    let actual: DeclSyntax = "struct S {\(nodes: decls)}"
    #expect(expected.description == actual.description)
  }

  @Test func appendInterpolationNodes_one() {
    let expected: DeclSyntax = """
      struct S {
        var x = 1
      }
      """
    let decls: [DeclSyntax] = ["var x = 1"]
    let actual: DeclSyntax = """
      struct S {
        \(nodes: decls)
      }
      """
    #expect(expected.description == actual.description)
  }

  @Test func appendInterpolationNodes_manyMultiline() {
    let expected: DeclSyntax = """
      struct S {
        var x: Int {
          1
        }
        var y: Int {
          2
        }
      }
      """
    let decls: [DeclSyntax] = [
      """
      var x: Int {
        1
      }
      """,
      """
      var y: Int {
        2
      }
      """,
    ]
    let actual: DeclSyntax = """
      struct S {
        \(nodes: decls)
      }
      """
    #expect(expected.description == actual.description)
  }
}
#endif
