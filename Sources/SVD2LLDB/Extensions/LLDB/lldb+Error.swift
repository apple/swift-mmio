//===----------------------------------------------------------------------===//
//
// This source file is part of the Swift MMIO open source project
//
// Copyright (c) 2024 Apple Inc. and the Swift project authors
// Licensed under Apache License v2.0 with Runtime Library Exception
//
// See https://swift.org/LICENSE.txt for license information
//
//===----------------------------------------------------------------------===//

import CLLDB

extension lldb {
  struct Error {
    var description: String

    init(_ error: lldb.SBError) {
      if error.IsValid(), let cString = unsafe lldb.GetCString(error) {
        self.description = unsafe String(cString: cString)
      } else {
        self.description = ""
      }
    }
  }
}

extension lldb.Error: CustomStringConvertible {}

extension lldb.Error: Swift.Error {}
