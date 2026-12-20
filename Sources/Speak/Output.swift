import CoreAudio

enum Output {
    static func mute() -> Bool {
        guard let device, read(device, muted) == 0 else { return false }
        return write(device, 1)
    }

    static func unmute() {
        if let device { _ = write(device, 0) }
    }

    private static let muted = AudioObjectPropertyAddress(mSelector: kAudioDevicePropertyMute, mScope: kAudioDevicePropertyScopeOutput, mElement: kAudioObjectPropertyElementMain)
    private static let defaultDevice = AudioObjectPropertyAddress(mSelector: kAudioHardwarePropertyDefaultOutputDevice, mScope: kAudioObjectPropertyScopeGlobal, mElement: kAudioObjectPropertyElementMain)

    private static var device: AudioObjectID? {
        read(AudioObjectID(kAudioObjectSystemObject), defaultDevice).flatMap { $0 == kAudioObjectUnknown ? nil : $0 }
    }

    private static func read(_ object: AudioObjectID, _ property: AudioObjectPropertyAddress) -> UInt32? {
        var address = property
        var value: UInt32 = 0
        var size = UInt32(MemoryLayout<UInt32>.size)
        return AudioObjectGetPropertyData(object, &address, 0, nil, &size, &value) == noErr ? value : nil
    }

    private static func write(_ device: AudioObjectID, _ value: UInt32) -> Bool {
        var address = muted
        var value = value
        let status = AudioObjectSetPropertyData(device, &address, 0, nil, UInt32(MemoryLayout<UInt32>.size), &value)
        if status != noErr { Log.error("output: cannot set mute to \(value): \(status)") }
        return status == noErr
    }
}
