# MouseFixer

A simple macOS Menu Bar utility designed to filter out and block involuntary double clicks caused by faulty mouse hardware.

## Features
- **Global Event Interception**: Uses `CGEventTap` to intercept system-wide mouse events.
- **Adjustable Debounce Filter**: Change the threshold (in milliseconds) via the Menu Bar slider to fit your specific hardware issue.
- **Blocked Clicks Counter**: Keeps track of how many involuntary double clicks have been successfully intercepted and blocked.
- **Lightweight**: Runs entirely in the background as a Menu Bar extra (`LSUIElement`).

## How it works
The application records the exact time of each left mouse click. If a second left click is detected within the configured threshold (default 150ms), the application immediately drops the event before it reaches the operating system.

## Compilation and Installation
You can compile the app directly using the Swift compiler:
```bash
chmod +x build.sh
./build.sh
```
This will generate `MouseFixer.app` in the same directory. You can drag this app to your `Applications` folder.

### Accessibility Permissions
Because the app intercepts global mouse events, macOS requires you to grant it Accessibility permissions.
When you run the app for the first time, it will prompt you. Go to **System Settings > Privacy & Security > Accessibility** and enable MouseFixer.
