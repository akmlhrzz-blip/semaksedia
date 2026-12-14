import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../data.dart';
import '../theme.dart';
import '../ui.dart';
import 'rental.dart';

class _RingPainter extends CustomPainter {
  final double v;
  final Color color;
  _RingPainter(this.v, this.color);
  @override
  void paint(Canvas c, Size s) {
    final r = Rect.fromLTWH(6, 6, s.width - 12, s.height - 12);
    final base = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 9
      ..strokeCap = StrokeCap.round
      ..color = Colors.white12;
    c.drawArc(r, 0, math.pi * 2, false, base);
    c.drawArc(r, -math.pi / 2, math.pi * 2 * v, false, base..color = color);
  }

  @override
  bool shouldRepaint(_RingPainter o) => o.v != v;
}

class _Ring extends StatelessWidget {
  final double value;
  final String label;
  final Color color;
  const _Ring(this.value, this.label, this.color);
  @override
  Widget build(BuildContext context) => TweenAnimationBuilder<double>(
        tween: Tween(end: value),
        duration: const Duration(milliseconds: 1300),
        curve: Curves.easeOutCubic,
        builder: (_, v, __) => SizedBox(
          width: 92,
          height: 92,
          child: CustomPaint(
              painter: _RingPainter(v, color),
              child: Center(child: Text('${(v * 100).round()}%', style: T.h2.copyWith(fontSize: 20)))),
        ),
      );
}

class _Stat extends StatelessWidget {
  final int v;
  final String label;
  const _Stat(this.v, this.label);
  @override
  Widget build(BuildContext context) => Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        CountUp(v, style: T.h1.copyWith(fontSize: 34, color: C.lime)),
        const SizedBox(height: 2),
        Text(label, style: T.cap.copyWith(fontSize: 12)),
      ]));
}

class _Metric extends StatelessWidget {
  final int n;
  final String title;
  final IconData icon;
  final Widget child;
  const _Metric(this.n, this.title, this.icon, this.child);
  @override
  Widget build(BuildContext context) => FadeSlide(
        index: n,
        child: Padding(
          padding: const EdgeInsets.only(bottom: 14),
          child: Glass(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                Container(
                    width: 30,
                    height: 30,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(color: C.lime.withValues(alpha: .16), shape: BoxShape.circle),
                    child: Text('$n', style: const TextStyle(color: C.lime, fontWeight: FontWeight.w800, fontSize: 13))),
                const SizedBox(width: 10),
                Expanded(child: Text(title, style: T.h3)),
                Icon(icon, color: C.sage, size: 20),
              ]),
              const SizedBox(height: 16),
              child,
            ]),
          ),
        ),
      );
}

// ───────────────────────── scorecard ─────────────────────────

class ScorecardScreen extends StatelessWidget {
  const ScorecardScreen({super.key});
  @override
  Widget build(BuildContext context) => Scroller(children: [
        const FadeSlide(child: Text('Pilot scorecard', style: T.h1)),
        const SizedBox(height: 8),
        const FadeSlide(
            index: 1,
            child: Row(children: [
              Pill('Mock data', color: C.warn, icon: CupertinoIcons.info_circle),
              SizedBox(width: 8),
              Expanded(child: Text('Illustrative only. Real figures come from the pilot.', style: T.cap)),
            ])),
        const SizedBox(height: 18),
        const _Metric(1, 'Supply & demand', CupertinoIcons.arrow_up_arrow_down, Row(children: [
          _Stat(14, 'approved\nlistings'),
          _Stat(5, 'requesting\nclubs'),
          _Stat(9, 'completed\nrentals'),
        ])),
        _Metric(2, 'Handover & return', CupertinoIcons.arrow_2_squarepath, Row(children: [
          const _Ring(.88, 'on time', C.ok),
          const SizedBox(width: 22),
          const _Stat(1, 'open\ndisputes'),
          const _Stat(2, 'damage /\nloss cases'),
        ])),
        _Metric(3, 'Willingness to pay', CupertinoIcons.money_dollar_circle, Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Text('Interview feedback (12 responses)', style: T.cap),
          const SizedBox(height: 12),
          _bar('Would pay a small fee', 7 / 12, C.lime),
          const SizedBox(height: 10),
          _bar('Prefer free', 5 / 12, C.info),
          const SizedBox(height: 14),
          const Text('Actual paid bookings: not recorded. Payments are not authorised in the pilot.', style: T.cap),
        ])),
        _Metric(4, 'SDG 12.5 reuse', CupertinoIcons.leaf_arrow_circlepath, const Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            _Stat(9, 'completed\nreuses'),
            _Stat(7, 'unique items\nreused'),
            _Stat(2, 'avoided\npurchases'),
          ]),
          SizedBox(height: 12),
          Text('Avoided purchases are counted only when the renter verifies they intended to buy.', style: T.cap),
        ])),
      ]);

  static Widget _bar(String label, double v, Color c) => Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(label, style: T.bodyW.copyWith(fontSize: 13)),
        const SizedBox(height: 6),
        TweenAnimationBuilder<double>(
          tween: Tween(end: v),
          duration: const Duration(milliseconds: 1000),
          curve: Curves.easeOutCubic,
          builder: (_, x, __) => ClipRRect(
              borderRadius: BorderRadius.circular(6),
              child: LinearProgressIndicator(value: x, minHeight: 10, backgroundColor: Colors.white12, color: c)),
        ),
      ]);
}

// ───────────────────────── verification ─────────────────────────

class VerifyScreen extends StatelessWidget {
  const VerifyScreen({super.key});
  @override
  Widget build(BuildContext context) => ListenableBuilder(
        listenable: app,
        builder: (context, _) => Scroller(children: [
          const FadeSlide(child: Text('Verification', style: T.h1)),
          const SizedBox(height: 6),
          const FadeSlide(index: 1, child: Text('Only verified reps can list items or approve bookings.', style: T.body)),
          const SizedBox(height: 18),
          for (var i = 0; i < app.verifications.length; i++)
            FadeSlide(
              index: i + 2,
              child: Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: _verifyCard(context, app.verifications[i]),
              ),
            ),
        ]),
      );

  Widget _verifyCard(BuildContext context, VerifyReq v) {
    final pending = v.status == 'pending';
    return Glass(
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Container(
              width: 46,
              height: 46,
              alignment: Alignment.center,
              decoration: const BoxDecoration(shape: BoxShape.circle, gradient: LinearGradient(colors: [C.lime, C.sage])),
              child: Text(v.name.split(' ').map((e) => e[0]).take(2).join(), style: const TextStyle(fontWeight: FontWeight.w800, color: C.ink))),
          const SizedBox(width: 14),
          Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(v.name, style: T.h3),
            Text(v.club, style: T.cap.copyWith(fontSize: 13)),
          ])),
          AnimatedSwitcher(
              duration: const Duration(milliseconds: 300),
              child: pending
                  ? const Pill('Pending', color: C.warn, key: ValueKey('p'))
                  : Pill(v.status == 'approved' ? 'Approved' : 'Rejected',
                      color: v.status == 'approved' ? C.ok : C.bad, key: ValueKey(v.status))),
        ]),
        const SizedBox(height: 10),
        Text('Requesting: ${v.role}', style: T.body.copyWith(fontSize: 13)),
        AnimatedSize(
          duration: const Duration(milliseconds: 320),
          curve: Curves.easeOutCubic,
          child: pending
              ? Padding(
                  padding: const EdgeInsets.only(top: 14),
                  child: Row(children: [
                    Expanded(child: GlassButton('Reject', primary: false, danger: true, onTap: () => app.decideVerify(v, false))),
                    const SizedBox(width: 12),
                    Expanded(
                        child: GlassButton('Approve', icon: CupertinoIcons.checkmark_alt, onTap: () {
                      app.decideVerify(v, true);
                      toast(context, '${v.name} verified');
                    })),
                  ]))
              : const SizedBox(width: double.infinity),
        ),
      ]),
    );
  }
}

// ───────────────────────── disputes ─────────────────────────

class DisputesScreen extends StatelessWidget {
  const DisputesScreen({super.key});
  @override
  Widget build(BuildContext context) => ListenableBuilder(
        listenable: app,
        builder: (context, _) {
          final list = app.disputes;
          return Scroller(children: [
            const FadeSlide(child: Text('Disputes', style: T.h1)),
            const SizedBox(height: 6),
            const FadeSlide(index: 1, child: Text('Review both sides, then uphold, reduce or waive the charge.', style: T.body)),
            const SizedBox(height: 18),
            if (list.isEmpty)
              const Padding(
                  padding: EdgeInsets.only(top: 50),
                  child: Column(children: [
                    Icon(CupertinoIcons.checkmark_seal, size: 56, color: C.faint),
                    SizedBox(height: 12),
                    Text('No open disputes', style: T.h3),
                  ]))
            else
              for (var i = 0; i < list.length; i++)
                FadeSlide(
                  index: i + 2,
                  child: Glass(
                    onTap: () => showGlassSheet(context, (_) => _DisputeDetail(list[i])),
                    child: Row(children: [
                      ItemThumb(list[i].item.asset, size: 60),
                      const SizedBox(width: 14),
                      Expanded(
                          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Text(list[i].item.name, style: T.h3),
                        Text('${list[i].renter} vs ${clubs[list[i].item.club]!.name}', style: T.cap.copyWith(fontSize: 13)),
                        const SizedBox(height: 7),
                        Pill('Charge ${rm(list[i].charge)}', color: C.bad),
                      ])),
                      const Icon(CupertinoIcons.chevron_right, size: 15, color: C.faint),
                    ]),
                  ),
                ),
          ]);
        },
      );
}

class _DisputeDetail extends StatelessWidget {
  final Rental r;
  const _DisputeDetail(this.r);
  @override
  Widget build(BuildContext context) {
    void decide(String how, int amount) {
      app.resolve(r, how, amount);
      Navigator.pop(context);
      toast(context, 'Dispute resolved: $how');
    }

    return SingleChildScrollView(
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [
        Text('${r.item.name} · dispute', style: T.h1.copyWith(fontSize: 22)),
        const SizedBox(height: 16),
        const Text('OWNER\'S REPORT', style: T.label),
        const SizedBox(height: 6),
        Text('${damageLabel(r.damage)} · ${rm(r.charge)}', style: T.h3),
        Text(r.damageNote, style: T.body),
        const SizedBox(height: 16),
        const Text('RENTER\'S RESPONSE', style: T.label),
        const SizedBox(height: 6),
        Text(r.disputeReason, style: T.bodyW),
        const SizedBox(height: 16),
        const PhotoSlots(),
        const SizedBox(height: 22),
        GlassButton('Uphold charge (${rm(r.charge)})', onTap: () => decide('charge upheld', r.charge)),
        const SizedBox(height: 10),
        GlassButton('Reduce by half (${rm((r.charge / 2).round())})', primary: false, onTap: () => decide('charge reduced', (r.charge / 2).round())),
        const SizedBox(height: 10),
        GlassButton('Waive charge', primary: false, onTap: () => decide('charge waived', 0)),
      ]),
    );
  }
}
