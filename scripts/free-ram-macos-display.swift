// Display settings for ../free-ram-macos.sh. Documentation: docs/Free-RAM.md (macOS).
//
//   swift scripts/free-ram-macos-display.swift status
//   swift scripts/free-ram-macos-display.swift mirror      every display mirrors the main display
//   swift scripts/free-ram-macos-display.swift unmirror
//   swift scripts/free-ram-macos-display.swift dim 0.01    brightness 0.0 ... 1.0 on every display that accepts it
import AppKit
import CoreGraphics

func onlineDisplays() -> [CGDirectDisplayID] {
    var ids = [CGDirectDisplayID](repeating: 0, count: 16)
    var count: UInt32 = 0
    CGGetOnlineDisplayList(16, &ids, &count)
    return Array(ids.prefix(Int(count)))
}

// Brightness is only available through the private DisplayServices framework; many external monitors reject it.
typealias SetBrightness = @convention(c) (CGDirectDisplayID, Float) -> Int32
typealias GetBrightness = @convention(c) (CGDirectDisplayID, UnsafeMutablePointer<Float>) -> Int32
let services = dlopen("/System/Library/PrivateFrameworks/DisplayServices.framework/DisplayServices", RTLD_NOW)
let setBrightness = services.flatMap { dlsym($0, "DisplayServicesSetBrightness") }.map { unsafeBitCast($0,
    to: SetBrightness.self) }
let getBrightness = services.flatMap { dlsym($0, "DisplayServicesGetBrightness") }.map { unsafeBitCast($0,
    to: GetBrightness.self) }

func brightness(_ display: CGDirectDisplayID) -> Float? {
    var value: Float = 0
    guard let getBrightness, getBrightness(display, &value) == 0 else { return nil }
    return value
}

func describe(_ display: CGDirectDisplayID) -> String {
    let kind = CGDisplayIsBuiltin(display) != 0 ? "built-in" : "external"
    let mirrorSource = CGDisplayMirrorsDisplay(display)
    let mirror = mirrorSource == kCGNullDirectDisplay ? "" : ", mirrors \(mirrorSource)"
    let level = brightness(display).map { String(format: "brightness %.2f", $0) } ?? "brightness not readable"
    return "display \(display) (\(kind)\(display == CGMainDisplayID() ? ", main" : "")\(mirror)), \(level)"
}

func configureMirroring(_ mirrorSource: (CGDirectDisplayID) -> CGDirectDisplayID?) -> Bool {
    var config: CGDisplayConfigRef?
    guard CGBeginDisplayConfiguration(&config) == .success, let config else { return false }
    for display in onlineDisplays() {
        if let target = mirrorSource(display) {
            CGConfigureDisplayMirrorOfDisplay(config, display, target)
        }
    }
    return CGCompleteDisplayConfiguration(config, .forSession) == .success
}

let arguments = Array(CommandLine.arguments.dropFirst())
switch arguments.first ?? "status" {
case "status":
    onlineDisplays().forEach { print("  " + describe($0)) }
case "mirror", "unmirror":
    if onlineDisplays().count < 2 {
        print("  one display only: nothing to mirror")
        break
    }
    let on = arguments.first == "mirror"
    let main = CGMainDisplayID()
    let done = configureMirroring { display in
        on ? (display == main ? nil : main) : kCGNullDirectDisplay
    }
    sleep(2)
    print(done ? "  \(on ? "mirroring" : "separate displays") applied" : "  error: the display configuration was refused")
    onlineDisplays().forEach { print("  " + describe($0)) }
    if !done { exit(1) }
case "dim":
    guard arguments.count > 1, let level = Float(arguments[1]), (0...1).contains(level) else {
        print("usage: dim <0.0 ... 1.0>")
        exit(2)
    }
    var missed = 0
    for display in onlineDisplays() {
        let accepted = setBrightness.map { $0(display, level) == 0 } ?? false
        if !accepted { missed += 1 }
        // Some external monitors accept the call but report no brightness: that is not proof they were dimmed.
        let verified = accepted && brightness(display) != nil
        if accepted && !verified { missed += 1 }
        let note = verified ? "" : accepted ? " -- NOT verified: check the monitor, or use its buttons" : " -- NOT dimmed: use the monitor's buttons"
        print("  \(describe(display))\(note)")
    }
    if missed > 0 { print("  \(missed) display(s) not confirmed dimmed") }
default:
    print("usage: status | mirror | unmirror | dim <level>")
    exit(2)
}
