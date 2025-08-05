import Foundation
import CoreMIDI

/// Main MIDI framework namespace
public enum MIFR {
    /// MIDI framework version
    public static let version = "1.0.0"
}

// MARK: - Core MIDI Types

/// Represents a MIDI message with its data and metadata
public struct MIDIMessage {
    /// The raw MIDI data bytes
    public let data: [UInt8]
    /// The timestamp when the message was received/sent
    public let timestamp: MIDITimeStamp
    /// The MIDI channel (1-16)
    public let channel: UInt8
    /// The message type
    public let type: MIDIMessageType
    
    public init(data: [UInt8], timestamp: MIDITimeStamp = 0, channel: UInt8 = 1) {
        self.data = data
        self.timestamp = timestamp
        self.channel = channel
        self.type = MIDIMessageType.from(data: data)
    }
}

/// MIDI message types
public enum MIDIMessageType: CaseIterable {
    case noteOff
    case noteOn
    case polyphonicKeyPressure
    case controlChange
    case programChange
    case channelPressure
    case pitchBend
    case systemExclusive
    case timeCode
    case songPosition
    case songSelect
    case tuneRequest
    case timingClock
    case start
    case `continue`
    case stop
    case activeSensing
    case reset
    case unknown
    
    /// MIDI status byte for each message type
    public var statusByte: UInt8 {
        switch self {
        case .noteOff: return 0x80
        case .noteOn: return 0x90
        case .polyphonicKeyPressure: return 0xA0
        case .controlChange: return 0xB0
        case .programChange: return 0xC0
        case .channelPressure: return 0xD0
        case .pitchBend: return 0xE0
        case .systemExclusive: return 0xF0
        case .timeCode: return 0xF1
        case .songPosition: return 0xF2
        case .songSelect: return 0xF3
        case .tuneRequest: return 0xF6
        case .timingClock: return 0xF8
        case .start: return 0xFA
        case .`continue`: return 0xFB
        case .stop: return 0xFC
        case .activeSensing: return 0xFE
        case .reset: return 0xFF
        case .unknown: return 0x00
        }
    }
    
    /// Number of data bytes for each message type
    public var dataByteCount: Int {
        switch self {
        case .noteOff, .noteOn, .polyphonicKeyPressure, .controlChange, .pitchBend:
            return 2
        case .programChange, .channelPressure, .timeCode, .songSelect:
            return 1
        case .songPosition:
            return 2
        case .systemExclusive, .tuneRequest, .timingClock, .start, .continue, .stop, .activeSensing, .reset:
            return 0
        case .unknown:
            return 0
        }
    }
    
    /// Create message type from MIDI data
    public static func from(data: [UInt8]) -> MIDIMessageType {
        guard !data.isEmpty else { return .unknown }
        
        let statusByte = data[0]
        let messageType = statusByte & 0xF0
        
        switch messageType {
        case 0x80: return .noteOff
        case 0x90: return .noteOn
        case 0xA0: return .polyphonicKeyPressure
        case 0xB0: return .controlChange
        case 0xC0: return .programChange
        case 0xD0: return .channelPressure
        case 0xE0: return .pitchBend
        case 0xF0:
            if statusByte == 0xF0 { return .systemExclusive }
            if statusByte == 0xF1 { return .timeCode }
            if statusByte == 0xF2 { return .songPosition }
            if statusByte == 0xF3 { return .songSelect }
            if statusByte == 0xF6 { return .tuneRequest }
            if statusByte == 0xF8 { return .timingClock }
            if statusByte == 0xFA { return .start }
            if statusByte == 0xFB { return .`continue` }
            if statusByte == 0xFC { return .stop }
            if statusByte == 0xFE { return .activeSensing }
            if statusByte == 0xFF { return .reset }
            return .unknown
        default:
            return .unknown
        }
    }
}

/// MIDI note representation
public struct MIDINote {
    /// Note number (0-127)
    public let number: UInt8
    /// Note velocity (0-127)
    public let velocity: UInt8
    /// Note duration in ticks
    public let duration: UInt32
    /// Note start time in ticks
    public let startTime: UInt32
    
    public init(number: UInt8, velocity: UInt8 = 64, duration: UInt32 = 480, startTime: UInt32 = 0) {
        self.number = number
        self.velocity = velocity
        self.duration = duration
        self.startTime = startTime
    }
    

}

/// MIDI control change types
public enum MIDIControlChange: UInt8, CaseIterable {
    case bankSelect = 0
    case modulationWheel = 1
    case breathController = 2
    case footController = 4
    case portamentoTime = 5
    case dataEntryMSB = 6
    case channelVolume = 7
    case balance = 8
    case pan = 10
    case expressionController = 11
    case effectControl1 = 12
    case effectControl2 = 13
    case generalPurposeController1 = 16
    case generalPurposeController2 = 17
    case generalPurposeController3 = 18
    case generalPurposeController4 = 19
    case bankSelectLSB = 32
    case modulationWheelLSB = 33
    case breathControllerLSB = 34
    case footControllerLSB = 36
    case portamentoTimeLSB = 37
    case dataEntryLSB = 38
    case channelVolumeLSB = 39
    case balanceLSB = 40
    case panLSB = 42
    case expressionControllerLSB = 43
    case effectControl1LSB = 44
    case effectControl2LSB = 45
    case damperPedal = 64
    case portamento = 65
    case sostenuto = 66
    case softPedal = 67
    case legatoFootswitch = 68
    case hold2 = 69
    case soundController1 = 70
    case soundController2 = 71
    case soundController3 = 72
    case soundController4 = 73
    case soundController5 = 74
    case soundController6 = 75
    case soundController7 = 76
    case soundController8 = 77
    case soundController9 = 78
    case soundController10 = 79
    case generalPurposeController5 = 80
    case generalPurposeController6 = 81
    case generalPurposeController7 = 82
    case generalPurposeController8 = 83
    case portamentoControl = 84
    case highResolutionVelocityPrefix = 88
    case effects1Depth = 91
    case effects2Depth = 92
    case effects3Depth = 93
    case effects4Depth = 94
    case effects5Depth = 95
    case dataIncrement = 96
    case dataDecrement = 97
    case nonRegisteredParameterNumberLSB = 98
    case nonRegisteredParameterNumberMSB = 99
    case registeredParameterNumberLSB = 100
    case registeredParameterNumberMSB = 101
    case allSoundOff = 120
    case resetAllControllers = 121
    case localControl = 122
    case allNotesOff = 123
    case omniModeOff = 124
    case omniModeOn = 125
    case monoModeOn = 126
    case polyModeOn = 127
} 