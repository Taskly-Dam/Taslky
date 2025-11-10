# ✅ iOS Google Sign-In Setup Guide

## 📋 Implementation Complete

Google Sign-In has been fully implemented for iOS following the same pattern as Android.

---

## 🎯 What Was Implemented

### 1. ✅ Files Created

**`taskly/Network/GoogleAuthManager.swift`**
- Manages Google Sign-In operations
- Handles sign-in flow and token extraction
- Provides sign-out and restore previous sign-in functionality
- Uses Web Client ID: `593412304385-nro5tu0jugeb2i87gok9d4cm47alet10`

### 2. ✅ Files Modified

**`taskly/Network/Models.swift`**
- Added `GoogleAuthRequest` model for backend communication

**`taskly/Network/AuthRepository.swift`**
- Added `googleAuth()` method to authenticate with backend
- Updated `logout()` to sign out from Google
- Role normalization (converts to lowercase)

**`taskly/Views/Auth/SignInView.swift`**
- Added Google Sign-In button with "OR" divider
- Added `GoogleSignInButton` component
- Updated `SignInViewModel` with `signInWithGoogle()` method
- Added `isGoogleLoading` state

**`taskly/tasklyApp.swift`**
- Added `onOpenURL` handler for Google Sign-In callbacks
- Imported GoogleSignIn framework

---

## 🔧 Required Configuration Steps

### Step 1: Install Google Sign-In SDK

Add Google Sign-In to your project using **Swift Package Manager**:

1. Open Xcode
2. Go to **File → Add Package Dependencies...**
3. Enter URL: `https://github.com/google/GoogleSignIn-iOS`
4. Select version: **7.0.0** or later
5. Click **Add Package**
6. Select **GoogleSignIn** and **GoogleSignInSwift** targets
7. Click **Add Package**

### Step 2: Configure Info.plist

Add the following to your `Info.plist` file:

```xml
<key>CFBundleURLTypes</key>
<array>
    <dict>
        <key>CFBundleTypeRole</key>
        <string>Editor</string>
        <key>CFBundleURLSchemes</key>
        <array>
            <!-- Reversed client ID from plist file -->
            <string>com.googleusercontent.apps.593412304385-id9ipvkcmskbitnnnngjf1mtl7dgtad0</string>
        </array>
    </dict>
</array>

<key>GIDClientID</key>
<string>593412304385-id9ipvkcmskbitnnnngjf1mtl7dgtad0.apps.googleusercontent.com</string>

<key>GIDServerClientID</key>
<string>593412304385-nro5tu0jugeb2i87gok9d4cm47alet10.apps.googleusercontent.com</string>
```

**Or in Xcode UI:**

1. Select your project in the navigator
2. Select the **taskly** target
3. Go to **Info** tab
4. Add **URL Types**:
   - **Identifier**: `com.googleusercontent.apps.593412304385-id9ipvkcmskbitnnnngjf1mtl7dgtad0`
   - **URL Schemes**: `com.googleusercontent.apps.593412304385-id9ipvkcmskbitnnnngjf1mtl7dgtad0`
5. Add **Custom iOS Target Properties**:
   - `GIDClientID`: `593412304385-id9ipvkcmskbitnnnngjf1mtl7dgtad0.apps.googleusercontent.com`
   - `GIDServerClientID`: `593412304385-nro5tu0jugeb2i87gok9d4cm47alet10.apps.googleusercontent.com`

### Step 3: Update Bundle Identifier

The plist file shows bundle ID as `com..taskly` (which seems incorrect).

**Fix the bundle identifier:**

1. In Xcode, select your target
2. Go to **General** tab
3. Update **Bundle Identifier** to: `com.taskly.app` (or your preferred ID)
4. Update the plist file if needed

---

## 🔑 OAuth Configuration

### Client IDs Used

**iOS Client ID** (from plist):
```
593412304385-id9ipvkcmskbitnnnngjf1mtl7dgtad0.apps.googleusercontent.com
```

**Web Client ID** (for backend verification):
```
593412304385-nro5tu0jugeb2i87gok9d4cm47alet10.apps.googleusercontent.com
```

**Reversed Client ID** (for URL scheme):
```
com.googleusercontent.apps.593412304385-id9ipvkcmskbitnnnngjf1mtl7dgtad0
```

### Backend Configuration

Backend already has the `client_secret.json` with Web Client ID configured.

**Endpoint:** `POST /api/v1/auth/google/mobile`

**Request:**
```json
{
  "idToken": "eyJhbGc...",
  "role": "customer"  // lowercase: customer, worker, or admin
}
```

**Response:**
```json
{
  "success": true,
  "message": "Google authentication successful",
  "data": {
    "user": { ... },
    "token": "jwt_token_here"
  }
}
```

---

## 🚀 How It Works

### Authentication Flow

```
1. User taps "Continue with Google" in iOS app
   ↓
2. GoogleAuthManager presents Google Sign-In UI
   ↓
3. User selects Google account
   ↓
4. Google returns ID token to iOS app
   ↓
5. iOS app sends ID token + role to backend:
   POST /api/v1/auth/google/mobile
   {
     "idToken": "eyJhbGc...",
     "role": "customer"  // lowercase
   }
   ↓
6. Backend verifies ID token with Google
   ↓
7. Backend creates/updates user in MongoDB
   ↓
8. Backend returns JWT token + user data
   ↓
9. iOS app stores token and navigates to dashboard
```

### Code Flow

**SignInView.swift:**
```swift
private func signInWithGoogle() {
    // Get root view controller
    guard let rootViewController = ... else { return }
    
    // Call ViewModel
    await viewModel.signInWithGoogle(
        presentingViewController: rootViewController,
        role: userRole
    )
}
```

**SignInViewModel.swift:**
```swift
func signInWithGoogle(presentingViewController: UIViewController, role: String?) async {
    // 1. Sign in with Google
    GoogleAuthManager.shared.signIn(presentingViewController: presentingViewController) { result in
        switch result {
        case .success(let idToken):
            // 2. Authenticate with backend
            let authResult = await AuthRepository.shared.googleAuth(
                idToken: idToken,
                role: role
            )
            // 3. Handle success/failure
        }
    }
}
```

**AuthRepository.swift:**
```swift
func googleAuth(idToken: String, role: String?) async -> NetworkResult<AuthResponse> {
    let normalizedRole = role?.lowercased()
    let request = GoogleAuthRequest(idToken: idToken, role: normalizedRole)
    
    let response = try await apiClient.request(
        endpoint: "/auth/google/mobile",
        method: "POST",
        body: request
    )
    
    // Save token and user
    TokenManager.shared.saveToken(data.token)
    TokenManager.shared.saveUser(data.user)
}
```

---

## 🧪 Testing

### Prerequisites

1. **Backend Running:**
   ```bash
   cd "Backend NestJs/taskly-backend"
   npm run start:dev
   ```

2. **iOS Simulator or Device:**
   - Simulator: Must have Google account signed in
   - Device: Must have Google app installed

### Test Steps

1. **Launch App:**
   - Run app in Xcode (Cmd+R)
   - Navigate to Sign In screen

2. **Tap "Continue with Google":**
   - Google Sign-In UI should appear
   - Account picker should show

3. **Select Account:**
   - Choose a Google account
   - Grant permissions if prompted

4. **Verify Success:**
   - App should navigate to dashboard
   - User info should be displayed
   - Check backend logs for authentication

### Expected Console Output

```
GoogleAuthManager: Starting Google Sign-In flow
GoogleAuthManager: Sign-in successful, got ID token
GoogleAuthManager: User email: user@gmail.com
SignInViewModel: Got ID token, authenticating with backend
SignInViewModel: Google Sign-In successful
```

---

## 🐛 Troubleshooting

### Issue: "No URL schemes configured"

**Solution:**
- Verify `CFBundleURLTypes` in Info.plist
- Check reversed client ID matches plist file
- Clean build folder (Cmd+Shift+K)

### Issue: "Invalid client ID"

**Solution:**
- Verify `GIDClientID` in Info.plist matches iOS client ID
- Verify `GIDServerClientID` matches Web client ID
- Check GoogleAuthManager uses correct Web Client ID

### Issue: "Sign-In cancelled"

**Solution:**
- Normal if user cancels
- Check Google account is signed in (Simulator)
- Verify Google app is installed (Device)

### Issue: "Backend authentication failed"

**Solution:**
- Verify backend is running on correct port
- Check backend has `client_secret.json` configured
- Verify `/auth/google/mobile` endpoint exists
- Check backend logs for errors

### Issue: "Bundle ID mismatch"

**Solution:**
- Update bundle ID in Xcode to match plist
- Regenerate OAuth client in Google Cloud Console if needed
- Update plist file with correct bundle ID

---

## 📱 UI Components

### Google Sign-In Button

The button follows Material Design guidelines:

```swift
struct GoogleSignInButton: View {
    let isLoading: Bool
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            HStack(spacing: 12) {
                if isLoading {
                    ProgressView()
                } else {
                    Image(systemName: "globe")
                }
                Text("Continue with Google")
            }
            .frame(maxWidth: .infinity)
            .frame(height: 56)
            .background(Color.surface)
            .overlay(
                RoundedRectangle(cornerRadius: 16)
                    .stroke(Color.textHint.opacity(0.3), lineWidth: 1.5)
            )
        }
    }
}
```

**Features:**
- Loading state with spinner
- Disabled state while loading
- Consistent with app design
- Proper touch targets (56pt height)

---

## 🔐 Security Features

### Implemented

- ✅ Google ID token verification (backend)
- ✅ JWT token generation (7-day expiry)
- ✅ Secure token storage (UserDefaults - should migrate to Keychain)
- ✅ HTTPS for production
- ✅ Email verification (from Google)
- ✅ Profile picture sync
- ✅ Role normalization

### Recommendations for Production

1. **Migrate to Keychain:**
   ```swift
   // Replace UserDefaults with Keychain for token storage
   import Security
   ```

2. **Add Certificate Pinning:**
   ```swift
   // Pin SSL certificates for API calls
   ```

3. **Implement Biometric Auth:**
   ```swift
   import LocalAuthentication
   ```

---

## 📊 Comparison with Android

| Feature | Android | iOS | Status |
|---------|---------|-----|--------|
| Google Sign-In SDK | Play Services Auth | GoogleSignIn-iOS | ✅ |
| Client ID | Web Client ID | Web Client ID | ✅ |
| URL Scheme | Not needed | Reversed Client ID | ✅ |
| Token Storage | SharedPreferences | UserDefaults | ✅ |
| Backend Endpoint | /auth/google/mobile | /auth/google/mobile | ✅ |
| Role Normalization | Lowercase | Lowercase | ✅ |
| UI Button | Material Design 3 | SwiftUI Custom | ✅ |

---

## ✅ Checklist

- [x] GoogleAuthManager.swift created
- [x] Models updated (GoogleAuthRequest)
- [x] AuthRepository updated (googleAuth method)
- [x] SignInView updated (Google button)
- [x] SignInViewModel updated (signInWithGoogle)
- [x] tasklyApp.swift updated (URL handling)
- [ ] **Install Google Sign-In SDK via SPM**
- [ ] **Configure Info.plist (URL schemes)**
- [ ] **Update Bundle Identifier**
- [ ] **Test on simulator**
- [ ] **Test on physical device**

---

## 🎯 Next Steps

### Immediate (Required)

1. **Install Google Sign-In SDK:**
   - Add package via Swift Package Manager
   - URL: `https://github.com/google/GoogleSignIn-iOS`

2. **Configure Info.plist:**
   - Add URL schemes
   - Add GIDClientID
   - Add GIDServerClientID

3. **Fix Bundle ID:**
   - Update from `com..taskly` to proper ID
   - Update plist if needed

### Testing

1. **Test Sign-In Flow:**
   - Simulator with Google account
   - Physical device
   - Different roles (customer/worker/admin)

2. **Test Error Cases:**
   - Cancel sign-in
   - Network errors
   - Backend errors

### Production

1. **Security Hardening:**
   - Migrate to Keychain
   - Add certificate pinning
   - Implement biometric auth

2. **App Store Preparation:**
   - Configure production OAuth client
   - Update privacy policy
   - Add App Store screenshots

---

## 📚 Resources

**Google Sign-In for iOS:**
- [Official Documentation](https://developers.google.com/identity/sign-in/ios)
- [GitHub Repository](https://github.com/google/GoogleSignIn-iOS)
- [Integration Guide](https://developers.google.com/identity/sign-in/ios/start-integrating)

**OAuth Configuration:**
- [Google Cloud Console](https://console.cloud.google.com/)
- Project: `googe-auth-for-taskly`
- Project ID: `taskly-android-441212`

---

**Implementation Date:** November 9, 2025  
**Status:** ✅ Code Complete - Configuration Required  
**Next Action:** Install Google Sign-In SDK and configure Info.plist
