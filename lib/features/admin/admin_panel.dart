import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/utils/formatters.dart';
import '../../core/constants/app_enums.dart';
import '../../data/models/hero_banner.dart';
import '../../data/models/inpass_plan.dart';
import '../../providers/providers.dart';

// Slightly smaller corners across the panel.
const double _r = 12;

class AdminPanel extends ConsumerWidget {
  const AdminPanel({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isAdmin = ref.watch(isAdminProvider);
    if (!isAdmin)
      return const Scaffold(body: Center(child: Text('Admins only.')));
    return DefaultTabController(
      length: 10,
      child: Scaffold(
        backgroundColor: AppColors.bg,
        appBar: AppBar(
          leading: const BackButton(),
          title: Text('Admin Panel',
              style: AppText.h2.copyWith(color: AppColors.primary)),
          bottom: const TabBar(
            isScrollable: true,
            labelColor: AppColors.primary,
            unselectedLabelColor: AppColors.textMuted,
            indicatorColor: AppColors.primary,
            tabs: [
              Tab(text: 'Banners'),
              Tab(text: 'Tips'),
              Tab(text: 'Inhacks'),
              Tab(text: 'Audio'),
              Tab(text: 'Promo'),
              Tab(text: 'Tutorial'),
              Tab(text: 'Notify'),
              Tab(text: 'inPass'),
              Tab(text: 'Card BGs'),
              Tab(text: 'Revenue'),
            ],
          ),
        ),
        body: const TabBarView(children: [
          _BannersTab(),
          _TipsTab(section: 'tips'),
          _TipsTab(section: 'inhacks'),
          _AudioTab(),
          _PromoTab(),
          _TutorialTab(),
          _AdminNotificationsTab(),
          _PlansTab(),
          _CardBgTab(),
          _RevenueTab(),
        ]),
      ),
    );
  }
}

// ============================ BANNERS ============================
class _BannersTab extends ConsumerWidget {
  const _BannersTab();
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final banners = ref.watch(allHeroBannersProvider);
    final fs = ref.read(firestoreServiceProvider);
    return _ListScaffold(
      addLabel: 'Add banner',
      onAdd: () => _edit(context, fs, null),
      child: banners.maybeWhen(
        data: (list) => list.isEmpty
            ? const _Empty('No banners yet')
            : ListView(padding: const EdgeInsets.all(12), children: [
                for (final b in list)
                  _Row(
                    leading: b.image.isEmpty
                        ? const Icon(Icons.image, color: AppColors.primary)
                        : ClipRRect(
                            borderRadius: BorderRadius.circular(6),
                            child: Image.network(b.image,
                                width: 54,
                                height: 40,
                                fit: BoxFit.cover,
                                errorBuilder: (_, __, ___) =>
                                    const Icon(Icons.broken_image))),
                    title: b.title.isEmpty ? '(no title)' : b.title,
                    subtitle:
                        'order ${b.order} • ${b.active ? "active" : "hidden"}',
                    onEdit: () => _edit(context, fs, b),
                    onDelete: () => _confirmDelete(
                        context, () => fs.deleteDoc('hero_banners', b.id)),
                  ),
              ]),
        orElse: () => const _Loading(),
      ),
    );
  }

  void _edit(BuildContext context, fs, HeroBanner? b) {
    final img = TextEditingController(text: b?.image ?? '');
    final title = TextEditingController(text: b?.title ?? '');
    final sub = TextEditingController(text: b?.subtitle ?? '');
    final order = TextEditingController(text: (b?.order ?? 0).toString());
    var active = b?.active ?? true;
    _editorSheet(
      context,
      title: b == null ? 'Add Hero Banner' : 'Edit Hero Banner',
      fieldsBuilder: (setSheet) => [
        _tf(img, 'Image URL'),
        _tf(title, 'Title'),
        _tf(sub, 'Subtitle'),
        _tf(order, 'Order (0,1,2..)', number: true),
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          title: const Text('Active (visible in app)'),
          value: active,
          activeColor: AppColors.primary,
          onChanged: (v) => setSheet(() => active = v),
        ),
      ],
      onSave: () => fs.addDoc(
          'hero_banners',
          {
            'image': img.text.trim(),
            'title': title.text.trim(),
            'subtitle': sub.text.trim(),
            'deeplink': null,
            'order': int.tryParse(order.text) ?? 0,
            'active': active,
          },
          id: b?.id),
    );
  }
}

// ============================ TIPS / INHACKS ============================
class _TipsTab extends ConsumerWidget {
  final String section;
  const _TipsTab({required this.section});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tips = ref.watch(tipsProvider(section));
    final fs = ref.read(firestoreServiceProvider);
    final label = section == 'tips' ? 'Tip' : 'Inhack';
    return _ListScaffold(
      addLabel: 'Add $label',
      onAdd: () => _edit(context, fs, null),
      child: tips.maybeWhen(
        data: (list) => list.isEmpty
            ? _Empty('No $section yet')
            : ListView(padding: const EdgeInsets.all(12), children: [
                for (final t in list)
                  _Row(
                    leading: t.thumbnail.isEmpty
                        ? const Icon(Icons.tips_and_updates,
                            color: AppColors.primary)
                        : ClipRRect(
                            borderRadius: BorderRadius.circular(6),
                            child: Image.network(t.thumbnail,
                                width: 54,
                                height: 40,
                                fit: BoxFit.cover,
                                errorBuilder: (_, __, ___) =>
                                    const Icon(Icons.broken_image))),
                    title: t.title,
                    subtitle: t.videoUrl.isEmpty ? 'no video' : t.videoUrl,
                    onEdit: () => _edit(context, fs, t),
                    onDelete: () => _confirmDelete(
                        context, () => fs.deleteDoc('tips', t.id)),
                  ),
              ]),
        orElse: () => const _Loading(),
      ),
    );
  }

  void _edit(BuildContext context, fs, dynamic t) {
    final title = TextEditingController(text: t?.title ?? '');
    final thumb = TextEditingController(text: t?.thumbnail ?? '');
    final video = TextEditingController(text: t?.videoUrl ?? '');
    final content = TextEditingController(text: t?.content ?? '');
    final isInhack = section == 'inhacks';
    _editorSheet(
      context,
      title: t == null ? 'Add ${isInhack ? "Inhack" : "Tip"}' : 'Edit',
      fieldsBuilder: (_) => [
        _tf(title, 'Title'),
        _tf(thumb, 'Thumbnail URL'),
        // Inhacks are blog posts -> content is the main body.
        _tf(content, isInhack ? 'Content (blog body)' : 'Content (optional)',
            maxLines: 8),
        Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: Text(
            'Tip: use ## for headings, **bold** for emphasis, and - for bullet points.',
            style: TextStyle(color: AppColors.textMuted, fontSize: 12),
          ),
        ),
        _tf(video, 'Video URL (optional)'),
      ],
      onSave: () => fs.addDoc(
          'tips',
          {
            'title': title.text.trim(),
            'thumbnail': thumb.text.trim(),
            'content': content.text.trim(),
            'videoUrl': video.text.trim(),
            'section': section,
          },
          id: t?.id),
    );
  }
}

// ============================ TRENDING AUDIO ============================
class _AudioTab extends ConsumerWidget {
  const _AudioTab();
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final audio = ref.watch(trendingAudioProvider);
    final fs = ref.read(firestoreServiceProvider);
    return _ListScaffold(
      addLabel: 'Add audio',
      onAdd: () => _edit(context, fs, null),
      child: audio.maybeWhen(
        data: (list) => list.isEmpty
            ? const _Empty('No audio yet')
            : ListView(padding: const EdgeInsets.all(12), children: [
                for (final a in list)
                  _Row(
                    leading: a.cover.isEmpty
                        ? const Icon(Icons.music_note, color: AppColors.primary)
                        : ClipRRect(
                            borderRadius: BorderRadius.circular(6),
                            child: Image.network(a.cover,
                                width: 44,
                                height: 44,
                                fit: BoxFit.cover,
                                errorBuilder: (_, __, ___) =>
                                    const Icon(Icons.music_note))),
                    title: a.title,
                    subtitle: a.audioUrl.isEmpty ? 'no link set' : a.audioUrl,
                    onEdit: () => _edit(context, fs, a),
                    onDelete: () => _confirmDelete(
                        context, () => fs.deleteDoc('trending_audio', a.id)),
                  ),
              ]),
        orElse: () => const _Loading(),
      ),
    );
  }

  void _edit(BuildContext context, fs, dynamic a) {
    final title = TextEditingController(text: a?.title ?? '');
    final cover = TextEditingController(text: a?.cover ?? '');
    final link = TextEditingController(text: a?.audioUrl ?? '');
    _editorSheet(
      context,
      title: a == null ? 'Add Trending Audio' : 'Edit Audio',
      fieldsBuilder: (_) => [
        _tf(title, 'Title'),
        _tf(cover, 'Cover URL'),
        _tf(link, 'Instagram audio link (opens on tap)'),
      ],
      onSave: () => fs.addDoc(
          'trending_audio',
          {
            'title': title.text.trim(),
            'cover': cover.text.trim(),
            'audioUrl': link.text.trim()
          },
          id: a?.id),
    );
  }
}

// ============================ PROMO BANNER ============================
class _PromoTab extends ConsumerWidget {
  const _PromoTab();
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final banner = ref.watch(promoBannerProvider);
    final fs = ref.read(firestoreServiceProvider);
    return banner.maybeWhen(
      data: (b) => _ListScaffold(
        addLabel: 'Set promo banner',
        onAdd: () => _editPromo(context, fs, b),
        child: b == null || b.image.isEmpty
            ? const _Empty('No promo banner set')
            : ListView(padding: const EdgeInsets.all(12), children: [
                _Row(
                  leading: ClipRRect(
                    borderRadius: BorderRadius.circular(6),
                    child: Image.network(b.image,
                        width: 54,
                        height: 40,
                        fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) => const Icon(Icons.image)),
                  ),
                  title: 'Promo Banner',
                  subtitle: b.active ? 'Active' : 'Inactive',
                  onEdit: () => _editPromo(context, fs, b),
                  onDelete: () {
                    fs.savePromoBanner(PromoBanner(
                        id: 'promo_banner', image: '', active: false));
                    ScaffoldMessenger.of(context)
                      ..hideCurrentSnackBar()
                      ..showSnackBar(const SnackBar(
                          content: Text('Promo banner removed')));
                  },
                ),
              ]),
      ),
      orElse: () => const _Loading(),
    );
  }

  void _editPromo(BuildContext context, fs, PromoBanner? b) {
    final image = TextEditingController(text: b?.image ?? '');
    final active = ValueNotifier(b?.active ?? true);
    _editorSheet(
      context,
      title: 'Edit Promo Banner',
      fieldsBuilder: (_) => [
        _tf(image, 'Image URL'),
        Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: ValueListenableBuilder<bool>(
            valueListenable: active,
            builder: (_, val, __) => CheckboxListTile(
              title: const Text('Active (visible in app)'),
              value: val,
              onChanged: (v) => active.value = v ?? false,
            ),
          ),
        ),
      ],
      onSave: () => fs.savePromoBanner(PromoBanner(
          id: 'promo_banner', image: image.text.trim(), active: active.value)),
    );
  }
}

// ============================ TUTORIAL VIDEO ============================
class _TutorialTab extends ConsumerWidget {
  const _TutorialTab();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final fs = ref.read(firestoreServiceProvider);
    final async = ref.watch(tutorialVideoProvider);
    return async.maybeWhen(
      data: (d) {
        final title = (d?['title'] ?? 'Tutorial Video').toString();
        final url = (d?['url'] ?? '').toString();
        final active = (d?['active'] ?? false) == true;
        return _ListScaffold(
          addLabel: 'Set tutorial video',
          onAdd: () => _editTutorial(context, fs, d),
          child: (url.isEmpty)
              ? const _Empty('No tutorial video configured')
              : ListView(
                  padding: const EdgeInsets.all(12),
                  children: [
                    _Row(
                      leading: const Icon(Icons.play_circle_fill,
                          color: AppColors.primary),
                      title: title,
                      subtitle: '${active ? "Active" : "Inactive"} • $url',
                      onEdit: () => _editTutorial(context, fs, d),
                      onDelete: () async {
                        await fs.saveTutorialVideo({
                          'title': '',
                          'description': '',
                          'url': '',
                          'active': false
                        });
                        if (context.mounted)
                          _toast(context, 'Tutorial removed');
                      },
                    ),
                  ],
                ),
        );
      },
      orElse: () => const _Loading(),
    );
  }

  void _editTutorial(
      BuildContext context, dynamic fs, Map<String, dynamic>? current) {
    final title =
        TextEditingController(text: (current?['title'] ?? '').toString());
    final description =
        TextEditingController(text: (current?['description'] ?? '').toString());
    final url = TextEditingController(text: (current?['url'] ?? '').toString());
    var active = (current?['active'] ?? true) == true;

    _editorSheet(
      context,
      title: 'Tutorial Video',
      fieldsBuilder: (setSheet) => [
        _tf(title, 'Title'),
        _tf(description, 'Description', maxLines: 3),
        _tf(url, 'Video URL (YouTube/Drive/etc)'),
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          title: const Text('Active (visible to users)'),
          value: active,
          onChanged: (v) => setSheet(() => active = v),
        ),
      ],
      onSave: () => fs.saveTutorialVideo({
        'title': title.text.trim(),
        'description': description.text.trim(),
        'url': url.text.trim(),
        'active': active,
      }),
    );
  }
}

// ============================ ADMIN NOTIFICATIONS ============================
class _AdminNotificationsTab extends ConsumerWidget {
  const _AdminNotificationsTab();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final fs = ref.read(firestoreServiceProvider);
    final async = ref.watch(notificationsProvider);
    return _ListScaffold(
      addLabel: 'Publish notification',
      onAdd: () => _publish(context, fs),
      child: async.maybeWhen(
        data: (list) => list.isEmpty
            ? const _Empty('No notifications published yet')
            : ListView(
                padding: const EdgeInsets.all(12),
                children: [
                  for (final n in list)
                    _Row(
                      leading: const Icon(Icons.notifications_active,
                          color: AppColors.primary),
                      title: (n['title'] ?? 'Notification').toString(),
                      subtitle: (n['body'] ?? '').toString(),
                      onEdit: () => _publish(context, fs, current: n),
                      onDelete: () => _confirmDelete(
                        context,
                        () => fs.deleteDoc(
                            'notifications', (n['id'] ?? '').toString()),
                      ),
                    ),
                ],
              ),
        orElse: () => const _Loading(),
      ),
    );
  }

  void _publish(BuildContext context, dynamic fs,
      {Map<String, dynamic>? current}) {
    final title =
        TextEditingController(text: (current?['title'] ?? '').toString());
    final body =
        TextEditingController(text: (current?['body'] ?? '').toString());
    final editingId = (current?['id'] ?? '').toString();

    _editorSheet(
      context,
      title: editingId.isEmpty ? 'Publish Notification' : 'Edit Notification',
      fieldsBuilder: (_) => [
        _tf(title, 'Title'),
        _tf(body, 'Message', maxLines: 5),
      ],
      onSave: () async {
        if (editingId.isEmpty) {
          await fs.publishNotification(
              title: title.text.trim(), body: body.text.trim());
        } else {
          await fs.updateDoc('notifications', editingId, {
            'title': title.text.trim(),
            'body': body.text.trim(),
            'createdAt': FieldValue.serverTimestamp(),
          });
        }
      },
    );
  }
}

// ============================ inPASS PLANS ============================
class _PlansTab extends ConsumerWidget {
  const _PlansTab();
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final plans = ref.watch(inPassPlansProvider);
    final seed = ref.read(seedServiceProvider);
    final fs = ref.read(firestoreServiceProvider);
    return _ListScaffold(
      addLabel: 'Add / edit a plan',
      onAdd: () => _openPlanEditor(context, fs, null),
      secondaryLabel: 'Load default Lite + Pro',
      onSecondary: () async {
        try {
          await seed.seedInPassOnly();
          _toast(context, 'Default Lite + Pro added ✓');
        } catch (e) {
          _toast(context, 'Failed: $e');
        }
      },
      child: plans.maybeWhen(
        data: (list) => list.isEmpty
            ? const _Empty('No plans. Use the buttons below to add.')
            : ListView(padding: const EdgeInsets.all(12), children: [
                for (final p in list)
                  _Row(
                    leading: Icon(
                        p.tier == InPassTier.pro
                            ? Icons.workspace_premium
                            : Icons.star,
                        color: AppColors.primary),
                    title:
                        '${p.title} — ${p.price == 0 ? "Free" : Money.inr(p.price)}/${p.period}',
                    subtitle:
                        '${p.features.length} features • ${p.highlights.length} highlights'
                        '${p.badge != null && p.badge!.isNotEmpty ? " • ${p.badge}" : ""}',
                    onEdit: () => _openPlanEditor(context, fs, p),
                    onDelete: () => _confirmDelete(context,
                        () => fs.deleteDoc('inpass_plans', p.tier.name)),
                  ),
              ]),
        orElse: () => const _Loading(),
      ),
    );
  }
}

void _openPlanEditor(BuildContext context, fs, InPassPlan? plan) {
  showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.white,
    shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(13))),
    builder: (_) => _PlanEditor(fs: fs, plan: plan),
  );
}

class _PlanEditor extends StatefulWidget {
  final dynamic fs;
  final InPassPlan? plan;
  const _PlanEditor({required this.fs, required this.plan});
  @override
  State<_PlanEditor> createState() => _PlanEditorState();
}

class _PlanEditorState extends State<_PlanEditor> {
  late InPassTier _tier;
  late TextEditingController _title,
      _price,
      _strike,
      _period,
      _badge,
      _highlights;
  late List<Map<String, dynamic>> _features; // {label, included}
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    final p = widget.plan;
    _tier = p?.tier ?? InPassTier.pro;
    _title = TextEditingController(text: p?.title ?? '');
    _price = TextEditingController(text: (p?.price ?? 0).toString());
    _strike = TextEditingController(text: (p?.strikePrice ?? '').toString());
    _period = TextEditingController(text: p?.period ?? 'month');
    _badge = TextEditingController(text: p?.badge ?? '');
    _highlights =
        TextEditingController(text: (p?.highlights ?? const []).join(', '));
    _features = (p?.features ?? const [])
        .map((f) => {'label': f.label, 'included': f.included})
        .toList();
    if (_features.isEmpty)
      _features = [
        {'label': '', 'included': true}
      ];
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding:
          EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
          child: Row(children: [
            Text(widget.plan == null ? 'Add Plan' : 'Edit Plan',
                style: AppText.h2),
            const Spacer(),
            IconButton(
                onPressed: () => Navigator.pop(context),
                icon: const Icon(Icons.close)),
          ]),
        ),
        Flexible(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
            child:
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                const Text('Tier:  '),
                ChoiceChip(
                    label: const Text('Lite'),
                    selected: _tier == InPassTier.lite,
                    onSelected: (_) => setState(() => _tier = InPassTier.lite)),
                const SizedBox(width: 8),
                ChoiceChip(
                    label: const Text('Pro'),
                    selected: _tier == InPassTier.pro,
                    onSelected: (_) => setState(() => _tier = InPassTier.pro)),
              ]),
              const SizedBox(height: 12),
              _tf(_title, 'Title (e.g. inPass Pro)'),
              _tf(_price, 'Price ₹ (0 for free)', number: true),
              _tf(_strike, 'Strike price ₹ (optional)', number: true),
              _tf(_period, "Period ('month' / 'year')"),
              _tf(_badge, "Badge (optional, e.g. 'Best Value')"),
              _tf(_highlights, 'Highlights (comma separated)'),
              const SizedBox(height: 8),
              Row(children: [
                Text('Features', style: AppText.h3),
                const Spacer(),
                TextButton.icon(
                  onPressed: () => setState(
                      () => _features.add({'label': '', 'included': true})),
                  icon: const Icon(Icons.add, size: 18),
                  label: const Text('Add feature'),
                ),
              ]),
              for (int i = 0; i < _features.length; i++)
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Row(children: [
                    Expanded(
                      child: TextField(
                        controller: TextEditingController(
                            text: _features[i]['label'])
                          ..selection = TextSelection.collapsed(
                              offset: (_features[i]['label'] as String).length),
                        onChanged: (v) => _features[i]['label'] = v,
                        decoration: InputDecoration(
                            labelText: 'Feature ${i + 1}',
                            isDense: true,
                            border: const OutlineInputBorder()),
                      ),
                    ),
                    IconButton(
                      tooltip: _features[i]['included'] == true
                          ? 'Included'
                          : 'Not included',
                      icon: Icon(
                          _features[i]['included'] == true
                              ? Icons.check_circle
                              : Icons.remove_circle_outline,
                          color: _features[i]['included'] == true
                              ? AppColors.success
                              : AppColors.textMuted),
                      onPressed: () => setState(() => _features[i]['included'] =
                          !(_features[i]['included'] as bool)),
                    ),
                    IconButton(
                      icon: const Icon(Icons.delete_outline,
                          color: AppColors.danger),
                      onPressed: () => setState(() => _features.removeAt(i)),
                    ),
                  ]),
                ),
            ]),
          ),
        ),
        _SaveFooter(
          saving: _saving,
          onSave: () async {
            if (_title.text.trim().isEmpty) {
              _toast(context, 'Title is required');
              return;
            }
            setState(() => _saving = true);
            try {
              final strike = int.tryParse(_strike.text.trim());
              await widget.fs.addDoc(
                  'inpass_plans',
                  {
                    'tier': _tier == InPassTier.pro ? 'pro' : 'lite',
                    'title': _title.text.trim(),
                    'price': int.tryParse(_price.text.trim()) ?? 0,
                    'period': _period.text.trim().isEmpty
                        ? 'month'
                        : _period.text.trim(),
                    'strikePrice': strike,
                    'badge':
                        _badge.text.trim().isEmpty ? null : _badge.text.trim(),
                    'highlights': _highlights.text
                        .split(',')
                        .map((e) => e.trim())
                        .where((e) => e.isNotEmpty)
                        .toList(),
                    'features': _features
                        .where((f) => (f['label'] as String).trim().isNotEmpty)
                        .map((f) => {
                              'label': (f['label'] as String).trim(),
                              'included': f['included'],
                              'subLabel': null,
                              'tag': null
                            })
                        .toList(),
                  },
                  id: _tier.name);
              if (mounted) {
                Navigator.pop(context);
                _toast(context, 'Plan saved ✓');
              }
            } catch (e) {
              setState(() => _saving = false);
              _toast(context, 'Save failed: $e');
            }
          },
        ),
      ]),
    );
  }
}

// ============================ CARD BACKGROUNDS ============================
class _CardBgTab extends ConsumerStatefulWidget {
  const _CardBgTab();
  @override
  ConsumerState<_CardBgTab> createState() => _CardBgTabState();
}

class _CardBgTabState extends ConsumerState<_CardBgTab> {
  final _autoDm = TextEditingController();
  final _influence = TextEditingController();
  final _refer = TextEditingController();
  bool _init = false, _saving = false;

  @override
  Widget build(BuildContext context) {
    final cfg = ref.watch(uiConfigProvider).valueOrNull;
    if (cfg != null && !_init) {
      _autoDm.text = cfg.autoDmBg;
      _influence.text = cfg.influenceBg;
      _refer.text = cfg.referBg;
      _init = true;
    }
    final fs = ref.read(firestoreServiceProvider);
    return Column(children: [
      Expanded(
        child: ListView(padding: const EdgeInsets.all(20), children: [
          Text('Background image URLs for the home quick-action cards.',
              style: AppText.muted),
          const SizedBox(height: 16),
          _tf(_autoDm, 'Automate DMs background URL'),
          _tf(_influence, 'Check Influence background URL'),
          _tf(_refer, 'Refer & Earn background URL'),
        ]),
      ),
      _SaveFooter(
        saving: _saving,
        label: 'Save backgrounds',
        onSave: () async {
          setState(() => _saving = true);
          try {
            await fs.saveUiConfig(UiConfig(
                autoDmBg: _autoDm.text.trim(),
                influenceBg: _influence.text.trim(),
                referBg: _refer.text.trim()));
            _toast(context, 'Saved ✓');
          } catch (e) {
            _toast(context, 'Save failed: $e');
          }
          if (mounted) setState(() => _saving = false);
        },
      ),
    ]);
  }
}

// ============================ REVENUE ============================
class _RevenueTab extends ConsumerWidget {
  const _RevenueTab();
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final purchases = ref.watch(purchasesProvider);
    return purchases.maybeWhen(
      data: (list) {
        final now = DateTime.now();
        final monthStart = DateTime(now.year, now.month, 1);
        final dayStart = DateTime(now.year, now.month, now.day);

        int total = 0, month = 0, today = 0;
        final byPlan = <String, List<int>>{}; // plan -> [count, amount]
        for (final p in list) {
          final amt = (p['amount'] ?? 0) as int;
          final at = (p['at'] as Timestamp?)?.toDate();
          total += amt;
          if (at != null && at.isAfter(monthStart)) month += amt;
          if (at != null && at.isAfter(dayStart)) today += amt;
          final plan = (p['plan'] ?? 'inPass').toString();
          byPlan.putIfAbsent(plan, () => [0, 0]);
          byPlan[plan]![0] += 1;
          byPlan[plan]![1] += amt;
        }
        final avg = list.isEmpty ? 0 : (total / list.length).round();
        final maxPlan =
            byPlan.values.fold<int>(1, (m, v) => v[1] > m ? v[1] : m);

        return ListView(padding: const EdgeInsets.all(16), children: [
          // Total
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
                gradient: AppColors.primaryGradient,
                borderRadius: BorderRadius.circular(_r + 2)),
            child: Column(children: [
              const Text('Total Revenue (all time)',
                  style: TextStyle(color: Colors.white70)),
              const SizedBox(height: 6),
              Text(Money.inr(total),
                  style: const TextStyle(
                      color: Colors.white,
                      fontSize: 34,
                      fontWeight: FontWeight.w900)),
              const SizedBox(height: 4),
              Text('${list.length} purchases',
                  style: const TextStyle(color: Colors.white70)),
            ]),
          ),
          const SizedBox(height: 12),
          // Stat row
          Row(children: [
            _stat('This month', Money.inr(month)),
            const SizedBox(width: 10),
            _stat('Today', Money.inr(today)),
            const SizedBox(width: 10),
            _stat('Avg order', Money.inr(avg)),
          ]),
          const SizedBox(height: 20),

          // Breakdown by plan
          Text('Revenue by plan', style: AppText.h3),
          const SizedBox(height: 10),
          if (byPlan.isEmpty)
            const _Empty('No sales yet')
          else
            ...byPlan.entries.map((e) => Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(children: [
                          Expanded(child: Text(e.key, style: AppText.label)),
                          Text('${e.value[0]} sales • ${Money.inr(e.value[1])}',
                              style: AppText.muted.copyWith(fontSize: 12)),
                        ]),
                        const SizedBox(height: 6),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(6),
                          child: LinearProgressIndicator(
                            value: (e.value[1] / maxPlan).clamp(0.0, 1.0),
                            minHeight: 8,
                            backgroundColor: AppColors.border,
                            valueColor:
                                const AlwaysStoppedAnimation(AppColors.primary),
                          ),
                        ),
                      ]),
                )),

          const SizedBox(height: 16),
          Text('Recent transactions', style: AppText.h3),
          const SizedBox(height: 8),
          if (list.isEmpty)
            const _Empty('No purchases yet')
          else
            ...list.map((p) {
              final at = (p['at'] as Timestamp?)?.toDate();
              return Container(
                margin: const EdgeInsets.only(bottom: 8),
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(_r),
                    border: Border.all(color: AppColors.border)),
                child: Row(children: [
                  const CircleAvatar(
                      radius: 16,
                      backgroundColor: AppColors.primarySoft,
                      child: Icon(Icons.payments,
                          size: 16, color: AppColors.primary)),
                  const SizedBox(width: 10),
                  Expanded(
                      child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                        Text(
                            '${p['plan'] ?? "inPass"} — ${Money.inr((p['amount'] ?? 0) as int)}',
                            style: AppText.label),
                        Text(
                            '${(p['uid'] ?? '').toString()}${at != null ? "  •  ${_dt(at)}" : ""}',
                            style: AppText.muted.copyWith(fontSize: 11),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis),
                      ])),
                  if ((p['paymentId'] ?? '').toString().isNotEmpty)
                    const Icon(Icons.verified,
                        color: AppColors.success, size: 16),
                ]),
              );
            }),
        ]);
      },
      orElse: () => const _Loading(),
    );
  }

  Widget _stat(String label, String value) => Expanded(
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 10),
          decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(_r),
              border: Border.all(color: AppColors.border)),
          child: Column(children: [
            Text(value, style: AppText.h3.copyWith(fontSize: 16)),
            const SizedBox(height: 2),
            Text(label, style: AppText.muted.copyWith(fontSize: 11)),
          ]),
        ),
      );

  String _dt(DateTime d) {
    String two(int n) => n.toString().padLeft(2, '0');
    final h = d.hour % 12 == 0 ? 12 : d.hour % 12;
    final ap = d.hour < 12 ? 'AM' : 'PM';
    return '${two(d.day)}/${two(d.month)}/${d.year}  ${two(h)}:${two(d.minute)} $ap';
  }
}

// ============================ shared widgets ============================
class _ListScaffold extends StatelessWidget {
  final Widget child;
  final VoidCallback onAdd;
  final String addLabel;
  final String? secondaryLabel;
  final VoidCallback? onSecondary;
  const _ListScaffold({
    required this.child,
    required this.onAdd,
    this.addLabel = 'Add',
    this.secondaryLabel,
    this.onSecondary,
  });
  @override
  Widget build(BuildContext context) => Column(children: [
        Expanded(child: child),
        SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Row(children: [
              if (secondaryLabel != null) ...[
                Expanded(
                  child: OutlinedButton(
                    style: OutlinedButton.styleFrom(
                      minimumSize: const Size.fromHeight(48),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(_r)),
                    ),
                    onPressed: onSecondary,
                    child: Text(secondaryLabel!, textAlign: TextAlign.center),
                  ),
                ),
                const SizedBox(width: 10),
              ],
              Expanded(
                child: FilledButton.icon(
                  style: FilledButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    minimumSize: const Size.fromHeight(48),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(_r)),
                  ),
                  onPressed: onAdd,
                  icon: const Icon(Icons.add),
                  label: Text(addLabel),
                ),
              ),
            ]),
          ),
        ),
      ]);
}

class _Row extends StatelessWidget {
  final Widget leading;
  final String title;
  final String subtitle;
  final VoidCallback onEdit;
  final VoidCallback onDelete;
  const _Row(
      {required this.leading,
      required this.title,
      required this.subtitle,
      required this.onEdit,
      required this.onDelete});
  @override
  Widget build(BuildContext context) => Container(
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(_r),
            border: Border.all(color: AppColors.border)),
        child: Row(children: [
          SizedBox(width: 54, child: Center(child: leading)),
          const SizedBox(width: 10),
          Expanded(
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                Text(title,
                    style: AppText.label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis),
                Text(subtitle,
                    style: AppText.muted.copyWith(fontSize: 12),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis),
              ])),
          IconButton(
              onPressed: onEdit,
              icon: const Icon(Icons.edit, color: AppColors.primary, size: 20)),
          IconButton(
              onPressed: onDelete,
              icon: const Icon(Icons.delete_outline,
                  color: AppColors.danger, size: 20)),
        ]),
      );
}

class _Empty extends StatelessWidget {
  final String text;
  const _Empty(this.text);
  @override
  Widget build(BuildContext context) => Center(
      child: Padding(
          padding: const EdgeInsets.all(24),
          child: Text(text,
              textAlign: TextAlign.center,
              style: const TextStyle(color: AppColors.textMuted))));
}

class _Loading extends StatelessWidget {
  const _Loading();
  @override
  Widget build(BuildContext context) =>
      const Center(child: CircularProgressIndicator());
}

class _SaveFooter extends StatelessWidget {
  final bool saving;
  final Future<void> Function() onSave;
  final String label;
  const _SaveFooter(
      {required this.saving, required this.onSave, this.label = 'Save'});
  @override
  Widget build(BuildContext context) => SafeArea(
        top: false,
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
          decoration: BoxDecoration(color: Colors.white, boxShadow: [
            BoxShadow(
                color: Colors.black.withOpacity(0.06),
                blurRadius: 12,
                offset: const Offset(0, -2)),
          ]),
          child: FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.primary,
              minimumSize: const Size.fromHeight(50),
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(_r)),
            ),
            onPressed: saving ? null : onSave,
            child: saving
                ? const SizedBox(
                    height: 20,
                    width: 20,
                    child: CircularProgressIndicator(
                        strokeWidth: 2.4, color: Colors.white))
                : Text(label),
          ),
        ),
      );
}

/// Reusable editor bottom sheet with the Save button pinned in a fixed footer
/// (always tappable, even with the keyboard open) + success/error feedback.
void _editorSheet(
  BuildContext context, {
  required String title,
  required List<Widget> Function(void Function(void Function()) setSheet)
      fieldsBuilder,
  required Future<void> Function() onSave,
}) {
  showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.white,
    shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(13))),
    builder: (ctx) {
      bool saving = false;
      return StatefulBuilder(
        builder: (ctx, setSheet) => Padding(
          padding:
              EdgeInsets.only(bottom: MediaQuery.of(ctx).viewInsets.bottom),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 12, 8),
              child: Row(children: [
                Text(title, style: AppText.h2),
                const Spacer(),
                IconButton(
                    onPressed: () => Navigator.pop(ctx),
                    icon: const Icon(Icons.close)),
              ]),
            ),
            Flexible(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: fieldsBuilder(setSheet)),
              ),
            ),
            _SaveFooter(
              saving: saving,
              onSave: () async {
                setSheet(() => saving = true);
                try {
                  await onSave();
                  if (ctx.mounted) {
                    Navigator.pop(ctx);
                    _toast(context, 'Saved ✓');
                  }
                } catch (e) {
                  setSheet(() => saving = false);
                  _toast(context, 'Save failed: $e');
                }
              },
            ),
          ]),
        ),
      );
    },
  );
}

Widget _tf(TextEditingController c, String label,
        {bool number = false, int maxLines = 1}) =>
    Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: TextField(
        controller: c,
        keyboardType: number
            ? TextInputType.number
            : (maxLines > 1 ? TextInputType.multiline : TextInputType.text),
        maxLines: maxLines,
        minLines: maxLines > 1 ? 4 : 1,
        decoration: InputDecoration(
          labelText: label,
          isDense: true,
          alignLabelWithHint: true,
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(_r)),
        ),
      ),
    );

void _confirmDelete(BuildContext context, VoidCallback onYes) {
  showDialog(
    context: context,
    builder: (ctx) => AlertDialog(
      shape:
          RoundedRectangleBorder(borderRadius: BorderRadius.circular(_r + 2)),
      title: const Text('Delete this item?'),
      content: const Text('This cannot be undone.'),
      actions: [
        TextButton(
            onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
        FilledButton(
          style: FilledButton.styleFrom(backgroundColor: AppColors.danger),
          onPressed: () {
            Navigator.pop(ctx);
            onYes();
          },
          child: const Text('Delete'),
        ),
      ],
    ),
  );
}

void _toast(BuildContext context, String msg) {
  final ok = msg.contains('✓');
  ScaffoldMessenger.of(context).showSnackBar(SnackBar(
    content: Text(msg),
    backgroundColor: ok ? AppColors.success : AppColors.danger,
    behavior: SnackBarBehavior.floating,
  ));
}
