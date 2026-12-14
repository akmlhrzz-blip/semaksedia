import 'package:flutter/material.dart';
import '../data.dart';
import '../theme.dart';
import '../ui.dart';
import 'welcome.dart';

// ───────────────────────── policy / terms ─────────────────────────

class DraftBanner extends StatelessWidget {
  const DraftBanner({super.key});
  @override
  Widget build(BuildContext context) => Glass(
        tint: C.warn,
        radius: 18,
        padding: const EdgeInsets.all(14),
        child: const Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Icon(CupertinoIcons.exclamationmark_triangle_fill, color: C.warn, size: 18),
          SizedBox(width: 10),
          Expanded(
              child: Text(
                  'Draft policy ($termsVersion). Amounts are placeholders until campus stakeholders approve the pilot rules.',
                  style: TextStyle(fontSize: 13, height: 1.4, color: C.text))),
        ]),
      );
}

class ChargesTable extends StatelessWidget {
  const ChargesTable({super.key});
  static const rows = [
    ('Rental fee', 'None during the pilot', C.ok),
    ('Deposit', 'To be decided. Not collected in this prototype', C.muted),
    ('Late return', 'RM 5 per day after the agreed end date', C.warn),
    ('Minor damage', 'Up to 15% of the item\'s replacement value', C.warn),
    ('Major damage', 'Up to 60% of replacement value (repair or parts)', C.bad),
    ('Lost / missing', '100% of replacement value', C.bad),
    ('Cancellation', 'Free up to 24h before pickup', C.ok),
  ];
  @override
  Widget build(BuildContext context) => Glass(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
        child: Column(children: [
          for (var i = 0; i < rows.length; i++) ...[
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 11),
              child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Container(
                    width: 8,
                    height: 8,
                    margin: const EdgeInsets.only(top: 5, right: 10),
                    decoration: BoxDecoration(color: rows[i].$3, shape: BoxShape.circle)),
                SizedBox(width: 104, child: Text(rows[i].$1, style: T.h3.copyWith(fontSize: 15))),
                Expanded(child: Text(rows[i].$2, style: T.body.copyWith(fontSize: 13))),
              ]),
            ),
            if (i < rows.length - 1) Divider(height: 1, color: Colors.white.withValues(alpha: .1)),
          ],
        ]),
      );
}

class _Expand extends StatefulWidget {
  final IconData icon;
  final String title;
  final List<String> points;
  final bool open;
  const _Expand(this.icon, this.title, this.points, {this.open = false});
  @override
  State<_Expand> createState() => _ExpandState();
}

class _ExpandState extends State<_Expand> {
  late bool open = widget.open;
  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: 10),
        child: Glass(
          onTap: () => setState(() => open = !open),
          padding: const EdgeInsets.all(16),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              Icon(widget.icon, color: C.lime, size: 20),
              const SizedBox(width: 12),
              Expanded(child: Text(widget.title, style: T.h3)),
              AnimatedRotation(
                  turns: open ? .25 : 0,
                  duration: const Duration(milliseconds: 280),
                  child: const Icon(CupertinoIcons.chevron_right, size: 16, color: C.muted)),
            ]),
            AnimatedSize(
              duration: const Duration(milliseconds: 320),
              curve: Curves.easeOutCubic,
              alignment: Alignment.topCenter,
              child: open
                  ? Padding(
                      padding: const EdgeInsets.only(top: 12),
                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        for (final p in widget.points)
                          Padding(
                              padding: const EdgeInsets.only(bottom: 8),
                              child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                                const Padding(
                                    padding: EdgeInsets.only(top: 7, right: 10),
                                    child: Icon(Icons.circle, size: 5, color: C.sage)),
                                Expanded(child: Text(p, style: T.body.copyWith(fontSize: 15))),
                              ])),
                      ]))
                  : const SizedBox(width: double.infinity),
            ),
          ]),
        ),
      );
}

/// Full rental terms: used on the Policy tab and in the request flow.
class TermsBody extends StatelessWidget {
  final bool startOpen;
  const TermsBody({super.key, this.startOpen = false});
  @override
  Widget build(BuildContext context) => Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const DraftBanner(),
        const SectionTitle('Charges & liability'),
        const ChargesTable(),
        const SizedBox(height: 18),
        _Expand(CupertinoIcons.calendar, 'Booking & approval', const [
          'Only verified students and club representatives can request items.',
          'The owning club approves or declines every request. Approval is not automatic.',
          'Items are for the stated purpose and dates only. No sub-letting.',
        ], open: startOpen),
        const _Expand(CupertinoIcons.arrow_up_arrow_down, 'Pickup & return', [
          'Self-pickup at the club storeroom. Both sides confirm condition and accessories on handover.',
          'Return on time to the same place. The owner inspects and confirms the return.',
          'The condition checklist and photos are the reference if there is a disagreement.',
        ]),
        const _Expand(CupertinoIcons.hammer, 'Condition & damage', [
          'You are responsible for the item from pickup until the owner confirms its return.',
          'If the item is damaged, lost or incomplete, the owner files a report with notes and photos.',
          'Charges follow the table above. You can accept the report or dispute it.',
          'Settlement happens offline per club policy. SemakSedia does not process payments in the pilot.',
        ]),
        const _Expand(CupertinoIcons.clock, 'Late return & cancellation', [
          'Tell the owner as early as possible if you need more time.',
          'Late returns may be charged per day and may affect future requests.',
          'Cancel at least 24 hours before pickup to avoid any penalty.',
        ]),
        const _Expand(CupertinoIcons.chat_bubble_2, 'Disputes', [
          'Raise a dispute from the rental page with your reason and evidence.',
          'Pilot support reviews both sides and can uphold, reduce or waive the charge.',
        ]),
      ]);
}

class PolicyScreen extends StatelessWidget {
  const PolicyScreen({super.key});
  @override
  Widget build(BuildContext context) => Scroller(children: const [
        FadeSlide(child: Text('Rental policy', style: T.h1)),
        SizedBox(height: 6),
        FadeSlide(index: 1, child: Text('What you agree to when you borrow, and what happens if something breaks.', style: T.body)),
        SizedBox(height: 16),
        FadeSlide(index: 2, child: TermsBody(startOpen: true)),
      ]);
}

// ───────────────────────── notifications ─────────────────────────

class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key});
  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  @override
  void initState() {
    super.initState();
    Future.delayed(const Duration(milliseconds: 1600), () {
      if (mounted) app.readAll();
    });
  }

  @override
  Widget build(BuildContext context) => SubPage(
        title: 'Notifications',
        body: ListenableBuilder(
          listenable: app,
          builder: (_, __) => Scroller(bottom: 40, children: [
            for (var i = 0; i < app.notices.length; i++)
              FadeSlide(
                index: i,
                child: Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: Glass(
                    child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                            shape: BoxShape.circle, color: _c(app.notices[i].kind).withValues(alpha: .18)),
                        child: Icon(_i(app.notices[i].kind), size: 20, color: _c(app.notices[i].kind)),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Row(children: [
                          Expanded(child: Text(app.notices[i].title, style: T.h3)),
                          if (app.notices[i].unread)
                            Container(width: 8, height: 8, decoration: const BoxDecoration(color: C.lime, shape: BoxShape.circle)),
                        ]),
                        const SizedBox(height: 4),
                        Text(app.notices[i].body, style: T.body.copyWith(fontSize: 15)),
                        const SizedBox(height: 6),
                        Text(app.notices[i].when, style: T.cap),
                      ])),
                    ]),
                  ),
                ),
              ),
          ]),
        ),
      );

  Color _c(String k) => switch (k) { 'ok' => C.ok, 'warn' => C.warn, _ => C.info };
  IconData _i(String k) => switch (k) {
        'ok' => CupertinoIcons.checkmark_circle_fill,
        'warn' => CupertinoIcons.exclamationmark_triangle_fill,
        _ => CupertinoIcons.bell_fill
      };
}

// ───────────────────────── profile ─────────────────────────

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});
  @override
  Widget build(BuildContext context) => ListenableBuilder(
        listenable: app,
        builder: (context, _) => Scroller(children: [
          FadeSlide(
            child: Column(children: [
              Container(
                width: 92,
                height: 92,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: const LinearGradient(colors: [C.lime, C.sage]),
                    boxShadow: [BoxShadow(color: C.sage.withValues(alpha: .4), blurRadius: 30)]),
                child: const Text('AH', style: TextStyle(fontSize: 34, fontWeight: FontWeight.w800, color: C.ink)),
              ),
              const SizedBox(height: 14),
              Text(app.userName, style: T.h2),
              const SizedBox(height: 4),
              Text(app.email, style: T.body),
              const SizedBox(height: 10),
              const Pill('Verified · UNITEN', icon: CupertinoIcons.checkmark_seal_fill),
            ]),
          ),
          const SizedBox(height: 24),
          FadeSlide(
            index: 1,
            child: Glass(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                const Text('DEMO · VIEW AS', style: T.label),
                const SizedBox(height: 12),
                Segmented(
                    labels: const ['Renter', 'Club rep', 'Admin'],
                    index: app.role.index,
                    onChanged: (i) => app.setRole(Role.values[i])),
                const SizedBox(height: 12),
                Text(
                    switch (app.role) {
                      Role.renter => 'Borrow gear from other clubs.',
                      Role.rep => 'Manage ${clubs[app.myClub]!.name}: inventory, listings and requests.',
                      Role.admin => 'Verify users, resolve disputes and track the pilot scorecard.',
                    },
                    style: T.cap.copyWith(fontSize: 13)),
              ]),
            ),
          ),
          const SizedBox(height: 14),
          FadeSlide(index: 2, child: _row(context, CupertinoIcons.bell, 'Notifications', const NotificationsScreen(), badge: app.unread)),
          FadeSlide(
              index: 3,
              child: _row(context, CupertinoIcons.doc_text, 'Rental policy & charges',
                  const SubPage(title: 'Rental policy', body: PolicyScreen()))),
          const SectionTitle('Coming later'),
          const FadeSlide(
              index: 4,
              child: Wrap(spacing: 10, runSpacing: 10, children: [
                _Locked('Sales', CupertinoIcons.tag),
                _Locked('Delivery riders', CupertinoIcons.bus),
                _Locked('Payments & deposits', CupertinoIcons.creditcard),
                _Locked('Student listings', CupertinoIcons.person_2),
              ])),
          const SizedBox(height: 10),
          const FadeSlide(
              index: 5,
              child: Text('These need campus policy approval before they can be switched on.', style: T.cap)),
          const SizedBox(height: 26),
          FadeSlide(
              index: 6,
              child: GlassButton('Sign out',
                  primary: false,
                  danger: true,
                  icon: CupertinoIcons.square_arrow_right,
                  onTap: () => Navigator.of(context)
                      .pushAndRemoveUntil(CupertinoPageRoute(builder: (_) => const WelcomeScreen()), (_) => false))),
        ]),
      );

  Widget _row(BuildContext c, IconData i, String t, Widget page, {int badge = 0}) => Padding(
        padding: const EdgeInsets.only(bottom: 10),
        child: Glass(
          onTap: () => push(c, page),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 15),
          child: Row(children: [
            Icon(i, color: C.lime, size: 21),
            const SizedBox(width: 14),
            Expanded(child: Text(t, style: T.h3)),
            if (badge > 0) Pill('$badge new', color: C.lime),
            const SizedBox(width: 8),
            const Icon(CupertinoIcons.chevron_right, size: 15, color: C.faint),
          ]),
        ),
      );
}

class _Locked extends StatelessWidget {
  final String t;
  final IconData i;
  const _Locked(this.t, this.i);
  @override
  Widget build(BuildContext context) => Opacity(
        opacity: .55,
        child: Glass(
          radius: 16,
          blur: 10,
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          child: Row(mainAxisSize: MainAxisSize.min, children: [
            Icon(i, size: 16, color: C.muted),
            const SizedBox(width: 8),
            Text(t, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: C.muted)),
            const SizedBox(width: 8),
            const Icon(CupertinoIcons.lock_fill, size: 12, color: C.faint),
          ]),
        ),
      );
}
