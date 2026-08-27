//
//  SwiftUICoreiOS18ReproApp.swift
//  SwiftUICoreiOS18Repro
//
//  Created by Rhys Morgan on 27/08/2026.
//

import SwiftUI

@main
struct SwiftUICoreiOS18ReproApp: App {
  var body: some Scene {
    WindowGroup {
      ContentView()
    }
  }
}

struct ContentView: View {
  var body: some View {
    VStack {
      Image(systemName: "globe")
        .imageScale(.large)
        .foregroundStyle(.tint)
      Text("Hello, world!")
    }
    .padding()
  }
}
