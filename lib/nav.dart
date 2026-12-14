import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'theme.dart';

class NavItem {
  final IconData icon, active;
  final String label;
  const NavItem(this.icon, this.active, this.label);
}

/// Compact floating glass tab bar: icons only, centred, with a springy sliding highlight.
class FloatingNavBar extends StatelessWidget {
  final List<NavItem> items;
  final int index;
  final ValueChanged<int> onChanged;
  const FloatingNavBar({super.key, required this.items, required this.index, required this.onChanged});

  static const _slot = 66.0; // width of one icon slot
  static const _pad = 8.0;
  static const _height = 60.0;

  @override
  Widget build(BuildContext context) {
    final bottom = MediaQuery.paddingOf(context).bottom;
    final width = items.length * _slot + _pad * 2 + 2; // +2 for the border
    return DecoratedBox(
      decoration: const BoxDecoration(
          gradient: LinearGradient(
              begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Color(0x00000000), Color(0xB3000000)])),
      child: Padding(
      padding: EdgeInsets.only(top: 26, bottom: 10 + bottom),
      child: Align(
        alignment: Alignment.bottomCenter,
        heightFactor: 1,
        child: DecoratedBox(
          decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(_height),
              boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: .35), blurRadius: 28, offset: const Offset(0, 10))]),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(_height),
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 28, sigmaY: 28),
              child: Container(
                width: width,
                height: _height,
                padding: const EdgeInsets.symmetric(horizontal: _pad),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(_height),
                  gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [Colors.white.withValues(alpha: .13), Colors.white.withValues(alpha: .05)]),
                  border: Border.all(color: Colors.white.withValues(alpha: .2)),
                ),
                child: Stack(alignment: Alignment.centerLeft, children: [
                  AnimatedPositioned(
                    duration: const Duration(milliseconds: 420),
                    curve: Curves.easeOutBack,
                    left: index * _slot + (_slot - 46) / 2,
                    width: 46,
                    height: 46,
                    child: Container(
                        decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: Colors.white.withValues(alpha: .16),
                            border: Border.all(color: Colors.white.withValues(alpha: .3)))),
                  ),
                  Row(children: [
                    for (var i = 0; i < items.length; i++)
                      SizedBox(
                        width: _slot,
                        child: GestureDetector(
                          behavior: HitTestBehavior.opaque,
                          onTap: () {
                            if (i != index) HapticFeedback.selectionClick();
                            onChanged(i);
                          },
                          child: Semantics(
                            label: items[i].label,
                            button: true,
                            child: Center(
                              child: AnimatedScale(
                                  scale: i == index ? 1.1 : 1,
                                  duration: const Duration(milliseconds: 320),
                                  curve: Curves.easeOutBack,
                                  child: Icon(i == index ? items[i].active : items[i].icon,
                                      size: 25, color: i == index ? C.lime : Colors.white70)),
                            ),
                          ),
                        ),
                      ),
                  ]),
                ]),
              ),
            ),
          ),
        ),
      ),
    ));
  }
}
