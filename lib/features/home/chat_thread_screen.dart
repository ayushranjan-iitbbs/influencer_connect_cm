import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../profile/public_profile_screen.dart';
import '../../providers/providers.dart';

class ChatThreadScreen extends ConsumerStatefulWidget {
  final Map<String, dynamic> connection;
  const ChatThreadScreen({super.key, required this.connection});

  @override
  ConsumerState<ChatThreadScreen> createState() => _ChatThreadScreenState();
}

class _ChatThreadScreenState extends ConsumerState<ChatThreadScreen> {
  final _textCtrl = TextEditingController();
  final _scrollCtrl = ScrollController();
  bool _sending = false;

  @override
  void dispose() {
    _textCtrl.dispose();
    _scrollCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final me = ref.watch(currentUserProvider).valueOrNull;
    final myUid = me?.uid ?? ref.watch(sessionUidProvider);
    final senderDisplayName = me?.businessName.isNotEmpty == true
        ? me!.businessName
        : (me?.name ?? '');
    final connectionId = (widget.connection['id'] ?? '').toString();
    final ownerUid = (widget.connection['ownerUid'] ?? '').toString();
    final creatorUid = (widget.connection['creatorUid'] ?? '').toString();
    final iAmBrand = myUid == ownerUid;
    final otherSnapshot =
        iAmBrand ? widget.connection['creator'] : widget.connection['brand'];
    final otherSnapshotMap = Map<String, dynamic>.from(otherSnapshot ?? {});
    final snapshotUid = (otherSnapshotMap['uid'] ?? '').toString();
    final otherUid = (() {
      final topLevelUid = (iAmBrand ? creatorUid : ownerUid).trim();
      if (topLevelUid.isNotEmpty) return topLevelUid;
      return snapshotUid;
    })();
    final liveOther = otherUid.isEmpty
        ? null
        : ref.watch(userByUidProvider(otherUid)).valueOrNull;
    final other = {
      ...otherSnapshotMap,
      if (liveOther != null) ...{
        'uid': liveOther.uid,
        'name': liveOther.name,
        'photoUrl': liveOther.photoUrl,
        'bio': liveOther.bio,
        'category': liveOther.category,
        'location': liveOther.location,
        'role': liveOther.role.name,
        'businessName': liveOther.businessName,
      },
    };
    final title = (() {
      final role = (other['role'] ?? '').toString();
      if (role == 'business' || role == 'agency') {
        final biz = (other['businessName'] ?? '').toString();
        if (biz.isNotEmpty) return biz;
      }
      final name = (other['name'] ?? '').toString();
      return name.isNotEmpty ? name : 'Chat';
    })();
    final detailParts = <String>[];
    final category = (other['category'] ?? '').toString();
    final location = (other['location'] ?? '').toString();
    final bio = (other['bio'] ?? '').toString();
    final followers = (other['followers'] ?? 0);
    final engagementRate = (other['engagementRate'] ?? 0);
    final avgReach = (other['avgReach'] ?? 0);
    if (category.isNotEmpty) detailParts.add(category);
    if (location.isNotEmpty) detailParts.add(location);
    final profileDetail = detailParts.join(' • ');
    final resolvedOtherUid = (other['uid'] ?? otherUid).toString();

    final messagesAsync = ref.watch(connectionMessagesProvider(connectionId));

    return Scaffold(
      backgroundColor: AppColors.bg,
      appBar: AppBar(
        leading: const BackButton(),
        title: InkWell(
          onTap: () {
            if (resolvedOtherUid.trim().isEmpty && other.isEmpty) {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Profile data not available yet')),
              );
              return;
            }
            Navigator.of(context).push(
              MaterialPageRoute(
                builder: (_) => PublicProfileScreen(
                  userUid: resolvedOtherUid,
                  fallback: other,
                ),
              ),
            );
          },
          borderRadius: BorderRadius.circular(8),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 2),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(title,
                    style: AppText.h3.copyWith(color: AppColors.primary)),
                Text(
                  profileDetail.isEmpty
                      ? (widget.connection['campaignTitle'] ?? '').toString()
                      : profileDetail,
                  style:
                      const TextStyle(color: AppColors.textMuted, fontSize: 12),
                ),
              ],
            ),
          ),
        ),
      ),
      body: Column(
        children: [
          if (iAmBrand &&
              (bio.isNotEmpty ||
                  profileDetail.isNotEmpty ||
                  (followers is num && followers > 0) ||
                  (avgReach is num && avgReach > 0) ||
                  (engagementRate is num && engagementRate > 0)))
            Container(
              width: double.infinity,
              margin: const EdgeInsets.fromLTRB(12, 12, 12, 0),
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: AppColors.border),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (profileDetail.isNotEmpty)
                    Text(
                      profileDetail,
                      style: const TextStyle(
                        color: AppColors.textMuted,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  if (bio.isNotEmpty) ...[
                    if (profileDetail.isNotEmpty) const SizedBox(height: 6),
                    Text(
                      bio,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: AppColors.textMuted,
                        fontSize: 12,
                      ),
                    ),
                  ],
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 6,
                    children: [
                      if (followers is num && followers > 0)
                        _metaChip('${_fmt(followers)} followers'),
                      if (engagementRate is num && engagementRate > 0)
                        _metaChip('${engagementRate.toStringAsFixed(1)}% eng'),
                      if (avgReach is num && avgReach > 0)
                        _metaChip('${_fmt(avgReach)} avg reach'),
                    ],
                  ),
                ],
              ),
            ),
          Expanded(
            child: messagesAsync.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (e, _) => Center(child: Text('Failed to load chat: $e')),
              data: (messages) {
                WidgetsBinding.instance.addPostFrameCallback((_) {
                  if (_scrollCtrl.hasClients) {
                    _scrollCtrl.jumpTo(_scrollCtrl.position.maxScrollExtent);
                  }
                });
                if (messages.isEmpty) {
                  return const Center(
                    child: Text(
                      'Start the conversation',
                      style: TextStyle(color: AppColors.textMuted),
                    ),
                  );
                }
                return ListView.builder(
                  controller: _scrollCtrl,
                  padding: const EdgeInsets.fromLTRB(12, 12, 12, 8),
                  itemCount: messages.length,
                  itemBuilder: (_, i) {
                    final m = messages[i];
                    final mine =
                        (m['senderUid'] ?? '').toString() == (myUid ?? '');
                    return _bubble(
                      mine: mine,
                      text: (m['text'] ?? '').toString(),
                      time: _fmtTime(m['createdAt']),
                    );
                  },
                );
              },
            ),
          ),
          SafeArea(
            top: false,
            child: Container(
              padding: const EdgeInsets.fromLTRB(10, 8, 10, 10),
              decoration: const BoxDecoration(
                color: Colors.white,
                border: Border(top: BorderSide(color: AppColors.border)),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _textCtrl,
                      minLines: 1,
                      maxLines: 4,
                      decoration: InputDecoration(
                        hintText: 'Type a message',
                        contentPadding: const EdgeInsets.symmetric(
                            horizontal: 14, vertical: 12),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(22),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(22),
                          borderSide: const BorderSide(color: AppColors.border),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  FilledButton(
                    style: FilledButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      shape: const CircleBorder(),
                      padding: const EdgeInsets.all(12),
                    ),
                    onPressed: _sending || myUid == null
                        ? null
                        : () => _send(connectionId, myUid, senderDisplayName),
                    child: _sending
                        ? const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(
                                strokeWidth: 2.2, color: Colors.white),
                          )
                        : const Icon(Icons.send),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _metaChip(String text) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        decoration: BoxDecoration(
          color: AppColors.bg,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppColors.border),
        ),
        child: Text(
          text,
          style: const TextStyle(fontSize: 11, color: AppColors.textMuted),
        ),
      );

  String _fmt(dynamic n) {
    final v = (n is int) ? n : int.tryParse('$n') ?? 0;
    if (v >= 100000) return '${(v / 100000).toStringAsFixed(1)}L';
    if (v >= 1000) return '${(v / 1000).toStringAsFixed(1)}K';
    return '$v';
  }

  Widget _bubble(
          {required bool mine, required String text, required String time}) =>
      Align(
        alignment: mine ? Alignment.centerRight : Alignment.centerLeft,
        child: Container(
          margin: const EdgeInsets.only(bottom: 8),
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
          constraints: const BoxConstraints(maxWidth: 280),
          decoration: BoxDecoration(
            color: mine ? AppColors.primary : Colors.white,
            borderRadius: BorderRadius.circular(14),
            border: mine ? null : Border.all(color: AppColors.border),
          ),
          child: Column(
            crossAxisAlignment:
                mine ? CrossAxisAlignment.end : CrossAxisAlignment.start,
            children: [
              Text(
                text,
                style: TextStyle(
                  color: mine ? Colors.white : AppColors.textDark,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                time,
                style: TextStyle(
                  fontSize: 10,
                  color: mine ? Colors.white70 : AppColors.textMuted,
                ),
              ),
            ],
          ),
        ),
      );

  Future<void> _send(
      String connectionId, String senderUid, String? senderName) async {
    final text = _textCtrl.text.trim();
    if (text.isEmpty) return;
    setState(() => _sending = true);
    try {
      final resolvedName = (senderName ?? '').trim().isEmpty
          ? 'User'
          : (senderName ?? '').trim();
      await ref.read(firestoreServiceProvider).sendConnectionMessage(
            connectionId: connectionId,
            senderUid: senderUid,
            senderName: resolvedName,
            text: text,
          );
      _textCtrl.clear();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Send failed: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  String _fmtTime(dynamic ts) {
    final d = (ts is Timestamp) ? ts.toDate() : null;
    if (d == null) return 'Now';
    String two(int n) => n.toString().padLeft(2, '0');
    return '${two(d.hour)}:${two(d.minute)}';
  }
}
