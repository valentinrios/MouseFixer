import Cocoa
import CoreGraphics

class AppDelegate: NSObject, NSApplicationDelegate {
    var statusItem: NSStatusItem!
    var eventTap: CFMachPort?
    var runLoopSource: CFRunLoopSource?
    
    // Threshold in seconds (e.g. 0.15 = 150ms)
    var debounceThreshold: TimeInterval = 0.15
    var lastClickTime: TimeInterval = 0
    var preventedClicks: Int = 0
    
    var slider: NSSlider!
    var thresholdLabel: NSTextField!
    var counterItem: NSMenuItem!
    
    func applicationDidFinishLaunching(_ aNotification: Notification) {
        setupMenu()
        setupEventTap()
    }
    
    func setupMenu() {
        statusItem = NSStatusBar.system.statusItem(withLength: NSStatusItem.variableLength)
        if let button = statusItem.button {
            button.image = NSImage(systemSymbolName: "cursorarrow.click.badge.clock", accessibilityDescription: "Mouse Fixer")
        }
        
        let menu = NSMenu()
        menu.addItem(NSMenuItem(title: "Mouse Fixer", action: nil, keyEquivalent: ""))
        menu.addItem(NSMenuItem.separator())
        
        // Counter item
        counterItem = NSMenuItem(title: "Blocked clicks: 0", action: nil, keyEquivalent: "")
        counterItem.isEnabled = false // So it looks like a label, not a clickable button
        menu.addItem(counterItem)
        menu.addItem(NSMenuItem.separator())
        
        // Custom menu item with slider
        let sliderItem = NSMenuItem()
        let customView = NSView(frame: NSRect(x: 0, y: 0, width: 220, height: 40))
        
        // Text label indicating what it is
        let label = NSTextField(labelWithString: "Filter (ms):")
        label.frame = NSRect(x: 20, y: 22, width: 180, height: 16)
        label.font = NSFont.systemFont(ofSize: 11)
        label.textColor = NSColor.secondaryLabelColor
        label.isEditable = false
        label.isBordered = false
        label.backgroundColor = .clear
        customView.addSubview(label)
        
        slider = NSSlider(value: 150, minValue: 10, maxValue: 500, target: self, action: #selector(sliderChanged(_:)))
        slider.frame = NSRect(x: 20, y: 0, width: 130, height: 20)
        customView.addSubview(slider)
        
        thresholdLabel = NSTextField(labelWithString: "150 ms")
        thresholdLabel.frame = NSRect(x: 160, y: 2, width: 50, height: 16)
        thresholdLabel.isEditable = false
        thresholdLabel.isBordered = false
        thresholdLabel.backgroundColor = .clear
        customView.addSubview(thresholdLabel)
        
        sliderItem.view = customView
        menu.addItem(sliderItem)
        
        menu.addItem(NSMenuItem.separator())
        menu.addItem(NSMenuItem(title: "Quit", action: #selector(NSApplication.terminate(_:)), keyEquivalent: "q"))
        statusItem.menu = menu
    }
    
    @objc func sliderChanged(_ sender: NSSlider) {
        let value = sender.integerValue
        thresholdLabel.stringValue = "\(value) ms"
        debounceThreshold = TimeInterval(value) / 1000.0
    }
    
    func setupEventTap() {
        let eventMask = (1 << CGEventType.leftMouseDown.rawValue) | (1 << CGEventType.leftMouseUp.rawValue)
        
        let userInfo = UnsafeMutableRawPointer(Unmanaged.passUnretained(self).toOpaque())
        
        guard let tap = CGEvent.tapCreate(
            tap: .cghidEventTap,
            place: .headInsertEventTap,
            options: .defaultTap,
            eventsOfInterest: CGEventMask(eventMask),
            callback: { (proxy, type, event, refcon) -> Unmanaged<CGEvent>? in
                guard let refcon = refcon else { return Unmanaged.passUnretained(event) }
                let mySelf = Unmanaged<AppDelegate>.fromOpaque(refcon).takeUnretainedValue()
                return mySelf.handleEvent(event: event, type: type)
            },
            userInfo: userInfo
        ) else {
            print("Failed to create event tap. Make sure the app has Accessibility permissions.")
            
            DispatchQueue.main.async {
                let alert = NSAlert()
                alert.messageText = "Accessibility Permissions Required"
                alert.informativeText = "MouseFixer needs Accessibility permissions to intercept clicks.\nPlease go to System Settings -> Privacy & Security -> Accessibility, add and enable it, then restart the app."
                alert.alertStyle = .warning
                alert.addButton(withTitle: "OK")
                alert.runModal()
                NSApp.terminate(nil)
            }
            return
        }
        
        self.eventTap = tap
        self.runLoopSource = CFMachPortCreateRunLoopSource(kCFAllocatorDefault, tap, 0)
        CFRunLoopAddSource(CFRunLoopGetCurrent(), self.runLoopSource, .commonModes)
        CGEvent.tapEnable(tap: tap, enable: true)
    }
    
    func handleEvent(event: CGEvent, type: CGEventType) -> Unmanaged<CGEvent>? {
        if type == .leftMouseDown {
            let currentTime = ProcessInfo.processInfo.systemUptime
            let timeSinceLastClick = currentTime - lastClickTime
            
            if timeSinceLastClick < debounceThreshold {
                // Drop the event (return nil)
                DispatchQueue.main.async { [weak self] in
                    guard let self = self else { return }
                    self.preventedClicks += 1
                    self.counterItem.title = "Blocked clicks: \(self.preventedClicks)"
                }
                print("Dropped double click: \(timeSinceLastClick)s")
                return nil
            } else {
                // Allow the event and update last click time
                lastClickTime = currentTime
                return Unmanaged.passUnretained(event)
            }
        }
        
        // For leftMouseUp or other events, just pass them through
        return Unmanaged.passUnretained(event)
    }
}

let app = NSApplication.shared
let delegate = AppDelegate()
app.delegate = delegate
app.run()
