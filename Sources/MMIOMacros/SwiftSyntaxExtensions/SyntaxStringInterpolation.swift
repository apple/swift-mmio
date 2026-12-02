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

extension SyntaxStringInterpolation {
  mutating func appendInterpolation(nodes: [some SyntaxProtocol]) {
    let newline = UInt8(ascii: "\n")
    let indentation = Array("  ".utf8)
    var text: [UInt8] = []
    for (index, node) in nodes.enumerated() {
      if index > 0 {
        text.append(newline)
        text.append(contentsOf: indentation)
      }
      for byte in node.syntaxTextBytes {
        text.append(byte)
        if byte == newline { text.append(contentsOf: indentation) }
      }
    }
    self.appendInterpolation(raw: String(decoding: text, as: UTF8.self))
  }
}
