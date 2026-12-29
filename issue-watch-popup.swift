// A small panel in the top right corner. It stays until a click.
// Usage: popup TITLE SUBTITLE MESSAGE URL
import Cocoa

let args = Array(CommandLine.arguments.dropFirst())
guard args.count == 4 else {
    FileHandle.standardError.write("usage: popup TITLE SUBTITLE MESSAGE URL\n".data(using: .utf8)!)
    exit(2)
}

// Each open panel holds a lock on one slot file, so the panels do not overlap.
let slots = FileManager.default.homeDirectoryForCurrentUser
    .appendingPathComponent(".cache/issue-watch/slots")
try? FileManager.default.createDirectory(at: slots, withIntermediateDirectories: true)
var slot = 0
while slot < 40 {
    let fd = open(slots.appendingPathComponent("\(slot)").path, O_CREAT | O_RDWR, 0o644)
    if fd >= 0 && flock(fd, LOCK_EX | LOCK_NB) == 0 { break }
    if fd >= 0 { Darwin.close(fd) }
    slot += 1
}

final class Card: NSVisualEffectView {
    var url = ""
    override func acceptsFirstMouse(for event: NSEvent?) -> Bool { true }
    override func mouseDown(with event: NSEvent) {
        if let u = URL(string: url) { NSWorkspace.shared.open(u) }
        NSApp.terminate(nil)
    }
    @objc func dismiss() { NSApp.terminate(nil) }
}

func label(_ text: String, _ font: NSFont, _ color: NSColor, lines: Int) -> NSTextField {
    let l = NSTextField(wrappingLabelWithString: text)
    l.font = font
    l.textColor = color
    l.maximumNumberOfLines = lines
    l.lineBreakMode = lines == 1 ? .byTruncatingTail : .byWordWrapping
    l.cell?.truncatesLastVisibleLine = true
    l.isSelectable = false
    return l
}

let app = NSApplication.shared
app.setActivationPolicy(.accessory)

let width: CGFloat = 400, height: CGFloat = 96, gap: CGFloat = 10
let screen = (NSScreen.main ?? NSScreen.screens[0]).visibleFrame
let perColumn = max(1, Int((screen.height - gap) / (height + gap)))
let origin = NSPoint(
    x: screen.maxX - CGFloat(slot / perColumn + 1) * (width + gap),
    y: screen.maxY - CGFloat(slot % perColumn + 1) * (height + gap))

let panel = NSPanel(
    contentRect: NSRect(origin: origin, size: NSSize(width: width, height: height)),
    styleMask: [.borderless, .nonactivatingPanel], backing: .buffered, defer: false)
panel.level = .floating
panel.collectionBehavior = [.canJoinAllSpaces, .fullScreenAuxiliary]
panel.isOpaque = false
panel.backgroundColor = .clear
panel.hasShadow = true

let card = Card(frame: NSRect(x: 0, y: 0, width: width, height: height))
card.url = args[3]
card.material = .hudWindow
card.state = .active
card.wantsLayer = true
card.layer?.cornerRadius = 12
card.layer?.masksToBounds = true
card.toolTip = args[3]

let title = label(args[0], .boldSystemFont(ofSize: 13), .labelColor, lines: 1)
let subtitle = label(args[1], .systemFont(ofSize: 11), .secondaryLabelColor, lines: 1)
let message = label(args[2], .systemFont(ofSize: 12), .labelColor, lines: 2)
title.frame = NSRect(x: 14, y: height - 28, width: width - 52, height: 18)
subtitle.frame = NSRect(x: 14, y: height - 46, width: width - 28, height: 16)
message.frame = NSRect(x: 14, y: 8, width: width - 28, height: 36)

let close = NSButton(title: "✕", target: card, action: #selector(Card.dismiss))
close.isBordered = false
close.frame = NSRect(x: width - 32, y: height - 30, width: 24, height: 22)

for view in [title, subtitle, message, close] { card.addSubview(view) }
panel.contentView = card
panel.orderFrontRegardless()
NSSound(named: "Glass")?.play()
app.run()
