import Foundation
import MIFR

// MARK: - CLI Tool

@main
struct MIFRCLI {
    static func main() {
        let arguments = CommandLine.arguments.dropFirst()
        
        guard let command = arguments.first else {
            printUsage()
            exit(1)
        }
        
        switch command {
        case "devices":
            listDevices()
        case "monitor":
            monitorMIDI()
        case "send":
            sendMIDI(arguments: Array(arguments.dropFirst()))
        case "create":
            createMIDIFile(arguments: Array(arguments.dropFirst()))
        case "play":
            playMIDIFile(arguments: Array(arguments.dropFirst()))
        case "help":
            printUsage()
        default:
            print("❌ Unknown command: \(command)")
            printUsage()
            exit(1)
        }
    }
    
    // MARK: - Commands
    
    static func listDevices() {
        print("🎹 MIFR MIDI Device List")
        print("=======================")
        
        let deviceManager = MIDIDeviceManager.shared
        
        // List devices
        let devices = deviceManager.getDevices()
        if devices.isEmpty {
            print("📱 No MIDI devices found")
        } else {
            print("\n📱 MIDI Devices:")
            for (index, device) in devices.enumerated() {
                print("  \(index + 1). \(device.name)")
                print("     Manufacturer: \(device.manufacturer)")
                print("     Model: \(device.model)")
                print("     Online: \(device.isOnline ? "✅" : "❌")")
                print("     Entities: \(device.entityCount)")
                
                for entity in device.entities() {
                    print("       📡 Entity: \(entity.name)")
                    print("         Sources: \(entity.sourceCount)")
                    print("         Destinations: \(entity.destinationCount)")
                }
                print()
            }
        }
        
        // List sources
        let sources = deviceManager.getOnlineSources()
        if sources.isEmpty {
            print("📡 No MIDI sources available")
        } else {
            print("📡 MIDI Sources:")
            for (index, source) in sources.enumerated() {
                print("  \(index + 1). \(source.name) (ID: \(source.uniqueID))")
            }
        }
        
        // List destinations
        let destinations = deviceManager.getOnlineDestinations()
        if destinations.isEmpty {
            print("\n🎯 No MIDI destinations available")
        } else {
            print("\n🎯 MIDI Destinations:")
            for (index, destination) in destinations.enumerated() {
                print("  \(index + 1). \(destination.name) (ID: \(destination.uniqueID))")
            }
        }
    }
    
    static func monitorMIDI() {
        print("🎵 MIFR MIDI Monitor")
        print("===================")
        print("Press Ctrl+C to stop\n")
        
        let monitor = MIDIMonitor()
        monitor.start()
        
        // Keep the program running
        RunLoop.main.run()
    }
    
    static func sendMIDI(arguments: [String]) {
        guard arguments.count >= 2 else {
            print("❌ Usage: mifr send <destination> <command> [parameters...]")
            print("Commands:")
            print("  note <note> <velocity> [duration]")
            print("  cc <controller> <value>")
            print("  pc <program>")
            print("  bend <value>")
            print("  clock")
            print("  start")
            print("  stop")
            exit(1)
        }
        
        let destinationName = arguments[0]
        let command = arguments[1]
        let params = Array(arguments.dropFirst(2))
        
        let deviceManager = MIDIDeviceManager.shared
        guard let destination = deviceManager.findDestination(named: destinationName) else {
            print("❌ Destination not found: \(destinationName)")
            exit(1)
        }
        
        let midiOutput = MIDIOutput()
        
        do {
            try midiOutput.start()
            
            switch command {
            case "note":
                guard params.count >= 2 else {
                    print("❌ Usage: mifr send <destination> note <note> <velocity> [duration]")
                    exit(1)
                }
                
                let noteStr = params[0]
                let velocity = UInt8(params[1]) ?? 64
                
                if let note = MIDIUtilities.noteFromName(noteStr) {
                    try midiOutput.sendNoteOn(note: note, velocity: velocity, to: destination)
                    print("🎵 Sent note: \(noteStr) (velocity: \(velocity))")
                    
                    if let duration = params.count > 2 ? Double(params[2]) : nil {
                        Thread.sleep(forTimeInterval: duration)
                        try midiOutput.sendNoteOff(note: note, to: destination)
                        print("🔇 Note off: \(noteStr)")
                    }
                } else {
                    print("❌ Invalid note: \(noteStr)")
                    exit(1)
                }
                
            case "cc":
                guard params.count >= 2 else {
                    print("❌ Usage: mifr send <destination> cc <controller> <value>")
                    exit(1)
                }
                
                let controller = UInt8(params[0]) ?? 0
                let value = UInt8(params[1]) ?? 0
                
                try midiOutput.sendControlChange(controller: controller, value: value, to: destination)
                print("🎛️ Sent control change: \(controller) = \(value)")
                
            case "pc":
                guard params.count >= 1 else {
                    print("❌ Usage: mifr send <destination> pc <program>")
                    exit(1)
                }
                
                let program = UInt8(params[0]) ?? 0
                try midiOutput.sendProgramChange(program: program, to: destination)
                print("🎼 Sent program change: \(program)")
                
            case "bend":
                guard params.count >= 1 else {
                    print("❌ Usage: mifr send <destination> bend <value>")
                    exit(1)
                }
                
                let value = UInt16(params[0]) ?? 8192
                try midiOutput.sendPitchBend(value: value, to: destination)
                print("🎚️ Sent pitch bend: \(value)")
                
            case "clock":
                try midiOutput.sendTimingClock(to: destination)
                print("⏱️ Sent timing clock")
                
            case "start":
                try midiOutput.sendStart(to: destination)
                print("▶️ Sent start")
                
            case "stop":
                try midiOutput.sendStop(to: destination)
                print("⏹️ Sent stop")
                
            default:
                print("❌ Unknown command: \(command)")
                exit(1)
            }
            
        } catch {
            print("❌ MIDI error: \(error)")
            exit(1)
        }
    }
    
    static func createMIDIFile(arguments: [String]) {
        guard arguments.count >= 2 else {
            print("❌ Usage: mifr create <output-file> <type> [parameters...]")
            print("Types:")
            print("  scale")
            print("  chord")
            print("  custom <notes...>")
            exit(1)
        }
        
        let outputFile = arguments[0]
        let type = arguments[1]
        let params = Array(arguments.dropFirst(2))
        
        do {
            let midiFile: MIDIFile
            
            switch type {
            case "scale":
                midiFile = MIDIUtilities.createCMajorScale()
                print("🎵 Created C major scale")
                
            case "chord":
                midiFile = MIDIUtilities.createChordProgression()
                print("🎵 Created chord progression")
                
            case "custom":
                guard !params.isEmpty else {
                    print("❌ Usage: mifr create <output-file> custom <note1> <note2> ...")
                    exit(1)
                }
                
                var events: [MIDIEvent] = []
                var currentTime: UInt32 = 0
                
                for noteStr in params {
                    if let note = MIDIUtilities.noteFromName(noteStr) {
                        // Note on
                        events.append(MIDIEvent(deltaTime: currentTime, type: .noteOn(channel: 1, note: note, velocity: 64)))
                        currentTime = 480 // Quarter note duration
                        
                        // Note off
                        events.append(MIDIEvent(deltaTime: 0, type: .noteOff(channel: 1, note: note, velocity: 0)))
                    } else {
                        print("⚠️ Invalid note: \(noteStr), skipping")
                    }
                }
                
                let track = MIDITrack(events: events)
                midiFile = MIDIFile(format: 1, timeDivision: 480, tracks: [track])
                print("🎵 Created custom sequence with \(params.count) notes")
                
            default:
                print("❌ Unknown type: \(type)")
                exit(1)
            }
            
            try midiFile.save(to: outputFile)
            print("✅ Saved MIDI file: \(outputFile)")
            
        } catch {
            print("❌ Error creating MIDI file: \(error)")
            exit(1)
        }
    }
    
    static func playMIDIFile(arguments: [String]) {
        guard arguments.count >= 2 else {
            print("❌ Usage: mifr play <midi-file> <destination>")
            exit(1)
        }
        
        let midiFile = arguments[0]
        let destinationName = arguments[1]
        
        let deviceManager = MIDIDeviceManager.shared
        guard let destination = deviceManager.findDestination(named: destinationName) else {
            print("❌ Destination not found: \(destinationName)")
            exit(1)
        }
        
        do {
            let file = try MIDIFile.load(from: midiFile)
            print("🎵 Playing MIDI file: \(midiFile)")
            print("   Format: \(file.format)")
            print("   Time division: \(file.timeDivision)")
            print("   Tracks: \(file.tracks.count)")
            
            let midiOutput = MIDIOutput()
            try midiOutput.start()
            
            // Simple playback - just send all note events
            for (trackIndex, track) in file.tracks.enumerated() {
                print("   Track \(trackIndex): \(track.events.count) events")
                
                for event in track.events {
                    switch event.type {
                    case .noteOn(let channel, let note, let velocity):
                        if velocity > 0 {
                            try midiOutput.sendNoteOn(note: note, velocity: velocity, channel: channel, to: destination)
                            print("     🎵 Note on: \(MIDIUtilities.noteName(note)) (velocity: \(velocity))")
                        }
                        
                    case .noteOff(let channel, let note, _):
                        try midiOutput.sendNoteOff(note: note, channel: channel, to: destination)
                        print("     🔇 Note off: \(MIDIUtilities.noteName(note))")
                        
                    case .controlChange(let channel, let controller, let value):
                        try midiOutput.sendControlChange(controller: controller, value: value, channel: channel, to: destination)
                        print("     🎛️ CC: \(controller) = \(value)")
                        
                    case .programChange(let channel, let program):
                        try midiOutput.sendProgramChange(program: program, channel: channel, to: destination)
                        print("     🎼 PC: \(program)")
                        
                    default:
                        break
                    }
                    
                    // Simple timing - just a small delay
                    Thread.sleep(forTimeInterval: 0.1)
                }
            }
            
            print("✅ Playback complete")
            
        } catch {
            print("❌ Error playing MIDI file: \(error)")
            exit(1)
        }
    }
    
    // MARK: - Helpers
    
    static func printUsage() {
        print("🎹 MIFR - MIDI Framework CLI Tool")
        print("=================================")
        print()
        print("Usage: mifr <command> [arguments...]")
        print()
        print("Commands:")
        print("  devices                    List all MIDI devices, sources, and destinations")
        print("  monitor                    Monitor MIDI input in real-time")
        print("  send <dest> <cmd> [args]   Send MIDI messages to a destination")
        print("  create <file> <type> [args] Create a MIDI file")
        print("  play <file> <dest>         Play a MIDI file to a destination")
        print("  help                       Show this help message")
        print()
        print("Examples:")
        print("  mifr devices")
        print("  mifr monitor")
        print("  mifr send \"IAC Driver Bus 1\" note C4 64")
        print("  mifr send \"IAC Driver Bus 1\" cc 7 100")
        print("  mifr create scale.mid scale")
        print("  mifr create custom.mid custom C4 D4 E4 F4")
        print("  mifr play scale.mid \"IAC Driver Bus 1\"")
        print()
        print("Note: Replace \"IAC Driver Bus 1\" with an actual destination name from 'mifr devices'")
    }
}

// MARK: - MIDI Monitor for CLI

class MIDIMonitor: MIDIInputDelegate {
    private let midiInput = MIDIInput()
    private var messageCount = 0
    
    func start() {
        midiInput.delegate = self
        
        do {
            try midiInput.start()
            
            let sources = MIDIDeviceManager.shared.getOnlineSources()
            if sources.isEmpty {
                print("⚠️  No MIDI sources available")
                print("   Connect a MIDI device or create a virtual MIDI port")
            } else {
                print("📡 Connected to \(sources.count) MIDI source(s)")
            }
            
        } catch {
            print("❌ Failed to start MIDI input: \(error)")
            exit(1)
        }
    }
    
    func midiInput(_ input: MIDIInput, didReceiveMessage message: MIDIMessage) {
        messageCount += 1
        let timestamp = String(format: "%.3f", Double(message.timestamp) / 1000000.0)
        
        print("[\(timestamp)] #\(messageCount) \(message.type) - Channel \(message.channel)")
        
        switch message.type {
        case .noteOn:
            if let note = message.noteNumber, let velocity = message.velocity {
                let noteName = MIDIUtilities.noteName(note)
                let frequency = MIDIUtilities.noteToFrequency(note)
                print("   🎵 Note On: \(noteName) (MIDI: \(note), Freq: \(String(format: "%.1f", frequency)) Hz, Velocity: \(velocity))")
            }
            
        case .noteOff:
            if let note = message.noteNumber {
                let noteName = MIDIUtilities.noteName(note)
                print("   🔇 Note Off: \(noteName) (MIDI: \(note))")
            }
            
        case .controlChange:
            if let controller = message.controllerNumber, let value = message.controllerValue {
                print("   🎛️  Control Change: \(controller) = \(value)")
            }
            
        case .programChange:
            if let program = message.programNumber {
                print("   🎼 Program Change: \(program)")
            }
            
        case .pitchBend:
            if let value = message.pitchBendValue {
                let semitones = MIDIUtilities.pitchBendToSemitones(value)
                print("   🎚️  Pitch Bend: \(String(format: "%.2f", semitones)) semitones")
            }
            
        default:
            let hexString = message.data.map { String(format: "0x%02X", $0) }.joined(separator: " ")
            print("   ❓ Unknown: \(hexString)")
        }
    }
} 