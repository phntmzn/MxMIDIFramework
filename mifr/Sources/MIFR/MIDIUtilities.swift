import Foundation

// MARK: - MIDI Utilities

/// MIDI utility functions
public struct MIDIUtilities {
    
    /// Convert MIDI note number to frequency in Hz
    public static func noteToFrequency(_ note: UInt8) -> Double {
        return 440.0 * pow(2.0, (Double(note) - 69.0) / 12.0)
    }
    
    /// Convert frequency in Hz to MIDI note number
    public static func frequencyToNote(_ frequency: Double) -> UInt8 {
        return UInt8(round(12.0 * log2(frequency / 440.0) + 69.0))
    }
    
    /// Get note name from MIDI note number
    public static func noteName(_ note: UInt8) -> String {
        let noteNames = ["C", "C#", "D", "D#", "E", "F", "F#", "G", "G#", "A", "A#", "B"]
        let octave = (note / 12) - 1
        let noteName = noteNames[Int(note % 12)]
        return "\(noteName)\(octave)"
    }
    
    /// Get MIDI note number from note name (e.g., "C4", "F#5")
    public static func noteFromName(_ name: String) -> UInt8? {
        let noteNames = ["C": 0, "C#": 1, "Db": 1, "D": 2, "D#": 3, "Eb": 3, "E": 4, "F": 5, "F#": 6, "Gb": 6, "G": 7, "G#": 8, "Ab": 8, "A": 9, "A#": 10, "Bb": 10, "B": 11]
        
        let pattern = "([A-G][#b]?)(-?\\d+)"
        guard let regex = try? NSRegularExpression(pattern: pattern),
              let match = regex.firstMatch(in: name, range: NSRange(name.startIndex..., in: name)),
              let noteRange = Range(match.range(at: 1), in: name),
              let octaveRange = Range(match.range(at: 2), in: name) else {
            return nil
        }
        
        let noteStr = String(name[noteRange])
        let octaveStr = String(name[octaveRange])
        
        guard let noteValue = noteNames[noteStr],
              let octave = Int(octaveStr) else {
            return nil
        }
        
        return UInt8(noteValue + (octave + 1) * 12)
    }
    
    /// Convert MIDI velocity to decibels
    public static func velocityToDecibels(_ velocity: UInt8) -> Double {
        return 20.0 * log10(Double(velocity) / 127.0)
    }
    
    /// Convert decibels to MIDI velocity
    public static func decibelsToVelocity(_ decibels: Double) -> UInt8 {
        return UInt8(round(127.0 * pow(10.0, decibels / 20.0)))
    }
    
    /// Convert MIDI pitch bend value to semitones
    public static func pitchBendToSemitones(_ value: UInt16) -> Double {
        let normalized = Double(value - 8192) / 8192.0
        return normalized * 2.0 // ±2 semitones
    }
    
    /// Convert semitones to MIDI pitch bend value
    public static func semitonesToPitchBend(_ semitones: Double) -> UInt16 {
        let normalized = semitones / 2.0 // ±2 semitones
        return UInt16(8192 + Int(round(normalized * 8192.0)))
    }
    
    /// Convert MIDI time to seconds (approximate)
    public static func ticksToSeconds(_ ticks: UInt32, timeDivision: UInt16, tempo: Double = 120.0) -> Double {
        let ticksPerBeat = Double(timeDivision)
        let beatsPerSecond = tempo / 60.0
        let ticksPerSecond = ticksPerBeat * beatsPerSecond
        return Double(ticks) / ticksPerSecond
    }
    
    /// Convert seconds to MIDI ticks (approximate)
    public static func secondsToTicks(_ seconds: Double, timeDivision: UInt16, tempo: Double = 120.0) -> UInt32 {
        let ticksPerBeat = Double(timeDivision)
        let beatsPerSecond = tempo / 60.0
        let ticksPerSecond = ticksPerBeat * beatsPerSecond
        return UInt32(round(seconds * ticksPerSecond))
    }
    
    /// Generate a simple MIDI file with a C major scale
    public static func createCMajorScale() -> MIDIFile {
        let notes: [UInt8] = [60, 62, 64, 65, 67, 69, 71, 72] // C4 to C5
        var events: [MIDIEvent] = []
        var currentTime: UInt32 = 0
        
        for note in notes {
            // Note on
            events.append(MIDIEvent(deltaTime: currentTime, type: .noteOn(channel: 1, note: note, velocity: 64)))
            currentTime = 480 // Quarter note duration
            
            // Note off
            events.append(MIDIEvent(deltaTime: 0, type: .noteOff(channel: 1, note: note, velocity: 0)))
        }
        
        let track = MIDITrack(events: events)
        return MIDIFile(format: 1, timeDivision: 480, tracks: [track])
    }
    
    /// Generate a simple MIDI file with a chord progression
    public static func createChordProgression() -> MIDIFile {
        let chords: [[UInt8]] = [
            [60, 64, 67], // C major
            [62, 65, 69], // D minor
            [64, 67, 71], // E minor
            [65, 69, 72]  // F major
        ]
        
        var events: [MIDIEvent] = []
        var currentTime: UInt32 = 0
        
        for chord in chords {
            // Note on for all notes in chord
            for note in chord {
                events.append(MIDIEvent(deltaTime: currentTime, type: .noteOn(channel: 1, note: note, velocity: 64)))
                currentTime = 0
            }
            
            // Wait for chord duration
            currentTime = 960 // Half note duration
            
            // Note off for all notes in chord
            for note in chord {
                events.append(MIDIEvent(deltaTime: 0, type: .noteOff(channel: 1, note: note, velocity: 0)))
            }
            
            currentTime = 0
        }
        
        let track = MIDITrack(events: events)
        return MIDIFile(format: 1, timeDivision: 480, tracks: [track])
    }
}

// MARK: - MIDI Message Extensions

public extension MIDIMessage {
    
    /// Create a note on message
    static func noteOn(note: UInt8, velocity: UInt8, channel: UInt8 = 1) -> MIDIMessage {
        let data: [UInt8] = [0x90 | (channel - 1), note, velocity]
        return MIDIMessage(data: data, channel: channel)
    }
    
    /// Create a note off message
    static func noteOff(note: UInt8, velocity: UInt8 = 0, channel: UInt8 = 1) -> MIDIMessage {
        let data: [UInt8] = [0x80 | (channel - 1), note, velocity]
        return MIDIMessage(data: data, channel: channel)
    }
    
    /// Create a control change message
    static func controlChange(controller: UInt8, value: UInt8, channel: UInt8 = 1) -> MIDIMessage {
        let data: [UInt8] = [0xB0 | (channel - 1), controller, value]
        return MIDIMessage(data: data, channel: channel)
    }
    
    /// Create a program change message
    static func programChange(program: UInt8, channel: UInt8 = 1) -> MIDIMessage {
        let data: [UInt8] = [0xC0 | (channel - 1), program]
        return MIDIMessage(data: data, channel: channel)
    }
    
    /// Create a pitch bend message
    static func pitchBend(value: UInt16, channel: UInt8 = 1) -> MIDIMessage {
        let lsb = UInt8(value & 0x7F)
        let msb = UInt8((value >> 7) & 0x7F)
        let data: [UInt8] = [0xE0 | (channel - 1), lsb, msb]
        return MIDIMessage(data: data, channel: channel)
    }
    
    /// Create a system exclusive message
    static func systemExclusive(data: [UInt8]) -> MIDIMessage {
        let sysexData = [0xF0] + data + [0xF7]
        return MIDIMessage(data: sysexData)
    }
    
    /// Create a timing clock message
    static func timingClock() -> MIDIMessage {
        return MIDIMessage(data: [0xF8])
    }
    
    /// Create a start message
    static func start() -> MIDIMessage {
        return MIDIMessage(data: [0xFA])
    }
    
    /// Create a continue message
    static func `continue`() -> MIDIMessage {
        return MIDIMessage(data: [0xFB])
    }
    
    /// Create a stop message
    static func stop() -> MIDIMessage {
        return MIDIMessage(data: [0xFC])
    }
    
    /// Create a reset message
    static func reset() -> MIDIMessage {
        return MIDIMessage(data: [0xFF])
    }
    
    /// Get the note number from a note on/off message
    var noteNumber: UInt8? {
        guard data.count >= 2 && (type == .noteOn || type == .noteOff) else { return nil }
        return data[1]
    }
    
    /// Get the velocity from a note on/off message
    var velocity: UInt8? {
        guard data.count >= 3 && (type == .noteOn || type == .noteOff) else { return nil }
        return data[2]
    }
    
    /// Get the controller number from a control change message
    var controllerNumber: UInt8? {
        guard data.count >= 2 && type == .controlChange else { return nil }
        return data[1]
    }
    
    /// Get the controller value from a control change message
    var controllerValue: UInt8? {
        guard data.count >= 3 && type == .controlChange else { return nil }
        return data[2]
    }
    
    /// Get the program number from a program change message
    var programNumber: UInt8? {
        guard data.count >= 2 && type == .programChange else { return nil }
        return data[1]
    }
    
    /// Get the pitch bend value from a pitch bend message
    var pitchBendValue: UInt16? {
        guard data.count >= 3 && type == .pitchBend else { return nil }
        let lsb = data[1]
        let msb = data[2]
        return UInt16(lsb) | (UInt16(msb) << 7)
    }
}

// MARK: - MIDI Note Extensions

public extension MIDINote {
    
    /// Create a note from a note name
    static func from(name: String) -> MIDINote? {
        guard let noteNumber = MIDIUtilities.noteFromName(name) else { return nil }
        return MIDINote(number: noteNumber)
    }
    
    /// Get the frequency of this note
    var noteFrequency: Double {
        return MIDIUtilities.noteToFrequency(number)
    }
    
    /// Get the note name
    var noteName: String {
        return MIDIUtilities.noteName(number)
    }
    
    /// Transpose the note by semitones
    func transposed(by semitones: Int) -> MIDINote {
        let newNumber = UInt8(max(0, min(127, Int(number) + semitones)))
        return MIDINote(number: newNumber, velocity: velocity, duration: duration, startTime: startTime)
    }
    
    /// Create a note with different velocity
    func withVelocity(_ newVelocity: UInt8) -> MIDINote {
        return MIDINote(number: number, velocity: newVelocity, duration: duration, startTime: startTime)
    }
    
    /// Create a note with different duration
    func withDuration(_ newDuration: UInt32) -> MIDINote {
        return MIDINote(number: number, velocity: velocity, duration: newDuration, startTime: startTime)
    }
    
    /// Create a note with different start time
    func withStartTime(_ newStartTime: UInt32) -> MIDINote {
        return MIDINote(number: number, velocity: velocity, duration: duration, startTime: newStartTime)
    }
}

// MARK: - MIDI Track Extensions

public extension MIDITrack {
    
    /// Add a note to the track
    func addingNote(_ note: MIDINote) -> MIDITrack {
        var events = self.events
        
        // Note on event
        events.append(MIDIEvent(deltaTime: note.startTime, type: .noteOn(channel: 1, note: note.number, velocity: note.velocity)))
        
        // Note off event
        events.append(MIDIEvent(deltaTime: note.duration, type: .noteOff(channel: 1, note: note.number, velocity: 0)))
        
        return MIDITrack(events: events)
    }
    
    /// Add multiple notes to the track
    func addingNotes(_ notes: [MIDINote]) -> MIDITrack {
        var track = self
        for note in notes {
            track = track.addingNote(note)
        }
        return track
    }
    
    /// Get all notes from the track
    var notes: [MIDINote] {
        var notes: [MIDINote] = []
        var currentTime: UInt32 = 0
        var noteOnEvents: [UInt8: (time: UInt32, velocity: UInt8)] = [:]
        
        for event in events {
            currentTime += event.deltaTime
            
            switch event.type {
            case .noteOn(_, let note, let velocity):
                if velocity > 0 {
                    noteOnEvents[note] = (currentTime, velocity)
                } else {
                    // Note off with velocity 0
                    if let (startTime, startVelocity) = noteOnEvents.removeValue(forKey: note) {
                        let duration = currentTime - startTime
                        notes.append(MIDINote(number: note, velocity: startVelocity, duration: duration, startTime: startTime))
                    }
                }
                
            case .noteOff(_, let note, _):
                if let (startTime, startVelocity) = noteOnEvents.removeValue(forKey: note) {
                    let duration = currentTime - startTime
                    notes.append(MIDINote(number: note, velocity: startVelocity, duration: duration, startTime: startTime))
                }
                
            default:
                break
            }
        }
        
        return notes
    }
    
    /// Get the duration of the track in ticks
    var duration: UInt32 {
        var currentTime: UInt32 = 0
        var maxTime: UInt32 = 0
        
        for event in events {
            currentTime += event.deltaTime
            maxTime = max(maxTime, currentTime)
        }
        
        return maxTime
    }
} 