

[//]: # (2. Click **"Sign in with Google"**)

[//]: # (3. Complete Google authentication in browser/popup)

[//]: # (4. Verify user data is displayed)

[//]: # (5. Test **Sign Out** and **Disconnect** functions)

[//]: # ()
[//]: # (### 3. Test Token Retrieval)

[//]: # (1. After signing in, click **"Get Access Token"**)

[//]: # (2. Click **"Get ID Token"**)

[//]: # (3. Verify tokens are displayed in dialog)

[//]: # ()
[//]: # (## 🔍 Troubleshooting)

[//]: # ()
[//]: # (### Common Issues:)

[//]: # ()
[//]: # (#### 1. "Sign-in failed" Error)

[//]: # (- **Check**: SHA-1 certificate fingerprint matches in Google Console)

[//]: # (- **Check**: Package name matches exactly &#40;`com.example.rozana_cash`&#41;)

[//]: # (- **Check**: `google-services.json` is in correct location)

[//]: # ()
[//]: # (#### 2. "Configuration not found" Error)

[//]: # (- **Check**: Firebase project ID matches in all config files)

[//]: # (- **Check**: `firebase_options.dart` has correct values)

[//]: # (- **Check**: Google Services plugin is applied)

[//]: # ()
[//]: # (#### 3. iOS Build Issues)

[//]: # (- **Check**: `GoogleService-Info.plist` is added to Xcode project)

[//]: # (- **Check**: URL scheme is configured correctly)

[//]: # (- **Check**: Bundle ID matches in all configurations)

[//]: # ()
[//]: # (#### 4. Web Client ID Issues)

[//]: # (- **Check**: Web OAuth client is created in Google Console)

[//]: # (- **Check**: Domain is authorized for OAuth)

[//]: # ()
[//]: # (## 🔐 Security Best Practices)

[//]: # ()
[//]: # (### 1. Token Management)

[//]: # (- Access tokens are automatically refreshed)

[//]: # (- ID tokens contain user identity information)

[//]: # (- Tokens are stored securely using shared preferences)

[//]: # ()
[//]: # (### 2. User Data Privacy)

[//]: # (- Only request necessary scopes &#40;`email`, `profile`, `openid`&#41;)

[//]: # (- User data is stored locally and can be cleared on sign-out)

[//]: # (- Implement proper data retention policies)

[//]: # ()
[//]: # (### 3. Error Handling)

[//]: # (- Network errors are handled gracefully)

[//]: # (- User-friendly error messages are displayed)

[//]: # (- Failed authentication attempts are logged)

[//]: # ()
[//]: # (## 📱 Usage Examples)

[//]: # ()
[//]: # (### Basic Sign-In)

[//]: # (```dart)

[//]: # (final authProvider = Provider.of<GoogleAuthProvider>&#40;context, listen: false&#41;;)

[//]: # (final success = await authProvider.signInWithGoogle&#40;&#41;;)

[//]: # (if &#40;success&#41; {)

[//]: # (  print&#40;'User signed in: ${authProvider.currentUser?.email}'&#41;;)

[//]: # (})

[//]: # (```)

[//]: # ()
[//]: # (### Get Access Token)

[//]: # (```dart)

[//]: # (final token = await authProvider.getAccessToken&#40;&#41;;)

[//]: # (if &#40;token != null&#41; {)

[//]: # (  // Use token for API calls)

[//]: # (  final response = await http.get&#40;)

[//]: # (    Uri.parse&#40;'https://api.example.com/data'&#41;,)

[//]: # (    headers: {'Authorization': 'Bearer $token'},)

[//]: # (  &#41;;)

[//]: # (})

[//]: # (```)

[//]: # ()
[//]: # (### Listen to Auth State)

[//]: # (```dart)

[//]: # (Consumer<GoogleAuthProvider>&#40;)

[//]: # (  builder: &#40;context, authProvider, child&#41; {)

[//]: # (    if &#40;authProvider.isSignedIn&#41; {)

[//]: # (      return WelcomeScreen&#40;user: authProvider.currentUser!&#41;;)

[//]: # (    } else {)

[//]: # (      return SignInScreen&#40;&#41;;)

[//]: # (    })

[//]: # (  },)

[//]: # (&#41;)

[//]: # (```)

[//]: # ()
[//]: # (## 🚀 Integration with Existing System)

[//]: # ()
[//]: # (The Google Auth system is completely standalone. To integrate with your existing user system:)

[//]: # ()
[//]: # (1. **After Google Sign-In**: Call your backend API with Google user data)

[//]: # (2. **Create/Link Account**: Create or link Google account with existing user)

[//]: # (3. **Session Management**: Use Google tokens alongside your existing auth tokens)

[//]: # (4. **Data Sync**: Sync Google profile data with your user database)

[//]: # ()
[//]: # (## 📞 Support)

[//]: # ()
[//]: # (If you encounter issues:)

[//]: # (1. Check the troubleshooting section above)

[//]: # (2. Verify all configuration files are correct)

[//]: # (3. Test with debug certificates first)

[//]: # (4. Check Firebase Console logs for errors)

[//]: # ()
[//]: # (## ✅ Verification Checklist)

[//]: # ()
[//]: # (Before going live, ensure:)

[//]: # (- [ ] Firebase project is configured)

[//]: # (- [ ] Google Sign-In is enabled in Firebase Auth)

[//]: # (- [ ] Android OAuth client is created with correct SHA-1)

[//]: # (- [ ] iOS OAuth client is created with correct Bundle ID)

[//]: # (- [ ] Configuration files are replaced with actual values)

[//]: # (- [ ] Testing works in debug mode)

[//]: # (- [ ] Release certificates are configured for production)

[//]: # ()
[//]: # (---)

[//]: # ()
[//]: # (**🎉 Your Google Sign-In authentication system is now ready to use!**)

[//]: # ()
[//]: # (The implementation provides a complete, secure, and user-friendly authentication experience that can be easily integrated into your existing app architecture.)
