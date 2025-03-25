# MemoryLeakDemo

A SwiftUI iOS application demonstrating memory leak patterns and their detection in Swift applications.

## Overview

This project showcases a common memory leak scenario in Swift caused by strong reference cycles (retain cycles). It provides a visual demonstration of how objects can remain in memory even after they should be deallocated.

## Features

- **Visual Memory Leak Demonstration**: Interactive UI showing real-time count of living instances
- **SwiftData Integration**: Demonstrates data persistence with SwiftData
- **Memory Tracking**: Real-time monitoring of object lifecycle
- **Educational Tool**: Perfect for learning about memory management in Swift

## Memory Leak Pattern

The app demonstrates a classic retain cycle:

```swift
class MemLeak {
  var handler: (() -> Void)?
  
  init(value: Int) {
    // Strong reference cycle: self captures handler, handler captures self
    handler = {
      self.doSomething()
    }
  }
}
```

### The Problem

1. `MemLeak` instance holds a strong reference to `handler` closure
2. The closure captures `self` strongly
3. This creates a retain cycle preventing deallocation
4. Objects remain in memory even after views are dismissed

### Expected Behavior

- **Without leak**: Living instances should return to 0 after closing detail view
- **With leak**: Living instances count keeps increasing

## Project Structure

```
MemoryLeakDemo/
├── MemoryLeakDemo/
│   ├── MemoryLeakDemoApp.swift    # App entry point
│   ├── ContentView.swift           # Main navigation view
│   ├── MemLeak.swift              # Memory leak demonstration
│   ├── Item.swift                 # SwiftData model
├── MemoryLeakDemoTests/           # Unit tests
└── MemoryLeakDemoUITests/         # UI tests
```

## Requirements

- iOS 18.0+
- Xcode 16.0+
- Swift 6.0+

## Installation

1. Clone the repository:
```bash
git clone https://github.com/yourusername/MemoryLeakDemo.git
```

2. Open the project:
```bash
cd MemoryLeakDemo
open MemoryLeakDemo.xcodeproj
```

3. Build and run the project in Xcode

## Usage

1. Launch the app
2. Tap "Show Memory Leak" from the main menu
3. Tap "Show Detail View (Creates MemLeak)" button
4. Close the detail view
5. Observe that the "Living in memory" count does not decrease to 0

## How to Fix the Memory Leak

To fix this leak, use `[weak self]` or `[unowned self]` in the closure:

```swift
handler = { [weak self] in
  self?.doSomething()
}
```

## Testing

Run tests using:
```bash
xcodebuild -scheme MemoryLeakDemo -destination 'platform=iOS Simulator,name=iPhone 17' test
```

Or use Xcode's Test Navigator (⌘+6).

## Profiling with Instruments

1. Run the app with Instruments (⌘+I)
2. Select "Leaks" or "Allocations" instrument
3. Interact with the app to create instances
4. Observe memory growth in the profiler

## License

This project is available for educational purposes.

## Author

Created by Vasuki Uday Kiran Vudathala

## Contributing

This is a demonstration project. Feel free to fork and experiment with different memory leak scenarios.
