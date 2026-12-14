import 'package:flutter/material.dart';
import '../calendar.dart';
import '../data.dart';
import '../model3d.dart';
import '../theme.dart';
import '../ui.dart';
import 'rental.dart';
import 'shared.dart';

const catIcons = {
  Cat.photo: CupertinoIcons.camera_fill,
  Cat.audio: CupertinoIcons.mic_fill,
  Cat.events: CupertinoIcons.flag_fill,
  Cat.tech: CupertinoIcons.desktopcomputer,
  Cat.sports: CupertinoIcons.sportscourt,
};

// ───────────────────────── browse ─────────────────────────

class BrowseScreen extends StatefulWidget {
  const BrowseScreen({super.key});
  @override
  State<BrowseScreen> createState() => _BrowseScreenState();
}

class _BrowseScreenState extends State<BrowseScreen> {
  final _search = TextEditingController();
  String q = '';
  Cat? cat;
  DateTimeRange? when;
  String? club;

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  Future<void> _pickWhen() async {
    final t = DateTime.now();
    final d = DateTime(t.year, t.month, t.day).add(const Duration(days: 1));
    final r = await pickRentalDates(context, initial: when ?? DateTimeRange(start: d, end: d));
    if (r != null) setState(() => when = r);
  }

  Future<void> _pickClub() async {
    final c = await showGlassSheet<String>(
        context,
        (ctx) => Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
              const Text('Which club?', style: T.h2),
              const SizedBox(height: 14),
              for (final e in [null, ...clubs.values.where((c) => c.id != app.myClub).map((c) => c.id)])
                Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: Glass(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                    tint: e == club ? C.lime : null,
                    onTap: () => Navigator.pop(ctx, e ?? ''),
                    child: Row(children: [
                      Expanded(child: Text(e == null ? 'All clubs' : clubs[e]!.name, style: T.h3)),
                      if (e == club) const Icon(CupertinoIcons.checkmark_alt, size: 18, color: C.lime),
                    ]),
                  ),
                ),
            ]));
    if (c != null) setState(() => club = c.isEmpty ? null : c);
  }

  void _clearAll() => setState(() {
        _search.clear();
        q = '';
        cat = null;
        when = null;
        club = null;
      });

  @override
  Widget build(BuildContext context) => ListenableBuilder(
        listenable: app,
        builder: (context, _) {
          final all = app.browseItems;
          var list = all
              .where((i) =>
                  (cat == null || i.cat == cat) &&
                  (club == null || i.club == club) &&
                  (q.isEmpty || i.name.toLowerCase().contains(q.toLowerCase()) || clubs[i.club]!.name.toLowerCase().contains(q.toLowerCase())))
              .toList();
          if (when != null) {
            final w = when!;
            list = [...list.where((i) => app.freeFor(i, w.start, w.end)), ...list.where((i) => !app.freeFor(i, w.start, w.end))];
          }
          final filtered = q.isNotEmpty || cat != null || when != null || club != null;
          final freeCount = when == null ? list.length : list.where((i) => app.freeFor(i, when!.start, when!.end)).length;
          return Scroller(children: [
            FadeSlide(
              child: Row(children: [
                Expanded(
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text('Hi, ${app.userName.split(' ').first}', style: T.body.copyWith(fontSize: 16)),
                  const SizedBox(height: 2),
                  const Text('Find gear for\nyour next event', style: T.h1),
                ])),
                GlassCircle(CupertinoIcons.bell, badge: app.unread, onTap: () => push(context, const NotificationsScreen())),
              ]),
            ),
            const SizedBox(height: 18),
            FadeSlide(
                index: 1,
                child: GlassField(
                    controller: _search,
                    hint: 'Search projectors, speakers, tents…',
                    icon: CupertinoIcons.search,
                    onChanged: (v) => setState(() => q = v))),
            const SizedBox(height: 10),
            FadeSlide(
              index: 2,
              child: Row(children: [
                Expanded(
                    child: _FilterChip(
                  icon: CupertinoIcons.calendar,
                  label: when == null ? 'Any dates' : fmtRange(when!.start, when!.end),
                  active: when != null,
                  onTap: _pickWhen,
                  onClear: () => setState(() => when = null),
                )),
                const SizedBox(width: 10),
                Expanded(
                    child: _FilterChip(
                  icon: CupertinoIcons.person_2,
                  label: club == null ? 'All clubs' : clubs[club]!.name,
                  active: club != null,
                  onTap: _pickClub,
                  onClear: () => setState(() => club = null),
                )),
              ]),
            ),
            if (!app.bannerDismissed) ...[
              const SizedBox(height: 12),
              FadeSlide(
                index: 3,
                child: Glass(
                  radius: 20,
                  padding: const EdgeInsets.fromLTRB(14, 6, 4, 6),
                  child: Row(children: [
                    Container(
                        width: 34,
                        height: 34,
                        decoration: BoxDecoration(shape: BoxShape.circle, color: C.lime.withValues(alpha: .16)),
                        child: const Icon(CupertinoIcons.leaf_arrow_circlepath, color: C.lime, size: 18)),
                    const SizedBox(width: 12),
                    Expanded(
                        child: Text('Pilot with ${clubs.length} clubs: self-pickup only, and every request needs owner approval.',
                            style: const TextStyle(fontSize: 13, height: 1.4, color: C.text))),
                    Pressable(
                      onTap: app.dismissBanner,
                      child: const SizedBox(width: 44, height: 44, child: Icon(CupertinoIcons.xmark, size: 15, color: C.muted)),
                    ),
                  ]),
                ),
              ),
            ],
            if (!filtered) ...[
              const SectionTitle('Featured gear'),
              SizedBox(
                height: 200,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  physics: const BouncingScrollPhysics(),
                  clipBehavior: Clip.none,
                  itemCount: all.take(6).length,
                  separatorBuilder: (_, __) => const SizedBox(width: 12),
                  itemBuilder: (_, i) => FadeSlide(index: i, dy: 0, child: _FeaturedCard(all[i])),
                ),
              ),
            ],
            const SectionTitle('Categories'),
            SizedBox(
              height: 46,
              child: ListView(
                scrollDirection: Axis.horizontal,
                physics: const BouncingScrollPhysics(),
                children: [
                  _CatChip('All', CupertinoIcons.square_grid_2x2_fill, cat == null, () => setState(() => cat = null)),
                  for (final c in Cat.values) _CatChip(c.label, catIcons[c]!, cat == c, () => setState(() => cat = c)),
                ],
              ),
            ),
            AnimatedSize(
              duration: const Duration(milliseconds: 420),
              curve: Curves.easeOutCubic,
              alignment: Alignment.topCenter,
              child: cat == null
                  ? const SizedBox(width: double.infinity)
                  : Padding(padding: const EdgeInsets.only(top: 14), child: _CategoryGuide(cat!)),
            ),
            SectionTitle(cat == null ? 'Available to borrow' : cat!.label,
                action: when == null ? '${list.length} items' : '$freeCount free'),
            if (list.isEmpty)
              Padding(
                  padding: const EdgeInsets.symmetric(vertical: 30),
                  child: Column(children: [
                    const Icon(CupertinoIcons.search, size: 34, color: C.faint),
                    const SizedBox(height: 12),
                    const Text('Nothing matches yet', style: T.h3),
                    const SizedBox(height: 4),
                    const Text('Try another category or date, or clear your filters.', style: T.body, textAlign: TextAlign.center),
                    const SizedBox(height: 16),
                    GlassButton('Clear filters', icon: CupertinoIcons.xmark_circle, primary: false, expanded: false, onTap: _clearAll),
                  ]))
            else
              GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2, mainAxisSpacing: 14, crossAxisSpacing: 14, childAspectRatio: .74),
                itemCount: list.length,
                itemBuilder: (_, i) => FadeSlide(index: i % 8, child: _ItemCard(list[i], when)),
              ),
          ]);
        },
      );
}

/// Compact glass filter chip with an optional clear button.
class _FilterChip extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool active;
  final VoidCallback onTap, onClear;
  const _FilterChip({required this.icon, required this.label, required this.active, required this.onTap, required this.onClear});
  @override
  Widget build(BuildContext context) => Pressable(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 250),
          height: 44,
          padding: const EdgeInsets.only(left: 12),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(22),
            color: Colors.white.withValues(alpha: active ? .2 : .08),
            border: Border.all(color: Colors.white.withValues(alpha: active ? .5 : .16)),
          ),
          child: Row(children: [
            Icon(icon, size: 16, color: active ? C.lime : C.muted),
            const SizedBox(width: 8),
            Expanded(
                child: Text(label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: active ? C.lime : C.muted))),
            if (active)
              GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: onClear,
                  child: const SizedBox(width: 40, height: 44, child: Icon(CupertinoIcons.xmark_circle_fill, size: 17, color: C.muted)))
            else
              const SizedBox(width: 12),
          ]),
        ),
      );
}

class _CatChip extends StatelessWidget {
  final String label;
  final IconData icon;
  final bool sel;
  final VoidCallback onTap;
  const _CatChip(this.label, this.icon, this.sel, this.onTap);
  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(right: 10),
        child: Pressable(
          onTap: onTap,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 280),
            curve: Curves.easeOutCubic,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(23),
              color: Colors.white.withValues(alpha: sel ? .22 : .08),
              border: Border.all(color: Colors.white.withValues(alpha: sel ? .5 : .16)),
            ),
            child: Row(children: [
              Icon(icon, size: 16, color: sel ? C.lime : C.muted),
              const SizedBox(width: 8),
              Text(label, style: TextStyle(fontWeight: FontWeight.w700, fontSize: 15, color: sel ? C.lime : C.muted)),
            ]),
          ),
        ),
      );
}

/// Short note on what usually comes with items in this category.
class _CategoryGuide extends StatelessWidget {
  final Cat cat;
  const _CategoryGuide(this.cat);
  @override
  Widget build(BuildContext context) {
    final extra = accessoryCatalog[cat]!;
    return Glass(
      padding: const EdgeInsets.all(14),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Icon(catIcons[cat], color: C.lime, size: 18),
          const SizedBox(width: 8),
          Expanded(child: Text('Often requested with ${cat.label.toLowerCase()}', style: T.h3)),
        ]),
        const SizedBox(height: 10),
        Wrap(spacing: 6, runSpacing: 6, children: [
          for (final a in extra.take(4)) Pill(a, color: C.muted),
          if (extra.length > 4) Pill('+${extra.length - 4} more', color: C.lime),
        ]),
        const SizedBox(height: 10),
        const Text('Mention add-ons in your request note. Availability depends on each club.', style: T.cap),
      ]),
    );
  }
}

class _FeaturedCard extends StatelessWidget {
  final Item i;
  const _FeaturedCard(this.i);
  @override
  Widget build(BuildContext context) => SizedBox(
        width: 160,
        child: Focusable(
          child: Glass(
            onTap: () => push(context, ItemDetailScreen(i)),
            padding: const EdgeInsets.all(12),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Expanded(child: _CardImage(i.asset)),
              const SizedBox(height: 8),
              Text(i.name, style: T.h3.copyWith(fontSize: 15), maxLines: 2, overflow: TextOverflow.ellipsis),
              const SizedBox(height: 2),
              Text(clubs[i.club]!.name, style: T.cap, maxLines: 1, overflow: TextOverflow.ellipsis),
            ]),
          ),
        ),
      );
}

class _ItemCard extends StatelessWidget {
  final Item i;
  final DateTimeRange? when;
  const _ItemCard(this.i, this.when);

  Widget _status() {
    if (when != null) {
      return app.freeFor(i, when!.start, when!.end)
          ? const Pill('Free', color: C.ok, icon: CupertinoIcons.checkmark_alt)
          : const Pill('Booked', color: C.warn, icon: CupertinoIcons.xmark);
    }
    return app.isOut(i) ? const Pill('Out now', color: C.warn) : Pill(i.cond, color: C.muted);
  }

  @override
  Widget build(BuildContext context) {
    return Focusable(
      child: Glass(
        onTap: () => push(context, ItemDetailScreen(i)),
        padding: const EdgeInsets.all(12),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Expanded(child: _CardImage(i.asset)),
          const SizedBox(height: 10),
          Text(i.name, style: T.h3.copyWith(fontSize: 15), maxLines: 2, overflow: TextOverflow.ellipsis),
          const SizedBox(height: 2),
          Text(clubs[i.club]!.name, style: T.cap, maxLines: 1, overflow: TextOverflow.ellipsis),
          const SizedBox(height: 8),
          _status(),
        ]),
      ),
    );
  }
}

// ───────────────────────── item detail ─────────────────────────

class ItemDetailScreen extends StatelessWidget {
  final Item item;
  const ItemDetailScreen(this.item, {super.key});

  Set<DateTime> _booked() {
    final s = <DateTime>{};
    for (final r in app.rentals.where((r) =>
        r.item == item && (r.status == RStatus.approved || r.status == RStatus.active || r.status == RStatus.requested))) {
      for (var d = r.start; !d.isAfter(r.end); d = d.add(const Duration(days: 1))) {
        s.add(DateTime(d.year, d.month, d.day));
      }
    }
    return s;
  }

  @override
  Widget build(BuildContext context) {
    final mine = item.club == app.myClub;
    final booked = _booked();
    final today = DateTime.now();
    final days = [for (var n = 0; n < 14; n++) DateTime(today.year, today.month, today.day).add(Duration(days: n))];
    const wd = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
    return SubPage(
      title: 'Item details',
      bottom: GlassButton(mine ? 'This is your club\'s item' : 'Request to rent',
          icon: mine ? null : CupertinoIcons.calendar_badge_plus,
          onTap: mine ? null : () => push(context, RequestFlowScreen(item))),
      body: Scroller(bottom: 30, top: 0, children: [
        // big interactive 3D model: slowly spins when idle, drag to rotate
        // the viewer keeps empty margin above the model; crop the top so the model sits closer to the header
        ClipRect(
            child: Align(
                alignment: Alignment.bottomCenter,
                heightFactor: 330 / 360,
                child: Model3D(item.id, name: item.name, height: 360))),
        const Center(
            child: Row(mainAxisSize: MainAxisSize.min, children: [
          Icon(CupertinoIcons.arrow_2_circlepath, size: 14, color: C.faint),
          SizedBox(width: 6),
          Text('Drag to rotate', style: T.cap),
        ])),
        const SizedBox(height: 14),
        FadeSlide(
            child: Row(children: [
          const Pill('Verified club', icon: CupertinoIcons.checkmark_seal_fill),
          const SizedBox(width: 8),
          Expanded(child: Text(clubs[item.club]!.name, style: T.cap.copyWith(fontSize: 13), overflow: TextOverflow.ellipsis)),
        ])),
        const SizedBox(height: 10),
        FadeSlide(index: 1, child: Text(item.name, style: T.h1)),
        const SizedBox(height: 10),
        FadeSlide(
            index: 2,
            child: Row(children: [
              Pill(item.cond, color: C.lime, icon: CupertinoIcons.sparkles),
              const SizedBox(width: 8),
              Pill(item.cat.label, color: C.info),
              const SizedBox(width: 8),
              Pill(app.isOut(item) ? 'Out now' : 'Available', color: app.isOut(item) ? C.warn : C.ok),
            ])),
        const SizedBox(height: 14),
        FadeSlide(index: 3, child: Text(item.desc, style: T.body.copyWith(fontSize: 16))),
        const SectionTitle('What you\'ll get'),
        FadeSlide(
          index: 4,
          child: Glass(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            child: Column(children: [
              for (final inc in item.includes)
                Padding(
                    padding: const EdgeInsets.symmetric(vertical: 7),
                    child: Row(children: [
                      const Icon(CupertinoIcons.checkmark_circle_fill, size: 18, color: C.sage),
                      const SizedBox(width: 12),
                      Expanded(child: Text(inc, style: T.bodyW)),
                    ])),
            ]),
          ),
        ),
        const SizedBox(height: 10),
        FadeSlide(
            index: 5,
            child: Text('Extra add-ons for ${item.cat.label.toLowerCase()} (${accessoryCatalog[item.cat]!.take(3).join(', ')}…) can be requested in your note.',
                style: T.cap)),
        const SectionTitle('Availability'),
        SizedBox(
          height: 78,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            physics: const BouncingScrollPhysics(),
            itemCount: days.length,
            separatorBuilder: (_, __) => const SizedBox(width: 8),
            itemBuilder: (_, i) {
              final b = booked.contains(days[i]);
              return Focusable(
                child: Container(
                  width: 56,
                  decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(18),
                      color: Colors.white.withValues(alpha: b ? .05 : .1),
                      border: Border.all(color: Colors.white.withValues(alpha: .16))),
                  child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                    Text(wd[days[i].weekday - 1], style: T.cap),
                    const SizedBox(height: 2),
                    Text('${days[i].day}', style: T.h3.copyWith(color: b ? C.bad : C.text)),
                    const SizedBox(height: 2),
                    Icon(b ? CupertinoIcons.xmark : CupertinoIcons.checkmark_alt, size: 11, color: b ? C.bad : C.ok),
                  ]),
                ),
              );
            },
          ),
        ),
        const SectionTitle('Details'),
        Glass(
            child: Column(children: [
          KV('Replacement value', rm(item.value)),
          KV('Pickup point', item.pickup),
          KV('Rental fee', 'None during the pilot', vc: C.ok),
        ])),
        const SectionTitle('Terms & possible charges'),
        Glass(
          tint: C.warn,
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const Text('Before you request, know that:', style: T.bodyW),
            const SizedBox(height: 8),
            for (final t in [
              'You are responsible for the item until the owner confirms its return.',
              'Damage: up to 15% (minor) or 60% (major) of ${rm(item.value)}.',
              'Lost or missing: ${rm(item.value)}. Late return: RM 5 per day.',
            ])
              Padding(
                  padding: const EdgeInsets.only(bottom: 6),
                  child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    const Padding(padding: EdgeInsets.only(top: 7, right: 10), child: Icon(Icons.circle, size: 5, color: C.warn)),
                    Expanded(child: Text(t, style: T.body.copyWith(fontSize: 15))),
                  ])),
            const SizedBox(height: 4),
            GestureDetector(
                onTap: () => push(context, const SubPage(title: 'Rental policy', body: PolicyScreen())),
                child: const Row(mainAxisSize: MainAxisSize.min, children: [
                  Text('Read the full terms', style: TextStyle(color: C.lime, fontWeight: FontWeight.w700)),
                  SizedBox(width: 6),
                  Icon(CupertinoIcons.arrow_right, size: 14, color: C.lime),
                ])),
          ]),
        ),
      ]),
    );
  }
}

// ───────────────────────── request flow ─────────────────────────

class RequestFlowScreen extends StatefulWidget {
  final Item item;
  const RequestFlowScreen(this.item, {super.key});
  @override
  State<RequestFlowScreen> createState() => _RequestFlowState();
}

class _RequestFlowState extends State<RequestFlowScreen> {
  int step = 0;
  late DateTimeRange range;
  final _purpose = TextEditingController();
  final _sc = ScrollController();
  bool readAll = false, agreed = false;
  Rental? sent;

  @override
  void initState() {
    super.initState();
    final t = DateTime.now();
    final s = DateTime(t.year, t.month, t.day).add(const Duration(days: 1));
    range = DateTimeRange(start: s, end: s.add(const Duration(days: 1)));
    _sc.addListener(_check);
  }

  void _check() {
    if (!_sc.hasClients) return;
    if (_sc.position.pixels >= _sc.position.maxScrollExtent - 40 && !readAll) setState(() => readAll = true);
  }

  @override
  void dispose() {
    _sc.dispose();
    _purpose.dispose();
    super.dispose();
  }

  Future<void> _pickDates() async {
    final r = await pickRentalDates(context, initial: range);
    if (r != null) setState(() => range = r);
  }

  int get days => range.end.difference(range.start).inDays + 1;

  @override
  Widget build(BuildContext context) {
    final i = widget.item;
    return SubPage(
      title: 'Request to rent',
      bottom: step == 3 ? null : _bottom(),
      body: Column(children: [
        if (step < 3)
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 4, 20, 8),
            child: Row(children: [
              for (var n = 0; n < 3; n++)
                Expanded(
                    child: AnimatedContainer(
                        duration: const Duration(milliseconds: 400),
                        curve: Curves.easeOutCubic,
                        height: 5,
                        margin: const EdgeInsets.symmetric(horizontal: 3),
                        decoration: BoxDecoration(
                            color: n <= step ? C.lime : Colors.white24, borderRadius: BorderRadius.circular(3)))),
            ]),
          ),
        Expanded(
          child: AnimatedSwitcher(
            duration: const Duration(milliseconds: 380),
            switchInCurve: Curves.easeOutCubic,
            transitionBuilder: (c, a) => FadeTransition(
                opacity: a, child: SlideTransition(position: Tween(begin: const Offset(.08, 0), end: Offset.zero).animate(a), child: c)),
            child: KeyedSubtree(key: ValueKey(step), child: switch (step) {
              0 => _dates(i),
              1 => _terms(i),
              2 => _review(i),
              _ => _done(i),
            }),
          ),
        ),
      ]),
    );
  }

  Widget _bottom() => Row(children: [
        if (step > 0) ...[
          Expanded(flex: 2, child: GlassButton('Back', primary: false, onTap: () => setState(() => step--))),
          const SizedBox(width: 12),
        ],
        Expanded(
          flex: 4,
          child: GlassButton(
            step == 2 ? 'Send request' : 'Continue',
            icon: step == 2 ? CupertinoIcons.paperplane_fill : null,
            onTap: step == 1 && !agreed
                ? null
                : () {
                    if (step == 2) {
                      sent = app.submitRequest(widget.item, range.start, range.end, _purpose.text.trim());
                    }
                    setState(() => step++);
                  },
          ),
        ),
      ]);

  Widget _dates(Item i) => Scroller(bottom: 30, children: [
        const Text('When do you need it?', style: T.h1),
        const SizedBox(height: 6),
        Text('${i.name} · ${clubs[i.club]!.name}', style: T.body),
        const SizedBox(height: 20),
        Glass(
          onTap: _pickDates,
          child: Row(children: [
            const Icon(CupertinoIcons.calendar, color: C.lime),
            const SizedBox(width: 14),
            Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(fmtRange(range.start, range.end), style: T.h2),
              Text('$days ${days == 1 ? 'day' : 'days'} · tap to change', style: T.cap),
            ])),
            const Icon(CupertinoIcons.chevron_right, size: 15, color: C.faint),
          ]),
        ),
        const SizedBox(height: 14),
        GlassField(controller: _purpose, hint: 'Event or purpose (e.g. Robotics Demo Night)', icon: CupertinoIcons.sparkles),
        const SizedBox(height: 14),
        Glass(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const Text('SELF-PICKUP', style: T.label),
            const SizedBox(height: 8),
            Text('Collect and return at: ${i.pickup}. The owner will confirm a time once approved.', style: T.body),
          ]),
        ),
      ]);

  Widget _terms(Item i) => ListView(
        controller: _sc,
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 30),
        children: [
          const Text('Rental terms', style: T.h1),
          const SizedBox(height: 6),
          const Text('Please read everything below. This is what you agree to if the owner approves.', style: T.body),
          const SizedBox(height: 14),
          Glass(
            tint: C.warn,
            radius: 18,
            padding: const EdgeInsets.all(14),
            child: Text(
                'For ${i.name}: replacement value ${rm(i.value)}. If it is damaged or lost, you may be charged up to ${rm((i.value * .6).round())} for major damage or ${rm(i.value)} if lost.',
                style: const TextStyle(fontSize: 15, height: 1.45, color: C.text, fontWeight: FontWeight.w600)),
          ),
          const TermsBody(startOpen: true),
          const SizedBox(height: 22),
          Pressable(
            onTap: readAll ? () => setState(() => agreed = !agreed) : null,
            child: AnimatedOpacity(
              opacity: readAll ? 1 : .45,
              duration: const Duration(milliseconds: 300),
              child: Glass(
                child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  AnimatedSwitcher(
                      duration: const Duration(milliseconds: 250),
                      transitionBuilder: (c, a) => ScaleTransition(scale: a, child: c),
                      child: Icon(agreed ? CupertinoIcons.checkmark_square_fill : CupertinoIcons.square,
                          key: ValueKey(agreed), color: agreed ? C.lime : C.muted, size: 26)),
                  const SizedBox(width: 12),
                  const Expanded(
                      child: Text('I have read and agree to the rental terms and the charges above (draft policy).', style: T.bodyW)),
                ]),
              ),
            ),
          ),
          const SizedBox(height: 10),
          AnimatedOpacity(
              opacity: readAll ? 0 : 1,
              duration: const Duration(milliseconds: 300),
              child: const Center(child: Text('Scroll to the bottom to enable the checkbox', style: T.cap))),
        ],
      );

  Widget _review(Item i) => Scroller(bottom: 30, children: [
        const Text('Review & send', style: T.h1),
        const SizedBox(height: 18),
        Glass(
          child: Column(children: [
            Row(children: [
              ItemThumb(i.asset, size: 64),
              const SizedBox(width: 14),
              Expanded(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(i.name, style: T.h3),
                Text(clubs[i.club]!.name, style: T.cap),
              ])),
            ]),
            const Divider(height: 26, color: Colors.white12),
            KV('Dates', '${fmtRange(range.start, range.end)} ($days d)'),
            KV('Purpose', _purpose.text.trim().isEmpty ? 'Club event' : _purpose.text.trim()),
            KV('Pickup', i.pickup),
            KV('Rental fee', 'None (pilot)', vc: C.ok),
            KV('Terms', '$termsVersion · accepted', vc: C.lime),
          ]),
        ),
        const SizedBox(height: 14),
        const Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Icon(CupertinoIcons.info_circle, size: 16, color: C.sage),
          SizedBox(width: 8),
          Expanded(child: Text('The owner reviews your request. You will be notified. Nothing is charged by the app.', style: T.cap)),
        ]),
      ]);

  Widget _done(Item i) => Padding(
        padding: const EdgeInsets.all(28),
        child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
          TweenAnimationBuilder<double>(
            tween: Tween(begin: 0, end: 1),
            duration: const Duration(milliseconds: 800),
            curve: Curves.elasticOut,
            builder: (_, v, __) => Transform.scale(
              scale: v,
              child: Container(
                width: 120,
                height: 120,
                decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: const LinearGradient(colors: [C.lime, C.sage]),
                    boxShadow: [BoxShadow(color: C.sage.withValues(alpha: .5), blurRadius: 40)]),
                child: const Icon(CupertinoIcons.checkmark_alt, size: 64, color: C.ink),
              ),
            ),
          ),
          const SizedBox(height: 28),
          const FadeSlide(index: 3, child: Text('Request sent', style: T.h1)),
          const SizedBox(height: 10),
          FadeSlide(
              index: 4,
              child: Text('${clubs[i.club]!.name} will review your request for ${i.name}.',
                  textAlign: TextAlign.center, style: T.body.copyWith(fontSize: 16))),
          const SizedBox(height: 34),
          FadeSlide(
              index: 5,
              child: GlassButton('View request', icon: CupertinoIcons.doc_text_search, onTap: () {
                final r = sent!;
                Navigator.of(context).pushReplacement(CupertinoPageRoute(builder: (_) => RentalDetailScreen(r)));
              })),
          const SizedBox(height: 12),
          FadeSlide(index: 6, child: GlassButton('Back to browse', primary: false, onTap: () => Navigator.of(context).popUntil((r) => r.isFirst))),
        ]),
      );
}

// ───────────────────────── my rentals ─────────────────────────

class MyRentalsScreen extends StatefulWidget {
  const MyRentalsScreen({super.key});
  @override
  State<MyRentalsScreen> createState() => _MyRentalsScreenState();
}

class _MyRentalsScreenState extends State<MyRentalsScreen> {
  int tab = 0;
  static const _groups = [
    [RStatus.requested],
    [RStatus.approved],
    [RStatus.active, RStatus.returned, RStatus.damageReported, RStatus.disputed],
    [RStatus.completed, RStatus.declined, RStatus.cancelled],
  ];

  @override
  Widget build(BuildContext context) => ListenableBuilder(
        listenable: app,
        builder: (context, _) {
          final list = app.myRentals.where((r) => _groups[tab].contains(r.status)).toList();
          final action = app.myRentals.where((r) => r.status == RStatus.damageReported).length;
          return Scroller(children: [
            const FadeSlide(child: Text('My rentals', style: T.h1)),
            const SizedBox(height: 16),
            FadeSlide(
                index: 1,
                child: Segmented(labels: const ['Pending', 'Upcoming', 'Active', 'Past'], index: tab, onChanged: (i) => setState(() => tab = i))),
            if (action > 0 && tab != 2)
              Padding(
                padding: const EdgeInsets.only(top: 14),
                child: Glass(
                  tint: C.bad,
                  radius: 18,
                  onTap: () => setState(() => tab = 2),
                  padding: const EdgeInsets.all(14),
                  child: const Row(children: [
                    Icon(CupertinoIcons.exclamationmark_triangle_fill, color: C.bad, size: 18),
                    SizedBox(width: 10),
                    Expanded(child: Text('A damage report needs your response.', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 15))),
                    Icon(CupertinoIcons.chevron_right, size: 14, color: C.faint),
                  ]),
                ),
              ),
            const SizedBox(height: 18),
            AnimatedSwitcher(
              duration: const Duration(milliseconds: 300),
              child: Column(
                key: ValueKey(tab),
                children: list.isEmpty
                    ? [
                        const SizedBox(height: 50),
                        const Icon(CupertinoIcons.cube_box, size: 54, color: C.faint),
                        const SizedBox(height: 12),
                        const Text('Nothing here yet', style: T.h3),
                        const SizedBox(height: 4),
                        const Text('Browse gear and send your first request.', style: T.body),
                      ]
                    : [for (var i = 0; i < list.length; i++) RentalCard(list[i], index: i)],
              ),
            ),
          ]);
        },
      );
}

/// Item picture that fills its card. Round items (balls) fill the box more than
/// the rest, so they are scaled down a little to look the same size.
class _CardImage extends StatelessWidget {
  final String asset;
  const _CardImage(this.asset);
  static const _fit = {'basketball': .66, 'football': .66, 'volleyball': .66};
  @override
  Widget build(BuildContext context) => SizedBox(
        width: double.infinity,
        child: FractionallySizedBox(
          widthFactor: _fit[asset] ?? 1,
          heightFactor: _fit[asset] ?? 1,
          child: Image.asset('assets/items/$asset.png', fit: BoxFit.contain, filterQuality: FilterQuality.medium),
        ),
      );
}
