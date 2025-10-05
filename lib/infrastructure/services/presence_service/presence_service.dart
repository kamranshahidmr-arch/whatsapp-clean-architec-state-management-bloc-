import 'package:firebase_database/firebase_database.dart';

class PresenceService {
  final FirebaseDatabase _db = FirebaseDatabase.instance;
  final String uid;
  DatabaseReference? _statusRef;
  DatabaseReference? _connectionsRef;
  DatabaseReference? _connectedRef;
  DatabaseReference? _myConnectionRef;

  PresenceService(this.uid) {
    _statusRef = _db.ref('status/$uid');
    _connectionsRef = _statusRef!.child('connections');
    _connectedRef = _db.ref('.info/connected');
  }

  Future<void> start() async {
    // Listen to the special connection state
    _connectedRef!.onValue.listen((event) async {
      final connected = event.snapshot.value as bool? ?? false;
      if (connected) {
        // Create a child in connections to represent THIS connection (device/tab)
        _myConnectionRef = _connectionsRef!.push();
        // Ensure this connection node is removed when this client disconnects
        await _myConnectionRef!.onDisconnect().remove();

        // Also schedule setting 'state: offline' and last_changed timestamp on disconnect
        await _statusRef!.onDisconnect().update({
          'state': 'offline',
          'last_changed': ServerValue.timestamp,
        });

        // Now set this connection flag and mark status online
        await _myConnectionRef!.set(true);
        await _statusRef!.update({
          'state': 'online',
          'last_changed': ServerValue.timestamp,
        });
      } else {
        // not connected: nothing to do here - onDisconnect handles cleanup
      }
    });
  }

  /// Optionally call this when user explicitly signs out to cleanup immediately:
  Future<void> stop() async {
    // Remove this particular connection node and set offline
    try {
      if (_myConnectionRef != null) {
        await _myConnectionRef!.remove();
        _myConnectionRef = null;
      }
      await _statusRef!.update({
        'state': 'offline',
        'last_changed': ServerValue.timestamp,
      });
    } catch (e) {
      // handle
    }
  }

  /// Helper to read current status once
  Future<Map?> getStatusOnce() async {
    final snap = await _statusRef!.get();
    return snap.exists ? Map.from(snap.value as Map) : null;
  }

  /// Listen continuously to this user's status changes
  Stream<DatabaseEvent> statusStream() => _statusRef!.onValue;
}
