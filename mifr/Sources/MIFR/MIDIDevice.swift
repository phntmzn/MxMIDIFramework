import Foundation
import CoreMIDI

/// Represents a MIDI device (input or output)
public struct MIDIDevice {
    /// The Core MIDI device reference
    public let deviceRef: MIDIDeviceRef
    /// Device name
    public let name: String
    /// Device manufacturer
    public let manufacturer: String
    /// Device model
    public let model: String
    /// Device unique ID
    public let uniqueID: MIDIUniqueID
    /// Whether the device is online
    public let isOnline: Bool
    /// Number of entities in the device
    public let entityCount: Int
    
    public init(deviceRef: MIDIDeviceRef) {
        self.deviceRef = deviceRef
        
        var name: Unmanaged<CFString>?
        var manufacturer: Unmanaged<CFString>?
        var model: Unmanaged<CFString>?
        var uniqueID: MIDIUniqueID = 0
        var isOnline: DarwinBoolean = false
        var entityCount: Int = 0
        
        MIDIObjectGetStringProperty(deviceRef, kMIDIPropertyName, &name)
        MIDIObjectGetStringProperty(deviceRef, kMIDIPropertyManufacturer, &manufacturer)
        MIDIObjectGetStringProperty(deviceRef, kMIDIPropertyModel, &model)
        MIDIObjectGetIntegerProperty(deviceRef, kMIDIPropertyUniqueID, &uniqueID)
        var offlineValue: UInt32 = 0
        MIDIObjectGetIntegerProperty(deviceRef, kMIDIPropertyOffline, &offlineValue)
        isOnline = DarwinBoolean(offlineValue == 0)
        let entityCountResult = MIDIDeviceGetNumberOfEntities(deviceRef)
        entityCount = entityCountResult
        
        self.name = name?.takeRetainedValue() as String? ?? ""
        self.manufacturer = manufacturer?.takeRetainedValue() as String? ?? ""
        self.model = model?.takeRetainedValue() as String? ?? ""
        self.uniqueID = uniqueID
        self.isOnline = !isOnline.boolValue
        self.entityCount = entityCount
    }
    
    /// Get all entities in this device
    public func entities() -> [MIDIEntity] {
        var entities: [MIDIEntity] = []
        for i in 0..<entityCount {
            let entityRef = MIDIDeviceGetEntity(deviceRef, i)
            entities.append(MIDIEntity(entityRef: entityRef))
        }
        return entities
    }
}

/// Represents a MIDI entity (contains sources and destinations)
public struct MIDIEntity {
    /// The Core MIDI entity reference
    public let entityRef: MIDIEntityRef
    /// Entity name
    public let name: String
    /// Number of sources
    public let sourceCount: Int
    /// Number of destinations
    public let destinationCount: Int
    
    public init(entityRef: MIDIEntityRef) {
        self.entityRef = entityRef
        
        var name: Unmanaged<CFString>?
        var sourceCount: Int = 0
        var destinationCount: Int = 0
        
        MIDIObjectGetStringProperty(entityRef, kMIDIPropertyName, &name)
        let sourceCountResult = MIDIEntityGetNumberOfSources(entityRef)
        sourceCount = sourceCountResult
        let destinationCountResult = MIDIEntityGetNumberOfDestinations(entityRef)
        destinationCount = destinationCountResult
        
        self.name = name?.takeRetainedValue() as String? ?? ""
        self.sourceCount = sourceCount
        self.destinationCount = destinationCount
    }
    
    /// Get all sources in this entity
    public func sources() -> [MIDISource] {
        var sources: [MIDISource] = []
        for i in 0..<sourceCount {
            let sourceRef = MIDIEntityGetSource(entityRef, i)
            sources.append(MIDISource(endpointRef: sourceRef))
        }
        return sources
    }
    
    /// Get all destinations in this entity
    public func destinations() -> [MIDIDestination] {
        var destinations: [MIDIDestination] = []
        for i in 0..<destinationCount {
            let destRef = MIDIEntityGetDestination(entityRef, i)
            destinations.append(MIDIDestination(endpointRef: destRef))
        }
        return destinations
    }
}

/// Represents a MIDI source (input endpoint)
public struct MIDISource {
    /// The Core MIDI endpoint reference
    public let endpointRef: MIDIEndpointRef
    /// Source name
    public let name: String
    /// Source unique ID
    public let uniqueID: MIDIUniqueID
    /// Whether the source is online
    public let isOnline: Bool
    
    public init(endpointRef: MIDIEndpointRef) {
        self.endpointRef = endpointRef
        
        var name: Unmanaged<CFString>?
        var uniqueID: MIDIUniqueID = 0
        var isOnline: DarwinBoolean = false
        
        MIDIObjectGetStringProperty(endpointRef, kMIDIPropertyName, &name)
        MIDIObjectGetIntegerProperty(endpointRef, kMIDIPropertyUniqueID, &uniqueID)
        var offlineValue: UInt32 = 0
        MIDIObjectGetIntegerProperty(endpointRef, kMIDIPropertyOffline, &offlineValue)
        isOnline = DarwinBoolean(offlineValue == 0)
        
        self.name = name?.takeRetainedValue() as String? ?? ""
        self.uniqueID = uniqueID
        self.isOnline = !isOnline.boolValue
    }
}

/// Represents a MIDI destination (output endpoint)
public struct MIDIDestination {
    /// The Core MIDI endpoint reference
    public let endpointRef: MIDIEndpointRef
    /// Destination name
    public let name: String
    /// Destination unique ID
    public let uniqueID: MIDIUniqueID
    /// Whether the destination is online
    public let isOnline: Bool
    
    public init(endpointRef: MIDIEndpointRef) {
        self.endpointRef = endpointRef
        
        var name: Unmanaged<CFString>?
        var uniqueID: MIDIUniqueID = 0
        var isOnline: DarwinBoolean = false
        
        MIDIObjectGetStringProperty(endpointRef, kMIDIPropertyName, &name)
        MIDIObjectGetIntegerProperty(endpointRef, kMIDIPropertyUniqueID, &uniqueID)
        var offlineValue: UInt32 = 0
        MIDIObjectGetIntegerProperty(endpointRef, kMIDIPropertyOffline, &offlineValue)
        isOnline = DarwinBoolean(offlineValue == 0)
        
        self.name = name?.takeRetainedValue() as String? ?? ""
        self.uniqueID = uniqueID
        self.isOnline = !isOnline.boolValue
    }
}

/// MIDI Device Manager for discovering and managing MIDI devices
public class MIDIDeviceManager {
    /// Shared instance
    public static let shared = MIDIDeviceManager()
    
    private init() {}
    
    /// Get all available MIDI devices
    public func getDevices() -> [MIDIDevice] {
        let deviceCount = MIDIGetNumberOfDevices()
        
        var devices: [MIDIDevice] = []
        for i in 0..<deviceCount {
            let deviceRef = MIDIGetDevice(i)
            devices.append(MIDIDevice(deviceRef: deviceRef))
        }
        
        return devices
    }
    
    /// Get all available MIDI sources
    public func getSources() -> [MIDISource] {
        let sourceCount = MIDIGetNumberOfSources()
        
        var sources: [MIDISource] = []
        for i in 0..<sourceCount {
            let sourceRef = MIDIGetSource(i)
            sources.append(MIDISource(endpointRef: sourceRef))
        }
        
        return sources
    }
    
    /// Get all available MIDI destinations
    public func getDestinations() -> [MIDIDestination] {
        let destCount = MIDIGetNumberOfDestinations()
        
        var destinations: [MIDIDestination] = []
        for i in 0..<destCount {
            let destRef = MIDIGetDestination(i)
            destinations.append(MIDIDestination(endpointRef: destRef))
        }
        
        return destinations
    }
    
    /// Find a device by name
    public func findDevice(named name: String) -> MIDIDevice? {
        return getDevices().first { $0.name == name }
    }
    
    /// Find a source by name
    public func findSource(named name: String) -> MIDISource? {
        return getSources().first { $0.name == name }
    }
    
    /// Find a destination by name
    public func findDestination(named name: String) -> MIDIDestination? {
        return getDestinations().first { $0.name == name }
    }
    
    /// Get online devices only
    public func getOnlineDevices() -> [MIDIDevice] {
        return getDevices().filter { $0.isOnline }
    }
    
    /// Get online sources only
    public func getOnlineSources() -> [MIDISource] {
        return getSources().filter { $0.isOnline }
    }
    
    /// Get online destinations only
    public func getOnlineDestinations() -> [MIDIDestination] {
        return getDestinations().filter { $0.isOnline }
    }
} 