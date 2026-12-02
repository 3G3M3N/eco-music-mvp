import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import '../models/models.dart';
import '../services/app_state.dart';
import '../widgets/eco_brand.dart';
import '../widgets/report_dialog.dart';

/// Full "Sosyal" Hub:
/// 0: Sohbetler (Only friends + active collab threads)
/// 1: Arkadaşlar (Incoming/Outgoing Friend Requests + Friends List)
/// 2: Ara (Live Search by @username, name, music style, or role + Add Friend)
class MessagesScreen extends StatefulWidget {
  final AppState appState;
  final String? initialPartnerId;
  final String? initialReferenceTrackId;
  final ValueChanged<AppUser> onOpenArtistProfile;

  const MessagesScreen({
    super.key,
    required this.appState,
    this.initialPartnerId,
    this.initialReferenceTrackId,
    required this.onOpenArtistProfile,
  });

  @override
  State<MessagesScreen> createState() => _MessagesScreenState();
}

class _MessagesScreenState extends State<MessagesScreen> {
  int _activeTab = 0; // 0: Sohbetler, 1: Arkadaşlar, 2: Ara
  String? _selectedPartnerId;
  bool _sendAsCollabRequest = false;
  String _selectedCollabRole = 'Vokal';
  String? _referenceTrackId;

  final _messageController = TextEditingController();
  final _searchController = TextEditingController();
  String _searchStyleFilter = 'Tümü';

  static const List<String> _searchFilterTags = [
    'Tümü',
    'Cover',
    'Rap',
    'Indie',
    'Alternatif Rock',
    'Rock',
    'Elektronik',
    'Vokal',
    'Prodüktör',
    'Gitarist',
    'Beatmaker',
  ];

  @override
  void initState() {
    super.initState();
    _selectedPartnerId = widget.initialPartnerId;
    _referenceTrackId = widget.initialReferenceTrackId;
    if (_referenceTrackId != null) {
      _sendAsCollabRequest = true;
      _activeTab = 0;
    }
  }

  @override
  void didUpdateWidget(covariant MessagesScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.initialPartnerId != null &&
        widget.initialPartnerId != oldWidget.initialPartnerId) {
      _selectedPartnerId = widget.initialPartnerId;
      _activeTab = 0;
    }
    if (widget.initialReferenceTrackId != null &&
        widget.initialReferenceTrackId != oldWidget.initialReferenceTrackId) {
      _referenceTrackId = widget.initialReferenceTrackId;
      _sendAsCollabRequest = true;
      _activeTab = 0;
    }
  }

  @override
  void dispose() {
    _messageController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  void _openChatWith(AppUser partner) {
    setState(() {
      _selectedPartnerId = partner.id;
      _activeTab = 0;
    });
  }

  Future<void> _handleSend(AppUser partner) async {
    if (_messageController.text.trim().isEmpty) return;
    await widget.appState.sendMessage(
      receiverId: partner.id,
      content: _messageController.text,
      isCollabRequest: _sendAsCollabRequest,
      collabRole: _sendAsCollabRequest ? _selectedCollabRole : null,
      referenceTrackId: _sendAsCollabRequest ? _referenceTrackId : null,
    );
    _messageController.clear();
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final pendingCount = widget.appState.pendingFriendRequestCount;
    final friendsCount = widget.appState.friends.length;

    return Column(
      children: [
        // Top Segmented Bar for Sosyal Hub
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          decoration: BoxDecoration(
            color: EcoColors.surface.withValues(alpha: 0.6),
            border: const Border(bottom: BorderSide(color: EcoColors.border)),
          ),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 720),
              child: Container(
                height: 40,
                padding: const EdgeInsets.all(3),
                decoration: BoxDecoration(
                  color: EcoColors.bg.withValues(alpha: 0.75),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: EcoColors.border),
                ),
                child: Row(
                  children: [
                    _buildSegmentTab(
                      index: 0,
                      icon: Icons.chat_bubble_outline_rounded,
                      label: 'Sohbetler',
                    ),
                    _buildSegmentTab(
                      index: 1,
                      icon: Icons.people_outline_rounded,
                      label: 'Arkadaşlar ($friendsCount)',
                      badgeCount: pendingCount,
                    ),
                    _buildSegmentTab(
                      index: 2,
                      icon: Icons.person_search_rounded,
                      label: 'Ara & Ekle',
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),

        Expanded(
          child: _activeTab == 0
              ? _buildChatsTab(context)
              : _activeTab == 1
                  ? _buildFriendsTab(context)
                  : _buildSearchTab(context),
        ),
      ],
    );
  }

  Widget _buildSegmentTab({
    required int index,
    required IconData icon,
    required String label,
    int badgeCount = 0,
  }) {
    final isSelected = _activeTab == index;
    return Expanded(
      child: GestureDetector(
        onTap: () => setState(() => _activeTab = index),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 160),
          decoration: BoxDecoration(
            color: isSelected ? EcoColors.surfaceHover : Colors.transparent,
            borderRadius: BorderRadius.circular(9),
            border: isSelected
                ? Border.all(color: EcoColors.borderStrong, width: 0.8)
                : null,
          ),
          alignment: Alignment.center,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                icon,
                size: 15,
                color: isSelected
                    ? EcoColors.accentBright
                    : EcoColors.textMuted,
              ),
              const SizedBox(width: 6),
              Flexible(
                child: Text(
                  label,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: isSelected
                        ? EcoColors.textPrimary
                        : EcoColors.textSecondary,
                    fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                    fontSize: 12,
                  ),
                ),
              ),
              if (badgeCount > 0) ...[
                const SizedBox(width: 5),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 5.5, vertical: 1),
                  decoration: BoxDecoration(
                    color: EcoColors.rose,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    '$badgeCount',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 10,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  // ===========================================================================
  // TAB 0: SOHBETLER (ONLY FRIENDS + ACTIVE COLLAB THREADS)
  // ===========================================================================

  Widget _buildChatsTab(BuildContext context) {
    final basePartners = widget.appState.activeConversationPartners;
    final partners = List<AppUser>.from(basePartners);

    // If opened directly from a feed card / profile collab CTA, include that partner
    if (_selectedPartnerId != null &&
        !partners.any((p) => p.id == _selectedPartnerId)) {
      final directTarget = widget.appState.getUserById(_selectedPartnerId!);
      if (directTarget != null &&
          !widget.appState.isUserBlocked(directTarget.id)) {
        partners.insert(0, directTarget);
      }
    }

    if (partners.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 360),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 60,
                  height: 60,
                  decoration: BoxDecoration(
                    color: EcoColors.surface,
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(color: EcoColors.border),
                  ),
                  child: const Icon(
                    Icons.forum_outlined,
                    color: EcoColors.accentBright,
                    size: 26,
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  'Henüz sohbetin yok',
                  style: GoogleFonts.spaceGrotesk(
                    color: Colors.white,
                    fontSize: 17,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 6),
                const Text(
                  'Sohbetlerde yalnızca arkadaş eklediğin kişiler ve iş birliği başlattığın sanatçılar görünür.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: EcoColors.textSecondary,
                    fontSize: 13,
                    height: 1.45,
                  ),
                ),
                const SizedBox(height: 20),
                SizedBox(
                  height: 40,
                  child: FilledButton.icon(
                    style: FilledButton.styleFrom(
                      backgroundColor: EcoColors.accent,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(horizontal: 18),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    onPressed: () => setState(() => _activeTab = 2),
                    icon: const Icon(Icons.person_search_rounded, size: 17),
                    label: const Text(
                      'Müzisyen Ara & Arkadaş Ekle',
                      style: TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        final bool isWide = constraints.maxWidth >= 720;

        if (isWide) {
          final activePartner = partners.firstWhere(
            (u) => u.id == _selectedPartnerId,
            orElse: () => partners.first,
          );
          _selectedPartnerId = activePartner.id;

          return Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 960),
              child: Row(
                children: [
                  SizedBox(
                    width: 280,
                    child: _buildPartnerList(partners, activePartner),
                  ),
                  const VerticalDivider(width: 1, color: EcoColors.border),
                  Expanded(
                    child: _buildChatArea(
                      context: context,
                      partner: activePartner,
                      showMobileBack: false,
                    ),
                  ),
                ],
              ),
            ),
          );
        }

        // Mobile view: cleanly toggle between Friend Chat List and Active Conversation
        final selectedPartner = _selectedPartnerId == null
            ? null
            : partners.cast<AppUser?>().firstWhere(
                  (u) => u!.id == _selectedPartnerId,
                  orElse: () => null,
                );

        if (selectedPartner != null) {
          return _buildChatArea(
            context: context,
            partner: selectedPartner,
            showMobileBack: true,
          );
        }

        return _buildPartnerList(partners, null);
      },
    );
  }

  Widget _buildPartnerList(List<AppUser> partners, AppUser? activePartner) {
    final timeFmt = DateFormat('HH:mm');
    return Container(
      color: Colors.transparent,
      child: ListView.separated(
        padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 10),
        itemCount: partners.length,
        separatorBuilder: (_, __) => const SizedBox(height: 4),
        itemBuilder: (context, index) {
          final u = partners[index];
          final isSelected = activePartner?.id == u.id;
          final thread = widget.appState.messagesWithUser(u.id);
          final lastMsg = thread.isNotEmpty ? thread.last : null;
          final isFriend =
              widget.appState.friendStatusWith(u.id) == FriendStatus.friends;

          return InkWell(
            borderRadius: BorderRadius.circular(12),
            onTap: () => setState(() => _selectedPartnerId = u.id),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 140),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              decoration: BoxDecoration(
                color: isSelected
                    ? EcoColors.surfaceElevated
                    : Colors.transparent,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: isSelected ? EcoColors.borderStrong : Colors.transparent,
                ),
              ),
              child: Row(
                children: [
                  Stack(
                    children: [
                      UserAvatar(
                        user: u,
                        appState: widget.appState,
                        radius: 21,
                      ),
                      if (u.isOpenToCollab)
                        Positioned(
                          right: 0,
                          bottom: 0,
                          child: Container(
                            width: 10,
                            height: 10,
                            decoration: BoxDecoration(
                              color: EcoColors.emerald,
                              shape: BoxShape.circle,
                              border:
                                  Border.all(color: EcoColors.bg, width: 1.8),
                            ),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(width: 11),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                u.displayName,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w700,
                                  fontSize: 13.5,
                                ),
                              ),
                            ),
                            if (lastMsg != null)
                              Text(
                                timeFmt.format(lastMsg.createdAt),
                                style: const TextStyle(
                                  color: EcoColors.textMuted,
                                  fontSize: 10.5,
                                ),
                              )
                            else if (isFriend)
                              const Text(
                                'Arkadaş',
                                style: TextStyle(
                                  color: EcoColors.emerald,
                                  fontSize: 10.5,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                          ],
                        ),
                        const SizedBox(height: 2),
                        Text(
                          lastMsg?.content ??
                              (u.combinedTags.isNotEmpty
                                  ? u.combinedTags.take(2).join(' · ')
                                  : '@${u.username}'),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: EcoColors.textSecondary,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildChatArea({
    required BuildContext context,
    required AppUser partner,
    required bool showMobileBack,
  }) {
    final me = widget.appState.currentUser;
    final messages = widget.appState.messagesWithUser(partner.id);
    final refTrack = widget.appState.getTrackById(_referenceTrackId);
    final friendStatus = widget.appState.friendStatusWith(partner.id);
    final timeFmt = DateFormat('HH:mm');

    return Column(
      children: [
        // Chat Header
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          decoration: const BoxDecoration(
            color: EcoColors.surface,
            border: Border(bottom: BorderSide(color: EcoColors.border)),
          ),
          child: Row(
            children: [
              if (showMobileBack) ...[
                IconButton(
                  visualDensity: VisualDensity.compact,
                  onPressed: () => setState(() => _selectedPartnerId = null),
                  icon: const Icon(
                    Icons.arrow_back_ios_new_rounded,
                    color: Colors.white70,
                    size: 17,
                  ),
                ),
                const SizedBox(width: 4),
              ],
              GestureDetector(
                onTap: () => widget.onOpenArtistProfile(partner),
                child: UserAvatar(
                  user: partner,
                  appState: widget.appState,
                  radius: 18,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: GestureDetector(
                  onTap: () => widget.onOpenArtistProfile(partner),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        partner.displayName,
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w700,
                          fontSize: 14,
                        ),
                      ),
                      Text(
                        '@${partner.username}${partner.combinedTags.isNotEmpty ? " · ${partner.combinedTags.take(2).join(', ')}" : ""}',
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: EcoColors.textMuted,
                          fontSize: 11.5,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              if (friendStatus == FriendStatus.none)
                Padding(
                  padding: const EdgeInsets.only(right: 4),
                  child: TextButton.icon(
                    style: TextButton.styleFrom(
                      backgroundColor: EcoColors.accent.withValues(alpha: 0.14),
                      foregroundColor: EcoColors.accentBright,
                      visualDensity: VisualDensity.compact,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    onPressed: () =>
                        widget.appState.sendFriendRequest(partner.id),
                    icon: const Icon(Icons.person_add_alt_1_rounded, size: 15),
                    label: const Text(
                      'Arkadaş Ekle',
                      style:
                          TextStyle(fontSize: 11.5, fontWeight: FontWeight.w700),
                    ),
                  ),
                ),
              PopupMenuButton<String>(
                icon: const Icon(
                  Icons.more_horiz_rounded,
                  color: Colors.white54,
                  size: 20,
                ),
                color: EcoColors.surfaceElevated,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                  side: const BorderSide(color: EcoColors.borderStrong),
                ),
                onSelected: (val) async {
                  if (val == 'profile') {
                    widget.onOpenArtistProfile(partner);
                  } else if (val == 'unfriend') {
                    await widget.appState.removeOrCancelFriend(partner.id);
                    setState(() => _selectedPartnerId = null);
                  } else if (val == 'block') {
                    await widget.appState.blockUser(partner.id);
                    setState(() => _selectedPartnerId = null);
                  } else if (val == 'report') {
                    await showReportContentDialog(
                      context: context,
                      appState: widget.appState,
                      targetType: 'user',
                      targetId: partner.id,
                      targetSummary: '@${partner.username}',
                      targetOwnerId: partner.id,
                    );
                  }
                },
                itemBuilder: (_) => [
                  const PopupMenuItem(
                    value: 'profile',
                    child: Text(
                      'Odasına Git',
                      style: TextStyle(color: Colors.white, fontSize: 13),
                    ),
                  ),
                  if (friendStatus == FriendStatus.friends)
                    const PopupMenuItem(
                      value: 'unfriend',
                      child: Text(
                        'Arkadaşlıktan Çıkar',
                        style: TextStyle(color: Colors.white70, fontSize: 13),
                      ),
                    ),
                  const PopupMenuItem(
                    value: 'report',
                    child: Text(
                      'Kullanıcıyı Bildir',
                      style: TextStyle(color: Colors.white, fontSize: 13),
                    ),
                  ),
                  const PopupMenuItem(
                    value: 'block',
                    child: Text(
                      'Kullanıcıyı Engelle',
                      style: TextStyle(color: EcoColors.rose, fontSize: 13),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),

        // Messages Feed
        Expanded(
          child: messages.isEmpty
              ? Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      UserAvatar(
                        user: partner,
                        appState: widget.appState,
                        radius: 28,
                      ),
                      const SizedBox(height: 10),
                      Text(
                        partner.displayName,
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w700,
                          fontSize: 15,
                        ),
                      ),
                      const SizedBox(height: 4),
                      const Text(
                        'İlk mesajı veya iş birliği teklifini gönder.',
                        style: TextStyle(
                          color: EcoColors.textMuted,
                          fontSize: 12.5,
                        ),
                      ),
                    ],
                  ),
                )
              : ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: messages.length,
                  itemBuilder: (context, index) {
                    final msg = messages[index];
                    final isMine = msg.senderId == me?.id;
                    final linkedTrack =
                        widget.appState.getTrackById(msg.referenceTrackId);

                    return Align(
                      alignment:
                          isMine ? Alignment.centerRight : Alignment.centerLeft,
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 420),
                        child: Container(
                          margin: const EdgeInsets.only(bottom: 10),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 10,
                          ),
                          decoration: BoxDecoration(
                            gradient: msg.isCollabRequest
                                ? const LinearGradient(
                                    colors: [
                                      Color(0xFF21163A),
                                      Color(0xFF141528),
                                    ],
                                  )
                                : (isMine ? EcoColors.brandGradient : null),
                            color: msg.isCollabRequest || isMine
                                ? null
                                : EcoColors.surfaceElevated,
                            borderRadius: BorderRadius.only(
                              topLeft: const Radius.circular(16),
                              topRight: const Radius.circular(16),
                              bottomLeft: Radius.circular(isMine ? 16 : 4),
                              bottomRight: Radius.circular(isMine ? 4 : 16),
                            ),
                            border: msg.isCollabRequest
                                ? Border.all(
                                    color: EcoColors.accent
                                        .withValues(alpha: 0.55),
                                  )
                                : null,
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              if (msg.isCollabRequest) ...[
                                Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    const Icon(
                                      Icons.handshake_outlined,
                                      color: Color(0xFFD8B4FE),
                                      size: 13,
                                    ),
                                    const SizedBox(width: 5),
                                    Text(
                                      'COLLAB TEKLİFİ${msg.collabRole != null ? " · ${msg.collabRole!.toUpperCase()}" : ""}',
                                      style: const TextStyle(
                                        color: Color(0xFFD8B4FE),
                                        fontWeight: FontWeight.w800,
                                        fontSize: 10,
                                        letterSpacing: 0.4,
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 5),
                              ],
                              Text(
                                msg.content,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 13.5,
                                  height: 1.4,
                                ),
                              ),
                              if (linkedTrack != null) ...[
                                const SizedBox(height: 8),
                                GestureDetector(
                                  onTap: () => widget.appState.audioEngine
                                      .togglePlay(linkedTrack),
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 10,
                                      vertical: 6,
                                    ),
                                    decoration: BoxDecoration(
                                      color:
                                          Colors.black.withValues(alpha: 0.35),
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        const Icon(
                                          Icons.play_arrow_rounded,
                                          color: EcoColors.accentBright,
                                          size: 18,
                                        ),
                                        const SizedBox(width: 5),
                                        Flexible(
                                          child: Text(
                                            linkedTrack.title,
                                            style: const TextStyle(
                                              color: Colors.white70,
                                              fontSize: 11.5,
                                              fontWeight: FontWeight.w600,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ],
                              const SizedBox(height: 4),
                              Align(
                                alignment: Alignment.bottomRight,
                                child: Text(
                                  timeFmt.format(msg.createdAt),
                                  style: TextStyle(
                                    color: Colors.white.withValues(alpha: 0.45),
                                    fontSize: 10,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  },
                ),
        ),

        // Composer
        Container(
          padding: const EdgeInsets.fromLTRB(14, 8, 14, 12),
          decoration: const BoxDecoration(
            color: EcoColors.surface,
            border: Border(top: BorderSide(color: EcoColors.border)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  GestureDetector(
                    onTap: () => setState(
                        () => _sendAsCollabRequest = !_sendAsCollabRequest),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4.5,
                      ),
                      decoration: BoxDecoration(
                        color: _sendAsCollabRequest
                            ? EcoColors.accent.withValues(alpha: 0.18)
                            : EcoColors.surfaceElevated,
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(
                          color: _sendAsCollabRequest
                              ? EcoColors.accent
                              : EcoColors.border,
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.handshake_outlined,
                            size: 13,
                            color: _sendAsCollabRequest
                                ? EcoColors.accentBright
                                : EcoColors.textSecondary,
                          ),
                          const SizedBox(width: 5),
                          Text(
                            'Collab Teklifi',
                            style: TextStyle(
                              color: _sendAsCollabRequest
                                  ? Colors.white
                                  : EcoColors.textSecondary,
                              fontSize: 11.5,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  if (_sendAsCollabRequest) ...[
                    const SizedBox(width: 10),
                    DropdownButtonHideUnderline(
                      child: DropdownButton<String>(
                        value: _selectedCollabRole,
                        isDense: true,
                        dropdownColor: EcoColors.surfaceElevated,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                        items: AppState.availableCollabRoles
                            .map((r) => DropdownMenuItem(
                                  value: r,
                                  child: Text(r),
                                ))
                            .toList(),
                        onChanged: (val) {
                          if (val != null) {
                            setState(() => _selectedCollabRole = val);
                          }
                        },
                      ),
                    ),
                  ],
                  if (_sendAsCollabRequest && refTrack != null) ...[
                    const SizedBox(width: 8),
                    Flexible(
                      child: Text(
                        '· ${refTrack.title}',
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: EcoColors.textMuted,
                          fontSize: 11,
                        ),
                      ),
                    ),
                  ],
                ],
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _messageController,
                      style: const TextStyle(color: Colors.white, fontSize: 13.5),
                      onSubmitted: (_) => _handleSend(partner),
                      decoration: InputDecoration(
                        hintText: _sendAsCollabRequest
                            ? 'İş birliği teklifini yaz...'
                            : 'Mesaj yaz...',
                        hintStyle: const TextStyle(
                          color: EcoColors.textMuted,
                          fontSize: 13,
                        ),
                        isDense: true,
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 12,
                        ),
                        filled: true,
                        fillColor: EcoColors.bg,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: const BorderSide(color: EcoColors.border),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: const BorderSide(color: EcoColors.border),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: const BorderSide(color: EcoColors.accent),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  SizedBox(
                    height: 42,
                    child: FilledButton(
                      style: FilledButton.styleFrom(
                        backgroundColor: Colors.white,
                        foregroundColor: EcoColors.bg,
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      onPressed: () => _handleSend(partner),
                      child: const Icon(Icons.arrow_upward_rounded, size: 19),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }

  // ===========================================================================
  // TAB 1: ARKADAŞLARIM & GELEN / GİDEN İSTEKLER
  // ===========================================================================

  Widget _buildFriendsTab(BuildContext context) {
    final incoming = widget.appState.incomingFriendRequests;
    final outgoing = widget.appState.outgoingFriendRequests;
    final friends = widget.appState.friends;

    return ListView(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 18),
      children: [
        Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 620),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (incoming.isNotEmpty) ...[
                  Text(
                    'GELEN ARKADAŞLIK İSTEKLERİ (${incoming.length})',
                    style: const TextStyle(
                      color: EcoColors.accentBright,
                      fontSize: 11,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 0.9,
                    ),
                  ),
                  const SizedBox(height: 10),
                  for (final req in incoming)
                    Builder(
                      builder: (ctx) {
                        final sender =
                            widget.appState.getUserById(req.requesterId);
                        if (sender == null) return const SizedBox.shrink();
                        return _buildArtistSocialCard(
                          artist: sender,
                          trailing: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              FilledButton(
                                style: FilledButton.styleFrom(
                                  backgroundColor: EcoColors.emerald,
                                  foregroundColor: Colors.white,
                                  minimumSize: const Size(0, 32),
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 12),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                ),
                                onPressed: () => widget.appState
                                    .acceptFriendRequest(sender.id),
                                child: const Text(
                                  'Kabul Et',
                                  style: TextStyle(
                                    fontSize: 11.5,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 6),
                              IconButton(
                                tooltip: 'Reddet',
                                visualDensity: VisualDensity.compact,
                                onPressed: () => widget.appState
                                    .removeOrCancelFriend(sender.id),
                                icon: const Icon(
                                  Icons.close_rounded,
                                  color: Colors.white38,
                                  size: 18,
                                ),
                              ),
                            ],
                          ),
                        );
                      },
                    ),
                  const SizedBox(height: 22),
                ],

                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'ARKADAŞLARIM (${friends.length})',
                      style: const TextStyle(
                        color: EcoColors.textMuted,
                        fontSize: 11,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 0.9,
                      ),
                    ),
                    TextButton.icon(
                      style: TextButton.styleFrom(
                        foregroundColor: EcoColors.accentBright,
                        visualDensity: VisualDensity.compact,
                      ),
                      onPressed: () => setState(() => _activeTab = 2),
                      icon: const Icon(Icons.person_add_alt_1_rounded, size: 15),
                      label: const Text(
                        'Arkadaş Ekle',
                        style: TextStyle(
                            fontSize: 12, fontWeight: FontWeight.w600),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),

                if (friends.isEmpty)
                  Container(
                    padding: const EdgeInsets.all(28),
                    decoration: BoxDecoration(
                      color: EcoColors.surface,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: EcoColors.border),
                    ),
                    child: Column(
                      children: [
                        const Icon(
                          Icons.group_add_outlined,
                          color: EcoColors.textMuted,
                          size: 32,
                        ),
                        const SizedBox(height: 10),
                        const Text(
                          'Henüz ekli arkadaşın yok',
                          style: TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w700,
                            fontSize: 14,
                          ),
                        ),
                        const SizedBox(height: 4),
                        const Text(
                          '"Ara & Ekle" sekmesinden kullanıcı adı veya müzik türüne göre arkadaş ekleyebilirsin.',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: EcoColors.textSecondary,
                            fontSize: 12.5,
                          ),
                        ),
                      ],
                    ),
                  )
                else
                  for (final f in friends)
                    _buildArtistSocialCard(
                      artist: f,
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          FilledButton.tonalIcon(
                            style: FilledButton.styleFrom(
                              backgroundColor: Colors.white,
                              foregroundColor: EcoColors.bg,
                              minimumSize: const Size(0, 32),
                              padding:
                                  const EdgeInsets.symmetric(horizontal: 12),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(8),
                              ),
                            ),
                            onPressed: () => _openChatWith(f),
                            icon: const Icon(
                              Icons.chat_bubble_outline_rounded,
                              size: 14,
                            ),
                            label: const Text(
                              'Mesaj',
                              style: TextStyle(
                                fontSize: 11.5,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                          const SizedBox(width: 4),
                          IconButton(
                            tooltip: 'Arkadaşlıktan Çıkar',
                            visualDensity: VisualDensity.compact,
                            onPressed: () =>
                                widget.appState.removeOrCancelFriend(f.id),
                            icon: const Icon(
                              Icons.person_remove_outlined,
                              color: Colors.white38,
                              size: 17,
                            ),
                          ),
                        ],
                      ),
                    ),

                if (outgoing.isNotEmpty) ...[
                  const SizedBox(height: 22),
                  Text(
                    'GÖNDERİLEN İSTEKLER (${outgoing.length})',
                    style: const TextStyle(
                      color: EcoColors.textMuted,
                      fontSize: 11,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 0.9,
                    ),
                  ),
                  const SizedBox(height: 8),
                  for (final req in outgoing)
                    Builder(
                      builder: (ctx) {
                        final target =
                            widget.appState.getUserById(req.receiverId);
                        if (target == null) return const SizedBox.shrink();
                        return _buildArtistSocialCard(
                          artist: target,
                          trailing: OutlinedButton(
                            style: OutlinedButton.styleFrom(
                              foregroundColor: EcoColors.textSecondary,
                              side: const BorderSide(color: EcoColors.borderStrong),
                              minimumSize: const Size(0, 30),
                              padding:
                                  const EdgeInsets.symmetric(horizontal: 10),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(8),
                              ),
                            ),
                            onPressed: () =>
                                widget.appState.removeOrCancelFriend(target.id),
                            child: const Text(
                              'İptal Et',
                              style: TextStyle(fontSize: 11.5),
                            ),
                          ),
                        );
                      },
                    ),
                ],
              ],
            ),
          ),
        ),
      ],
    );
  }

  // ===========================================================================
  // TAB 2: ARA & ARKADAŞ EKLE (SEARCH ARTISTS BY @USERNAME, NAME, GENRE, ROLE)
  // ===========================================================================

  Widget _buildSearchTab(BuildContext context) {
    final results = widget.appState.searchUsers(
      _searchController.text,
      styleFilter: _searchStyleFilter,
    );

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 10),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 620),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  TextField(
                    controller: _searchController,
                    onChanged: (_) => setState(() {}),
                    style: const TextStyle(color: Colors.white, fontSize: 13.5),
                    decoration: InputDecoration(
                      hintText:
                          'Kullanıcı adı (@...), isim, tarz (Rap, Cover, Indie) veya rol ara...',
                      hintStyle: const TextStyle(
                        color: EcoColors.textMuted,
                        fontSize: 13,
                      ),
                      prefixIcon: const Icon(
                        Icons.search_rounded,
                        color: EcoColors.textSecondary,
                        size: 20,
                      ),
                      suffixIcon: _searchController.text.isNotEmpty
                          ? IconButton(
                              onPressed: () {
                                _searchController.clear();
                                setState(() {});
                              },
                              icon: const Icon(
                                Icons.close_rounded,
                                color: EcoColors.textMuted,
                                size: 18,
                              ),
                            )
                          : null,
                      filled: true,
                      fillColor: EcoColors.surface,
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 13,
                      ),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14),
                        borderSide: const BorderSide(color: EcoColors.border),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14),
                        borderSide: const BorderSide(color: EcoColors.border),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14),
                        borderSide: const BorderSide(color: EcoColors.accent),
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  SizedBox(
                    height: 32,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      itemCount: _searchFilterTags.length,
                      separatorBuilder: (_, __) => const SizedBox(width: 6),
                      itemBuilder: (ctx, i) {
                        final tag = _searchFilterTags[i];
                        final selected = _searchStyleFilter == tag;
                        return GestureDetector(
                          onTap: () =>
                              setState(() => _searchStyleFilter = tag),
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 12),
                            decoration: BoxDecoration(
                              color: selected
                                  ? Colors.white
                                  : EcoColors.surface,
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(
                                color: selected
                                    ? Colors.white
                                    : EcoColors.border,
                              ),
                            ),
                            alignment: Alignment.center,
                            child: Text(
                              tag,
                              style: TextStyle(
                                color: selected
                                    ? EcoColors.bg
                                    : EcoColors.textSecondary,
                                fontSize: 11.5,
                                fontWeight: selected
                                    ? FontWeight.w700
                                    : FontWeight.w500,
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        Expanded(
          child: results.isEmpty
              ? const Center(
                  child: Text(
                    'Aramana uygun kullanıcı bulunamadı.',
                    style: TextStyle(
                      color: EcoColors.textMuted,
                      fontSize: 13,
                    ),
                  ),
                )
              : ListView.builder(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 6,
                  ),
                  itemCount: results.length,
                  itemBuilder: (ctx, index) {
                    final artist = results[index];
                    final status = widget.appState.friendStatusWith(artist.id);
                    return Center(
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 620),
                        child: _buildArtistSocialCard(
                          artist: artist,
                          trailing: _buildFriendActionButton(artist, status),
                        ),
                      ),
                    );
                  },
                ),
        ),
      ],
    );
  }

  Widget _buildFriendActionButton(AppUser artist, FriendStatus status) {
    switch (status) {
      case FriendStatus.friends:
        return FilledButton.tonalIcon(
          style: FilledButton.styleFrom(
            backgroundColor: EcoColors.emerald.withValues(alpha: 0.16),
            foregroundColor: const Color(0xFF34D399),
            minimumSize: const Size(0, 32),
            padding: const EdgeInsets.symmetric(horizontal: 12),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(9),
            ),
          ),
          onPressed: () => _openChatWith(artist),
          icon: const Icon(Icons.chat_bubble_outline_rounded, size: 14),
          label: const Text(
            'Mesaj',
            style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w700),
          ),
        );
      case FriendStatus.outgoingPending:
        return OutlinedButton(
          style: OutlinedButton.styleFrom(
            foregroundColor: EcoColors.textSecondary,
            side: const BorderSide(color: EcoColors.borderStrong),
            minimumSize: const Size(0, 32),
            padding: const EdgeInsets.symmetric(horizontal: 11),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(9),
            ),
          ),
          onPressed: () => widget.appState.removeOrCancelFriend(artist.id),
          child: const Text(
            'İstek Gönderildi',
            style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w600),
          ),
        );
      case FriendStatus.incomingPending:
        return FilledButton(
          style: FilledButton.styleFrom(
            backgroundColor: EcoColors.emerald,
            foregroundColor: Colors.white,
            minimumSize: const Size(0, 32),
            padding: const EdgeInsets.symmetric(horizontal: 12),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(9),
            ),
          ),
          onPressed: () => widget.appState.acceptFriendRequest(artist.id),
          child: const Text(
            'Kabul Et',
            style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w700),
          ),
        );
      case FriendStatus.none:
        return FilledButton.icon(
          style: FilledButton.styleFrom(
            backgroundColor: Colors.white,
            foregroundColor: EcoColors.bg,
            minimumSize: const Size(0, 32),
            padding: const EdgeInsets.symmetric(horizontal: 12),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(9),
            ),
          ),
          onPressed: () => widget.appState.sendFriendRequest(artist.id),
          icon: const Icon(Icons.person_add_alt_1_rounded, size: 14),
          label: const Text(
            'Arkadaş Ekle',
            style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w700),
          ),
        );
    }
  }

  Widget _buildArtistSocialCard({
    required AppUser artist,
    required Widget trailing,
  }) {
    final tags = artist.combinedTags;
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: EcoColors.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: EcoColors.border),
      ),
      child: Row(
        children: [
          GestureDetector(
            onTap: () => widget.onOpenArtistProfile(artist),
            child: UserAvatar(
              user: artist,
              appState: widget.appState,
              radius: 22,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: GestureDetector(
              onTap: () => widget.onOpenArtistProfile(artist),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Flexible(
                        child: Text(
                          artist.displayName,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w700,
                            fontSize: 14,
                          ),
                        ),
                      ),
                      const SizedBox(width: 6),
                      Text(
                        '@${artist.username}',
                        style: const TextStyle(
                          color: EcoColors.textMuted,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 3),
                  Row(
                    children: [
                      if (artist.isOpenToCollab) ...[
                        const OpenToCollabBadge(compact: true),
                        const SizedBox(width: 6),
                      ],
                      Flexible(
                        child: Text(
                          tags.isNotEmpty
                              ? tags.take(3).join(' · ')
                              : '${artist.followerCount} takipçi',
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: EcoColors.textSecondary,
                            fontSize: 11.5,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(width: 8),
          trailing,
        ],
      ),
    );
  }
}
