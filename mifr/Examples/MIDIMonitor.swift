import Foundation
import MIFR

/// Example MIDI Monitor Application
/// This demonstrates how to use the MIFR framework to monitor MIDI input
class MIDIMonitor: MIDIInputDelegate {
    private let midiInput = MIDIInput()
    private var messageCount = 0
    
    func start() {
        print("🎹 MIFR MIDI Monitor")
        print("==================")
        
        // Set up MIDI input
        midiInput.delegate = self
        
        do {
            try midiInput.start()
            print("✅ MIDI input started successfully")
            
            // Show available sources
            let sources = MIDIDeviceManager.shared.getOnlineSources()
            if sources.isEmpty {
                print("⚠️  No MIDI sources available")
                print("   Connect a MIDI device or create a virtual MIDI port")
            } else {
                print("📡 Available MIDI sources:")
                for source in sources {
                    print("   • \(source.name)")
                }
            }
            
            print("\n🎵 Listening for MIDI messages...")
            print("   Press Ctrl+C to stop\n")
            
        } catch {
            print("❌ Failed to start MIDI input: \(error)")
            exit(1)
        }
    }
    
    // MARK: - MIDIInputDelegate
    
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
                let controllerName = getControllerName(controller)
                print("   🎛️  Control Change: \(controllerName) (\(controller)) = \(value)")
            }
            
        case .programChange:
            if let program = message.programNumber {
                let instrumentName = getInstrumentName(program)
                print("   🎼 Program Change: \(instrumentName) (\(program))")
            }
            
        case .pitchBend:
            if let value = message.pitchBendValue {
                let semitones = MIDIUtilities.pitchBendToSemitones(value)
                print("   🎚️  Pitch Bend: \(String(format: "%.2f", semitones)) semitones")
            }
            
        case .channelPressure:
            if let pressure = message.data.count > 1 ? message.data[1] : nil {
                print("   💨 Channel Pressure: \(pressure)")
            }
            
        case .polyphonicKeyPressure:
            if message.data.count > 2 {
                let note = message.data[1]
                let pressure = message.data[2]
                let noteName = MIDIUtilities.noteName(note)
                print("   🎹 Polyphonic Key Pressure: \(noteName) = \(pressure)")
            }
            
        case .timingClock:
            print("   ⏱️  Timing Clock")
            
        case .start:
            print("   ▶️  Start")
            
        case .continue:
            print("   ⏯️  Continue")
            
        case .stop:
            print("   ⏹️  Stop")
            
        case .activeSensing:
            print("   💓 Active Sensing")
            
        case .reset:
            print("   🔄 Reset")
            
        case .systemExclusive:
            let sysexData = message.data.dropFirst().dropLast() // Remove F0 and F7
            let hexString = sysexData.map { String(format: "%02X", $0) }.joined(separator: " ")
            print("   🔧 System Exclusive: \(hexString)")
            
        case .timeCode:
            if let timeCode = message.data.count > 1 ? message.data[1] : nil {
                print("   🕐 Time Code: \(timeCode)")
            }
            
        case .songPosition:
            if message.data.count > 2 {
                let lsb = message.data[1]
                let msb = message.data[2]
                let position = UInt16(lsb) | (UInt16(msb) << 7)
                print("   📍 Song Position: \(position)")
            }
            
        case .songSelect:
            if let song = message.data.count > 1 ? message.data[1] : nil {
                print("   🎵 Song Select: \(song)")
            }
            
        case .tuneRequest:
            print("   🎶 Tune Request")
            
        case .unknown:
            let hexString = message.data.map { String(format: "%02X", $0) }.joined(separator: " ")
            print("   ❓ Unknown: \(hexString)")
        }
    }
    
    func midiInput(_ input: MIDIInput, didConnectSource source: MIDISource) {
        print("🔌 Connected to MIDI source: \(source.name)")
    }
    
    func midiInput(_ input: MIDIInput, didDisconnectSource source: MIDISource) {
        print("🔌 Disconnected from MIDI source: \(source.name)")
    }
    
    // MARK: - Helper Methods
    
    private func getControllerName(_ controller: UInt8) -> String {
        switch controller {
        case 0: return "Bank Select"
        case 1: return "Modulation Wheel"
        case 2: return "Breath Controller"
        case 4: return "Foot Controller"
        case 5: return "Portamento Time"
        case 6: return "Data Entry MSB"
        case 7: return "Channel Volume"
        case 8: return "Balance"
        case 10: return "Pan"
        case 11: return "Expression Controller"
        case 12: return "Effect Control 1"
        case 13: return "Effect Control 2"
        case 16: return "General Purpose Controller 1"
        case 17: return "General Purpose Controller 2"
        case 18: return "General Purpose Controller 3"
        case 19: return "General Purpose Controller 4"
        case 64: return "Damper Pedal"
        case 65: return "Portamento"
        case 66: return "Sostenuto"
        case 67: return "Soft Pedal"
        case 68: return "Legato Footswitch"
        case 69: return "Hold 2"
        case 70: return "Sound Controller 1"
        case 71: return "Sound Controller 2"
        case 72: return "Sound Controller 3"
        case 73: return "Sound Controller 4"
        case 74: return "Sound Controller 5"
        case 75: return "Sound Controller 6"
        case 76: return "Sound Controller 7"
        case 77: return "Sound Controller 8"
        case 78: return "Sound Controller 9"
        case 79: return "Sound Controller 10"
        case 80: return "General Purpose Controller 5"
        case 81: return "General Purpose Controller 6"
        case 82: return "General Purpose Controller 7"
        case 83: return "General Purpose Controller 8"
        case 84: return "Portamento Control"
        case 88: return "High Resolution Velocity Prefix"
        case 91: return "Effects 1 Depth"
        case 92: return "Effects 2 Depth"
        case 93: return "Effects 3 Depth"
        case 94: return "Effects 4 Depth"
        case 95: return "Effects 5 Depth"
        case 96: return "Data Increment"
        case 97: return "Data Decrement"
        case 98: return "Non-Registered Parameter Number LSB"
        case 99: return "Non-Registered Parameter Number MSB"
        case 100: return "Registered Parameter Number LSB"
        case 101: return "Registered Parameter Number MSB"
        case 120: return "All Sound Off"
        case 121: return "Reset All Controllers"
        case 122: return "Local Control"
        case 123: return "All Notes Off"
        case 124: return "Omni Mode Off"
        case 125: return "Omni Mode On"
        case 126: return "Mono Mode On"
        case 127: return "Poly Mode On"
        default: return "Controller \(controller)"
        }
    }
    
    private func getInstrumentName(_ program: UInt8) -> String {
        let instruments = [
            "Acoustic Grand Piano", "Bright Acoustic Piano", "Electric Grand Piano", "Honky-tonk Piano",
            "Electric Piano 1", "Electric Piano 2", "Harpsichord", "Clavi",
            "Celesta", "Glockenspiel", "Music Box", "Vibraphone",
            "Marimba", "Xylophone", "Tubular Bells", "Dulcimer",
            "Drawbar Organ", "Percussive Organ", "Rock Organ", "Church Organ",
            "Reed Organ", "Accordion", "Harmonica", "Tango Accordion",
            "Acoustic Guitar (nylon)", "Acoustic Guitar (steel)", "Electric Guitar (jazz)", "Electric Guitar (clean)",
            "Electric Guitar (muted)", "Overdriven Guitar", "Distortion Guitar", "Guitar Harmonics",
            "Acoustic Bass", "Electric Bass (finger)", "Electric Bass (pick)", "Fretless Bass",
            "Slap Bass 1", "Slap Bass 2", "Synth Bass 1", "Synth Bass 2",
            "Violin", "Viola", "Cello", "Contrabass",
            "Tremolo Strings", "Pizzicato Strings", "Orchestral Harp", "Timpani",
            "String Ensemble 1", "String Ensemble 2", "Synth Strings 1", "Synth Strings 2",
            "Choir Aahs", "Voice Oohs", "Synth Voice", "Orchestra Hit",
            "Trumpet", "Trombone", "Tuba", "Muted Trumpet",
            "French Horn", "Brass Section", "Synth Brass 1", "Synth Brass 2",
            "Soprano Sax", "Alto Sax", "Tenor Sax", "Baritone Sax",
            "Oboe", "English Horn", "Bassoon", "Clarinet",
            "Piccolo", "Flute", "Recorder", "Pan Flute",
            "Blown Bottle", "Shakuhachi", "Whistle", "Ocarina",
            "Lead 1 (square)", "Lead 2 (sawtooth)", "Lead 3 (calliope)", "Lead 4 (chiff)",
            "Lead 5 (charang)", "Lead 6 (voice)", "Lead 7 (fifths)", "Lead 8 (bass + lead)",
            "Pad 1 (new age)", "Pad 2 (warm)", "Pad 3 (polysynth)", "Pad 4 (choir)",
            "Pad 5 (bowed)", "Pad 6 (metallic)", "Pad 7 (halo)", "Pad 8 (sweep)",
            "FX 1 (rain)", "FX 2 (soundtrack)", "FX 3 (crystal)", "FX 4 (atmosphere)",
            "FX 5 (brightness)", "FX 6 (goblins)", "FX 7 (echoes)", "FX 8 (sci-fi)",
            "Sitar", "Banjo", "Shamisen", "Koto",
            "Kalimba", "Bag pipe", "Fiddle", "Shanai",
            "Tinkle Bell", "Agogo", "Steel Drums", "Woodblock",
            "Taiko Drum", "Melodic Tom", "Synth Drum", "Reverse Cymbal",
            "Guitar Fret Noise", "Breath Noise", "Seashore", "Bird Tweet",
            "Telephone Ring", "Helicopter", "Applause", "Gunshot"
        ]
        
        return instruments[Int(program)]
    }
}

// MARK: - Main

func main() {
    let monitor = MIDIMonitor()
    
    // Set up signal handling for graceful shutdown
    signal(SIGINT) { _ in
        print("\n👋 Shutting down MIDI monitor...")
        exit(0)
    }
    
    monitor.start()
    
    // Keep the program running
    RunLoop.main.run()
}

// Run the monitor if this file is executed directly
if CommandLine.arguments.contains("--run") {
    main()
} 