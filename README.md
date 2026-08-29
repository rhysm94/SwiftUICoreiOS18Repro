# SwiftUICore x iOS 18 `LazyState` runtime crash repro

> [!NOTE]
> Human-written bug write-up!

Xcode 27 introduces the new `@State` macro, which - when used as `@State private var` - generates code which references `LazyState`. This is a type that existed in the iOS 17+ SDK, but was - until now - inaccessible.

In iOS 17 and 18, this type lived in SwiftUI.framework, but iOS 26 onwards moved it to the modularised SwiftUICore.framework.
When Apple have moved types from SwiftUI to SwiftUICore before, `$ld$previous` entries were added to the `SwiftUICore.tbd` file to tell the linker where to find the original type. This has not happened for `LazyState`, however.

Most modules *cannot* link against SwiftUICore directly though, and SwiftUI re-exports it, so this isn't an issue in most cases. SwiftUICore's `tbd` file gives a list of modules it allows to link against it - `allowable-clients`. `ld` checks this list, and rejects linking if these don't match – e.g. `AppKit`, `SwiftUI`, `UIKKit`, etc. are allowed to link against it.

Unfortunately, as I've discovered, `ld` links pretty optimistically, using only client name prefixing for determining if a module is allowed to link - in this case, a module named anything from `UIKi`, `UIK`, `UI`, `U`, `AppKi`, `AppK`, `App`, etc. would be allowed to link against SwiftUICore. Again, this isn't an issue in *most* cases.

Double unfortunately, the app I work on daily has a module named `App`, which means it's been linking directly against `SwiftUICore` all this time. Xcode 27's automatic upgrade of `@State` to a macro that expands to `LazyState` now tries to access the symbol via `SwiftUICore`, where it doesn't exist on iOS 18. The missing `$ld$previous` entry in `SwiftUICore.tbd` means iOS 18 can't re-point the symbol to the right place, and ultimately, the app crashes at runtime with an error something like this:

```
dyld: Symbol not found:  _$s7SwiftUI9LazyStateV7StorageOMn
  Referenced from: .../SwiftUICoreiOS18Repro.app/App.framework/App
  Expected in:     .../iOS 18.6.simruntime/.../SwiftUICore.framework/SwiftUICore
```

SwiftUICore, as distributed by Xcode 27, needs to add the `$ld$previous` entries, so that `LazyState` can be successfully linked.

A workaround I've found is forcibly preventing my `App` module from auto-linking against SwiftUICore by adding this to the `OTHER_SWIFT_FLAGS`: `-Xfrontend -disable-autolink-framework -Xfrontend SwiftUICore`
