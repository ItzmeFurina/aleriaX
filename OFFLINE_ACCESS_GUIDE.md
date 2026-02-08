# Offline Access & Data Sync Setup Guide 📴➡️🌐

## Overview
Your Flutter app now supports **offline access** with automatic data synchronization. Users can continue learning even without internet, and all their progress automatically syncs when they reconnect.

---

## What's Been Implemented ✅

### 1. **Offline Sync Service** (`lib/services/offline_sync_service.dart`)
- Saves user progress and data locally using **Hive** database
- Queues changes for sync when offline
- Automatically syncs when connection is restored
- Handles conflicts and ensures data consistency

### 2. **Connectivity Helper** (`lib/services/connectivity_helper.dart`)
- Real-time network status monitoring
- Shows offline indicator banner to users
- Notifies app when connection changes

### 3. **Enhanced Module Screen** (`lib/screens/modulescreen.dart`)
- Displays offline indicator when no internet
- Reads from local cache if offline
- Falls back to cached data if Firebase unavailable
- Automatically syncs progress when online restored

### 4. **Dependencies Added**
```yaml
hive: ^2.2.3
hive_flutter: ^1.1.0
```

---

## How It Works 🔄

### User Journey:
1. **User logs in** → Progress synced to local Hive database
2. **User goes offline** → App switches to offline mode
3. **User completes a module** → Progress saved locally + queued for sync
4. **Offline indicator** → Shows user they're offline
5. **User goes online** → Automatic sync triggered
6. **Data merged** → Firebase updated with offline changes

### Data Flow:
```
User Action (Offline)
    ↓
Save to Hive (Local)
    ↓
Queue for Sync (Pending)
    ↓
[Internet Restored]
    ↓
Sync to Firebase
    ↓
Update Complete ✅
```

---

## Key Features 🎯

### For Users:
- ✅ Continue learning without internet
- ✅ See "Offline Mode" indicator
- ✅ All progress saved automatically
- ✅ Seamless sync when reconnected
- ✅ No data loss

### For Developers:
- 📦 Hive database for local persistence
- 🔄 Automatic sync service
- 📡 Connectivity monitoring
- 🛟 Error handling and fallbacks
- 🔍 Debug logging

---

## Usage in Your Code 💻

### In ModulesScreen:
```dart
// Access offline sync service
final offlineSync = OfflineSyncService();

// Save progress locally (and queue for sync)
await offlineSync.saveUserProgress(uid, progressList);

// Get cached progress if offline
final cachedProgress = offlineSync.getCachedProgress(uid);

// Manually sync pending data
await offlineSync.syncPendingData();
```

### Adding Offline Indicator:
Already added to `modulescreen.dart`. Just add to other screens:
```dart
Scaffold(
  body: Column(
    children: [
      const OfflineIndicator(), // Add this
      // Rest of your content
    ],
  ),
)
```

---

## Extending to Other Screens 🚀

### Example: Save Quiz Results Offline
```dart
import 'package:aleriax/services/offline_sync_service.dart';

class QuizScreen extends StatefulWidget {
  // ... code ...
}

// In your quiz completion logic:
Future<void> submitQuiz(String uid, Map<String, dynamic> quizData) async {
  final offlineSync = OfflineSyncService();
  
  try {
    // Save locally first
    await offlineSync.saveUserData(uid, {
      'quizResults': quizData,
      'completedAt': DateTime.now().toIso8601String(),
    });
    
    // Try sync if online
    if (await offlineSync.isOnline()) {
      await FirebaseFirestore.instance.collection('users').doc(uid).set({
        'quizResults': quizData,
      }, SetOptions(merge: true));
    }
  } catch (e) {
    print('Error: $e');
  }
}
```

---

## Testing Offline Mode 🧪

### Manual Testing:
1. **Desktop**: Disable WiFi in Windows Settings
2. **Android**: Use Android Studio Emulator
   - Click ⋰ (panel) → Settings → Connectivity → Toggle WiFi
3. **iOS**: Settings → WiFi → Turn off

### What to Test:
- ✅ Complete a module offline
- ✅ Check offline indicator appears
- ✅ Enable internet
- ✅ Verify progress synced to Firebase
- ✅ Check Firestore Console for updated data

---

## Monitoring & Debugging 🔍

### Check Pending Sync Count:
```dart
final offlineSync = OfflineSyncService();
int pending = offlineSync.getPendingSyncCount();
print('Pending syncs: $pending');
```

### Console Logs:
```
📴 Offline mode activated
🌐 Back online! Syncing data...
💾 Progress saved locally
✅ Progress synced to Firebase
```

### Hive Inspector (Debug):
```dart
// In main.dart after Hive init
Hive.openBox('user_progress');
Hive.openBox('user_data');
Hive.openBox('pending_sync');
// View in Flutter DevTools
```

---

## Architecture Diagram 📊

```
┌─────────────────────────────────┐
│   Firebase Auth & Firestore     │
├─────────────────────────────────┤
│   OfflineSyncService            │
│   - Monitors connectivity       │
│   - Manages sync queue          │
├─────────────────────────────────┤
│   Hive Database (Local Cache)   │
│   - user_progress box           │
│   - user_data box               │
│   - pending_sync box            │
├─────────────────────────────────┤
│   Your Screens                  │
│   (ModulesScreen, QuizScreen)   │
└─────────────────────────────────┘
```

---

## Troubleshooting 🆘

### "Data not syncing"
- Check internet connection
- Verify pending_sync box has data: `print(offlineSync.getPendingSyncCount());`
- Check Firebase permissions

### "Old cached data showing"
- Clear cache: `await offlineSync.clearOfflineData();`
- Or on logout automatically

### "Multiple sync attempts"
- Service has built-in duplicate prevention
- Check console logs for sync status

### "Hive errors"
- Run `flutter pub get`
- Clean build: `flutter clean && flutter pub get`
- Restart emulator/device

---

## Best Practices ✨

1. **Always use OfflineSyncService** for user data
2. **Show offline indicator** on all content screens
3. **Clear cache on logout** to avoid data leaks
4. **Test extensively** with weak/no internet
5. **Log everything** for debugging
6. **Handle Firebase errors** gracefully

### Example Logout:
```dart
Future<void> logout() async {
  await OfflineSyncService().clearOfflineData();
  await FirebaseAuth.instance.signOut();
}
```

---

## Files Modified/Created 📁

### Created:
- ✅ `lib/services/offline_sync_service.dart` - Main sync logic
- ✅ `lib/services/connectivity_helper.dart` - Network monitoring

### Modified:
- ✅ `lib/main.dart` - Initialize services
- ✅ `lib/screens/modulescreen.dart` - Use offline features
- ✅ `pubspec.yaml` - Added Hive dependencies

---

## Next Steps 🎯

1. **Run**: `flutter pub get` (to install Hive)
2. **Test**: Turn off WiFi and complete a module
3. **Verify**: Check Firebase console for synced data
4. **Extend**: Add offline support to other screens (Quiz, Maps, etc.)
5. **Monitor**: Watch console logs for sync activity

---

## Support & Debugging 🛠

For issues or questions:
1. Check console logs (filter for 📴 or ✅ or ❌)
2. Verify internet connection is actually off
3. Clear Hive cache: `await offlineSync.clearOfflineData();`
4. Check Firebase Firestore permissions
5. Restart app and try again

---

**Happy offline learning! 🎓📴🌐**
