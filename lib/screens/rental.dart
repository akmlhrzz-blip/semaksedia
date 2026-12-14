import 'package:flutter/material.dart';
import '../data.dart';
import '../theme.dart';
import '../ui.dart';

(String, Color) statusInfo(RStatus s) => switch (s) {
      RStatus.requested => ('Pending approval', C.warn),
      RStatus.approved => ('Approved · pickup', C.info),
      RStatus.active => ('On rental', C.lime),
      RStatus.returned => ('Awaiting inspection', C.info),
      RStatus.damageReported => ('Damage reported', C.bad),
      RStatus.disputed => ('In dispute', C.bad),
      RStatus.completed => ('Completed', C.ok),
      RStatus.declined => ('Declined', C.muted),
      RStatus.cancelled => ('Cancelled', C.muted),
    };

String damageLabel(Damage d) => switch (d) {
      Damage.none => 'No issues',
      Damage.minor => 'Minor damage',
      Damage.major => 'Major damage',
      Damage.missing => 'Lost / missing',
    };

class RentalCard extends StatelessWidget {
  final Rental r;
  final int index;
  final bool asRep;
  const RentalCard(this.r, {super.key, this.index = 0, this.asRep = false});
  @override
  Widget build(BuildContext context) {
    final (label, color) = statusInfo(r.status);
    return FadeSlide(
      index: index,
      child: Focusable(
       child: Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: Glass(
          onTap: () => push(context, RentalDetailScreen(r, asRep: asRep)),
          child: Row(children: [
            ItemThumb(r.item.asset, size: 62),
            const SizedBox(width: 14),
            Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(r.item.name, style: T.h3, maxLines: 1, overflow: TextOverflow.ellipsis),
              const SizedBox(height: 3),
              Text(asRep ? '${r.renter} · ${r.renterClub}' : clubs[r.item.club]!.name,
                  style: T.cap.copyWith(fontSize: 13), maxLines: 1, overflow: TextOverflow.ellipsis),
              const SizedBox(height: 3),
              Row(children: [
                const Icon(CupertinoIcons.calendar, size: 12, color: C.faint),
                const SizedBox(width: 4),
                Text(fmtRange(r.start, r.end), style: T.cap.copyWith(fontSize: 13)),
              ]),
              const SizedBox(height: 8),
              Pill(label, color: color),
            ])),
            const Icon(CupertinoIcons.chevron_right, size: 15, color: C.faint),
          ]),
        ),
       ),
      ),
    );
  }
}

// ───────────────────────── detail ─────────────────────────

class RentalDetailScreen extends StatelessWidget {
  final Rental r;
  final bool asRep;
  const RentalDetailScreen(this.r, {super.key, this.asRep = false});

  static const _steps = ['Requested', 'Approved', 'Picked up', 'Returned', 'Done'];
  int get _stage => switch (r.status) {
        RStatus.requested || RStatus.declined || RStatus.cancelled => 0,
        RStatus.approved => 1,
        RStatus.active => 2,
        RStatus.returned || RStatus.damageReported || RStatus.disputed => 3,
        RStatus.completed => 4,
      };

  @override
  Widget build(BuildContext context) => ListenableBuilder(
        listenable: app,
        builder: (context, _) {
          final (label, color) = statusInfo(r.status);
          return SubPage(
            title: 'Rental details',
            bottom: _actions(context),
            body: Scroller(bottom: 30, children: [
              FadeSlide(
                child: Glass(
                  child: Row(children: [
                    ItemThumb(r.item.asset, size: 76, heroTag: 'rental-${r.id}'),
                    const SizedBox(width: 14),
                    Expanded(
                        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text(r.item.name, style: T.h2.copyWith(fontSize: 20)),
                      const SizedBox(height: 3),
                      Text(clubs[r.item.club]!.name, style: T.cap.copyWith(fontSize: 13)),
                      const SizedBox(height: 8),
                      AnimatedSwitcher(
                          duration: const Duration(milliseconds: 300),
                          child: Pill(label, color: color, key: ValueKey(r.status))),
                    ])),
                  ]),
                ),
              ),
              const SizedBox(height: 14),
              FadeSlide(index: 1, child: _stepper(color)),
              const SizedBox(height: 14),
              FadeSlide(
                index: 2,
                child: Glass(
                  child: Column(children: [
                    KV('Dates', fmtRange(r.start, r.end)),
                    KV('Purpose', r.purpose),
                    KV(asRep ? 'Renter' : 'Owner', asRep ? '${r.renter} · ${r.renterClub}' : clubs[r.item.club]!.name),
                    KV('Pickup point', r.item.pickup),
                    KV('Terms accepted', '$termsVersion · ${fmtStamp(r.agreedAt!)}'),
                  ]),
                ),
              ),
              if (r.status == RStatus.approved) ...[
                const SizedBox(height: 14),
                FadeSlide(
                    index: 3,
                    child: Glass(
                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        const Text('TWO-SIDED HANDOVER', style: T.label),
                        const SizedBox(height: 12),
                        _check('Owner confirmed handover', r.pickupRep),
                        const SizedBox(height: 8),
                        _check('Renter confirmed pickup & condition', r.pickupRenter),
                      ]),
                    )),
              ],
              if (r.damage != Damage.none) ...[
                const SizedBox(height: 14),
                FadeSlide(index: 3, child: _damageCard()),
              ],
              if (r.disputeReason.isNotEmpty) ...[
                const SizedBox(height: 14),
                Glass(
                    tint: C.bad,
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      const Text('RENTER\'S DISPUTE', style: T.label),
                      const SizedBox(height: 8),
                      Text(r.disputeReason, style: T.bodyW),
                    ])),
              ],
              const SectionTitle('Activity'),
              for (var i = 0; i < r.log.length; i++)
                FadeSlide(
                  index: 4 + i,
                  child: Padding(
                    padding: const EdgeInsets.only(bottom: 14),
                    child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Container(
                          width: 10,
                          height: 10,
                          margin: const EdgeInsets.only(top: 5, right: 14, left: 4),
                          decoration: const BoxDecoration(color: C.sage, shape: BoxShape.circle)),
                      Expanded(
                          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Text(r.log[i].$1, style: T.bodyW.copyWith(fontSize: 15)),
                        Text(fmtStamp(r.log[i].$2), style: T.cap),
                      ])),
                    ]),
                  ),
                ),
            ]),
          );
        },
      );

  Widget _check(String t, bool ok) => Row(children: [
        AnimatedSwitcher(
            duration: const Duration(milliseconds: 300),
            transitionBuilder: (c, a) => ScaleTransition(scale: a, child: c),
            child: Icon(ok ? CupertinoIcons.checkmark_circle_fill : CupertinoIcons.circle,
                key: ValueKey(ok), color: ok ? C.ok : C.faint, size: 22)),
        const SizedBox(width: 10),
        Expanded(child: Text(t, style: T.bodyW.copyWith(fontSize: 15))),
      ]);

  Widget _stepper(Color active) {
    final dead = r.status == RStatus.declined || r.status == RStatus.cancelled;
    return Glass(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 18),
      child: Row(children: [
        for (var i = 0; i < _steps.length; i++) ...[
          Expanded(
            child: Column(children: [
              TweenAnimationBuilder<double>(
                tween: Tween(end: !dead && i <= _stage ? 1 : 0),
                duration: Duration(milliseconds: 400 + i * 120),
                curve: Curves.easeOutBack,
                builder: (_, v, __) => Container(
                  width: 26,
                  height: 26,
                  decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: Color.lerp(Colors.white12, C.lime, v.clamp(0, 1)),
                      border: Border.all(color: Colors.white24)),
                  child: Icon(CupertinoIcons.checkmark, size: 13 * v.clamp(0, 1), color: C.ink),
                ),
              ),
              const SizedBox(height: 6),
              Text(_steps[i],
                  style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: i <= _stage && !dead ? C.text : C.faint)),
            ]),
          ),
        ],
      ]),
    );
  }

  Widget _damageCard() => Glass(
        tint: r.damage == Damage.major || r.damage == Damage.missing ? C.bad : C.warn,
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            const Icon(CupertinoIcons.exclamationmark_triangle_fill, size: 18, color: C.warn),
            const SizedBox(width: 8),
            Expanded(child: Text(damageLabel(r.damage), style: T.h3)),
            Text(r.charge == 0 ? 'TBD' : rm(r.charge), style: T.h2.copyWith(color: C.lime)),
          ]),
          const SizedBox(height: 10),
          Text(r.damageNote.isEmpty ? 'No note added.' : r.damageNote, style: T.body),
          const SizedBox(height: 12),
          Row(children: [
            for (var i = 0; i < 3; i++)
              Container(
                  width: 56,
                  height: 56,
                  margin: const EdgeInsets.only(right: 8),
                  decoration: BoxDecoration(color: Colors.white10, borderRadius: BorderRadius.circular(12)),
                  child: const Icon(CupertinoIcons.photo, color: C.faint, size: 22)),
          ]),
          const SizedBox(height: 10),
          Text(
              r.resolution.isNotEmpty
                  ? 'Support decision: ${r.resolution}'
                  : 'Draft policy · settled offline per club rules. No payment is taken in the app.',
              style: T.cap),
        ]),
      );

  Widget? _actions(BuildContext context) {
    final s = r.status;
    if (asRep) {
      return switch (s) {
        RStatus.requested => Row(children: [
            Expanded(
                child: GlassButton('Decline', primary: false, danger: true, onTap: () {
              app.decline(r);
              toast(context, 'Request declined', icon: CupertinoIcons.xmark_circle_fill);
            })),
            const SizedBox(width: 12),
            Expanded(
                child: GlassButton('Approve', icon: CupertinoIcons.checkmark_alt, onTap: () {
              app.approve(r);
              toast(context, 'Approved. ${r.renter} can now arrange pickup.');
            })),
          ]),
        RStatus.approved => GlassButton(r.pickupRep ? 'Waiting for renter to confirm' : 'Confirm handover',
            icon: CupertinoIcons.hand_raised_fill,
            onTap: r.pickupRep
                ? null
                : () => showGlassSheet(
                    context,
                    (_) => ChecklistSheet('Handover check', 'Confirm the item is complete and in the condition listed.', r.item,
                        () => app.confirmPickup(r, asRep: true)))),
        RStatus.active || RStatus.returned => GlassButton('Inspect return', icon: CupertinoIcons.search, onTap: () {
            if (r.status == RStatus.active) app.markReturned(r);
            push(context, InspectionScreen(r));
          }),
        RStatus.damageReported => const GlassButton('Waiting for renter to respond', onTap: null),
        RStatus.disputed => const GlassButton('With pilot support for review', onTap: null),
        _ => null,
      };
    }
    return switch (s) {
      RStatus.requested => GlassButton('Cancel request', primary: false, danger: true, onTap: () {
          app.cancel(r);
          toast(context, 'Request cancelled', icon: CupertinoIcons.xmark_circle_fill);
        }),
      RStatus.approved => GlassButton(r.pickupRenter ? 'Waiting for owner to confirm' : 'Confirm pickup & condition',
          icon: CupertinoIcons.checkmark_shield_fill,
          onTap: r.pickupRenter
              ? null
              : () => showGlassSheet(
                  context,
                  (_) => ChecklistSheet('Pickup check', 'Check the item with the owner before you take it.', r.item,
                      () => app.confirmPickup(r, asRep: false)))),
      RStatus.active => GlassButton('Return item', icon: CupertinoIcons.arrow_uturn_left, onTap: () {
          app.markReturned(r);
          toast(context, 'Return recorded. The owner will inspect it.');
        }),
      RStatus.damageReported => Row(children: [
          Expanded(
              child: GlassButton('Dispute', primary: false, onTap: () => showGlassSheet(context, (_) => DisputeSheet(r)))),
          const SizedBox(width: 12),
          Expanded(
              child: GlassButton('Accept', icon: CupertinoIcons.checkmark_alt, onTap: () {
            app.respondDamage(r, accept: true);
            toast(context, 'Report accepted. Settle with the club offline.');
          })),
        ]),
      _ => null,
    };
  }
}

// ───────────────────────── sheets ─────────────────────────

class PhotoSlots extends StatefulWidget {
  const PhotoSlots({super.key});
  @override
  State<PhotoSlots> createState() => _PhotoSlotsState();
}

class _PhotoSlotsState extends State<PhotoSlots> {
  final _on = [false, false, false];
  @override
  Widget build(BuildContext context) => Row(children: [
        for (var i = 0; i < 3; i++)
          Padding(
            padding: const EdgeInsets.only(right: 10),
            child: Pressable(
              onTap: () => setState(() => _on[i] = !_on[i]),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 260),
                width: 70,
                height: 70,
                decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(16),
                    color: Colors.white.withValues(alpha: _on[i] ? .24 : .08),
                    border: Border.all(color: Colors.white.withValues(alpha: _on[i] ? .55 : .16))),
                child: Icon(_on[i] ? CupertinoIcons.checkmark_alt : CupertinoIcons.camera_fill,
                    color: _on[i] ? C.lime : C.faint, size: 24),
              ),
            ),
          ),
      ]);
}

class ChecklistSheet extends StatefulWidget {
  final String title, sub;
  final Item item;
  final VoidCallback onConfirm;
  const ChecklistSheet(this.title, this.sub, this.item, this.onConfirm, {super.key});
  @override
  State<ChecklistSheet> createState() => _ChecklistSheetState();
}

class _ChecklistSheetState extends State<ChecklistSheet> {
  final _ticks = [false, false, false];
  static const _labels = [
    'Item works as described',
    'All listed accessories are present',
    'No visible damage (or noted below)',
  ];
  @override
  Widget build(BuildContext context) {
    final all = _ticks.every((e) => e);
    return SingleChildScrollView(
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [
        Text(widget.title, style: T.h1.copyWith(fontSize: 28)),
        const SizedBox(height: 6),
        Text(widget.sub, style: T.body),
        const SizedBox(height: 16),
        Text(widget.item.name, style: T.h3),
        const SizedBox(height: 8),
        Wrap(spacing: 6, runSpacing: 6, children: [for (final i in widget.item.includes) Pill(i, color: C.sage)]),
        const SizedBox(height: 18),
        for (var i = 0; i < _labels.length; i++)
          Pressable(
            onTap: () => setState(() => _ticks[i] = !_ticks[i]),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: Row(children: [
                AnimatedSwitcher(
                    duration: const Duration(milliseconds: 250),
                    transitionBuilder: (c, a) => ScaleTransition(scale: a, child: c),
                    child: Icon(_ticks[i] ? CupertinoIcons.checkmark_circle_fill : CupertinoIcons.circle,
                        key: ValueKey(_ticks[i]), color: _ticks[i] ? C.lime : C.faint, size: 26)),
                const SizedBox(width: 12),
                Expanded(child: Text(_labels[i], style: T.bodyW.copyWith(fontSize: 16))),
              ]),
            ),
          ),
        const SizedBox(height: 14),
        const Text('PHOTOS (OPTIONAL)', style: T.label),
        const SizedBox(height: 10),
        const PhotoSlots(),
        const SizedBox(height: 22),
        GlassButton('Confirm', icon: CupertinoIcons.checkmark_alt, onTap: all
            ? () {
                widget.onConfirm();
                Navigator.pop(context);
              }
            : null),
      ]),
    );
  }
}

class DisputeSheet extends StatefulWidget {
  final Rental r;
  const DisputeSheet(this.r, {super.key});
  @override
  State<DisputeSheet> createState() => _DisputeSheetState();
}

class _DisputeSheetState extends State<DisputeSheet> {
  int _sel = -1;
  final _t = TextEditingController();
  static const _reasons = ['Already damaged at pickup', 'Charge is too high', 'Not caused by me', 'Other'];
  @override
  Widget build(BuildContext context) => SingleChildScrollView(
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [
          Text('Dispute this report', style: T.h1.copyWith(fontSize: 28)),
          const SizedBox(height: 6),
          const Text('Pilot support will review both sides and decide. You will be notified.', style: T.body),
          const SizedBox(height: 16),
          Wrap(spacing: 8, runSpacing: 8, children: [
            for (var i = 0; i < _reasons.length; i++)
              Pressable(
                  onTap: () => setState(() => _sel = i),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 220),
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                    decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(20),
                        color: Colors.white.withValues(alpha: _sel == i ? .22 : .08),
                        border: Border.all(color: Colors.white.withValues(alpha: _sel == i ? .5 : .16))),
                    child: Text(_reasons[i],
                        style: TextStyle(fontWeight: FontWeight.w600, fontSize: 15, color: _sel == i ? C.lime : C.muted)),
                  )),
          ]),
          const SizedBox(height: 14),
          GlassField(controller: _t, hint: 'Explain what happened…', maxLines: 3),
          const SizedBox(height: 14),
          const Text('EVIDENCE', style: T.label),
          const SizedBox(height: 10),
          const PhotoSlots(),
          const SizedBox(height: 22),
          GlassButton('Submit dispute', icon: CupertinoIcons.paperplane_fill, onTap: _sel < 0
              ? null
              : () {
                  final reason = '${_reasons[_sel]}${_t.text.isEmpty ? '' : '. ${_t.text}'}';
                  app.respondDamage(widget.r, accept: false, reason: reason);
                  Navigator.pop(context);
                  toast(context, 'Dispute sent to pilot support');
                }),
        ]),
      );
}

// ───────────────────────── inspection ─────────────────────────

class InspectionScreen extends StatefulWidget {
  final Rental r;
  const InspectionScreen(this.r, {super.key});
  @override
  State<InspectionScreen> createState() => _InspectionScreenState();
}

class _InspectionScreenState extends State<InspectionScreen> {
  Damage d = Damage.none;
  int charge = 0;
  final _note = TextEditingController();

  static const _opts = [
    (Damage.none, CupertinoIcons.checkmark_seal_fill, 'Returned OK', 'As expected', C.ok),
    (Damage.minor, CupertinoIcons.exclamationmark_circle_fill, 'Minor damage', 'Cosmetic or small', C.warn),
    (Damage.major, CupertinoIcons.hammer_fill, 'Major damage', 'Not fully working', C.bad),
    (Damage.missing, CupertinoIcons.question_circle_fill, 'Lost / missing', 'Item or parts', C.bad),
  ];

  void _pick(Damage v) => setState(() {
        d = v;
        charge = AppState.suggestedCharge(widget.r.item, v);
      });

  @override
  Widget build(BuildContext context) {
    final r = widget.r;
    return SubPage(
      title: 'Return inspection',
      bottom: GlassButton(d == Damage.none ? 'Complete return' : 'Send damage report',
          icon: d == Damage.none ? CupertinoIcons.checkmark_alt : CupertinoIcons.paperplane_fill, onTap: () {
        app.inspect(r, d, _note.text.trim(), charge);
        Navigator.pop(context);
        toast(context, d == Damage.none ? 'Return confirmed. Rental complete.' : 'Report sent to ${r.renter}');
      }),
      body: Scroller(bottom: 30, children: [
        FadeSlide(
            child: Glass(
                child: Row(children: [
          ItemThumb(r.item.asset, size: 64),
          const SizedBox(width: 14),
          Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(r.item.name, style: T.h3),
            Text('Returned by ${r.renter}', style: T.cap.copyWith(fontSize: 13)),
          ])),
        ]))),
        const SectionTitle('Included items'),
        FadeSlide(
            index: 1,
            child: Wrap(spacing: 6, runSpacing: 6, children: [for (final i in r.item.includes) Pill(i, icon: CupertinoIcons.checkmark_alt)])),
        const SectionTitle('Condition on return'),
        GridView.count(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          crossAxisCount: 2,
          mainAxisSpacing: 12,
          crossAxisSpacing: 12,
          childAspectRatio: 1.45,
          children: [
            for (var i = 0; i < _opts.length; i++)
              FadeSlide(
                index: 2 + i,
                child: Glass(
                  tint: d == _opts[i].$1 ? _opts[i].$5 : null,
                  strength: d == _opts[i].$1 ? 1.8 : 1,
                  onTap: () => _pick(_opts[i].$1),
                  padding: const EdgeInsets.all(14),
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                    Icon(_opts[i].$2, color: _opts[i].$5, size: 26),
                    Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text(_opts[i].$3, style: T.h3.copyWith(fontSize: 15)),
                      Text(_opts[i].$4, style: T.cap),
                    ]),
                  ]),
                ),
              ),
          ],
        ),
        AnimatedSize(
          duration: const Duration(milliseconds: 380),
          curve: Curves.easeOutCubic,
          alignment: Alignment.topCenter,
          child: d == Damage.none
              ? const SizedBox(width: double.infinity)
              : Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  const SectionTitle('Damage details'),
                  GlassField(controller: _note, hint: 'What is damaged or missing?', maxLines: 3),
                  const SizedBox(height: 14),
                  const PhotoSlots(),
                  const SizedBox(height: 18),
                  Glass(
                    tint: C.warn,
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      const Text('SUGGESTED CHARGE · DRAFT POLICY', style: T.label),
                      const SizedBox(height: 10),
                      Row(children: [
                        Expanded(
                            child: TweenAnimationBuilder<double>(
                                tween: Tween(end: charge.toDouble()),
                                duration: const Duration(milliseconds: 450),
                                curve: Curves.easeOutCubic,
                                builder: (_, v, __) => Text('RM ${v.round()}', style: T.h1.copyWith(color: C.lime)))),
                        GlassCircle(CupertinoIcons.minus, size: 40, onTap: () => setState(() => charge = (charge - 10).clamp(0, r.item.value))),
                        const SizedBox(width: 8),
                        GlassCircle(CupertinoIcons.plus, size: 40, onTap: () => setState(() => charge = (charge + 10).clamp(0, r.item.value))),
                      ]),
                      const SizedBox(height: 6),
                      Text(
                          'Based on the table: ${switch (d) { Damage.minor => '15%', Damage.major => '60%', _ => '100%' }} of ${rm(r.item.value)} replacement value. You can lower it. The renter can accept or dispute.',
                          style: T.cap.copyWith(fontSize: 13)),
                    ]),
                  ),
                ]),
        ),
      ]),
    );
  }
}
