# Family Member Invite Feature

This implementation adds a complete invite system to your family member management app using GetX for state management.

## Features

### 1. **Send Invite via SMS**
- Enter a phone number and send an SMS with the invite link
- Pre-filled message with invite code and app link
- Opens the device's SMS app automatically

### 2. **Share Invite**
- Share invite through any app (WhatsApp, Email, Messenger, etc.)
- Uses the native share sheet
- Includes formatted invite message with code

### 3. **QR Code Invite**
- Generate a scannable QR code containing invite information
- Beautiful full-screen QR code display
- Shows member info and invite code
- Easy to share or scan

## File Structure

```
lib/
├── controllers/
│   └── family_member_controller.dart    # GetX controller for state management
├── models/
│   └── family_members.dart              # Updated with invite fields
├── screens/
│   └── family_members_screen_getx.dart  # GetX-based family members screen
├── services/
│   └── invite_service.dart              # Invite logic and utilities
├── widgets/
│   ├── invite_dialog.dart               # Invite options dialog
│   └── qr_code_screen.dart              # QR code display screen
├── add_family_member_screen.dart        # Updated form with phone number
└── main_getx_example.dart               # Example usage
```

## New Model Fields

The `FamilyMember` model now includes:
- `phoneNumber` (String?) - Optional phone number for SMS invites
- `inviteCode` (String) - Unique 8-character invite code
- `isInvitePending` (bool) - Tracks if invite has been accepted

## Usage

### Option 1: Use the GetX Screen (Recommended)

Replace your main.dart with the GetX version:

```dart
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'screens/family_members_screen_getx.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(  // Use GetMaterialApp instead of MaterialApp
      title: 'Family Health Manager',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFFE13D56)),
      ),
      home: const FamilyMembersScreenGetX(),
    );
  }
}
```

### Option 2: Integrate into Existing Code

If you want to keep your existing structure, you can:

1. Import the controller:
```dart
import 'package:get/get.dart';
import 'controllers/family_member_controller.dart';
```

2. Initialize the controller:
```dart
final controller = Get.put(FamilyMemberController());
```

3. Use the invite dialog:
```dart
import 'widgets/invite_dialog.dart';

// Show invite dialog
Get.dialog(InviteDialog(member: member));
```

## How It Works

### Invite Flow

1. **User adds a family member** → Unique invite code is generated
2. **User clicks "Invite" button** → Invite dialog appears with 3 options
3. **User chooses an invite method:**
   - **SMS**: Enter phone number → SMS app opens with pre-filled message
   - **Share**: Share sheet opens → User selects app to share through
   - **QR Code**: Full-screen QR code displays → Can be scanned or shared

### Invite Code Generation

Each family member gets a unique 8-character invite code (e.g., `A1B2C3D4`). This code is:
- Generated automatically when adding a new member
- Stored in the member's data
- Used in SMS messages, share text, and QR codes
- Displayed in the invite dialog and QR screen

### Pending Status

Members with pending invites show:
- Orange "Pending" badge in the member list
- Orange clock icon on their avatar
- Invite status in the details dialog
- Quick access to resend invite

## Dependencies

The following packages are required (already added to pubspec.yaml):

```yaml
dependencies:
  qr_flutter: ^4.1.0      # QR code generation
  share_plus: ^10.1.2     # Native sharing
  url_launcher: ^6.3.1    # Open SMS app
  get: ^4.6.6             # State management
```

## Customization

### Change App Link

Edit `lib/services/invite_service.dart`:

```dart
static const String _appLink = 'https://your-app-link.com';
```

### Customize Invite Message

Edit the `createInviteMessage` method in `invite_service.dart`:

```dart
String createInviteMessage({
  required String memberName,
  required String relation,
  required String inviteCode,
}) {
  return '''
Your custom message here...
Invite Code: $inviteCode
''';
}
```

### Change Colors

The app uses a consistent color scheme:
- Primary: `Color(0xFFE13D56)` (Pink/Red)
- Primary Light: `Color(0xFFFFF5F7)` (Light Pink)
- Primary Dark: `Color(0xFFD13551)` (Dark Pink)

Update these in each screen file to match your brand.

## Testing

### Test SMS Invite
1. Add a family member
2. Click the invite button (send icon)
3. Select "Send via SMS"
4. Enter a phone number
5. Verify SMS app opens with the invite message

### Test Share Invite
1. Click invite button
2. Select "Share Invite"
3. Verify share sheet appears
4. Try sharing to different apps

### Test QR Code
1. Click invite button
2. Select "Show QR Code"
3. Verify QR code displays correctly
4. Scan with another device to test the link

## Platform-Specific Notes

### iOS
- SMS and sharing work out of the box
- QR code scanning requires camera permission

### Android
- SMS and sharing work out of the box
- May need to add permissions in AndroidManifest.xml for camera (QR scanning)

## Troubleshooting

### SMS not opening
- Ensure `url_launcher` is properly installed
- Check that the phone number format is valid
- Try with and without country code

### Share not working
- Ensure `share_plus` is properly installed
- Test on a physical device (may not work in simulator)

### QR code not displaying
- Ensure `qr_flutter` is properly installed
- Check that the QR data string is valid
- Verify the widget is properly rendered

## Future Enhancements

Potential improvements:
- [ ] Deep linking to handle invite acceptance
- [ ] Push notifications when invite is accepted
- [ ] Invite expiration dates
- [ ] Custom invite messages per member
- [ ] Track invite analytics (sent, opened, accepted)
- [ ] Bulk invite sending
- [ ] Email invite option

## Support

For issues or questions, check:
1. Ensure all dependencies are installed: `flutter pub get`
2. Verify GetX is properly initialized with `GetMaterialApp`
3. Check console for error messages
4. Test on a physical device for share/SMS features
