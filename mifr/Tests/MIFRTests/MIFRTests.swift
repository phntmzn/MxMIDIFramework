import XCTest
@testable import MIFR

final class MIFRTests: XCTestCase {
    
    // MARK: - MIDI Utilities Tests
    
    func testNoteToFrequency() {
        // Test A4 (440 Hz)
        let a4 = MIDIUtilities.noteToFrequency(69)
        XCTAssertEqual(a4, 440.0, accuracy: 0.1)
        
        // Test C4 (261.63 Hz)
        let c4 = MIDIUtilities.noteToFrequency(60)
        XCTAssertEqual(c4, 261.63, accuracy: 0.1)
        
        // Test C5 (523.25 Hz)
        let c5 = MIDIUtilities.noteToFrequency(72)
        XCTAssertEqual(c5, 523.25, accuracy: 0.1)
    }
    
    func testFrequencyToNote() {
        // Test A4 (440 Hz)
        let a4Note = MIDIUtilities.frequencyToNote(440.0)
        XCTAssertEqual(a4Note, 69)
        
        // Test C4 (261.63 Hz)
        let c4Note = MIDIUtilities.frequencyToNote(261.63)
        XCTAssertEqual(c4Note, 60)
        
        // Test C5 (523.25 Hz)
        let c5Note = MIDIUtilities.frequencyToNote(523.25)
        XCTAssertEqual(c5Note, 72)
    }
    
    func testNoteName() {
        XCTAssertEqual(MIDIUtilities.noteName(60), "C4")
        XCTAssertEqual(MIDIUtilities.noteName(69), "A4")
        XCTAssertEqual(MIDIUtilities.noteName(72), "C5")
        XCTAssertEqual(MIDIUtilities.noteName(61), "C#4")
        XCTAssertEqual(MIDIUtilities.noteName(62), "D4")
    }
    
    func testNoteFromName() {
        XCTAssertEqual(MIDIUtilities.noteFromName("C4"), 60)
        XCTAssertEqual(MIDIUtilities.noteFromName("A4"), 69)
        XCTAssertEqual(MIDIUtilities.noteFromName("C5"), 72)
        XCTAssertEqual(MIDIUtilities.noteFromName("C#4"), 61)
        XCTAssertEqual(MIDIUtilities.noteFromName("Db4"), 61)
        XCTAssertEqual(MIDIUtilities.noteFromName("D4"), 62)
        
        // Test invalid names
        XCTAssertNil(MIDIUtilities.noteFromName("Invalid"))
        XCTAssertNil(MIDIUtilities.noteFromName("H4"))
        XCTAssertNil(MIDIUtilities.noteFromName("C"))
    }
    
    func testVelocityToDecibels() {
        // Test maximum velocity (127)
        let maxDb = MIDIUtilities.velocityToDecibels(127)
        XCTAssertEqual(maxDb, 0.0, accuracy: 0.1)
        
        // Test half velocity (64)
        let halfDb = MIDIUtilities.velocityToDecibels(64)
        XCTAssertEqual(halfDb, -6.0, accuracy: 0.1)
        
        // Test minimum velocity (1)
        let minDb = MIDIUtilities.velocityToDecibels(1)
        XCTAssertEqual(minDb, -42.1, accuracy: 0.1)
    }
    
    func testPitchBendConversion() {
        // Test center position (8192)
        let centerSemitones = MIDIUtilities.pitchBendToSemitones(8192)
        XCTAssertEqual(centerSemitones, 0.0, accuracy: 0.01)
        
        // Test maximum bend (16383)
        let maxSemitones = MIDIUtilities.pitchBendToSemitones(16383)
        XCTAssertEqual(maxSemitones, 2.0, accuracy: 0.01)
        
        // Test minimum bend (0)
        let minSemitones = MIDIUtilities.pitchBendToSemitones(0)
        XCTAssertEqual(minSemitones, -2.0, accuracy: 0.01)
        
        // Test round trip conversion
        let originalValue: UInt16 = 10000
        let semitones = MIDIUtilities.pitchBendToSemitones(originalValue)
        let convertedBack = MIDIUtilities.semitonesToPitchBend(semitones)
        XCTAssertEqual(originalValue, convertedBack)
    }
    
    // MARK: - MIDI Message Tests
    
    func testMIDIMessageCreation() {
        // Test note on message
        let noteOn = MIDIMessage.noteOn(note: 60, velocity: 64, channel: 1)
        XCTAssertEqual(noteOn.type, .noteOn)
        XCTAssertEqual(noteOn.channel, 1)
        XCTAssertEqual(noteOn.data, [0x90, 60, 64])
        
        // Test note off message
        let noteOff = MIDIMessage.noteOff(note: 60, velocity: 0, channel: 1)
        XCTAssertEqual(noteOff.type, .noteOff)
        XCTAssertEqual(noteOff.channel, 1)
        XCTAssertEqual(noteOff.data, [0x80, 60, 0])
        
        // Test control change message
        let cc = MIDIMessage.controlChange(controller: 7, value: 100, channel: 1)
        XCTAssertEqual(cc.type, .controlChange)
        XCTAssertEqual(cc.channel, 1)
        XCTAssertEqual(cc.data, [0xB0, 7, 100])
        
        // Test program change message
        let pc = MIDIMessage.programChange(program: 0, channel: 1)
        XCTAssertEqual(pc.type, .programChange)
        XCTAssertEqual(pc.channel, 1)
        XCTAssertEqual(pc.data, [0xC0, 0])
    }
    
    func testMIDIMessageProperties() {
        let noteOn = MIDIMessage.noteOn(note: 60, velocity: 64, channel: 1)
        
        XCTAssertEqual(noteOn.noteNumber, 60)
        XCTAssertEqual(noteOn.velocity, 64)
        
        let cc = MIDIMessage.controlChange(controller: 7, value: 100, channel: 1)
        XCTAssertEqual(cc.controllerNumber, 7)
        XCTAssertEqual(cc.controllerValue, 100)
        
        let pc = MIDIMessage.programChange(program: 5, channel: 1)
        XCTAssertEqual(pc.programNumber, 5)
        
        let pb = MIDIMessage.pitchBend(value: 8192, channel: 1)
        XCTAssertEqual(pb.pitchBendValue, 8192)
    }
    
    // MARK: - MIDI Note Tests
    
    func testMIDINoteCreation() {
        let note = MIDINote(number: 60, velocity: 64, duration: 480, startTime: 0)
        XCTAssertEqual(note.number, 60)
        XCTAssertEqual(note.velocity, 64)
        XCTAssertEqual(note.duration, 480)
        XCTAssertEqual(note.startTime, 0)
        XCTAssertEqual(note.noteName, "C4")
        XCTAssertEqual(note.noteFrequency, 261.63, accuracy: 0.1)
    }
    
    func testMIDINoteFromName() {
        let note = MIDINote.from(name: "C4")
        XCTAssertNotNil(note)
        XCTAssertEqual(note?.number, 60)
        XCTAssertEqual(note?.noteName, "C4")
        
        let invalidNote = MIDINote.from(name: "Invalid")
        XCTAssertNil(invalidNote)
    }
    
    func testMIDINoteTransposition() {
        let note = MIDINote(number: 60, velocity: 64, duration: 480, startTime: 0)
        
        let transposedUp = note.transposed(by: 12)
        XCTAssertEqual(transposedUp.number, 72)
        XCTAssertEqual(transposedUp.noteName, "C5")
        
        let transposedDown = note.transposed(by: -12)
        XCTAssertEqual(transposedDown.number, 48)
        XCTAssertEqual(transposedDown.noteName, "C3")
        
        // Test bounds
        let veryHigh = note.transposed(by: 100)
        XCTAssertEqual(veryHigh.number, 127)
        
        let veryLow = note.transposed(by: -100)
        XCTAssertEqual(veryLow.number, 0)
    }
    
    // MARK: - MIDI File Tests
    
    func testMIDIFileCreation() {
        let midiFile = MIDIFile(format: 1, timeDivision: 480, tracks: [])
        XCTAssertEqual(midiFile.format, 1)
        XCTAssertEqual(midiFile.timeDivision, 480)
        XCTAssertEqual(midiFile.tracks.count, 0)
    }
    
    func testMIDITrackCreation() {
        let track = MIDITrack(events: [])
        XCTAssertEqual(track.events.count, 0)
        
        let event = MIDIEvent(deltaTime: 0, type: .noteOn(channel: 1, note: 60, velocity: 64))
        let trackWithEvent = track.adding(event)
        XCTAssertEqual(trackWithEvent.events.count, 1)
    }
    
    func testMIDIEventCreation() {
        let event = MIDIEvent(deltaTime: 480, type: .noteOn(channel: 1, note: 60, velocity: 64))
        XCTAssertEqual(event.deltaTime, 480)
        
        switch event.type {
        case .noteOn(let channel, let note, let velocity):
            XCTAssertEqual(channel, 1)
            XCTAssertEqual(note, 60)
            XCTAssertEqual(velocity, 64)
        default:
            XCTFail("Expected note on event")
        }
    }
    
    func testCMajorScaleCreation() {
        let scale = MIDIUtilities.createCMajorScale()
        XCTAssertEqual(scale.format, 1)
        XCTAssertEqual(scale.timeDivision, 480)
        XCTAssertEqual(scale.tracks.count, 1)
        
        let track = scale.tracks[0]
        XCTAssertEqual(track.events.count, 16) // 8 notes * 2 events each (note on + note off)
        
        let notes = track.notes
        XCTAssertEqual(notes.count, 8)
        
        let expectedNotes: [UInt8] = [60, 62, 64, 65, 67, 69, 71, 72]
        for (index, note) in notes.enumerated() {
            XCTAssertEqual(note.number, expectedNotes[index])
        }
    }
    
    func testChordProgressionCreation() {
        let progression = MIDIUtilities.createChordProgression()
        XCTAssertEqual(progression.format, 1)
        XCTAssertEqual(progression.timeDivision, 480)
        XCTAssertEqual(progression.tracks.count, 1)
        
        let track = progression.tracks[0]
        let notes = track.notes
        XCTAssertEqual(notes.count, 12) // 4 chords * 3 notes each
    }
    
    // MARK: - MIDI Device Manager Tests
    
    func testMIDIDeviceManager() {
        let manager = MIDIDeviceManager.shared
        
        // These tests will depend on the system's MIDI setup
        // We can't guarantee devices will be available, so we just test the API
        let devices = manager.getDevices()
        let sources = manager.getSources()
        let destinations = manager.getDestinations()
        
        // Test that we can call these methods without crashing
        XCTAssertNotNil(devices)
        XCTAssertNotNil(sources)
        XCTAssertNotNil(destinations)
        
        // Test online filtering
        let onlineDevices = manager.getOnlineDevices()
        let onlineSources = manager.getOnlineSources()
        let onlineDestinations = manager.getOnlineDestinations()
        
        XCTAssertNotNil(onlineDevices)
        XCTAssertNotNil(onlineSources)
        XCTAssertNotNil(onlineDestinations)
    }
    
    // MARK: - Performance Tests
    
    func testNoteNamePerformance() {
        measure {
            for i in 0..<128 {
                _ = MIDIUtilities.noteName(UInt8(i))
            }
        }
    }
    
    func testFrequencyConversionPerformance() {
        measure {
            for i in 0..<128 {
                let freq = MIDIUtilities.noteToFrequency(UInt8(i))
                _ = MIDIUtilities.frequencyToNote(freq)
            }
        }
    }
    
    // MARK: - Error Handling Tests
    
    func testMIDIErrorDescriptions() {
        let clientError = MIDIError.clientCreationFailed(1)
        XCTAssertNotNil(clientError.errorDescription)
        
        let portError = MIDIError.portCreationFailed(2)
        XCTAssertNotNil(portError.errorDescription)
        
        let notActiveError = MIDIError.notActive
        XCTAssertNotNil(notActiveError.errorDescription)
    }
    
    func testMIDIFileErrorDescriptions() {
        let headerError = MIDIFileError.invalidHeader
        XCTAssertNotNil(headerError.errorDescription)
        
        let trackError = MIDIFileError.invalidTrack
        XCTAssertNotNil(trackError.errorDescription)
        
        let eofError = MIDIFileError.unexpectedEndOfFile
        XCTAssertNotNil(eofError.errorDescription)
        
        let unknownError = MIDIFileError.unknownEventType(0xFF)
        XCTAssertNotNil(unknownError.errorDescription)
    }
} 