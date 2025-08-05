import Foundation

/// Represents a MIDI file with tracks and metadata
public struct MIDIFile {
    /// File format (0, 1, or 2)
    public let format: UInt16
    /// Time division (ticks per quarter note or SMPTE)
    public let timeDivision: UInt16
    /// All tracks in the file
    public let tracks: [MIDITrack]
    /// File path
    public let path: String?
    
    public init(format: UInt16 = 1, timeDivision: UInt16 = 480, tracks: [MIDITrack] = []) {
        self.format = format
        self.timeDivision = timeDivision
        self.tracks = tracks
        self.path = nil
    }
    
    /// Load a MIDI file from a file path
    public static func load(from path: String) throws -> MIDIFile {
        let data = try Data(contentsOf: URL(fileURLWithPath: path))
        return try parse(data: data, path: path)
    }
    
    /// Load a MIDI file from data
    public static func load(from data: Data) throws -> MIDIFile {
        return try parse(data: data, path: nil)
    }
    
    /// Save the MIDI file to a file path
    public func save(to path: String) throws {
        let data = try encode()
        try data.write(to: URL(fileURLWithPath: path))
    }
    
    /// Get the encoded MIDI file data
    public func encode() throws -> Data {
        var data = Data()
        
        // Write header chunk
        data.append(contentsOf: "MThd".utf8)
        data.append(contentsOf: withUnsafeBytes(of: UInt32(6).bigEndian) { Data($0) })
        data.append(contentsOf: withUnsafeBytes(of: format.bigEndian) { Data($0) })
        data.append(contentsOf: withUnsafeBytes(of: UInt16(tracks.count).bigEndian) { Data($0) })
        data.append(contentsOf: withUnsafeBytes(of: timeDivision.bigEndian) { Data($0) })
        
        // Write track chunks
        for track in tracks {
            data.append(try track.encode())
        }
        
        return data
    }
    
    /// Parse MIDI file data
    private static func parse(data: Data, path: String?) throws -> MIDIFile {
        var offset = 0
        
        // Read header chunk
        let headerChunk = try readChunk(from: data, at: &offset)
        guard headerChunk.type == "MThd" else {
            throw MIDIFileError.invalidHeader
        }
        
        guard headerChunk.data.count >= 6 else {
            throw MIDIFileError.invalidHeader
        }
        
        let format = headerChunk.data[0...1].withUnsafeBytes { $0.load(as: UInt16.self).bigEndian }
        let trackCount = headerChunk.data[2...3].withUnsafeBytes { $0.load(as: UInt16.self).bigEndian }
        let timeDivision = headerChunk.data[4...5].withUnsafeBytes { $0.load(as: UInt16.self).bigEndian }
        
        // Read track chunks
        var tracks: [MIDITrack] = []
        for _ in 0..<trackCount {
            let trackChunk = try readChunk(from: data, at: &offset)
            guard trackChunk.type == "MTrk" else {
                throw MIDIFileError.invalidTrack
            }
            
            let track = try MIDITrack.parse(data: trackChunk.data)
            tracks.append(track)
        }
        
        return MIDIFile(format: format, timeDivision: timeDivision, tracks: tracks)
    }
    
    /// Read a chunk from MIDI data
    private static func readChunk(from data: Data, at offset: inout Int) throws -> (type: String, data: Data) {
        guard offset + 8 <= data.count else {
            throw MIDIFileError.unexpectedEndOfFile
        }
        
        let type = String(data: data[offset..<(offset + 4)], encoding: .ascii) ?? ""
        offset += 4
        
        let length = data[offset..<(offset + 4)].withUnsafeBytes { $0.load(as: UInt32.self).bigEndian }
        offset += 4
        
        guard offset + Int(length) <= data.count else {
            throw MIDIFileError.unexpectedEndOfFile
        }
        
        let chunkData = data[offset..<(offset + Int(length))]
        offset += Int(length)
        
        return (type: type, data: Data(chunkData))
    }
}

/// Represents a MIDI track with events
public struct MIDITrack {
    /// All events in the track
    public let events: [MIDIEvent]
    
    public init(events: [MIDIEvent] = []) {
        self.events = events
    }
    
    /// Add an event to the track
    public func adding(_ event: MIDIEvent) -> MIDITrack {
        return MIDITrack(events: events + [event])
    }
    
    /// Add multiple events to the track
    public func adding(_ newEvents: [MIDIEvent]) -> MIDITrack {
        return MIDITrack(events: events + newEvents)
    }
    
    /// Encode the track to MIDI data
    public func encode() throws -> Data {
        var data = Data()
        
        // Write track header
        data.append(contentsOf: "MTrk".utf8)
        
        // Encode events
        var eventData = Data()
        for event in events {
            eventData.append(try event.encode())
        }
        
        // Write track length
        data.append(contentsOf: withUnsafeBytes(of: UInt32(eventData.count).bigEndian) { Data($0) })
        data.append(eventData)
        
        return data
    }
    
    /// Parse track data
    public static func parse(data: Data) throws -> MIDITrack {
        var offset = 0
        var events: [MIDIEvent] = []
        
        while offset < data.count {
            let event = try MIDIEvent.parse(from: data, at: &offset)
            events.append(event)
        }
        
        return MIDITrack(events: events)
    }
}

/// Represents a MIDI event with timing and data
public struct MIDIEvent {
    /// Delta time (ticks from previous event)
    public let deltaTime: UInt32
    /// Event type
    public let type: MIDIEventType
    
    public init(deltaTime: UInt32 = 0, type: MIDIEventType) {
        self.deltaTime = deltaTime
        self.type = type
    }
    
    /// Encode the event to MIDI data
    public func encode() throws -> Data {
        var data = Data()
        
        // Write delta time (variable length quantity)
        data.append(encodeVariableLength(deltaTime))
        
        // Write event data
        data.append(try type.encode())
        
        return data
    }
    
    /// Parse an event from MIDI data
    public static func parse(from data: Data, at offset: inout Int) throws -> MIDIEvent {
        let deltaTime = try readVariableLength(from: data, at: &offset)
        let eventType = try MIDIEventType.parse(from: data, at: &offset)
        
        return MIDIEvent(deltaTime: deltaTime, type: eventType)
    }
    
    /// Encode a variable length quantity
    private func encodeVariableLength(_ value: UInt32) -> Data {
        var data = Data()
        let v = value
        
        if v >= 0x80 {
            data.append(UInt8((v >> 21) | 0x80))
            data.append(UInt8((v >> 14) | 0x80))
            data.append(UInt8((v >> 7) | 0x80))
        } else if v >= 0x4000 {
            data.append(UInt8((v >> 14) | 0x80))
            data.append(UInt8((v >> 7) | 0x80))
        } else if v >= 0x80 {
            data.append(UInt8((v >> 7) | 0x80))
        }
        
        data.append(UInt8(v & 0x7F))
        return data
    }
    
    /// Read a variable length quantity
    private static func readVariableLength(from data: Data, at offset: inout Int) throws -> UInt32 {
        var value: UInt32 = 0
        var byte: UInt8
        
        repeat {
            guard offset < data.count else {
                throw MIDIFileError.unexpectedEndOfFile
            }
            
            byte = data[offset]
            offset += 1
            
            value = (value << 7) | UInt32(byte & 0x7F)
        } while (byte & 0x80) != 0
        
        return value
    }
}

/// MIDI event types
public enum MIDIEventType {
    case noteOff(channel: UInt8, note: UInt8, velocity: UInt8)
    case noteOn(channel: UInt8, note: UInt8, velocity: UInt8)
    case polyphonicKeyPressure(channel: UInt8, note: UInt8, pressure: UInt8)
    case controlChange(channel: UInt8, controller: UInt8, value: UInt8)
    case programChange(channel: UInt8, program: UInt8)
    case channelPressure(channel: UInt8, pressure: UInt8)
    case pitchBend(channel: UInt8, value: UInt16)
    case systemExclusive(data: [UInt8])
    case metaEvent(type: UInt8, data: [UInt8])
    
    /// Encode the event type to MIDI data
    public func encode() throws -> Data {
        var data = Data()
        
        switch self {
        case .noteOff(let channel, let note, let velocity):
            data.append(0x80 | (channel & 0x0F))
            data.append(note)
            data.append(velocity)
            
        case .noteOn(let channel, let note, let velocity):
            data.append(0x90 | (channel & 0x0F))
            data.append(note)
            data.append(velocity)
            
        case .polyphonicKeyPressure(let channel, let note, let pressure):
            data.append(0xA0 | (channel & 0x0F))
            data.append(note)
            data.append(pressure)
            
        case .controlChange(let channel, let controller, let value):
            data.append(0xB0 | (channel & 0x0F))
            data.append(controller)
            data.append(value)
            
        case .programChange(let channel, let program):
            data.append(0xC0 | (channel & 0x0F))
            data.append(program)
            
        case .channelPressure(let channel, let pressure):
            data.append(0xD0 | (channel & 0x0F))
            data.append(pressure)
            
        case .pitchBend(let channel, let value):
            data.append(0xE0 | (channel & 0x0F))
            data.append(UInt8(value & 0x7F))
            data.append(UInt8((value >> 7) & 0x7F))
            
        case .systemExclusive(let sysexData):
            data.append(0xF0)
            data.append(contentsOf: sysexData)
            data.append(0xF7)
            
        case .metaEvent(let type, let metaData):
            data.append(0xFF)
            data.append(type)
            data.append(encodeVariableLength(UInt32(metaData.count)))
            data.append(contentsOf: metaData)
        }
        
        return data
    }
    
    /// Parse an event type from MIDI data
    public static func parse(from data: Data, at offset: inout Int) throws -> MIDIEventType {
        guard offset < data.count else {
            throw MIDIFileError.unexpectedEndOfFile
        }
        
        let statusByte = data[offset]
        offset += 1
        
        let messageType = statusByte & 0xF0
        let channel = statusByte & 0x0F
        
        switch messageType {
        case 0x80:
            guard offset + 2 <= data.count else { throw MIDIFileError.unexpectedEndOfFile }
            let note = data[offset]
            let velocity = data[offset + 1]
            offset += 2
            return .noteOff(channel: channel + 1, note: note, velocity: velocity)
            
        case 0x90:
            guard offset + 2 <= data.count else { throw MIDIFileError.unexpectedEndOfFile }
            let note = data[offset]
            let velocity = data[offset + 1]
            offset += 2
            return .noteOn(channel: channel + 1, note: note, velocity: velocity)
            
        case 0xA0:
            guard offset + 2 <= data.count else { throw MIDIFileError.unexpectedEndOfFile }
            let note = data[offset]
            let pressure = data[offset + 1]
            offset += 2
            return .polyphonicKeyPressure(channel: channel + 1, note: note, pressure: pressure)
            
        case 0xB0:
            guard offset + 2 <= data.count else { throw MIDIFileError.unexpectedEndOfFile }
            let controller = data[offset]
            let value = data[offset + 1]
            offset += 2
            return .controlChange(channel: channel + 1, controller: controller, value: value)
            
        case 0xC0:
            guard offset + 1 <= data.count else { throw MIDIFileError.unexpectedEndOfFile }
            let program = data[offset]
            offset += 1
            return .programChange(channel: channel + 1, program: program)
            
        case 0xD0:
            guard offset + 1 <= data.count else { throw MIDIFileError.unexpectedEndOfFile }
            let pressure = data[offset]
            offset += 1
            return .channelPressure(channel: channel + 1, pressure: pressure)
            
        case 0xE0:
            guard offset + 2 <= data.count else { throw MIDIFileError.unexpectedEndOfFile }
            let lsb = data[offset]
            let msb = data[offset + 1]
            offset += 2
            let value = UInt16(lsb) | (UInt16(msb) << 7)
            return .pitchBend(channel: channel + 1, value: value)
            
        case 0xF0:
            if statusByte == 0xF0 {
                // System exclusive
                var sysexData: [UInt8] = []
                while offset < data.count && data[offset] != 0xF7 {
                    sysexData.append(data[offset])
                    offset += 1
                }
                if offset < data.count {
                    offset += 1 // Skip 0xF7
                }
                return .systemExclusive(data: sysexData)
            } else if statusByte == 0xFF {
                // Meta event
                guard offset + 1 <= data.count else { throw MIDIFileError.unexpectedEndOfFile }
                let metaType = data[offset]
                offset += 1
                
                let metaLength = try readVariableLength(from: data, at: &offset)
                guard offset + Int(metaLength) <= data.count else { throw MIDIFileError.unexpectedEndOfFile }
                
                let metaData = Array(data[offset..<(offset + Int(metaLength))])
                offset += Int(metaLength)
                
                return .metaEvent(type: metaType, data: metaData)
            }
            
        default:
            break
        }
        
        throw MIDIFileError.unknownEventType(statusByte)
    }
    
    /// Encode a variable length quantity
    private func encodeVariableLength(_ value: UInt32) -> Data {
        var data = Data()
        let v = value
        
        if v >= 0x80 {
            data.append(UInt8((v >> 21) | 0x80))
            data.append(UInt8((v >> 14) | 0x80))
            data.append(UInt8((v >> 7) | 0x80))
        } else if v >= 0x4000 {
            data.append(UInt8((v >> 14) | 0x80))
            data.append(UInt8((v >> 7) | 0x80))
        } else if v >= 0x80 {
            data.append(UInt8((v >> 7) | 0x80))
        }
        
        data.append(UInt8(v & 0x7F))
        return data
    }
    
    /// Read a variable length quantity
    private static func readVariableLength(from data: Data, at offset: inout Int) throws -> UInt32 {
        var value: UInt32 = 0
        var byte: UInt8
        
        repeat {
            guard offset < data.count else {
                throw MIDIFileError.unexpectedEndOfFile
            }
            
            byte = data[offset]
            offset += 1
            
            value = (value << 7) | UInt32(byte & 0x7F)
        } while (byte & 0x80) != 0
        
        return value
    }
}

/// MIDI file error types
public enum MIDIFileError: Error, LocalizedError {
    case invalidHeader
    case invalidTrack
    case unexpectedEndOfFile
    case unknownEventType(UInt8)
    case invalidData
    
    public var errorDescription: String? {
        switch self {
        case .invalidHeader:
            return "Invalid MIDI file header"
        case .invalidTrack:
            return "Invalid MIDI track"
        case .unexpectedEndOfFile:
            return "Unexpected end of file"
        case .unknownEventType(let type):
            return "Unknown MIDI event type: 0x\(String(type, radix: 16))"
        case .invalidData:
            return "Invalid MIDI data"
        }
    }
} 