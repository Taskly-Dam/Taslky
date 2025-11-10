# 🔨 iOS Build Troubleshooting Guide

## Quick Fix Checklist

If you encounter build errors, follow these steps in order:

### 1. ✅ Clean Build Folder
```
Xcode → Product → Clean Build Folder
Or press: Cmd + Shift + K
```

### 2. ✅ Delete Derived Data
```
Xcode → Preferences → Locations → Derived Data
Click the arrow → Delete the folder
Or run in Terminal:
rm -rf ~/Library/Developer/Xcode/DerivedData
```

### 3. ✅ Restart Xcode
```
Quit Xcode completely (Cmd + Q)
Reopen the project
```

### 4. ✅ Clean Simulator
```
Simulator → Device → Erase All Content and Settings
Or in Terminal:
xcrun simctl erase all
```

## Common Build Errors & Solutions

### Error: "Cannot find 'User' in scope"

**Cause**: Missing import or file not in target

**Solution**:
1. Check that `Network/Models.swift` is in the project
2. Verify file is added to target:
   - Select file in Project Navigator
   - Check "Target Membership" in File Inspector
   - Ensure "taskly" target is checked

### Error: "No such module 'SwiftUI'"

**Cause**: Wrong deployment target or SDK

**Solution**:
1. Select project in Navigator
2. Go to Build Settings
3. Set "iOS Deployment Target" to 16.0 or higher
4. Clean and rebuild

### Error: "Type 'Color' has no member 'primary'"

**Cause**: Missing Colors.swift file

**Solution**:
1. Verify `Theme/Colors.swift` exists
2. Check it's added to target
3. Rebuild project

### Error: "@StateObject property wrapper requires..."

**Cause**: ViewModel initialization issue

**Solution**: Already fixed! All ViewModels now have explicit `init()` methods.

### Error: "Cannot convert value of type 'String' to expected argument type 'LocalizedStringKey'"

**Cause**: SwiftUI Text localization

**Solution**: This is usually not an error, just a warning. Ignore or wrap strings:
```swift
Text(verbatim: "Your text here")
```

### Error: "Command PhaseScriptExecution failed"

**Cause**: Build script issue

**Solution**:
1. Go to Build Phases
2. Check for any custom scripts
3. Remove or fix problematic scripts
4. Clean and rebuild

## Network/Backend Issues

### Error: "Cannot connect to localhost"

**For Simulator**:
```swift
// In APIClient.swift, use:
private let baseURL = "http://localhost:3000/api/v1"
```

**For Physical Device**:
```swift
// Use your Mac's IP address:
private let baseURL = "http://192.168.1.235:3000/api/v1"
```

**Find your Mac's IP**:
```bash
ifconfig | grep "inet " | grep -v 127.0.0.1
```

### Backend Not Running

**Check if backend is running**:
```bash
curl http://localhost:3000/api/v1
```

**Start backend**:
```bash
cd "Backend NestJs/taskly-backend"
npm run start:dev
```

## Simulator Issues

### Simulator is Slow

**Solutions**:
1. Use iPhone 15 Pro (fastest)
2. Close other apps
3. Restart Mac
4. Reset simulator:
   ```
   Simulator → Device → Erase All Content and Settings
   ```

### Simulator Won't Launch

**Solutions**:
1. Quit Simulator
2. In Terminal:
   ```bash
   killall Simulator
   xcrun simctl shutdown all
   ```
3. Relaunch from Xcode

### Keyboard Not Showing

**Solution**:
```
Simulator → I/O → Keyboard → Toggle Software Keyboard
Or press: Cmd + K
```

## Code Signing Issues

### Error: "Signing for 'taskly' requires a development team"

**Solution**:
1. Select project in Navigator
2. Select "taskly" target
3. Go to "Signing & Capabilities"
4. Check "Automatically manage signing"
5. Select your Apple ID team

### No Team Available

**Solution**:
1. Xcode → Preferences → Accounts
2. Add your Apple ID
3. Download manual profiles if needed

## File Organization Issues

### Files Not Showing in Navigator

**Solution**:
1. Right-click project folder
2. Select "Add Files to 'taskly'"
3. Select missing files
4. Ensure "Copy items if needed" is checked
5. Select "taskly" target

### Duplicate Files

**Solution**:
1. Select duplicate file
2. Press Delete
3. Choose "Move to Trash" (not just remove reference)
4. Clean build folder

## Runtime Errors

### App Crashes on Launch

**Check**:
1. Look at crash log in Xcode console
2. Common causes:
   - Missing required files
   - Network configuration
   - Force unwrapping nil values

**Solution**:
```
Debug → Activate Breakpoints (Cmd + Y)
Run again and check where it crashes
```

### "Thread 1: Fatal error: Unexpectedly found nil"

**Cause**: Force unwrapping optional value

**Solution**:
- Check the line number in error
- Use optional binding instead:
  ```swift
  if let value = optionalValue {
      // Use value
  }
  ```

### Navigation Not Working

**Check**:
1. Verify NavigationStack is present
2. Check navigationDestination modifiers
3. Ensure @State variables are properly bound

## Performance Issues

### App Laggy or Slow

**Solutions**:
1. Run in Release mode:
   ```
   Product → Scheme → Edit Scheme → Run → Build Configuration → Release
   ```
2. Profile with Instruments:
   ```
   Product → Profile (Cmd + I)
   ```

### Memory Warnings

**Check**:
1. Look for retain cycles
2. Use weak/unowned references where needed
3. Profile memory usage with Instruments

## Build Settings Verification

### Recommended Settings

```
iOS Deployment Target: 16.0
Swift Language Version: Swift 5
Build Active Architecture Only: Yes (Debug), No (Release)
Enable Bitcode: No
```

### Check Settings
```
Project → Build Settings → Search for setting name
```

## Quick Commands Reference

### Clean Everything
```bash
# In Terminal
cd "/Users/baha/Desktop/Taskly Android/taskly"
rm -rf ~/Library/Developer/Xcode/DerivedData
xcrun simctl erase all
```

### Rebuild from Scratch
```
1. Clean Build Folder (Cmd + Shift + K)
2. Delete Derived Data
3. Quit Xcode
4. Reopen project
5. Build (Cmd + B)
```

### Reset Simulator
```bash
xcrun simctl shutdown all
xcrun simctl erase all
```

## Still Having Issues?

### Debug Steps
1. Check Xcode version (need 15.0+)
2. Check macOS version (need Ventura+)
3. Verify all files are present
4. Check file permissions
5. Try creating new simulator

### Get Help
1. Check error message carefully
2. Look at full error in Issue Navigator (Cmd + 5)
3. Check console output
4. Review FIXES_APPLIED.md for recent changes

## Prevention Tips

### Before Building
- ✅ Ensure backend is running
- ✅ Check network configuration
- ✅ Verify all files are in project
- ✅ Clean build folder periodically

### Good Practices
- ✅ Commit working code frequently
- ✅ Test on simulator before device
- ✅ Keep Xcode updated
- ✅ Document any custom changes

## Success Indicators

When everything is working:
- ✅ Build succeeds with no errors
- ✅ No warnings (or only minor ones)
- ✅ App launches on simulator
- ✅ Splash screen appears
- ✅ Navigation works smoothly
- ✅ Backend API calls succeed

---

**Last Updated**: November 7, 2025
**Xcode Version**: 15.0+
**iOS Target**: 16.0+
