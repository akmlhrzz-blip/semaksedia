import 'dart:math' as math;
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'data.dart';
import 'nav.dart';
import 'screens/admin.dart';
import 'screens/rep.dart';
import 'screens/renter.dart';
import 'screens/shared.dart';
import 'screens/welcome.dart';
import 'theme.dart';
import 'ui.dart';

void main() => runApp(const SemakSediaApp());

class _Scroll extends MaterialScrollBehavior {
  @override
  Set<PointerDeviceKind> get dragDevices => {PointerDeviceKind.touch, PointerDeviceKind.mouse, PointerDeviceKind.trackpad};
  @override
  ScrollPhysics getScrollPhysics(BuildContext context) => const BouncingScrollPhysics();
}

class SemakSediaApp extends StatelessWidget {
  const SemakSediaApp({super.key});
  @override
  Widget build(BuildContext context) => MaterialApp(
        title: 'SemakSedia',
        debugShowCheckedModeBanner: false,
        theme: buildTheme(),
        scrollBehavior: _Scroll(),
        builder: (ctx, child) => PhoneFrame(child: child!),
        home: const WelcomeScreen(),
      );
}

/// On wide screens (desktop / browser) show the app inside a phone-shaped frame.
class PhoneFrame extends StatelessWidget {
  final Widget child;
  const PhoneFrame({super.key, required this.child});
  @override
  Widget build(BuildContext context) {
    final mq = MediaQuery.of(context);
    if (mq.size.width < 600) return child;
    final h = math.min(mq.size.height - 28, 900.0);
    final w = math.min(h * .47, 430.0);
    return Container(
      color: const Color(0xFF050E0B),
      alignment: Alignment.center,
      child: Container(
        width: w + 14,
        height: h + 14,
        padding: const EdgeInsets.all(7),
        decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(52),
            color: const Color(0xFF16261F),
            border: Border.all(color: Colors.white24, width: 1.5),
            boxShadow: [BoxShadow(color: C.sage.withValues(alpha: .18), blurRadius: 60)]),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(46),
          child: MediaQuery(
            data: mq.copyWith(size: Size(w, h), padding: const EdgeInsets.only(top: 48, bottom: 14)),
            child: Stack(children: [
              Positioned.fill(child: child),
              Positioned(
                  top: 10,
                  left: 0,
                  right: 0,
                  child: IgnorePointer(
                      child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                    const Padding(
                        padding: EdgeInsets.only(left: 30),
                        child: Text('9:41', style: TextStyle(
                                fontFamily: 'SFProText',
                                decoration: TextDecoration.none,
                                fontWeight: FontWeight.w600,
                                fontSize: 15,
                                color: Colors.white))),
                    Container(
                        width: 96,
                        height: 28,
                        decoration: BoxDecoration(color: Colors.black, borderRadius: BorderRadius.circular(20))),
                    const Padding(
                        padding: EdgeInsets.only(right: 26),
                        child: Row(children: [
                          Icon(Icons.signal_cellular_alt, size: 15, color: Colors.white),
                          SizedBox(width: 4),
                          Icon(Icons.wifi, size: 15, color: Colors.white),
                          SizedBox(width: 4),
                          Icon(Icons.battery_full, size: 16, color: Colors.white),
                        ])),
                  ]))),
            ]),
          ),
        ),
      ),
    );
  }
}

class AppShell extends StatefulWidget {
  const AppShell({super.key});
  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  int idx = 0;
  Role? last;

  List<(NavItem, Widget)> tabs(Role r) => switch (r) {
        Role.renter => [
            (const NavItem(CupertinoIcons.house, CupertinoIcons.house_fill, 'Browse'), const BrowseScreen()),
            (const NavItem(CupertinoIcons.cube_box, CupertinoIcons.cube_box_fill, 'Rentals'), const MyRentalsScreen()),
            (const NavItem(CupertinoIcons.doc_text, CupertinoIcons.doc_text_fill, 'Policy'), const PolicyScreen()),
            (const NavItem(CupertinoIcons.person, CupertinoIcons.person_fill, 'Profile'), const ProfileScreen()),
          ],
        Role.rep => [
            (const NavItem(CupertinoIcons.square_grid_2x2, CupertinoIcons.square_grid_2x2_fill, 'Dashboard'),
                const DashboardScreen()),
            (const NavItem(CupertinoIcons.archivebox, CupertinoIcons.archivebox_fill, 'Inventory'),
                const InventoryScreen()),
            (const NavItem(CupertinoIcons.tray_full, CupertinoIcons.tray_full_fill, 'Requests'), const RequestsScreen()),
            (const NavItem(CupertinoIcons.person, CupertinoIcons.person_fill, 'Profile'), const ProfileScreen()),
          ],
        Role.admin => [
            (const NavItem(CupertinoIcons.chart_bar, CupertinoIcons.chart_bar_fill, 'Scorecard'),
                const ScorecardScreen()),
            (const NavItem(CupertinoIcons.checkmark_shield, CupertinoIcons.checkmark_shield_fill, 'Verify'),
                const VerifyScreen()),
            (const NavItem(CupertinoIcons.exclamationmark_bubble, CupertinoIcons.exclamationmark_bubble_fill, 'Disputes'),
                const DisputesScreen()),
            (const NavItem(CupertinoIcons.person, CupertinoIcons.person_fill, 'Profile'), const ProfileScreen()),
          ],
      };

  @override
  Widget build(BuildContext context) => ListenableBuilder(
        listenable: app,
        builder: (context, _) {
          if (last != app.role) {
            last = app.role;
            idx = 0;
          }
          final t = tabs(app.role);
          return AppBackground(
            child: Scaffold(
              backgroundColor: Colors.transparent,
              extendBody: true,
              body: AnimatedSwitcher(
                duration: const Duration(milliseconds: 380),
                switchInCurve: Curves.easeOutCubic,
                transitionBuilder: (c, a) => FadeTransition(
                    opacity: a,
                    child: SlideTransition(
                        position: Tween(begin: const Offset(0, .02), end: Offset.zero).animate(a), child: c)),
                child: KeyedSubtree(key: ValueKey('${app.role.name}-$idx'), child: t[idx].$2),
              ),
              bottomNavigationBar:
                  FloatingNavBar(items: [for (final e in t) e.$1], index: idx, onChanged: (i) => setState(() => idx = i)),
            ),
          );
        },
      );
}
