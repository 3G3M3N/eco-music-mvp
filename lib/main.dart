import 'package:flutter/material.dart';
import 'models/models.dart';
import 'screens/admin_panel_screen.dart';
import 'screens/auth_screen.dart';
import 'screens/feed_screen.dart';
import 'screens/messages_screen.dart';
import 'screens/myspace_profile_screen.dart';
import 'screens/upload_screen.dart';
import 'services/app_state.dart';
import 'services/audio_engine.dart';
import 'widgets/eco_brand.dart';
import 'widgets/report_dialog.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final appState = AppState();
  await appState.initialize();
  runApp(EcoApp(appState: appState));
}

class EcoApp extends StatelessWidget {
  final AppState appState;
  const EcoApp({super.key, required this.appState});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Qord — Bağımsız Müzik, Cover & İş Birliği',
      debugShowCheckedModeBanner: false,
      themeMode: ThemeMode.dark,
      darkTheme: EcoTheme.buildDarkTheme(),
      routes: {
        '/admin': (ctx) => AdminPanelScreen(appState: appState),
      },
      home: MainShell(appState: appState),
    );
  }
}

class MainShell extends StatefulWidget {
  final AppState appState;
  const MainShell({super.key, required this.appState});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _selectedIndex = 0; // 0: Akış, 1: Paylaş, 2: Sosyal, 3: Profil
  String? _viewedProfileUserId;
  String? _chatPartnerId;
  String? _chatReferenceTrackId;

  void _openArtistProfile(AppUser artist) {
    setState(() {
      _viewedProfileUserId = artist.id;
      _selectedIndex = 3;
    });
  }

  void _startCollabChat(AppUser artist, {Track? referenceTrack}) {
    setState(() {
      _chatPartnerId = artist.id;
      _chatReferenceTrackId = referenceTrack?.id;
      _selectedIndex = 2;
    });
  }

  void _openStandaloneAdminConsole() {
    Navigator.of(context).pushNamed('/admin');
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.appState,
      builder: (context, _) {
        final me = widget.appState.currentUser;
        if (me == null) {
          return AuthScreen(
            appState: widget.appState,
            onOpenStandaloneAdmin: _openStandaloneAdminConsole,
          );
        }

        final activeProfileId = _viewedProfileUserId ?? me.id;
        final pendingRequests = widget.appState.pendingFriendRequestCount;

        final pages = [
          FeedScreen(
            appState: widget.appState,
            onOpenArtistProfile: _openArtistProfile,
            onStartCollabChat: _startCollabChat,
            onGoToUpload: () => setState(() => _selectedIndex = 1),
          ),
          UploadScreen(
            appState: widget.appState,
            onUploadSuccess: () => setState(() => _selectedIndex = 0),
          ),
          MessagesScreen(
            appState: widget.appState,
            initialPartnerId: _chatPartnerId,
            initialReferenceTrackId: _chatReferenceTrackId,
            onOpenArtistProfile: _openArtistProfile,
          ),
          MyspaceProfileScreen(
            appState: widget.appState,
            viewedUserId: activeProfileId,
            onBackToOwnProfile: activeProfileId != me.id
                ? () => setState(() => _viewedProfileUserId = me.id)
                : null,
            onStartCollabChat: _startCollabChat,
            onOpenStandaloneAdmin: _openStandaloneAdminConsole,
          ),
        ];

        return Scaffold(
          backgroundColor: EcoColors.bg,
          appBar: PreferredSize(
            preferredSize: const Size.fromHeight(54),
            child: Container(
              height: 54,
              padding: const EdgeInsets.symmetric(horizontal: 18),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    const Color(0xFF140929),
                    EcoColors.bg.withValues(alpha: 0.96),
                  ],
                ),
                border: const Border(
                  bottom: BorderSide(color: EcoColors.border),
                ),
              ),
              child: SafeArea(
                bottom: false,
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 720),
                    child: Row(
                      children: [
                        GestureDetector(
                          onTap: () => setState(() => _selectedIndex = 0),
                          child: const EcoBrandLockup(
                            markSize: 28,
                            fontSize: 21,
                            showGlow: true,
                          ),
                        ),
                        const Spacer(),
                        if (me.isAdmin)
                          Padding(
                            padding: const EdgeInsets.only(right: 10),
                            child: TextButton.icon(
                              style: TextButton.styleFrom(
                                foregroundColor: const Color(0xFFFBBF24),
                                visualDensity: VisualDensity.compact,
                              ),
                              onPressed: _openStandaloneAdminConsole,
                              icon: const Icon(Icons.shield_outlined, size: 15),
                              label: const Text(
                                'Moderasyon',
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ),
                        IconButton(
                          tooltip: 'Müzisyen Ara & Arkadaş Ekle',
                          visualDensity: VisualDensity.compact,
                          onPressed: () => setState(() => _selectedIndex = 2),
                          icon: Badge(
                            isLabelVisible: pendingRequests > 0,
                            backgroundColor: EcoColors.rose,
                            label: Text(
                              '$pendingRequests',
                              style: const TextStyle(
                                fontSize: 9,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            child: const Icon(
                              Icons.search_rounded,
                              color: EcoColors.accentLavender,
                              size: 21,
                            ),
                          ),
                        ),
                        const SizedBox(width: 6),
                        GestureDetector(
                          onTap: () {
                            setState(() {
                              _viewedProfileUserId = me.id;
                              _selectedIndex = 3;
                            });
                          },
                          child: Container(
                            padding: const EdgeInsets.all(1.5),
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: _selectedIndex == 3
                                    ? EcoColors.accentBright
                                    : EcoColors.borderStrong,
                                width: 1.6,
                              ),
                              boxShadow: _selectedIndex == 3
                                  ? [
                                      BoxShadow(
                                        color: EcoColors.accent
                                            .withValues(alpha: 0.45),
                                        blurRadius: 8,
                                      ),
                                    ]
                                  : null,
                            ),
                            child: UserAvatar(
                              user: me,
                              appState: widget.appState,
                              radius: 14,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
          body: QordAmbientBackdrop(
            child: Column(
              children: [
                Expanded(child: pages[_selectedIndex]),
                _buildSlimMiniPlayerBar(),
              ],
            ),
          ),
          bottomNavigationBar: Container(
            height: 56,
            decoration: BoxDecoration(
              color: const Color(0xFF0C071A),
              border: const Border(top: BorderSide(color: EcoColors.border)),
              boxShadow: [
                BoxShadow(
                  color: EcoColors.accentDeep.withValues(alpha: 0.25),
                  blurRadius: 20,
                  offset: const Offset(0, -4),
                ),
              ],
            ),
            child: SafeArea(
              top: false,
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 500),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      _buildSlimNavItem(
                        index: 0,
                        iconType: QordIconType.feed,
                        label: 'Akış',
                      ),
                      _buildSlimNavItem(
                        index: 1,
                        iconType: QordIconType.upload,
                        label: 'Paylaş',
                      ),
                      _buildSlimNavItem(
                        index: 2,
                        iconType: QordIconType.social,
                        label: 'Sosyal',
                        badgeCount: pendingRequests,
                      ),
                      _buildSlimNavItem(
                        index: 3,
                        iconType: QordIconType.profile,
                        label: 'Profil',
                        onTapOverride: () {
                          setState(() {
                            _viewedProfileUserId = me.id;
                            _selectedIndex = 3;
                          });
                        },
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildSlimNavItem({
    required int index,
    required QordIconType iconType,
    required String label,
    int badgeCount = 0,
    VoidCallback? onTapOverride,
  }) {
    final isSelected = _selectedIndex == index;
    return Expanded(
      child: InkWell(
        onTap: onTapOverride ?? () => setState(() => _selectedIndex = index),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            AnimatedContainer(
              duration: const Duration(milliseconds: 180),
              width: isSelected ? 22 : 0,
              height: 2.5,
              margin: const EdgeInsets.only(bottom: 4),
              decoration: BoxDecoration(
                color: EcoColors.accentBright,
                borderRadius: BorderRadius.circular(2),
                boxShadow: isSelected
                    ? [
                        BoxShadow(
                          color: EcoColors.accentBright.withValues(alpha: 0.7),
                          blurRadius: 6,
                        ),
                      ]
                    : null,
              ),
            ),
            Badge(
              isLabelVisible: badgeCount > 0,
              backgroundColor: EcoColors.rose,
              label: Text(
                '$badgeCount',
                style: const TextStyle(
                  fontSize: 9,
                  fontWeight: FontWeight.w800,
                ),
              ),
              child: QordVectorIcon(
                type: iconType,
                size: 21,
                color: isSelected
                    ? EcoColors.accentLavender
                    : EcoColors.textMuted,
                filled: isSelected,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              label,
              style: TextStyle(
                color: isSelected ? Colors.white : EcoColors.textMuted,
                fontSize: 10,
                fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSlimMiniPlayerBar() {
    return ListenableBuilder(
      listenable: widget.appState.audioEngine,
      builder: (context, _) {
        final audio = widget.appState.audioEngine;
        final activeTrack = widget.appState.getTrackById(audio.activeTrackId);
        if (activeTrack == null || activeTrack.hasExternalLink) {
          return const SizedBox.shrink();
        }

        final artist = widget.appState.getUserById(activeTrack.userId);
        final progress = audio.progressForTrack(activeTrack);

        return Container(
          height: 50,
          decoration: const BoxDecoration(
            color: EcoColors.surfaceElevated,
            border: Border(top: BorderSide(color: EcoColors.borderStrong)),
          ),
          child: Column(
            children: [
              LinearProgressIndicator(
                value: progress,
                minHeight: 2.5,
                backgroundColor: Colors.transparent,
                valueColor:
                    const AlwaysStoppedAnimation(EcoColors.accentBright),
              ),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Row(
                    children: [
                      GestureDetector(
                        onTap: () => audio.togglePlay(activeTrack),
                        child: Container(
                          width: 30,
                          height: 30,
                          decoration: const BoxDecoration(
                            gradient: EcoColors.brandGradient,
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            audio.isPlaying
                                ? Icons.pause_rounded
                                : Icons.play_arrow_rounded,
                            color: Colors.white,
                            size: 18,
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          '${activeTrack.title}  ·  ${artist?.displayName ?? ""}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w600,
                            fontSize: 12.5,
                          ),
                        ),
                      ),
                      Text(
                        '${AudioEngine.formatDuration(audio.currentSecondInt)} / ${AudioEngine.formatDuration(activeTrack.durationSec)}',
                        style: const TextStyle(
                          color: EcoColors.accentLavender,
                          fontSize: 11,
                          fontFeatures: [FontFeature.tabularFigures()],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
