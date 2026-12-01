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

import SwiftCompilerPlugin
import SwiftSyntaxMacros

// FIXME: Use `@inline(always)` in place of `@inline(__always)` when
// rdar://194022202 is fixed. The macros in this module emit
// `@inline(__always)`. When the compiler inlines generic code with
// `@inline(always)`, it loads the full witness tables of the concrete types,
// which makes -Onone builds of clients much slower.

@main
struct CompilerPluginMain: CompilerPlugin {
  let providingMacros: [any Macro.Type] = [
    // RegisterBlock macros
    RegisterBlockMacro.self,
    RegisterBlockScalarMemberMacro.self,
    RegisterBlockArrayMemberMacro.self,
    // Register macros
    RegisterMacro.self,
    ReservedMacro.self,
    ReadWriteMacro.self,
    ReadOnlyMacro.self,
    WriteOnlyMacro.self,
  ]
}
