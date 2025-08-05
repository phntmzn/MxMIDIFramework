import Foundation
import CoreMIDI

/// Protocol for MIDI input callbacks
public protocol MIDIInputDelegate: AnyObject {
    /// Called when a MIDI message is received
    func midiInput(_ input: MIDIInput, didReceiveMessage message: MIDIMessage)
    /// Called when a MIDI source is connected
    func midiInput(_ input: MIDIInput, didConnectSource source: MIDISource)
    /// Called when a MIDI source is disconnected
    func midiInput(_ input: MIDIInput, didDisconnectSource source: MIDISource)
}

/// Default implementation of MIDIInputDelegate
public extension MIDIInputDelegate {
    func midiInput(_ input: MIDIInput, didConnectSource source: MIDISource) {}
    func midiInput(_ input: MIDIInput, didDisconnectSource source: MIDISource) {}
}

/// MIDI Input for receiving MIDI messages
public class MIDIInput {
    /// The Core MIDI client reference
    private var clientRef: MIDIClientRef = 0
    /// The Core MIDI port reference
    private var portRef: MIDIPortRef = 0
    /// The delegate to receive callbacks
    public weak var delegate: MIDIInputDelegate?
    /// Whether the input is active
    public private(set) var isActive = false
    
    public init() {}
    
    deinit {
        stop()
    }
    
    /// Start listening for MIDI messages
    public func start() throws {
        guard !isActive else { return }
        
        // Create MIDI client
        var status = MIDIClientCreate("MIFR MIDI Input" as CFString, nil, nil, &clientRef)
        guard status == noErr else {
            throw MIDIError.clientCreationFailed(status)
        }
        
        // Create MIDI input port
        status = MIDIInputPortCreate(clientRef, "MIFR Input Port" as CFString, midiInputCallback, Unmanaged.passUnretained(self).toOpaque(), &portRef)
        guard status == noErr else {
            throw MIDIError.portCreationFailed(status)
        }
        
        // Connect to all sources
        let sources = MIDIDeviceManager.shared.getOnlineSources()
        for source in sources {
            MIDIPortConnectSource(portRef, source.endpointRef, nil)
        }
        
        isActive = true
    }
    
    /// Stop listening for MIDI messages
    public func stop() {
        guard isActive else { return }
        
        if portRef != 0 {
            MIDIPortDispose(portRef)
            portRef = 0
        }
        
        if clientRef != 0 {
            MIDIClientDispose(clientRef)
            clientRef = 0
        }
        
        isActive = false
    }
    
    /// Connect to a specific MIDI source
    public func connect(to source: MIDISource) throws {
        guard isActive else {
            throw MIDIError.notActive
        }
        
        let status = MIDIPortConnectSource(portRef, source.endpointRef, nil)
        guard status == noErr else {
            throw MIDIError.connectionFailed(status)
        }
    }
    
    /// Disconnect from a specific MIDI source
    public func disconnect(from source: MIDISource) throws {
        guard isActive else {
            throw MIDIError.notActive
        }
        
        let status = MIDIPortDisconnectSource(portRef, source.endpointRef)
        guard status == noErr else {
            throw MIDIError.disconnectionFailed(status)
        }
    }
}

/// MIDI Output for sending MIDI messages
public class MIDIOutput {
    /// The Core MIDI client reference
    private var clientRef: MIDIClientRef = 0
    /// The Core MIDI port reference
    private var portRef: MIDIPortRef = 0
    /// Whether the output is active
    public private(set) var isActive = false
    
    public init() {}
    
    deinit {
        stop()
    }
    
    /// Start the MIDI output
    public func start() throws {
        guard !isActive else { return }
        
        // Create MIDI client
        var status = MIDIClientCreate("MIFR MIDI Output" as CFString, nil, nil, &clientRef)
        guard status == noErr else {
            throw MIDIError.clientCreationFailed(status)
        }
        
        // Create MIDI output port
        status = MIDIOutputPortCreate(clientRef, "MIFR Output Port" as CFString, &portRef)
        guard status == noErr else {
            throw MIDIError.portCreationFailed(status)
        }
        
        isActive = true
    }
    
    /// Stop the MIDI output
    public func stop() {
        guard isActive else { return }
        
        if portRef != 0 {
            MIDIPortDispose(portRef)
            portRef = 0
        }
        
        if clientRef != 0 {
            MIDIClientDispose(clientRef)
            clientRef = 0
        }
        
        isActive = false
    }
    
    /// Send a MIDI message to a destination
    public func send(_ message: MIDIMessage, to destination: MIDIDestination) throws {
        guard isActive else {
            throw MIDIError.notActive
        }
        
        var packetList = MIDIPacketList()
        var packet = MIDIPacket()
        
        packet.timeStamp = message.timestamp
        packet.length = UInt16(message.data.count)
        
        for (index, byte) in message.data.enumerated() {
            packet.data.0 = byte
            if index > 0 {
                packet.data.1 = index < message.data.count ? message.data[index] : 0
            }
        }
        
        packetList.numPackets = 1
        packetList.packet = packet
        
        let status = MIDISend(portRef, destination.endpointRef, &packetList)
        guard status == noErr else {
            throw MIDIError.sendFailed(status)
        }
    }
    
    /// Send a note on message
    public func sendNoteOn(note: UInt8, velocity: UInt8, channel: UInt8 = 1, to destination: MIDIDestination) throws {
        let data: [UInt8] = [0x90 | (channel - 1), note, velocity]
        let message = MIDIMessage(data: data, channel: channel)
        try send(message, to: destination)
    }
    
    /// Send a note off message
    public func sendNoteOff(note: UInt8, velocity: UInt8 = 0, channel: UInt8 = 1, to destination: MIDIDestination) throws {
        let data: [UInt8] = [0x80 | (channel - 1), note, velocity]
        let message = MIDIMessage(data: data, channel: channel)
        try send(message, to: destination)
    }
    
    /// Send a control change message
    public func sendControlChange(controller: UInt8, value: UInt8, channel: UInt8 = 1, to destination: MIDIDestination) throws {
        let data: [UInt8] = [0xB0 | (channel - 1), controller, value]
        let message = MIDIMessage(data: data, channel: channel)
        try send(message, to: destination)
    }
    
    /// Send a program change message
    public func sendProgramChange(program: UInt8, channel: UInt8 = 1, to destination: MIDIDestination) throws {
        let data: [UInt8] = [0xC0 | (channel - 1), program]
        let message = MIDIMessage(data: data, channel: channel)
        try send(message, to: destination)
    }
    
    /// Send a pitch bend message
    public func sendPitchBend(value: UInt16, channel: UInt8 = 1, to destination: MIDIDestination) throws {
        let lsb = UInt8(value & 0x7F)
        let msb = UInt8((value >> 7) & 0x7F)
        let data: [UInt8] = [0xE0 | (channel - 1), lsb, msb]
        let message = MIDIMessage(data: data, channel: channel)
        try send(message, to: destination)
    }
    
    /// Send a system exclusive message
    public func sendSystemExclusive(data: [UInt8], to destination: MIDIDestination) throws {
        let sysexData = [0xF0] + data + [0xF7]
        let message = MIDIMessage(data: sysexData)
        try send(message, to: destination)
    }
    
    /// Send a timing clock message
    public func sendTimingClock(to destination: MIDIDestination) throws {
        let data: [UInt8] = [0xF8]
        let message = MIDIMessage(data: data)
        try send(message, to: destination)
    }
    
    /// Send a start message
    public func sendStart(to destination: MIDIDestination) throws {
        let data: [UInt8] = [0xFA]
        let message = MIDIMessage(data: data)
        try send(message, to: destination)
    }
    
    /// Send a continue message
    public func sendContinue(to destination: MIDIDestination) throws {
        let data: [UInt8] = [0xFB]
        let message = MIDIMessage(data: data)
        try send(message, to: destination)
    }
    
    /// Send a stop message
    public func sendStop(to destination: MIDIDestination) throws {
        let data: [UInt8] = [0xFC]
        let message = MIDIMessage(data: data)
        try send(message, to: destination)
    }
    
    /// Send a reset message
    public func sendReset(to destination: MIDIDestination) throws {
        let data: [UInt8] = [0xFF]
        let message = MIDIMessage(data: data)
        try send(message, to: destination)
    }
}

/// MIDI Error types
public enum MIDIError: Error, LocalizedError {
    case clientCreationFailed(OSStatus)
    case portCreationFailed(OSStatus)
    case connectionFailed(OSStatus)
    case disconnectionFailed(OSStatus)
    case sendFailed(OSStatus)
    case notActive
    case invalidData
    
    public var errorDescription: String? {
        switch self {
        case .clientCreationFailed(let status):
            return "Failed to create MIDI client: \(status)"
        case .portCreationFailed(let status):
            return "Failed to create MIDI port: \(status)"
        case .connectionFailed(let status):
            return "Failed to connect to MIDI source: \(status)"
        case .disconnectionFailed(let status):
            return "Failed to disconnect from MIDI source: \(status)"
        case .sendFailed(let status):
            return "Failed to send MIDI message: \(status)"
        case .notActive:
            return "MIDI input/output is not active"
        case .invalidData:
            return "Invalid MIDI data"
        }
    }
}

/// MIDI Input callback function
private func midiInputCallback(packetList: UnsafePointer<MIDIPacketList>, readProcRefCon: UnsafeMutableRawPointer?, srcConnRefCon: UnsafeMutableRawPointer?) {
    let input = Unmanaged<MIDIInput>.fromOpaque(readProcRefCon!).takeUnretainedValue()
    
    let packets = packetList.pointee
    let packet = packets.packet
    
    for i in 0..<Int(packets.numPackets) {
        let currentPacket = withUnsafePointer(to: packet) { ptr in
            ptr.advanced(by: i)
        }
        
        var data: [UInt8] = []
        for j in 0..<Int(currentPacket.pointee.length) {
            let byte = withUnsafePointer(to: currentPacket.pointee.data) { ptr in
                ptr.withMemoryRebound(to: UInt8.self, capacity: 256) { bytes in
                    bytes[j]
                }
            }
            data.append(byte)
        }
        
        let message = MIDIMessage(data: data, timestamp: currentPacket.pointee.timeStamp)
        
        DispatchQueue.main.async {
            input.delegate?.midiInput(input, didReceiveMessage: message)
        }
    }
} 