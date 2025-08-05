# MIFR - MIDI Framework for Swift

A comprehensive MIDI framework for Swift that provides high-level abstractions for MIDI device management, real-time MIDI communication, and MIDI file handling.

## Features

- **Device Management**: Discover and manage MIDI devices, sources, and destinations
- **Real-time MIDI I/O**: Send and receive MIDI messages in real-time
- **MIDI File Support**: Read, write, and manipulate MIDI files
- **High-level Abstractions**: Easy-to-use APIs for common MIDI operations
- **Cross-platform**: Works on macOS and iOS
- **No Dependencies**: Pure Swift implementation using Core MIDI

## Installation

### Swift Package Manager

Add the following to your `Package.swift`:

```swift
dependencies: [
    .package(url: "https://github.com/yourusername/mifr.git", from: "1.0.0")
]
```

Or add it directly in Xcode:
1. File → Add Package Dependencies
2. Enter the repository URL
3. Select the version you want to use

## Quick Start

### Basic Usage

```swift
import MIFR

// Discover MIDI devices
let deviceManager = MIDIDeviceManager.shared
let devices = deviceManager.getDevices()
let sources = deviceManager.getSources()
let destinations = deviceManager.getDestinations()

print("Available devices: \(devices.map { $0.name })")
print("Available sources: \(sources.map { $0.name })")
print("Available destinations: \(destinations.map { $0.name })")
```

### Real-time MIDI Input

```swift
import MIFR

class MyMIDIHandler: MIDIInputDelegate {
    func midiInput(_ input: MIDIInput, didReceiveMessage message: MIDIMessage) {
        switch message.type {
        case .noteOn:
            if let note = message.noteNumber, let velocity = message.velocity {
                print("Note On: \(MIDIUtilities.noteName(note)) (velocity: \(velocity))")
            }
        case .noteOff:
            if let note = message.noteNumber {
                print("Note Off: \(MIDIUtilities.noteName(note))")
            }
        case .controlChange:
            if let controller = message.controllerNumber, let value = message.controllerValue {
                print("Control Change: \(controller) = \(value)")
            }
        default:
            break
        }
    }
}

// Set up MIDI input
let midiInput = MIDIInput()
let handler = MyMIDIHandler()
midiInput.delegate = handler

do {
    try midiInput.start()
    print("MIDI input started")
} catch {
    print("Failed to start MIDI input: \(error)")
}
```

### Real-time MIDI Output

```swift
import MIFR

// Set up MIDI output
let midiOutput = MIDIOutput()

do {
    try midiOutput.start()
    
    // Get a destination
    let destinations = MIDIDeviceManager.shared.getDestinations()
    guard let destination = destinations.first else {
        print("No MIDI destinations available")
        return
    }
    
    // Send a note
    try midiOutput.sendNoteOn(note: 60, velocity: 64, to: destination) // Middle C
    try midiOutput.sendNoteOff(note: 60, to: destination)
    
    // Send a control change
    try midiOutput.sendControlChange(controller: 7, value: 100, to: destination) // Volume
    
    // Send a program change
    try midiOutput.sendProgramChange(program: 0, to: destination) // Piano
    
} catch {
    print("MIDI output error: \(error)")
}
```

### MIDI File Handling

```swift
import MIFR

// Create a simple MIDI file
let cMajorScale = MIDIUtilities.createCMajorScale()
try cMajorScale.save(to: "/path/to/scale.mid")

// Load a MIDI file
let midiFile = try MIDIFile.load(from: "/path/to/song.mid")
print("File format: \(midiFile.format)")
print("Time division: \(midiFile.timeDivision)")
print("Number of tracks: \(midiFile.tracks.count)")

// Access notes in a track
for (index, track) in midiFile.tracks.enumerated() {
    let notes = track.notes
    print("Track \(index): \(notes.count) notes")
    
    for note in notes {
        print("  \(note.name) (velocity: \(note.velocity), duration: \(note.duration))")
    }
}
```

### Creating Custom MIDI Files

```swift
import MIFR

// Create a custom MIDI file
var events: [MIDIEvent] = []

// Add some notes
let notes: [(UInt8, UInt32)] = [
    (60, 0),   // C4 at time 0
    (62, 480), // D4 at time 480
    (64, 960), // E4 at time 960
    (65, 1440) // F4 at time 1440
]

for (note, time) in notes {
    // Note on
    events.append(MIDIEvent(deltaTime: time, type: .noteOn(channel: 1, note: note, velocity: 64)))
    // Note off (after 480 ticks)
    events.append(MIDIEvent(deltaTime: 480, type: .noteOff(channel: 1, note: note, velocity: 0)))
}

let track = MIDITrack(events: events)
let midiFile = MIDIFile(format: 1, timeDivision: 480, tracks: [track])

try midiFile.save(to: "/path/to/custom.mid")
```

## API Reference

### Core Types

- `MIDIMessage`: Represents a MIDI message with data and metadata
- `MIDINote`: Represents a MIDI note with timing information
- `MIDIMessageType`: Enumeration of all MIDI message types
- `MIDIControlChange`: Enumeration of MIDI control change types

### Device Management

- `MIDIDeviceManager`: Singleton for discovering and managing MIDI devices
- `MIDIDevice`: Represents a MIDI device
- `MIDISource`: Represents a MIDI input endpoint
- `MIDIDestination`: Represents a MIDI output endpoint

### Real-time MIDI

- `MIDIInput`: Class for receiving MIDI messages
- `MIDIOutput`: Class for sending MIDI messages
- `MIDIInputDelegate`: Protocol for MIDI input callbacks

### MIDI Files

- `MIDIFile`: Represents a MIDI file with tracks and metadata
- `MIDITrack`: Represents a MIDI track with events
- `MIDIEvent`: Represents a MIDI event with timing and data
- `MIDIEventType`: Enumeration of MIDI event types

### Utilities

- `MIDIUtilities`: Static utility functions for MIDI operations
- Extensions on core types for convenience methods

## Examples

### MIDI Monitor

```swift
import MIFR

class MIDIMonitor: MIDIInputDelegate {
    func midiInput(_ input: MIDIInput, didReceiveMessage message: MIDIMessage) {
        let timestamp = String(format: "%.3f", Double(message.timestamp) / 1000000.0)
        print("[\(timestamp)] \(message.type) - Channel \(message.channel)")
        
        switch message.type {
        case .noteOn:
            if let note = message.noteNumber, let velocity = message.velocity {
                print("  Note: \(MIDIUtilities.noteName(note)) (velocity: \(velocity))")
            }
        case .noteOff:
            if let note = message.noteNumber {
                print("  Note: \(MIDIUtilities.noteName(note))")
            }
        case .controlChange:
            if let controller = message.controllerNumber, let value = message.controllerValue {
                print("  Controller: \(controller) = \(value)")
            }
        case .programChange:
            if let program = message.programNumber {
                print("  Program: \(program)")
            }
        case .pitchBend:
            if let value = message.pitchBendValue {
                let semitones = MIDIUtilities.pitchBendToSemitones(value)
                print("  Pitch Bend: \(semitones) semitones")
            }
        default:
            print("  Data: \(message.data.map { String(format: "0x%02X", $0) }.joined(separator: " "))")
        }
    }
}
```

### MIDI Player

```swift
import MIFR

class MIDIPlayer {
    private let midiOutput: MIDIOutput
    private let destination: MIDIDestination
    private var activeNotes: Set<UInt8> = []
    
    init(destination: MIDIDestination) throws {
        self.midiOutput = MIDIOutput()
        self.destination = destination
        try midiOutput.start()
    }
    
    func playNote(_ note: UInt8, velocity: UInt8 = 64) throws {
        try midiOutput.sendNoteOn(note: note, velocity: velocity, to: destination)
        activeNotes.insert(note)
    }
    
    func stopNote(_ note: UInt8) throws {
        try midiOutput.sendNoteOff(note: note, to: destination)
        activeNotes.remove(note)
    }
    
    func stopAllNotes() throws {
        for note in activeNotes {
            try midiOutput.sendNoteOff(note: note, to: destination)
        }
        activeNotes.removeAll()
    }
    
    func setVolume(_ volume: UInt8) throws {
        try midiOutput.sendControlChange(controller: 7, value: volume, to: destination)
    }
    
    func setProgram(_ program: UInt8) throws {
        try midiOutput.sendProgramChange(program: program, to: destination)
    }
}
```

## Requirements

- iOS 16.0+ / macOS 13.0+
- Swift 5.9+
- Xcode 15.0+

## License

This project is licensed under the MIT License - see the LICENSE file for details.

## Contributing

Contributions are welcome! Please feel free to submit a Pull Request.

## Support

If you encounter any issues or have questions, please open an issue on GitHub. 