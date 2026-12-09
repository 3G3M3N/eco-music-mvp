import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:myspace_music/models/models.dart';
import 'package:myspace_music/services/app_state.dart';
import 'package:myspace_music/widgets/social_video_embed.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('eco Production MVP End-to-End Flow: Clean Start, Music Styles, TikTok/IG/YouTube Social Links, Early Supporter, Timestamped Comments, Block & Standalone Admin', () async {
    SharedPreferences.setMockInitialValues({});
    final appState = AppState();
    await appState.initialize();

    expect(appState.currentUser, isNull);
    expect(appState.feedTracks, isEmpty);

    // 1. Yapılan Müzik Türleri (Rap, Indie, Alternatif Rock) + Rol ile kayıt
    await appState.signUpWithEmail(
      username: 'kaan',
      displayName: 'Kaan',
      email: 'kaan@eco.fm',
      password: 'password123',
      musicStyles: ['Indie', 'Alternatif Rock', 'Rap'],
      roles: ['Gitarist'],
      acceptedTermsAndPrivacy: true,
    );
    final user1 = appState.currentUser!;
    expect(user1.musicStyles, containsAll(['Indie', 'Alternatif Rock', 'Rap']));

    // 2. TikTok / Instagram / YouTube Linki ile doğrudan kayıt paylaşımı
    final tiktokTrack = await appState.uploadTrack(
      title: 'Gece Kaydı (TikTok Kesiti)',
      description: 'TikTok performansım',
      genre: 'Alternatif Rock',
      tags: ['#demo', '#orijinal'],
      durationSec: 45,
      copyrightAccepted: true,
      mediaType: 'social_link',
      externalUrl: 'https://www.tiktok.com/@kaan/video/734918273',
    );
    expect(tiktokTrack.externalPlatform, 'tiktok');
    expect(tiktokTrack.hasExternalLink, isTrue);

    final ytTrack = await appState.uploadTrack(
      title: 'Stüdyo Canlı (YouTube)',
      description: 'YouTube Shorts',
      genre: 'Indie',
      tags: ['#demo'],
      durationSec: 50,
      copyrightAccepted: true,
      mediaType: 'social_link',
      externalUrl: 'https://youtu.be/dQw4w9WgXcQ',
    );
    expect(ytTrack.externalPlatform, 'youtube');
    expect(ytTrack.coverUrl, contains('img.youtube.com/vi/dQw4w9WgXcQ'));
    expect(
      SocialVideoEmbedPlayer.resolveEmbedUrl(ytTrack.externalUrl!),
      'https://www.youtube.com/embed/dQw4w9WgXcQ?autoplay=1&rel=0&modestbranding=1&playsinline=1',
    );
    expect(
      SocialVideoEmbedPlayer.resolveEmbedUrl(tiktokTrack.externalUrl!),
      'https://www.tiktok.com/embed/v2/734918273',
    );

    // 3. 2. sanatçı kaydı ve <100 takipçili sanatçıyı takip ederek Early Supporter rozeti kazanma
    await appState.signOut();
    await appState.signUpWithEmail(
      username: 'selin',
      displayName: 'Selin',
      email: 'selin@eco.fm',
      password: 'password123',
      musicStyles: ['Indie', 'Pop'],
      roles: ['Vokal'],
      acceptedTermsAndPrivacy: true,
    );
    final user2 = appState.currentUser!;

    final earnedEarly = await appState.toggleFollow(user1.id);
    expect(earnedEarly, isTrue);
    expect(
      appState.isEarlySupporterOf(followerId: user2.id, artistId: user1.id),
      isTrue,
    );

    // 3.5 Arkadaşlık ve Arama Sistemi: Arkadaş olmadan sohbet listesi boş olmalı
    expect(appState.activeConversationPartners, isEmpty);
    expect(appState.searchUsers('kaan').length, 1);
    expect(appState.searchUsers('', styleFilter: 'Alternatif Rock').length, 1);

    // Selin -> Kaan'a arkadaşlık isteği gönderir
    await appState.sendFriendRequest(user1.id);
    expect(appState.friendStatusWith(user1.id), FriendStatus.outgoingPending);

    // Kaan giriş yapar, gelen isteği görür ve kabul eder -> OTOMATİK KARŞILIKLI TAKİP de oluşmalı!
    await appState.signOut();
    await appState.signInWithEmail(email: 'kaan@eco.fm', password: 'password123');
    expect(appState.pendingFriendRequestCount, 1);
    await appState.acceptFriendRequest(user2.id);
    expect(appState.friendStatusWith(user2.id), FriendStatus.friends);
    expect(appState.isFollowing(user2.id), isTrue); // Kaan da otomatik Selin'i takip ediyor!
    expect(appState.activeConversationPartners.any((u) => u.id == user2.id), isTrue);

    // Selin hesabına geri dönüp yorum + rapor testine devam et
    await appState.signOut();
    await appState.signInWithEmail(email: 'selin@eco.fm', password: 'password123');

    // 4. 0:24 saniyesine nokta atışı yorum bırakma
    await appState.addTimestampedComment(
      trackId: tiktokTrack.id,
      content: '0:24 geçişi çok iyi',
      timestampSec: 24,
    );
    expect(appState.commentsForTrack(tiktokTrack.id).first.timestampSec, 24);

    // 5. Raporlama (DMCA/5651) ve Bağımsız Admin Konsolu (admin@eco.fm) ile Soft-Delete
    await appState.submitReport(
      targetType: 'track',
      targetId: tiktokTrack.id,
      targetSummary: tiktokTrack.title,
      targetOwnerId: user1.id,
      reason: 'Telif Hakkı İhlali (DMCA/5651)',
    );

    // 5.5 Güvenlik testleri: javascript: XSS URL reddedilmeli ve yanlış admin şifresi engellenmeli
    expect(
      () => appState.uploadTrack(
        title: 'XSS Test',
        description: 'test',
        genre: 'Cover',
        tags: ['#cover'],
        durationSec: 30,
        copyrightAccepted: true,
        mediaType: 'social_link',
        externalUrl: 'javascript:alert(1)',
      ),
      throwsException,
    );

    await appState.signOut();
    expect(
      () => appState.signInWithEmail(
        email: 'admin@qord.app',
        password: 'wrong-password',
      ),
      throwsException,
    );

    await appState.signInWithEmail(
      email: 'admin@qord.app',
      password: 'QordAdmin#2026!',
    );
    expect(appState.currentUser!.isAdmin, isTrue);

    final report = appState.allReports.first;
    await appState.adminSoftDeleteContent(report);
    expect(appState.getTrackById(tiktokTrack.id)!.isHidden, isTrue);
  });
}
