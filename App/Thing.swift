//
//  Thing.swift
//  SwiftUICoreiOS18Repro
//
//  Created by Rhys Morgan on 27/08/2026.
//

import SwiftUI

public struct Thing: View {
  @State private var count = 0
  
  public init() {}
  
  public var body: some View {
    VStack {
      Button("Increment") {
        count += 1
      }
      Text("Count: \(count)")
      Button("Reset") {
        count = 0
      }
    }
  }
}

