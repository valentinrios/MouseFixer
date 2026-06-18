# MouseFixer

A simple macOS Menu Bar utility designed to filter out and block involuntary double clicks and phantom drag-drops caused by faulty mouse hardware.

## Features
- **Global Event Interception**: Uses `CGEventTap` to intercept system-wide mouse events safely in the background.
- **Advanced Dragging Debounce**: Solves the frustrating issue where faulty hardware causes items to "drop" mid-drag. It does this by temporarily holding `leftMouseUp` events to verify they aren't mechanical bounces.
- **Adjustable Filter**: Change the threshold (in milliseconds) via the Menu Bar slider to fit your specific hardware issue (Default: 150ms).
- **Blocked Clicks Counter**: Keeps track of how many involuntary clicks have been successfully intercepted and blocked.
- **Lightweight**: Runs entirely in the background as a Menu Bar extra (`LSUIElement`).

## How it works
The application records the exact time of each mouse event. 
- If a second `leftMouseDown` is detected within the configured threshold, the application immediately drops the event before it reaches the operating system, preventing accidental double-clicks.
- When you release the mouse button (`leftMouseUp`), the app holds the event for the duration of the threshold. If the switch mechanically bounces and sends another `leftMouseDown` during that window, the app catches it, cancels the release, and drops the bounce. This completely solves "stuttering" drags, at the cost of a tiny, configurable visual lag when releasing clicks.

## Compilation and Installation
You can compile the app directly using the Swift compiler:
```bash
chmod +x build.sh
./build.sh
```
This will generate `MouseFixer.app` in the same directory. You can drag this app to your `Applications` folder.

### Accessibility Permissions
Because the app intercepts global mouse events, macOS requires you to grant it Accessibility permissions.
When you run the app for the first time, it will prompt you. Go to **System Settings > Privacy & Security > Accessibility**, add the app, enable it, and restart MouseFixer.
