import 'package:flutter/material.dart';
import '../data.dart';
import '../main.dart';
import '../theme.dart';
import '../ui.dart';

class WelcomeScreen extends StatefulWidget {
  const WelcomeScreen({super.key});
  @override
  State<WelcomeScreen> createState() => _WelcomeScreenState();
}

class _WelcomeScreenState extends State<WelcomeScreen> {
  final _pc = PageController();
  int _page = 0;

  static const _slides = [
    (CupertinoIcons.archivebox_fill, 'Your club\'s gear,\nin one place', 'Record every item and its condition. Inventory stays private until your club chooses to list it.'),
    (CupertinoIcons.search, 'Borrow what\nyou need', 'Search gear that other clubs have opted in, request your dates and get owner approval.'),
    (CupertinoIcons.arrow_2_circlepath, 'Reuse it.\nReturn it right.', 'Two-sided pickup and return checks keep everyone accountable and cut campus waste (SDG 12.5).'),
  ];

  @override
  void dispose() {
    _pc.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AppBackground(
        child: Scaffold(
          backgroundColor: Colors.transparent,
          body: SafeArea(
            child: Column(children: [
              const SizedBox(height: 28),
              FadeSlide(
                  dy: -16,
                  child: Image.asset('assets/logo.png', width: 220, filterQuality: FilterQuality.high)),
              const SizedBox(height: 6),
              const FadeSlide(
                  index: 2,
                  child: Text('Share what\'s idle. Borrow what you need.',
                      style: TextStyle(color: C.sage, fontSize: 15, fontWeight: FontWeight.w600))),
              Expanded(
                child: PageView.builder(
                  controller: _pc,
                  itemCount: _slides.length,
                  onPageChanged: (i) => setState(() => _page = i),
                  itemBuilder: (_, i) {
                    final s = _slides[i];
                    return Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 26, vertical: 30),
                      child: Glass(
                        radius: 34,
                        padding: const EdgeInsets.all(28),
                        child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                          FadeSlide(
                            index: 3,
                            child: Container(
                              width: 92,
                              height: 92,
                              decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: Colors.white.withValues(alpha: .1),
                                  border: Border.all(color: Colors.white.withValues(alpha: .25))),
                              child: Icon(s.$1, size: 40, color: C.lime),
                            ),
                          ),
                          const SizedBox(height: 28),
                          FadeSlide(index: 4, child: Text(s.$2, textAlign: TextAlign.center, style: T.h1)),
                          const SizedBox(height: 14),
                          FadeSlide(index: 5, child: Text(s.$3, textAlign: TextAlign.center, style: T.body)),
                        ]),
                      ),
                    );
                  },
                ),
              ),
              Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                for (var i = 0; i < _slides.length; i++)
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 300),
                    curve: Curves.easeOutCubic,
                    margin: const EdgeInsets.symmetric(horizontal: 4),
                    width: i == _page ? 24 : 8,
                    height: 8,
                    decoration: BoxDecoration(
                        color: i == _page ? C.lime : Colors.white30, borderRadius: BorderRadius.circular(4)),
                  ),
              ]),
              Padding(
                padding: const EdgeInsets.fromLTRB(26, 22, 26, 10),
                child: GlassButton(_page == _slides.length - 1 ? 'Get started' : 'Next',
                    icon: CupertinoIcons.arrow_right,
                    onTap: () => _page == _slides.length - 1
                        ? push(context, const SignInScreen())
                        : _pc.nextPage(duration: const Duration(milliseconds: 450), curve: Curves.easeOutCubic)),
              ),
              Padding(
                  padding: const EdgeInsets.only(bottom: 14),
                  child: GestureDetector(
                      onTap: () => push(context, const SignInScreen()),
                      child: const Text('I already have an account', style: TextStyle(color: C.muted, fontSize: 13)))),
            ]),
          ),
        ),
      );
}

class SignInScreen extends StatefulWidget {
  const SignInScreen({super.key});
  @override
  State<SignInScreen> createState() => _SignInScreenState();
}

class _SignInScreenState extends State<SignInScreen> {
  Role role = Role.renter;
  final _email = TextEditingController(text: 'aiman@uniten.edu.my');

  static const _opts = [
    (Role.renter, CupertinoIcons.search, 'Student organiser', 'Browse gear and request to borrow'),
    (Role.rep, CupertinoIcons.archivebox_fill, 'Club representative', 'Manage inventory, approve requests'),
    (Role.admin, CupertinoIcons.shield_fill, 'Pilot admin (demo)', 'Verify users, resolve disputes, view scorecard'),
  ];

  @override
  Widget build(BuildContext context) => SubPage(
        title: 'Sign in',
        bottom: GlassButton('Continue', icon: CupertinoIcons.arrow_right, onTap: () {
          app.setRole(role);
          Navigator.of(context).pushAndRemoveUntil(
              PageRouteBuilder(
                  transitionDuration: const Duration(milliseconds: 650),
                  pageBuilder: (_, a, __) => FadeTransition(opacity: a, child: const AppShell())),
              (_) => false);
        }),
        body: Scroller(bottom: 30, children: [
          const FadeSlide(child: Text('Welcome back', style: T.h1)),
          const SizedBox(height: 6),
          const FadeSlide(index: 1, child: Text('Use your UNITEN email. This is a mock sign-in for the prototype.', style: T.body)),
          const SizedBox(height: 22),
          FadeSlide(index: 2, child: GlassField(controller: _email, hint: 'UNITEN email', icon: CupertinoIcons.mail)),
          const SizedBox(height: 26),
          const FadeSlide(index: 3, child: Text('CONTINUE AS', style: T.label)),
          const SizedBox(height: 12),
          for (var i = 0; i < _opts.length; i++)
            FadeSlide(
              index: 4 + i,
              child: Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Glass(
                  tint: role == _opts[i].$1 ? C.lime : null,
                  strength: role == _opts[i].$1 ? 1.5 : 1,
                  onTap: () => setState(() => role = _opts[i].$1),
                  child: Row(children: [
                    Icon(_opts[i].$2, color: role == _opts[i].$1 ? C.lime : C.muted),
                    const SizedBox(width: 14),
                    Expanded(
                        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text(_opts[i].$3, style: T.h3),
                      const SizedBox(height: 2),
                      Text(_opts[i].$4, style: T.cap.copyWith(fontSize: 13)),
                    ])),
                    AnimatedScale(
                        scale: role == _opts[i].$1 ? 1 : 0,
                        duration: const Duration(milliseconds: 260),
                        curve: Curves.easeOutBack,
                        child: const Icon(CupertinoIcons.checkmark_circle_fill, color: C.lime)),
                  ]),
                ),
              ),
            ),
          const SizedBox(height: 8),
          const FadeSlide(
              index: 8,
              child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Icon(CupertinoIcons.lock_shield, size: 16, color: C.sage),
                SizedBox(width: 8),
                Expanded(
                    child: Text(
                        'In the pilot, club reps and organisers are verified before they can list or book. No payments are processed.',
                        style: T.cap)),
              ])),
        ]),
      );
}
