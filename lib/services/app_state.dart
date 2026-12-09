import 'dart:async';
import 'dart:convert';
import 'dart:math' as math;
import 'dart:typed_data';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:crypto/crypto.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/models.dart';
import 'audio_engine.dart';

class AppState extends ChangeNotifier {
  static const String _storageKey = 'eco_production_state_v2';

  static const FirebaseOptions _firebaseOptions = FirebaseOptions(
    apiKey: 'AIzaSyATdajvIWiXKSw_PLduCNEYkHQ7hiHbTC8',
    appId: '1:291762993564:web:d4901f54951de762217059',
    messagingSenderId: '291762993564',
    projectId: 'dunyakupasi2026',
    authDomain: 'dunyakupasi2026.firebaseapp.com',
    storageBucket: 'dunyakupasi2026.firebasestorage.app',
    measurementId: 'G-T0D6H3R7YD',
  );

  // Namespaced collections in Cloud Firestore so everyone sees the same live database
  static const String _colUsers = 'eco_users';
  static const String _colTracks = 'eco_tracks';
  static const String _colComments = 'eco_comments';
  static const String _colFollows = 'eco_follows';
  static const String _colMessages = 'eco_messages';
  static const String _colReports = 'eco_reports';
  static const String _colBlocks = 'eco_blocks';
  static const String _colFriends = 'eco_friends';

  final AudioEngine audioEngine = AudioEngine();

  bool _firebaseAvailable = false;
  bool get firebaseAvailable => _firebaseAvailable;

  AppUser? _currentUser;
  AppUser? get currentUser => _currentUser;

  final List<AppUser> _users = [];
  final List<Track> _tracks = [];
  final List<TrackComment> _comments = [];
  final List<FollowRelation> _follows = [];
  final List<DirectMessage> _messages = [];
  final List<ContentReport> _reports = [];
  final List<UserBlock> _blocks = [];
  final List<FriendConnection> _friends = [];

  static const String _adminPasswordSalt = 'qord_v1_admin_salt_2026';
  static const String _adminPasswordHash =
      '949b8fc0fe37a1461a6a2a1c58ebd5ba9ba4fbc49f9ef7914a247bac564c8193';

  static String _hashPassword(String salt, String password) {
    final bytes = utf8.encode('$salt:$password');
    return sha256.convert(bytes).toString();
  }

  static String _generateSalt(String seed) {
    final rnd = math.Random.secure();
    final nonce = List.generate(12, (_) => rnd.nextInt(256));
    return sha256
        .convert(utf8.encode('$seed:${base64UrlEncode(nonce)}'))
        .toString()
        .substring(0, 24);
  }

  // Stored as "salt$sha256hex" — NEVER plaintext!
  final Map<String, String> _credentials = {};

  final Map<String, Uint8List> _uploadedCoverBytes = {};
  final Map<String, Uint8List> _uploadedAvatarBytes = {};
  final Map<String, Uint8List> _uploadedVideoBytes = {};

  final List<StreamSubscription> _firestoreSubs = [];

  String _selectedGenre = 'Tümü';
  String get selectedGenre => _selectedGenre;

  static const List<String> genres = [
    'Tümü',
    'Cover',
    'Rap',
    'Indie',
    'Alternatif Rock',
    'Rock',
    'Elektronik',
    'R&B',
    'Pop',
    'Lo-Fi',
    'Trap',
    'Metal',
    'Akustik',
  ];

  static const List<String> availableMusicStyles = [
    'Cover',
    'Rap',
    'Indie',
    'Alternatif Rock',
    'Rock',
    'Elektronik',
    'R&B',
    'Pop',
    'Lo-Fi',
    'Trap',
    'Metal',
    'Akustik',
  ];

  static const List<String> availableCollabRoles = [
    'Vokal',
    'Beatmaker',
    'Gitarist',
    'Mix/Mastering',
    'Söz Yazarı',
    'Prodüktör',
    'Bas Gitar',
    'Davul',
  ];

  static const List<String> reportReasons = [
    'Telif Hakkı İhlali (DMCA/5651)',
    'Uygunsuz İçerik',
    'Spam',
  ];

  List<AppUser> get allUsers => List.unmodifiable(_users);
  List<Track> get allTracks => List.unmodifiable(_tracks);
  List<ContentReport> get allReports => List.unmodifiable(_reports);

  Uint8List? getCoverBytes(String trackId) => _uploadedCoverBytes[trackId];
  Uint8List? getAvatarBytes(String userId) => _uploadedAvatarBytes[userId];
  Uint8List? getVideoBytes(String trackId) => _uploadedVideoBytes[trackId];

  Future<void> initialize() async {
    await _loadPersistedState();

    try {
      if (Firebase.apps.isEmpty) {
        await Firebase.initializeApp(options: _firebaseOptions);
      }
      _firebaseAvailable = true;
      await _syncLocalToFirestoreAndSubscribe();
    } catch (_) {
      _firebaseAvailable = false;
    }

    notifyListeners();
  }

  /// Mevcut tarayıcıda oluşturulmuş kullanıcı/parça varsa Firestore'a aktarır ve
  /// tüm koleksiyonları gerçek zamanlı (real-time snapshots) dinlemeye başlar.
  Future<void> _syncLocalToFirestoreAndSubscribe() async {
    if (!_firebaseAvailable) return;
    final db = FirebaseFirestore.instance;

    try {
      // Push any locally cached users/tracks/comments up to shared Firestore (never write plaintext passwords)
      for (final u in _users) {
        if (u.isAdmin) continue;
        final map = u.toMap();
        final cred = _credentials[u.email.toLowerCase()];
        if (cred != null && cred.contains(r'$')) {
          final parts = cred.split(r'$');
          map['password_salt'] = parts[0];
          map['password_hash'] = parts[1];
        }
        await db.collection(_colUsers).doc(u.id).set(map, SetOptions(merge: true));
      }
      for (final t in _tracks) {
        await db.collection(_colTracks).doc(t.id).set(t.toMap(), SetOptions(merge: true));
      }
      for (final c in _comments) {
        await db.collection(_colComments).doc(c.id).set(c.toMap(), SetOptions(merge: true));
      }
      for (final f in _friends) {
        await db.collection(_colFriends).doc(f.id).set(f.toMap(), SetOptions(merge: true));
      }
    } catch (_) {}

    // Real-time stream listeners so any device opening the URL sees live updates immediately
    _firestoreSubs.add(
      db.collection(_colUsers).snapshots().listen((snap) {
        final remoteUsers = <AppUser>[];
        for (final doc in snap.docs) {
          final data = doc.data();
          final user = AppUser.fromMap(data);
          remoteUsers.add(user);
          if (data['password_salt'] != null && data['password_hash'] != null) {
            _credentials[user.email.toLowerCase()] =
                '${data['password_salt']}\$${data['password_hash']}';
          } else if (data['password_plain'] != null) {
            // Legacy migration fallback (read-only in memory, hashed on next sign-in)
            final legacySalt = _generateSalt(user.id);
            final legacyHash =
                _hashPassword(legacySalt, data['password_plain'].toString());
            _credentials[user.email.toLowerCase()] = '$legacySalt\$$legacyHash';
          }
          if (data['avatar_b64'] != null) {
            try {
              _uploadedAvatarBytes[user.id] =
                  base64Decode(data['avatar_b64'].toString());
            } catch (_) {}
          }
        }
        _users
          ..clear()
          ..addAll(remoteUsers);
        if (_currentUser != null) {
          _currentUser = getUserById(_currentUser!.id) ?? _currentUser;
        }
        _persistState();
        notifyListeners();
      }),
    );

    _firestoreSubs.add(
      db.collection(_colTracks).snapshots().listen((snap) {
        final remoteTracks = snap.docs
            .map((doc) {
              final data = doc.data();
              if (data['cover_b64'] != null) {
                try {
                  _uploadedCoverBytes[data['id'].toString()] =
                      base64Decode(data['cover_b64'].toString());
                } catch (_) {}
              }
              return Track.fromMap(data);
            })
            .toList();
        remoteTracks.sort((a, b) => b.createdAt.compareTo(a.createdAt));
        _tracks
          ..clear()
          ..addAll(remoteTracks);
        _persistState();
        notifyListeners();
      }),
    );

    _firestoreSubs.add(
      db.collection(_colComments).snapshots().listen((snap) {
        final remoteComments =
            snap.docs.map((doc) => TrackComment.fromMap(doc.data())).toList();
        _comments
          ..clear()
          ..addAll(remoteComments);
        _persistState();
        notifyListeners();
      }),
    );

    _firestoreSubs.add(
      db.collection(_colFollows).snapshots().listen((snap) {
        final remoteFollows =
            snap.docs.map((doc) => FollowRelation.fromMap(doc.data())).toList();
        _follows
          ..clear()
          ..addAll(remoteFollows);
        _persistState();
        notifyListeners();
      }),
    );

    _firestoreSubs.add(
      db.collection(_colMessages).snapshots().listen((snap) {
        final remoteMessages =
            snap.docs.map((doc) => DirectMessage.fromMap(doc.data())).toList();
        _messages
          ..clear()
          ..addAll(remoteMessages);
        _persistState();
        notifyListeners();
      }),
    );

    _firestoreSubs.add(
      db.collection(_colReports).snapshots().listen((snap) {
        final remoteReports =
            snap.docs.map((doc) => ContentReport.fromMap(doc.data())).toList();
        remoteReports.sort((a, b) => b.createdAt.compareTo(a.createdAt));
        _reports
          ..clear()
          ..addAll(remoteReports);
        _persistState();
        notifyListeners();
      }),
    );

    _firestoreSubs.add(
      db.collection(_colBlocks).snapshots().listen((snap) {
        final remoteBlocks =
            snap.docs.map((doc) => UserBlock.fromMap(doc.data())).toList();
        _blocks
          ..clear()
          ..addAll(remoteBlocks);
        _persistState();
        notifyListeners();
      }),
    );

    _firestoreSubs.add(
      db.collection(_colFriends).snapshots().listen((snap) {
        final remoteFriends = snap.docs
            .map((doc) => FriendConnection.fromMap(doc.data()))
            .toList();
        _friends
          ..clear()
          ..addAll(remoteFriends);
        _persistState();
        notifyListeners();
      }),
    );
  }

  Future<void> _loadPersistedState() async {
    final prefs = await SharedPreferences.getInstance();
    final savedJson = prefs.getString(_storageKey);
    if (savedJson == null) return;

    try {
      final decoded = jsonDecode(savedJson) as Map<String, dynamic>;
      _users
        ..clear()
        ..addAll((decoded['users'] as List? ?? const [])
            .map((e) => AppUser.fromMap(Map<String, dynamic>.from(e))));
      _tracks
        ..clear()
        ..addAll((decoded['tracks'] as List? ?? const [])
            .map((e) => Track.fromMap(Map<String, dynamic>.from(e))));
      _comments
        ..clear()
        ..addAll((decoded['comments'] as List? ?? const [])
            .map((e) => TrackComment.fromMap(Map<String, dynamic>.from(e))));
      _follows
        ..clear()
        ..addAll((decoded['follows'] as List? ?? const [])
            .map((e) => FollowRelation.fromMap(Map<String, dynamic>.from(e))));
      _messages
        ..clear()
        ..addAll((decoded['messages'] as List? ?? const [])
            .map((e) => DirectMessage.fromMap(Map<String, dynamic>.from(e))));
      _reports
        ..clear()
        ..addAll((decoded['reports'] as List? ?? const [])
            .map((e) => ContentReport.fromMap(Map<String, dynamic>.from(e))));
      _blocks
        ..clear()
        ..addAll((decoded['blocks'] as List? ?? const [])
            .map((e) => UserBlock.fromMap(Map<String, dynamic>.from(e))));
      _friends
        ..clear()
        ..addAll((decoded['friends'] as List? ?? const [])
            .map((e) => FriendConnection.fromMap(Map<String, dynamic>.from(e))));

      final creds = decoded['credentials'] as Map<String, dynamic>?;
      if (creds != null) {
        _credentials
          ..clear()
          ..addAll(creds.map((k, v) => MapEntry(k, v.toString())));
      }

      final avatarsMap = decoded['avatars_b64'] as Map<String, dynamic>?;
      if (avatarsMap != null) {
        avatarsMap.forEach((k, v) {
          _uploadedAvatarBytes[k] = base64Decode(v.toString());
        });
      }
      final coversMap = decoded['covers_b64'] as Map<String, dynamic>?;
      if (coversMap != null) {
        coversMap.forEach((k, v) {
          _uploadedCoverBytes[k] = base64Decode(v.toString());
        });
      }

      final currentUserId = decoded['current_user_id'] as String?;
      if (currentUserId != null) {
        _currentUser = getUserById(currentUserId);
      }
    } catch (_) {}
  }

  Future<void> _persistState() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final avatarsB64 = <String, String>{};
      _uploadedAvatarBytes.forEach((k, v) {
        if (v.lengthInBytes < 500000) {
          avatarsB64[k] = base64Encode(v);
        }
      });
      final coversB64 = <String, String>{};
      _uploadedCoverBytes.forEach((k, v) {
        if (v.lengthInBytes < 750000) {
          coversB64[k] = base64Encode(v);
        }
      });

      final payload = jsonEncode({
        'current_user_id': _currentUser?.id,
        'users': _users.map((u) => u.toMap()).toList(),
        'tracks': _tracks.map((t) => t.toMap()).toList(),
        'comments': _comments.map((c) => c.toMap()).toList(),
        'follows': _follows.map((f) => f.toMap()).toList(),
        'messages': _messages.map((m) => m.toMap()).toList(),
        'reports': _reports.map((r) => r.toMap()).toList(),
        'blocks': _blocks.map((b) => b.toMap()).toList(),
        'friends': _friends.map((f) => f.toMap()).toList(),
        'credentials': _credentials,
        'avatars_b64': avatarsB64,
        'covers_b64': coversB64,
      });
      await prefs.setString(_storageKey, payload);
    } catch (_) {}
  }

  static List<double> generateWaveform(int count, int seed) {
    final rnd = math.Random(seed);
    return List<double>.generate(count, (index) {
      final base = 0.25 + 0.55 * math.sin((index / count) * math.pi);
      final jitter = (rnd.nextDouble() - 0.3) * 0.45;
      return (base + jitter).clamp(0.14, 1.0);
    });
  }

  // ===========================================================================
  // AUTHENTICATION & LEGAL TERMS ACCEPTANCE
  // ===========================================================================

  Future<void> signInWithEmail({
    required String email,
    required String password,
  }) async {
    final normalizedEmail = email.trim().toLowerCase();
    if (normalizedEmail.isEmpty || password.isEmpty) {
      throw Exception('E-posta ve şifre alanları zorunludur.');
    }

    if (normalizedEmail == 'admin@qord.app' ||
        normalizedEmail == 'admin@qord.fm' ||
        normalizedEmail == 'admin@eco.fm' ||
        normalizedEmail == 'admin@eco.app') {
      final candidateHash = _hashPassword(_adminPasswordSalt, password);
      if (candidateHash != _adminPasswordHash) {
        throw Exception('Yönetici şifresi hatalı.');
      }

      var adminUser = _users.cast<AppUser?>().firstWhere(
            (u) => u!.email.toLowerCase() == normalizedEmail,
            orElse: () => null,
          );
      if (adminUser == null) {
        adminUser = AppUser(
          id: 'usr_eco_admin',
          username: 'qordadmin',
          displayName: 'Qord Moderasyon',
          email: normalizedEmail,
          avatarUrl: '',
          bio: 'Qord Platform Yönetimi',
          themeGradient: 'obsidian_violet',
          isOpenToCollab: false,
          musicStyles: const ['Indie'],
          roles: const ['Prodüktör'],
          followerCount: 0,
          role: 'admin',
          termsAcceptedAt: DateTime.now(),
          createdAt: DateTime.now(),
        );
        _users.add(adminUser);
      }
      _currentUser = adminUser;
      await _persistState();
      notifyListeners();
      return;
    }

    // If Firebase is available, also check Firestore directly in case user signed up on another device
    if (_firebaseAvailable) {
      try {
        final snap = await FirebaseFirestore.instance
            .collection(_colUsers)
            .get();
        for (final doc in snap.docs) {
          final data = doc.data();
          final u = AppUser.fromMap(data);
          final idx = _users.indexWhere((existing) => existing.id == u.id);
          if (idx >= 0) {
            _users[idx] = u;
          } else {
            _users.add(u);
          }
          if (data['password_salt'] != null && data['password_hash'] != null) {
            _credentials[u.email.toLowerCase()] =
                '${data['password_salt']}\$${data['password_hash']}';
          } else if (data['password_plain'] != null) {
            final legacySalt = _generateSalt(u.id);
            final legacyHash =
                _hashPassword(legacySalt, data['password_plain'].toString());
            _credentials[u.email.toLowerCase()] = '$legacySalt\$$legacyHash';
          }
        }
      } catch (_) {}
    }

    final existing = _users.cast<AppUser?>().firstWhere(
          (u) =>
              u!.email.toLowerCase() == normalizedEmail ||
              u.username.toLowerCase() == normalizedEmail.replaceAll('@', ''),
          orElse: () => null,
        );

    if (existing == null) {
      throw Exception(
          'Bu e-posta veya kullanıcı adıyla kayıtlı hesap bulunamadı.');
    }
    if (existing.isSuspended) {
      throw Exception(
          'Bu hesap kullanım koşulları ihlali nedeniyle askıya alınmıştır.');
    }

    final savedCred = _credentials[existing.email.toLowerCase()];
    if (savedCred != null) {
      if (savedCred.contains(r'$')) {
        final parts = savedCred.split(r'$');
        final expectedHash = _hashPassword(parts[0], password);
        if (expectedHash != parts[1]) {
          throw Exception('Girdiğiniz şifre hatalı.');
        }
      } else if (savedCred != password) {
        throw Exception('Girdiğiniz şifre hatalı.');
      }
    }

    _currentUser = existing;
    await _persistState();
    notifyListeners();
  }

  Future<void> signUpWithEmail({
    required String username,
    required String displayName,
    required String email,
    required String password,
    List<String> musicStyles = const [],
    required List<String> roles,
    required bool acceptedTermsAndPrivacy,
    Uint8List? avatarBytes,
  }) async {
    if (!acceptedTermsAndPrivacy) {
      throw Exception(
        'Kayıt olabilmek için Kullanım Koşulları ve Gizlilik Politikası\'nı onaylamanız zorunludur.',
      );
    }

    final cleanEmail = email.trim().toLowerCase();
    final cleanUsername =
        username.trim().toLowerCase().replaceAll(RegExp(r'[^a-z0-9_.]'), '');

    if (cleanUsername.isEmpty || cleanEmail.isEmpty || password.length < 6) {
      throw Exception(
          'Geçerli bir kullanıcı adı, e-posta ve en az 6 karakterli şifre girin.');
    }

    if (cleanEmail == 'admin@qord.app' ||
        cleanEmail == 'admin@qord.fm' ||
        cleanEmail == 'admin@eco.fm' ||
        cleanEmail == 'admin@eco.app') {
      throw Exception('Bu e-posta adresi sistem yönetimine ayrılmıştır.');
    }

    final duplicate = _users.any(
      (u) =>
          u.email.toLowerCase() == cleanEmail ||
          u.username.toLowerCase() == cleanUsername,
    );
    if (duplicate) {
      throw Exception(
          'Bu kullanıcı adı veya e-posta adresi zaten kullanılıyor.');
    }

    final now = DateTime.now();
    final String uid = 'usr_${now.millisecondsSinceEpoch}';

    if (avatarBytes != null) {
      _uploadedAvatarBytes[uid] = avatarBytes;
    }

    final salt = _generateSalt(uid);
    final passHash = _hashPassword(salt, password);

    final newUser = AppUser(
      id: uid,
      username: cleanUsername,
      displayName:
          displayName.trim().isEmpty ? cleanUsername : displayName.trim(),
      email: cleanEmail,
      avatarUrl: '',
      bio: '',
      themeGradient: 'obsidian_violet',
      isOpenToCollab: true,
      musicStyles: musicStyles.isEmpty ? const ['Indie'] : musicStyles,
      roles: roles,
      followerCount: 0,
      role: 'user',
      termsAcceptedAt: now,
      createdAt: now,
    );

    _users.add(newUser);
    _credentials[cleanEmail] = '$salt\$$passHash';
    _currentUser = newUser;

    if (_firebaseAvailable) {
      try {
        final userMap = newUser.toMap();
        userMap['password_salt'] = salt;
        userMap['password_hash'] = passHash;
        if (avatarBytes != null && avatarBytes.lengthInBytes < 500000) {
          userMap['avatar_b64'] = base64Encode(avatarBytes);
        }
        await FirebaseFirestore.instance
            .collection(_colUsers)
            .doc(newUser.id)
            .set(userMap);
      } catch (_) {}
    }

    await _persistState();
    notifyListeners();
  }

  Future<void> signOut() async {
    await audioEngine.pause();
    _currentUser = null;
    await _persistState();
    notifyListeners();
  }

  // ===========================================================================
  // QUERIES & FILTERING
  // ===========================================================================

  void setSelectedGenre(String genre) {
    _selectedGenre = genre;
    notifyListeners();
  }

  AppUser? getUserById(String userId) {
    for (final u in _users) {
      if (u.id == userId) return u;
    }
    return null;
  }

  Track? getTrackById(String? trackId) {
    if (trackId == null) return null;
    for (final t in _tracks) {
      if (t.id == trackId) return t;
    }
    return null;
  }

  Set<String> get blockedUserIds {
    final uid = _currentUser?.id;
    if (uid == null) return {};
    return _blocks
        .where((b) => b.blockerId == uid)
        .map((b) => b.blockedId)
        .toSet();
  }

  bool isUserBlocked(String targetUserId) {
    return blockedUserIds.contains(targetUserId);
  }

  List<Track> get feedTracks {
    final blocked = blockedUserIds;
    return _tracks.where((track) {
      if (track.isHidden) return false;
      if (blocked.contains(track.userId)) return false;
      final author = getUserById(track.userId);
      if (author != null && author.isSuspended) return false;
      if (_selectedGenre != 'Tümü') {
        final g = _selectedGenre.toLowerCase();
        final matchesGenre = track.genre.toLowerCase() == g;
        final matchesCoverTag = g == 'cover' &&
            track.tags.any((t) => t.toLowerCase().contains('cover'));
        if (!matchesGenre && !matchesCoverTag) {
          return false;
        }
      }
      return true;
    }).toList();
  }

  List<Track> tracksForUser(String userId) {
    return _tracks.where((t) => t.userId == userId && !t.isHidden).toList();
  }

  List<TrackComment> commentsForTrack(String trackId) {
    final blocked = blockedUserIds;
    final list = _comments.where((c) {
      if (c.trackId != trackId) return false;
      if (c.isHidden) return false;
      if (blocked.contains(c.userId)) return false;
      final author = getUserById(c.userId);
      if (author != null && author.isSuspended) return false;
      return true;
    }).toList();
    list.sort((a, b) => a.timestampSec.compareTo(b.timestampSec));
    return list;
  }

  // ===========================================================================
  // EARLY SUPPORTER & FOLLOW LOGIC (< 100 followers automatic badge)
  // ===========================================================================

  bool isFollowing(String targetUserId) {
    final uid = _currentUser?.id;
    if (uid == null) return false;
    return _follows.any(
      (f) => f.followerId == uid && f.followingId == targetUserId,
    );
  }

  bool isEarlySupporterOf({
    required String followerId,
    required String artistId,
  }) {
    return _follows.any(
      (f) =>
          f.followerId == followerId &&
          f.followingId == artistId &&
          f.isEarlySupporter,
    );
  }

  int earlySupporterCountForUser(String userId) {
    return _follows
        .where((f) => f.followerId == userId && f.isEarlySupporter)
        .length;
  }

  /// Tek yönlü takip ilişkisini yoksa oluşturur (arkadaşlık <-> karşılıklı takip senkronizasyonu için)
  Future<bool> _ensureFollowOneWay(String followerId, String followingId) async {
    if (followerId == followingId) return false;
    final already = _follows.any(
      (f) => f.followerId == followerId && f.followingId == followingId,
    );
    if (already) return false;

    final target = getUserById(followingId);
    if (target == null) return false;

    final earnedEarlyBadge = target.followerCount < 100;
    final relation = FollowRelation(
      followerId: followerId,
      followingId: followingId,
      isEarlySupporter: earnedEarlyBadge,
      createdAt: DateTime.now(),
    );
    _follows.add(relation);
    final updatedTarget = target.copyWith(
      followerCount: target.followerCount + 1,
    );
    _updateUserInList(updatedTarget);

    if (_firebaseAvailable) {
      try {
        await FirebaseFirestore.instance
            .collection(_colFollows)
            .doc('${followerId}_$followingId')
            .set(relation.toMap());
        await FirebaseFirestore.instance
            .collection(_colUsers)
            .doc(updatedTarget.id)
            .update({'follower_count': updatedTarget.followerCount});
      } catch (_) {}
    }
    return earnedEarlyBadge;
  }

  /// İki kullanıcı karşılıklı takipleşiyorsa otomatik olarak arkadaş bağlantısını kabul eder
  Future<void> _ensureAcceptedFriendship(String userA, String userB) async {
    final pid = FriendConnection.pairId(userA, userB);
    final idx = _friends.indexWhere((f) => f.id == pid);
    if (idx >= 0) {
      if (_friends[idx].isAccepted) return;
      _friends[idx] = _friends[idx].copyWith(status: 'accepted');
      if (_firebaseAvailable) {
        try {
          await FirebaseFirestore.instance
              .collection(_colFriends)
              .doc(pid)
              .update({'status': 'accepted'});
        } catch (_) {}
      }
      return;
    }

    final conn = FriendConnection(
      id: pid,
      requesterId: userA,
      receiverId: userB,
      status: 'accepted',
      createdAt: DateTime.now(),
    );
    _friends.add(conn);
    if (_firebaseAvailable) {
      try {
        await FirebaseFirestore.instance
            .collection(_colFriends)
            .doc(pid)
            .set(conn.toMap());
      } catch (_) {}
    }
  }

  Future<bool> toggleFollow(String targetUserId) async {
    final me = _currentUser;
    if (me == null || me.id == targetUserId) return false;
    final target = getUserById(targetUserId);
    if (target == null) return false;

    final existingIdx = _follows.indexWhere(
      (f) => f.followerId == me.id && f.followingId == targetUserId,
    );

    bool earnedEarlyBadge = false;
    if (existingIdx >= 0) {
      _follows.removeAt(existingIdx);
      final updatedTarget = target.copyWith(
        followerCount: math.max(0, target.followerCount - 1),
      );
      _updateUserInList(updatedTarget);

      if (_firebaseAvailable) {
        try {
          await FirebaseFirestore.instance
              .collection(_colFollows)
              .doc('${me.id}_$targetUserId')
              .delete();
          await FirebaseFirestore.instance
              .collection(_colUsers)
              .doc(updatedTarget.id)
              .update({'follower_count': updatedTarget.followerCount});
        } catch (_) {}
      }
    } else {
      earnedEarlyBadge = await _ensureFollowOneWay(me.id, targetUserId);

      // Karşılıklı takip kontrolü: Karşı taraf da bizi takip ediyorsa OTOMATİK ARKADAŞ ol!
      final targetFollowsMe = _follows.any(
        (f) => f.followerId == targetUserId && f.followingId == me.id,
      );
      if (targetFollowsMe) {
        await _ensureAcceptedFriendship(me.id, targetUserId);
      }
    }

    await _persistState();
    notifyListeners();
    return earnedEarlyBadge;
  }

  // ===========================================================================
  // TRACK INTERACTIONS & TIMESTAMPED COMMENTS
  // ===========================================================================

  Future<void> incrementPlayCount(String trackId) async {
    final idx = _tracks.indexWhere((t) => t.id == trackId);
    if (idx < 0) return;
    final newCount = _tracks[idx].playCount + 1;
    _tracks[idx] = _tracks[idx].copyWith(playCount: newCount);

    if (_firebaseAvailable) {
      try {
        await FirebaseFirestore.instance
            .collection(_colTracks)
            .doc(trackId)
            .update({'play_count': newCount});
      } catch (_) {}
    }

    await _persistState();
    notifyListeners();
  }

  Future<void> toggleLike(String trackId) async {
    final me = _currentUser;
    if (me == null) return;
    final idx = _tracks.indexWhere((t) => t.id == trackId);
    if (idx < 0) return;
    final track = _tracks[idx];
    final likes = List<String>.from(track.likedByUserIds);
    if (likes.contains(me.id)) {
      likes.remove(me.id);
    } else {
      likes.add(me.id);
    }
    _tracks[idx] = track.copyWith(likedByUserIds: likes);

    if (_firebaseAvailable) {
      try {
        await FirebaseFirestore.instance
            .collection(_colTracks)
            .doc(trackId)
            .update({'liked_by_user_ids': likes});
      } catch (_) {}
    }

    await _persistState();
    notifyListeners();
  }

  Future<void> toggleSave(String trackId) async {
    final me = _currentUser;
    if (me == null) return;
    final idx = _tracks.indexWhere((t) => t.id == trackId);
    if (idx < 0) return;
    final track = _tracks[idx];
    final saves = List<String>.from(track.savedByUserIds);
    if (saves.contains(me.id)) {
      saves.remove(me.id);
    } else {
      saves.add(me.id);
    }
    _tracks[idx] = track.copyWith(savedByUserIds: saves);

    if (_firebaseAvailable) {
      try {
        await FirebaseFirestore.instance
            .collection(_colTracks)
            .doc(trackId)
            .update({'saved_by_user_ids': saves});
      } catch (_) {}
    }

    await _persistState();
    notifyListeners();
  }

  Future<void> addTimestampedComment({
    required String trackId,
    required String content,
    required int timestampSec,
  }) async {
    final me = _currentUser;
    if (me == null || content.trim().isEmpty) return;

    final comment = TrackComment(
      id: 'cmt_${DateTime.now().millisecondsSinceEpoch}',
      trackId: trackId,
      userId: me.id,
      content: content.trim(),
      timestampSec: timestampSec,
      createdAt: DateTime.now(),
    );

    _comments.add(comment);

    if (_firebaseAvailable) {
      try {
        await FirebaseFirestore.instance
            .collection(_colComments)
            .doc(comment.id)
            .set(comment.toMap());
      } catch (_) {}
    }

    await _persistState();
    notifyListeners();
  }

  // ===========================================================================
  // TRACK / VIDEO / SOCIAL LINK UPLOAD (SYNCED TO SHARED FIRESTORE)
  // ===========================================================================

  Future<Track> uploadTrack({
    required String title,
    required String description,
    required String genre,
    required List<String> tags,
    required int durationSec,
    required bool copyrightAccepted,
    String mediaType = 'audio',
    Uint8List? audioBytes,
    String? audioFileName,
    Uint8List? videoBytes,
    String? videoFileName,
    String? videoUrl,
    String? externalUrl,
    Uint8List? coverBytes,
    String? coverUrlFallback,
  }) async {
    final me = _currentUser;
    if (me == null) {
      throw Exception('Yükleme yapmak için giriş yapmalısınız.');
    }
    if (!copyrightAccepted) {
      throw Exception(
        'Yasal telif ve yayın hakları beyanını onaylamadan yükleme yapılamaz.',
      );
    }

    final now = DateTime.now();
    final trackId = 'trk_${now.millisecondsSinceEpoch}';

    final cleanExternalUrl =
        (externalUrl != null && externalUrl.trim().isNotEmpty)
            ? externalUrl.trim()
            : null;
    if (cleanExternalUrl != null) {
      final parsed = Uri.tryParse(cleanExternalUrl);
      if (parsed == null ||
          (parsed.scheme != 'https' && parsed.scheme != 'http') ||
          parsed.host.isEmpty) {
        throw Exception(
            'Lütfen yalnızca geçerli bir https:// YouTube, TikTok veya Instagram bağlantısı girin.');
      }
    }
    final detectedPlatform = Track.detectSocialPlatform(cleanExternalUrl);
    final ytThumb = Track.extractYoutubeThumbnail(cleanExternalUrl);

    String resolvedAudioUrl = 'synth://$trackId';
    String? resolvedVideoUrl = videoUrl;
    String resolvedCoverUrl = coverUrlFallback ?? ytThumb ?? '';

    if (audioBytes != null) {
      audioEngine.registerUploadedBytes(trackId, audioBytes);
      resolvedAudioUrl =
          'local://audio/$trackId/${audioFileName ?? "audio.mp3"}';
    }
    if (videoBytes != null) {
      _uploadedVideoBytes[trackId] = videoBytes;
      resolvedVideoUrl ??=
          'memory://video/$trackId/${videoFileName ?? "clip.mp4"}';
    }
    if (coverBytes != null) {
      _uploadedCoverBytes[trackId] = coverBytes;
      resolvedCoverUrl = 'memory://cover/$trackId';
    }

    if (_firebaseAvailable) {
      try {
        if (audioBytes != null) {
          final ref = FirebaseStorage.instance.ref(
              'eco_tracks/${me.id}/$trackId/${audioFileName ?? "audio.mp3"}');
          await ref.putData(audioBytes);
          resolvedAudioUrl = await ref.getDownloadURL();
        }
        if (videoBytes != null) {
          final ref = FirebaseStorage.instance.ref(
              'eco_tracks/${me.id}/$trackId/${videoFileName ?? "video.mp4"}');
          await ref.putData(videoBytes);
          resolvedVideoUrl = await ref.getDownloadURL();
        }
        if (coverBytes != null) {
          final ref = FirebaseStorage.instance
              .ref('eco_tracks/${me.id}/$trackId/cover.jpg');
          await ref.putData(coverBytes);
          resolvedCoverUrl = await ref.getDownloadURL();
        }
      } catch (_) {}
    }

    final newTrack = Track(
      id: trackId,
      userId: me.id,
      title: title.trim(),
      description: description.trim(),
      mediaType: cleanExternalUrl != null ? 'social_link' : mediaType,
      audioUrl: resolvedAudioUrl,
      videoUrl: resolvedVideoUrl,
      externalUrl: cleanExternalUrl,
      externalPlatform: detectedPlatform,
      coverUrl: resolvedCoverUrl,
      genre: genre,
      tags: tags,
      durationSec: durationSec,
      playCount: 0,
      likedByUserIds: const [],
      savedByUserIds: const [],
      waveform: generateWaveform(48, trackId.hashCode),
      copyrightAcceptedAt: now,
      copyrightAcceptedByUserId: me.id,
      isHidden: false,
      createdAt: now,
    );

    _tracks.insert(0, newTrack);

    if (me.pinnedTrackId == null) {
      final updatedMe = me.copyWith(pinnedTrackId: newTrack.id);
      _updateUserInList(updatedMe);
      _currentUser = updatedMe;
      if (_firebaseAvailable) {
        try {
          await FirebaseFirestore.instance
              .collection(_colUsers)
              .doc(updatedMe.id)
              .update({'pinned_track_id': newTrack.id});
        } catch (_) {}
      }
    }

    if (_firebaseAvailable) {
      try {
        final trackMap = newTrack.toMap();
        if (coverBytes != null && coverBytes.lengthInBytes < 600000) {
          trackMap['cover_b64'] = base64Encode(coverBytes);
        }
        await FirebaseFirestore.instance
            .collection(_colTracks)
            .doc(newTrack.id)
            .set(trackMap);
      } catch (_) {}
    }

    await _persistState();
    notifyListeners();
    return newTrack;
  }

  // ===========================================================================
  // PROFILE / MYSPACE ROOM CUSTOMIZATION
  // ===========================================================================

  Future<void> updateMyspaceProfile({
    String? displayName,
    String? bio,
    String? themeGradient,
    bool? isOpenToCollab,
    List<String>? musicStyles,
    List<String>? roles,
    String? pinnedTrackId,
    Uint8List? avatarBytes,
  }) async {
    final me = _currentUser;
    if (me == null) return;

    if (avatarBytes != null) {
      _uploadedAvatarBytes[me.id] = avatarBytes;
    }

    final updated = me.copyWith(
      displayName: displayName,
      bio: bio,
      themeGradient: themeGradient,
      isOpenToCollab: isOpenToCollab,
      musicStyles: musicStyles,
      roles: roles,
      pinnedTrackId: pinnedTrackId,
    );

    _updateUserInList(updated);
    _currentUser = updated;

    if (_firebaseAvailable) {
      try {
        final updateMap = updated.toMap();
        if (avatarBytes != null && avatarBytes.lengthInBytes < 500000) {
          updateMap['avatar_b64'] = base64Encode(avatarBytes);
        }
        await FirebaseFirestore.instance
            .collection(_colUsers)
            .doc(updated.id)
            .set(updateMap, SetOptions(merge: true));
      } catch (_) {}
    }

    await _persistState();
    notifyListeners();
  }

  void _updateUserInList(AppUser updated) {
    final idx = _users.indexWhere((u) => u.id == updated.id);
    if (idx >= 0) {
      _users[idx] = updated;
    }
    if (_currentUser?.id == updated.id) {
      _currentUser = updated;
    }
  }

  // ===========================================================================
  // SOCIAL: FRIENDS SYSTEM, USER SEARCH & FRIENDS-ONLY DM / COLLAB
  // ===========================================================================

  FriendStatus friendStatusWith(String otherUserId) {
    final me = _currentUser;
    if (me == null || me.id == otherUserId) return FriendStatus.none;
    final pid = FriendConnection.pairId(me.id, otherUserId);
    for (final f in _friends) {
      if (f.id == pid) {
        if (f.isAccepted) return FriendStatus.friends;
        if (f.requesterId == me.id) return FriendStatus.outgoingPending;
        return FriendStatus.incomingPending;
      }
    }
    return FriendStatus.none;
  }

  List<AppUser> get friends {
    final me = _currentUser;
    if (me == null) return [];
    final blocked = blockedUserIds;
    final ids = <String>[];
    for (final f in _friends) {
      if (f.isAccepted && f.involves(me.id)) {
        final other = f.otherUserId(me.id);
        if (!blocked.contains(other)) {
          ids.add(other);
        }
      }
    }
    return ids
        .map(getUserById)
        .whereType<AppUser>()
        .where((u) => !u.isSuspended)
        .toList();
  }

  List<FriendConnection> get incomingFriendRequests {
    final me = _currentUser;
    if (me == null) return [];
    final blocked = blockedUserIds;
    return _friends
        .where((f) =>
            f.isPending &&
            f.receiverId == me.id &&
            !blocked.contains(f.requesterId))
        .toList();
  }

  List<FriendConnection> get outgoingFriendRequests {
    final me = _currentUser;
    if (me == null) return [];
    final blocked = blockedUserIds;
    return _friends
        .where((f) =>
            f.isPending &&
            f.requesterId == me.id &&
            !blocked.contains(f.receiverId))
        .toList();
  }

  int get pendingFriendRequestCount => incomingFriendRequests.length;

  Future<void> sendFriendRequest(String targetUserId) async {
    final me = _currentUser;
    if (me == null || me.id == targetUserId) return;

    // Arkadaşlık isteği gönderirken otomatik olarak o kişiyi takip et
    await _ensureFollowOneWay(me.id, targetUserId);

    final pid = FriendConnection.pairId(me.id, targetUserId);
    final idx = _friends.indexWhere((f) => f.id == pid);

    if (idx >= 0) {
      final existing = _friends[idx];
      // Karşı taraf zaten istek gönderdiyse anında kabul et + karşılıklı takibi tamamla
      if (existing.isPending && existing.receiverId == me.id) {
        await acceptFriendRequest(targetUserId);
      }
      return;
    }

    // Karşı taraf bizi zaten takip ediyorsa direkt karşılıklı takip & arkadaş ol!
    final targetFollowsMe = _follows.any(
      (f) => f.followerId == targetUserId && f.followingId == me.id,
    );
    if (targetFollowsMe) {
      await _ensureAcceptedFriendship(me.id, targetUserId);
      await _persistState();
      notifyListeners();
      return;
    }

    final conn = FriendConnection(
      id: pid,
      requesterId: me.id,
      receiverId: targetUserId,
      status: 'pending',
      createdAt: DateTime.now(),
    );
    _friends.add(conn);

    if (_firebaseAvailable) {
      try {
        await FirebaseFirestore.instance
            .collection(_colFriends)
            .doc(conn.id)
            .set(conn.toMap());
      } catch (_) {}
    }

    await _persistState();
    notifyListeners();
  }

  Future<void> acceptFriendRequest(String requesterId) async {
    final me = _currentUser;
    if (me == null) return;
    final pid = FriendConnection.pairId(me.id, requesterId);
    final idx = _friends.indexWhere((f) => f.id == pid);
    if (idx < 0) return;

    final updated = _friends[idx].copyWith(status: 'accepted');
    _friends[idx] = updated;

    // Arkadaşlık kabul edildiğinde karşılıklı takipleşmeyi otomatik sağla
    await _ensureFollowOneWay(me.id, requesterId);
    await _ensureFollowOneWay(requesterId, me.id);

    if (_firebaseAvailable) {
      try {
        await FirebaseFirestore.instance
            .collection(_colFriends)
            .doc(pid)
            .update({'status': 'accepted'});
      } catch (_) {}
    }

    await _persistState();
    notifyListeners();
  }

  Future<void> removeOrCancelFriend(String otherUserId) async {
    final me = _currentUser;
    if (me == null) return;
    final pid = FriendConnection.pairId(me.id, otherUserId);
    _friends.removeWhere((f) => f.id == pid);

    if (_firebaseAvailable) {
      try {
        await FirebaseFirestore.instance
            .collection(_colFriends)
            .doc(pid)
            .delete();
      } catch (_) {}
    }

    await _persistState();
    notifyListeners();
  }

  /// Arkadaş eklemek ve müzisyen keşfetmek için canlı arama (@kullanıcı adı, ad, müzik türü veya rol)
  List<AppUser> searchUsers(String query, {String? styleFilter}) {
    final me = _currentUser;
    final blocked = blockedUserIds;
    final q = query.trim().toLowerCase().replaceAll('@', '');

    return _users.where((u) {
      if (me != null && u.id == me.id) return false;
      if (blocked.contains(u.id)) return false;
      if (u.isSuspended || u.isAdmin) return false;

      if (styleFilter != null && styleFilter != 'Tümü') {
        final sf = styleFilter.toLowerCase();
        final matchesStyle = u.combinedTags.any((t) => t.toLowerCase() == sf);
        if (!matchesStyle) return false;
      }

      if (q.isEmpty) return true;
      return u.username.toLowerCase().contains(q) ||
          u.displayName.toLowerCase().contains(q) ||
          u.combinedTags.any((t) => t.toLowerCase().contains(q));
    }).toList();
  }

  /// Sohbetler listesinde YALNIZCA arkadaş eklediğin kişiler ve halihazırda
  /// mesajlaştığın/collab başlattığın kişiler görünür.
  List<AppUser> get activeConversationPartners {
    final me = _currentUser;
    if (me == null) return [];
    final blocked = blockedUserIds;
    final partnerIds = <String>{};

    // 1. Önce arkadaş olarak eklenen tüm kişiler
    for (final f in _friends) {
      if (f.isAccepted && f.involves(me.id)) {
        final other = f.otherUserId(me.id);
        if (!blocked.contains(other)) {
          partnerIds.add(other);
        }
      }
    }

    // 2. Halihazırda mesaj/collab geçmişi olan kişiler
    for (final m in _messages) {
      if (m.senderId == me.id && !blocked.contains(m.receiverId)) {
        partnerIds.add(m.receiverId);
      } else if (m.receiverId == me.id && !blocked.contains(m.senderId)) {
        partnerIds.add(m.senderId);
      }
    }

    final partners = partnerIds
        .map(getUserById)
        .whereType<AppUser>()
        .where((u) => !u.isSuspended)
        .toList();

    // Son mesaj tarihine göre sırala
    partners.sort((a, b) {
      final ma = messagesWithUser(a.id);
      final mb = messagesWithUser(b.id);
      if (ma.isEmpty && mb.isEmpty) {
        return a.displayName.compareTo(b.displayName);
      }
      if (ma.isEmpty) return 1;
      if (mb.isEmpty) return -1;
      return mb.last.createdAt.compareTo(ma.last.createdAt);
    });

    return partners;
  }

  List<DirectMessage> messagesWithUser(String partnerId) {
    final me = _currentUser;
    if (me == null) return [];
    if (isUserBlocked(partnerId)) return [];

    final list = _messages
        .where((m) =>
            (m.senderId == me.id && m.receiverId == partnerId) ||
            (m.senderId == partnerId && m.receiverId == me.id))
        .toList();
    list.sort((a, b) => a.createdAt.compareTo(b.createdAt));
    return list;
  }

  Future<void> sendMessage({
    required String receiverId,
    required String content,
    bool isCollabRequest = false,
    String? collabRole,
    String? referenceTrackId,
  }) async {
    final me = _currentUser;
    if (me == null || content.trim().isEmpty) return;

    final msg = DirectMessage(
      id: 'msg_${DateTime.now().millisecondsSinceEpoch}',
      senderId: me.id,
      receiverId: receiverId,
      content: content.trim(),
      isCollabRequest: isCollabRequest,
      collabRole: collabRole,
      referenceTrackId: referenceTrackId,
      createdAt: DateTime.now(),
    );

    _messages.add(msg);

    if (_firebaseAvailable) {
      try {
        await FirebaseFirestore.instance
            .collection(_colMessages)
            .doc(msg.id)
            .set(msg.toMap());
      } catch (_) {}
    }

    await _persistState();
    notifyListeners();
  }

  // ===========================================================================
  // UGC SAFETY: REPORT (DMCA/5651), BLOCK & ADMIN MODERATION
  // ===========================================================================

  Future<void> submitReport({
    required String targetType,
    required String targetId,
    required String targetSummary,
    required String targetOwnerId,
    required String reason,
    String details = '',
  }) async {
    final me = _currentUser;
    if (me == null) return;

    final report = ContentReport(
      id: 'rep_${DateTime.now().millisecondsSinceEpoch}',
      reporterId: me.id,
      targetType: targetType,
      targetId: targetId,
      targetSummary: targetSummary,
      targetOwnerId: targetOwnerId,
      reason: reason,
      details: details.trim(),
      status: 'pending',
      createdAt: DateTime.now(),
    );

    _reports.insert(0, report);

    if (_firebaseAvailable) {
      try {
        await FirebaseFirestore.instance
            .collection(_colReports)
            .doc(report.id)
            .set(report.toMap());
      } catch (_) {}
    }

    await _persistState();
    notifyListeners();
  }

  Future<void> blockUser(String blockedUserId) async {
    final me = _currentUser;
    if (me == null || me.id == blockedUserId) return;

    if (!isUserBlocked(blockedUserId)) {
      final block = UserBlock(
        blockerId: me.id,
        blockedId: blockedUserId,
        createdAt: DateTime.now(),
      );
      _blocks.add(block);

      final activeTrack = getTrackById(audioEngine.activeTrackId);
      if (activeTrack != null && activeTrack.userId == blockedUserId) {
        await audioEngine.pause();
      }

      if (_firebaseAvailable) {
        try {
          await FirebaseFirestore.instance
              .collection(_colBlocks)
              .doc('${me.id}_$blockedUserId')
              .set(block.toMap());
        } catch (_) {}
      }

      await _persistState();
      notifyListeners();
    }
  }

  Future<void> unblockUser(String blockedUserId) async {
    final me = _currentUser;
    if (me == null) return;
    _blocks.removeWhere(
      (b) => b.blockerId == me.id && b.blockedId == blockedUserId,
    );
    if (_firebaseAvailable) {
      try {
        await FirebaseFirestore.instance
            .collection(_colBlocks)
            .doc('${me.id}_$blockedUserId')
            .delete();
      } catch (_) {}
    }
    await _persistState();
    notifyListeners();
  }

  Future<void> adminSoftDeleteContent(ContentReport report) async {
    if (_currentUser?.isAdmin != true) return;

    if (report.targetType == 'track') {
      final idx = _tracks.indexWhere((t) => t.id == report.targetId);
      if (idx >= 0) {
        _tracks[idx] = _tracks[idx].copyWith(isHidden: true);
        if (audioEngine.activeTrackId == report.targetId) {
          await audioEngine.pause();
        }
        if (_firebaseAvailable) {
          try {
            await FirebaseFirestore.instance
                .collection(_colTracks)
                .doc(report.targetId)
                .update({'is_hidden': true});
          } catch (_) {}
        }
      }
    } else if (report.targetType == 'comment') {
      final idx = _comments.indexWhere((c) => c.id == report.targetId);
      if (idx >= 0) {
        _comments[idx] = _comments[idx].copyWith(isHidden: true);
        if (_firebaseAvailable) {
          try {
            await FirebaseFirestore.instance
                .collection(_colComments)
                .doc(report.targetId)
                .update({'is_hidden': true});
          } catch (_) {}
        }
      }
    }

    final repIdx = _reports.indexWhere((r) => r.id == report.id);
    if (repIdx >= 0) {
      _reports[repIdx] = _reports[repIdx].copyWith(status: 'resolved');
      if (_firebaseAvailable) {
        try {
          await FirebaseFirestore.instance
              .collection(_colReports)
              .doc(report.id)
              .update({'status': 'resolved'});
        } catch (_) {}
      }
    }

    await _persistState();
    notifyListeners();
  }

  Future<void> adminSuspendUser(String targetUserId,
      {String? relatedReportId}) async {
    if (_currentUser?.isAdmin != true) return;
    final target = getUserById(targetUserId);
    if (target == null) return;

    final updatedUser = target.copyWith(isSuspended: !target.isSuspended);
    _updateUserInList(updatedUser);

    if (_firebaseAvailable) {
      try {
        await FirebaseFirestore.instance
            .collection(_colUsers)
            .doc(targetUserId)
            .update({'is_suspended': updatedUser.isSuspended});
      } catch (_) {}
    }

    if (relatedReportId != null) {
      final repIdx = _reports.indexWhere((r) => r.id == relatedReportId);
      if (repIdx >= 0) {
        _reports[repIdx] = _reports[repIdx].copyWith(status: 'resolved');
        if (_firebaseAvailable) {
          try {
            await FirebaseFirestore.instance
                .collection(_colReports)
                .doc(relatedReportId)
                .update({'status': 'resolved'});
          } catch (_) {}
        }
      }
    }

    await _persistState();
    notifyListeners();
  }

  Future<void> adminToggleTrackHidden(String trackId) async {
    if (_currentUser?.isAdmin != true) return;
    final idx = _tracks.indexWhere((t) => t.id == trackId);
    if (idx < 0) return;
    final newHidden = !_tracks[idx].isHidden;
    _tracks[idx] = _tracks[idx].copyWith(isHidden: newHidden);

    if (_firebaseAvailable) {
      try {
        await FirebaseFirestore.instance
            .collection(_colTracks)
            .doc(trackId)
            .update({'is_hidden': newHidden});
      } catch (_) {}
    }

    await _persistState();
    notifyListeners();
  }

  @override
  void dispose() {
    for (final s in _firestoreSubs) {
      s.cancel();
    }
    audioEngine.dispose();
    super.dispose();
  }
}
