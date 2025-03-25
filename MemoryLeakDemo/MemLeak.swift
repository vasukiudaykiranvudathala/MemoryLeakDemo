//
//  MemLeak.swift
//  MemoryLeakDemo
//
//  Created by Vasuki Uday Kiran Vudathala on 3/23/26.

import SwiftUI

class MemLeak {
  static var livingInstances = 0
  
  var handler: (() -> Void)?
  let value: Int
  let largeData: [Int]

  init(value: Int) {
    self.value = value
    // Allocate 1MB of data to make it visible in Instruments
    self.largeData = Array(repeating: value, count: 250_000)
    MemLeak.livingInstances += 1
    handler = {
      self.doSomething()
    }
  }

  func doSomething() {
  }

  deinit {
    MemLeak.livingInstances -= 1
  }
}

struct MemLeakDemoView: View {
  @State private var showDetail = false
  @State private var counter = 0
  @State private var refreshID = UUID()

  var body: some View {
    VStack(spacing: 20) {
      Text("Memory Leak Demo")
        .font(.title)
        .padding()
      
      VStack(spacing: 10) {
        Text("Created instances: \(counter)")
          .font(.headline)
        
        Text("Living in memory: \(MemLeak.livingInstances)")
          .font(.title2)
          .foregroundColor(MemLeak.livingInstances > 0 ? .red : .green)
          .bold()
          .id(refreshID)
      }
      .padding()
      .background(Color.gray.opacity(0.1))
      .cornerRadius(10)
      
      Button("Show Detail View (Creates MemLeak)") {
        counter += 1
        showDetail = true
      }
      .buttonStyle(.borderedProminent)
      
      Text("⚠️ After closing detail view:\nLiving count should be 0, but it stays at \(counter)!")
        .font(.caption)
        .foregroundColor(.red)
        .multilineTextAlignment(.center)
        .padding()
    }
    .sheet(isPresented: $showDetail) {
      DetailViewWithLeak(instanceNumber: counter)
    }
    .onChange(of: showDetail) { _, newValue in
      if !newValue {
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
          refreshID = UUID()
        }
      }
    }
  }
}

struct DetailViewWithLeak: View {
  @Environment(\.dismiss) private var dismiss
  let instanceNumber: Int
  let memLeak: MemLeak
  
  init(instanceNumber: Int) {
    self.instanceNumber = instanceNumber
    self.memLeak = MemLeak(value: instanceNumber)
    print("🔴 Created MemLeak #\(instanceNumber)")
  }

  var body: some View {
    NavigationView {
      VStack(spacing: 20) {
        Text("Detail View")
          .font(.title)
        
        Text("Instance #\(memLeak.value)")
          .font(.headline)
        
        Button("Call Handler") {
          memLeak.handler?()
        }
        .buttonStyle(.bordered)
        
        Text("Close this view and check console.\nYou should NOT see deinit message!")
          .font(.caption)
          .foregroundColor(.red)
          .multilineTextAlignment(.center)
          .padding()
      }
      .padding()
      .toolbar {
        ToolbarItem(placement: .navigationBarTrailing) {
          Button("Close") {
            dismiss()
          }
        }
      }
    }
  }
}
