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
              decoration: const BoxDecoration(
                color: EcoColors.bg,
                border: Border(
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
                        // Quick Find Friends button in Top Bar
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
                              Icons.person_search_outlined,
                              color: EcoColors.textSecondary,
                              size: 20,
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
                                width: 1.5,
                              ),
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
          body: Column(
            children: [
              Expanded(child: pages[_selectedIndex]),
              _buildSlimMiniPlayerBar(),
            ],
          ),
          bottomNavigationBar: Container(
            height: 54,
            decoration: const BoxDecoration(
              color: Color(0xFF08090E),
              border: Border(top: BorderSide(color: EcoColors.border)),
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
                        icon: Icons.home_outlined,
                        activeIcon: Icons.home_rounded,
                        label: 'Akış',
                      ),
                      _buildSlimNavItem(
                        index: 1,
                        icon: Icons.add_circle_outline_rounded,
                        activeIcon: Icons.add_circle_rounded,
                        label: 'Paylaş',
                      ),
                      _buildSlimNavItem(
                        index: 2,
                        icon: Icons.people_outline_rounded,
                        activeIcon: Icons.people_rounded,
                        label: 'Sosyal',
                        badgeCount: pendingRequests,
                      ),
                      _buildSlimNavItem(
                        index: 3,
                        icon: Icons.person_outline_rounded,
                        activeIcon: Icons.person_rounded,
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
    required IconData icon,
    required IconData activeIcon,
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
              child: Icon(
                isSelected ? activeIcon : icon,
                size: 21,
                color: isSelected ? Colors.white : EcoColors.textMuted,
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
          height: 48,
          decoration: const BoxDecoration(
            color: EcoColors.surface,
            border: Border(top: BorderSide(color: EcoColors.border)),
          ),
          child: Column(
            children: [
              LinearProgressIndicator(
                value: progress,
                minHeight: 2,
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
                          width: 28,
                          height: 28,
                          decoration: const BoxDecoration(
                            color: Colors.white,
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            audio.isPlaying
                                ? Icons.pause_rounded
                                : Icons.play_arrow_rounded,
                            color: EcoColors.bg,
                            size: 17,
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
                          color: EcoColors.textMuted,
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
