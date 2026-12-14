import 'dart:ui';
import 'package:flutter/cupertino.dart' show CupertinoPageRoute, CupertinoIcons;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'theme.dart';

export 'package:flutter/cupertino.dart' show CupertinoIcons, CupertinoPageRoute;

// ───────────────────────── helpers ─────────────────────────

Future<T?> push<T>(BuildContext c, Widget w) =>
    Navigator.of(c).push<T>(CupertinoPageRoute(builder: (_) => w));

const _months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
String fmtDate(DateTime d) => '${d.day} ${_months[d.month - 1]}';
String fmtRange(DateTime a, DateTime b) =>
    (a.year == b.year && a.month == b.month && a.day == b.day) ? fmtDate(a) : '${fmtDate(a)} – ${fmtDate(b)}';
String fmtStamp(DateTime d) =>
    '${fmtDate(d)}, ${d.hour.toString().padLeft(2, '0')}:${d.minute.toString().padLeft(2, '0')}';
String rm(int v) => 'RM $v';

void toast(BuildContext c, String msg, {IconData icon = CupertinoIcons.checkmark_circle_fill}) {
  final m = ScaffoldMessenger.of(c);
  m.hideCurrentSnackBar();
  m.showSnackBar(SnackBar(
    behavior: SnackBarBehavior.floating,
    backgroundColor: const Color(0xEE12302A),
    elevation: 0,
    margin: const EdgeInsets.fromLTRB(24, 0, 24, 110),
    shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: BorderSide(color: Colors.white.withValues(alpha: .2))),
    content: Row(children: [
      Icon(icon, color: C.lime, size: 20),
      const SizedBox(width: 10),
      Expanded(child: Text(msg, style: T.bodyW)),
    ]),
  ));
}

// ───────────────────────── background ─────────────────────────

class AppBackground extends StatelessWidget {
  final Widget child;
  const AppBackground({super.key, required this.child});
  @override
  Widget build(BuildContext context) {
    final top = MediaQuery.paddingOf(context).top;
    return Stack(fit: StackFit.expand, children: [
        Image.asset('assets/bg.jpg', fit: BoxFit.cover),
        const DecoratedBox(
            decoration: BoxDecoration(
                gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [Color(0x8004130E), Color(0xB3051812)]))),
        // soft black vignette around the whole frame
        const IgnorePointer(
          child: DecoratedBox(
              decoration: BoxDecoration(
                  gradient: RadialGradient(
                      center: Alignment.center,
                      radius: 1.05,
                      colors: [Color(0x00000000), Color(0x00000000), Color(0xB0000000)],
                      stops: [0, .55, 1]))),
        ),
        // Content is clipped at the bottom edge of the status bar / Dynamic Island,
        // so only the wallpaper is ever visible behind it.
        Positioned(
          left: 0,
          right: 0,
          bottom: 0,
          top: top,
          child: ShaderMask(
            // Soft fade instead of a hard edge where content meets the status bar.
            blendMode: BlendMode.dstIn,
            // Long, eased ramp (smoothstep-like) so the content melts away instead of cutting off.
            shaderCallback: (r) {
              const fade = 36.0;
              final f = (fade / r.height).clamp(0.0, 1.0);
              const alphas = [0.0, .02, .08, .2, .38, .6, .8, .93, 1.0];
              return LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [for (final a in alphas) Color.fromRGBO(0, 0, 0, a)],
                stops: [for (var i = 0; i < alphas.length; i++) f * i / (alphas.length - 1)],
              ).createShader(r);
            },
            child: MediaQuery.removePadding(context: context, removeTop: true, child: child),
          ),
        ),
      ]);
  }
}

// ───────────────────────── glass primitives ─────────────────────────

class Glass extends StatelessWidget {
  final Widget child;
  final EdgeInsets padding;
  final double radius, blur, strength;
  final Color? tint;
  final VoidCallback? onTap;
  const Glass({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(16),
    this.radius = 24,
    this.blur = 18,
    this.strength = 1,
    this.tint,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    // Glass is always neutral. A non-null tint only means "emphasised" (selected / important).
    final emph = tint != null;
    const base = Colors.white;
    final box = DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(radius),
        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: .22), blurRadius: 24, offset: const Offset(0, 10))],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(radius),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: blur, sigmaY: blur),
          child: Container(
            padding: padding,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(radius),
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  base.withValues(alpha: (emph ? .2 : .11) * strength),
                  base.withValues(alpha: (emph ? .08 : .035) * strength),
                ],
              ),
              border: Border.all(color: Colors.white.withValues(alpha: emph ? .5 : .16), width: 1),
            ),
            child: child,
          ),
        ),
      ),
    );
    return onTap == null ? box : Pressable(onTap: onTap, child: box);
  }
}

class Pressable extends StatefulWidget {
  final Widget child;
  final VoidCallback? onTap;
  final double scale;
  const Pressable({super.key, required this.child, this.onTap, this.scale = .96});
  @override
  State<Pressable> createState() => _PressableState();
}

class _PressableState extends State<Pressable> {
  bool _down = false;
  @override
  Widget build(BuildContext context) => GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTapDown: (_) => setState(() => _down = true),
        onTapUp: (_) => setState(() => _down = false),
        onTapCancel: () => setState(() => _down = false),
        onTap: widget.onTap == null
            ? null
            : () {
                HapticFeedback.selectionClick();
                widget.onTap!();
              },
        child: AnimatedScale(
            scale: _down ? widget.scale : 1,
            duration: const Duration(milliseconds: 140),
            curve: Curves.easeOut,
            child: widget.child),
      );
}

/// Staggered fade + rise-in used for list items and cards.
class FadeSlide extends StatefulWidget {
  final Widget child;
  final int index;
  final double dy;
  const FadeSlide({super.key, required this.child, this.index = 0, this.dy = 26});
  @override
  State<FadeSlide> createState() => _FadeSlideState();
}

class _FadeSlideState extends State<FadeSlide> with SingleTickerProviderStateMixin {
  late final AnimationController _c =
      AnimationController(vsync: this, duration: const Duration(milliseconds: 650));
  late final Animation<double> _a = CurvedAnimation(parent: _c, curve: Curves.easeOutCubic);
  @override
  void initState() {
    super.initState();
    Future.delayed(Duration(milliseconds: 70 * widget.index.clamp(0, 12)), () {
      if (mounted) _c.forward();
    });
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
        animation: _a,
        builder: (_, child) => Opacity(
            opacity: _a.value,
            child: Transform.translate(offset: Offset(0, (1 - _a.value) * widget.dy), child: child)),
        child: widget.child,
      );
}

class CountUp extends StatelessWidget {
  final num value;
  final TextStyle style;
  final String suffix;
  const CountUp(this.value, {super.key, this.style = T.h1, this.suffix = ''});
  @override
  Widget build(BuildContext context) => TweenAnimationBuilder<double>(
        tween: Tween(begin: 0, end: value.toDouble()),
        duration: const Duration(milliseconds: 1100),
        curve: Curves.easeOutCubic,
        builder: (_, v, __) => Text('${v.round()}$suffix', style: style),
      );
}

// ───────────────────────── buttons, chips, fields ─────────────────────────

class GlassButton extends StatelessWidget {
  final String label;
  final IconData? icon;
  final VoidCallback? onTap;
  final bool primary, danger, expanded;
  const GlassButton(this.label,
      {super.key, this.icon, this.onTap, this.primary = true, this.danger = false, this.expanded = true});

  @override
  Widget build(BuildContext context) {
    final enabled = onTap != null;
    final fg = primary ? C.ink : (danger ? C.bad : C.text);
    final content = Row(
      mainAxisSize: MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        if (icon != null) ...[Icon(icon, size: 19, color: fg), const SizedBox(width: 8)],
        Flexible(
            child: Text(label,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700, color: fg))),
      ],
    );
    final Widget btn = primary
        ? Container(
            height: 54,
            padding: const EdgeInsets.symmetric(horizontal: 22),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(27),
              gradient: const LinearGradient(colors: [C.lime, C.sage]),
              boxShadow: [BoxShadow(color: C.sage.withValues(alpha: .35), blurRadius: 22, offset: const Offset(0, 8))],
            ),
            child: Center(child: content),
          )
        : Glass(
            radius: 27,
            blur: 14,
            padding: const EdgeInsets.symmetric(horizontal: 22),
            tint: danger ? C.bad : null,
            child: SizedBox(height: 52, child: Center(child: content)));
    return AnimatedOpacity(
      opacity: enabled ? 1 : .4,
      duration: const Duration(milliseconds: 250),
      child: IgnorePointer(
          ignoring: !enabled,
          child: Pressable(onTap: onTap, child: expanded ? SizedBox(width: double.infinity, child: btn) : btn)),
    );
  }
}

class GlassCircle extends StatelessWidget {
  final IconData icon;
  final VoidCallback? onTap;
  final double size;
  final Color? color;
  final int badge;
  const GlassCircle(this.icon, {super.key, this.onTap, this.size = 44, this.color, this.badge = 0});
  @override
  Widget build(BuildContext context) => Stack(clipBehavior: Clip.none, children: [
        Glass(
            radius: size,
            blur: 14,
            padding: EdgeInsets.zero,
            onTap: onTap,
            child: SizedBox(width: size, height: size, child: Icon(icon, size: size * .46, color: color ?? C.text))),
        if (badge > 0)
          Positioned(
              right: -2,
              top: -2,
              child: Container(
                  width: 18,
                  height: 18,
                  alignment: Alignment.center,
                  decoration: const BoxDecoration(color: C.lime, shape: BoxShape.circle),
                  child: Text('$badge', style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w800, color: C.ink)))),
      ]);
}

class Pill extends StatelessWidget {
  final String text;
  final Color color;
  final IconData? icon;
  const Pill(this.text, {super.key, this.color = C.sage, this.icon});
  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: .1),
            borderRadius: BorderRadius.circular(20)),
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          if (icon != null) ...[Icon(icon, size: 12, color: color), const SizedBox(width: 4)],
          Flexible(child: Text(text, maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: color))),
        ]),
      );
}

class GlassField extends StatelessWidget {
  final TextEditingController? controller;
  final String hint;
  final IconData? icon;
  final int maxLines;
  final ValueChanged<String>? onChanged;
  final TextInputType? keyboard;
  const GlassField(
      {super.key, this.controller, required this.hint, this.icon, this.maxLines = 1, this.onChanged, this.keyboard});
  @override
  Widget build(BuildContext context) => Glass(
        radius: 18,
        blur: 14,
        padding: EdgeInsets.symmetric(horizontal: 14, vertical: maxLines > 1 ? 6 : 2),
        child: Row(crossAxisAlignment: maxLines > 1 ? CrossAxisAlignment.start : CrossAxisAlignment.center, children: [
          if (icon != null)
            Padding(
                padding: EdgeInsets.only(top: maxLines > 1 ? 14 : 0),
                child: Icon(icon, size: 19, color: C.muted)),
          if (icon != null) const SizedBox(width: 10),
          Expanded(
              child: TextField(
            controller: controller,
            onChanged: onChanged,
            maxLines: maxLines,
            keyboardType: keyboard,
            cursorColor: C.lime,
            style: const TextStyle(fontSize: 16, color: C.text),
            decoration: InputDecoration(
                border: InputBorder.none,
                hintText: hint,
                hintStyle: const TextStyle(color: C.faint),
                contentPadding: const EdgeInsets.symmetric(vertical: 14)),
          )),
        ]),
      );
}

/// Apple-style segmented control with a sliding thumb.
class Segmented extends StatelessWidget {
  final List<String> labels;
  final int index;
  final ValueChanged<int> onChanged;
  const Segmented({super.key, required this.labels, required this.index, required this.onChanged});
  @override
  Widget build(BuildContext context) => Glass(
        radius: 16,
        blur: 14,
        padding: const EdgeInsets.all(4),
        child: LayoutBuilder(builder: (_, cons) {
          final w = cons.maxWidth / labels.length;
          return SizedBox(
            height: 38,
            child: Stack(children: [
              AnimatedPositioned(
                duration: const Duration(milliseconds: 320),
                curve: Curves.easeOutCubic,
                left: index * w,
                width: w,
                top: 0,
                bottom: 0,
                child: Container(
                    decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: .2),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: Colors.white.withValues(alpha: .3)))),
              ),
              Row(children: [
                for (var i = 0; i < labels.length; i++)
                  Expanded(
                      child: GestureDetector(
                          behavior: HitTestBehavior.opaque,
                          onTap: () {
                            HapticFeedback.selectionClick();
                            onChanged(i);
                          },
                          child: Center(
                              child: AnimatedDefaultTextStyle(
                                  duration: const Duration(milliseconds: 200),
                                  style: TextStyle(
                                      fontSize: 13,
                                      fontWeight: FontWeight.w700,
                                      color: i == index ? C.lime : C.muted),
                                  child: Text(labels[i]))))),
              ]),
            ]),
          );
        }),
      );
}

class GlassSwitch extends StatelessWidget {
  final bool value;
  final ValueChanged<bool> onChanged;
  const GlassSwitch(this.value, this.onChanged, {super.key});
  @override
  Widget build(BuildContext context) => GestureDetector(
        onTap: () {
          HapticFeedback.lightImpact();
          onChanged(!value);
        },
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 260),
          curve: Curves.easeOutCubic,
          width: 52,
          height: 30,
          padding: const EdgeInsets.all(3),
          decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(20),
              color: value ? C.sage : Colors.white.withValues(alpha: .18),
              border: Border.all(color: Colors.white.withValues(alpha: .2))),
          child: AnimatedAlign(
              duration: const Duration(milliseconds: 260),
              curve: Curves.easeOutBack,
              alignment: value ? Alignment.centerRight : Alignment.centerLeft,
              child: Container(
                  width: 24,
                  height: 24,
                  decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle, boxShadow: [
                    BoxShadow(color: Colors.black26, blurRadius: 4, offset: Offset(0, 2))
                  ]))),
        ),
      );
}

// ───────────────────────── item imagery ─────────────────────────

class ItemThumb extends StatelessWidget {
  final String asset;
  final double size;
  final String? heroTag;
  const ItemThumb(this.asset, {super.key, this.size = 64, this.heroTag});
  @override
  Widget build(BuildContext context) {
    final w = SizedBox(
      width: size,
      height: size,
      child: Image.asset('assets/items/$asset.png', fit: BoxFit.contain, filterQuality: FilterQuality.medium),
    );
    return heroTag == null ? w : Hero(tag: heroTag!, child: w);
  }
}

// ───────────────────────── layout shells ─────────────────────────

class Scroller extends StatelessWidget {
  final List<Widget> children;
  final double bottom;
  final double? top; // null = below the status bar / Dynamic Island
  const Scroller({super.key, required this.children, this.bottom = 140, this.top});
  @override
  Widget build(BuildContext context) => ListView(
        physics: const BouncingScrollPhysics(),
        padding: EdgeInsets.fromLTRB(20, top ?? MediaQuery.paddingOf(context).top + 14, 20, bottom),
        children: children,
      );
}

class SectionTitle extends StatelessWidget {
  final String text;
  final String? action;
  final VoidCallback? onAction;
  const SectionTitle(this.text, {super.key, this.action, this.onAction});
  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(top: 22, bottom: 12),
        child: Row(children: [
          Expanded(child: Text(text, style: T.h2)),
          if (action != null)
            GestureDetector(
                onTap: onAction,
                child: Text(action!, style: const TextStyle(color: C.sage, fontWeight: FontWeight.w600, fontSize: 15))),
        ]),
      );
}

/// Full-screen pushed page with a glass back button, own background, optional pinned bottom bar.
class SubPage extends StatelessWidget {
  final String title;
  final Widget body;
  final Widget? bottom;
  final List<Widget> actions;
  const SubPage({super.key, required this.title, required this.body, this.bottom, this.actions = const []});
  @override
  Widget build(BuildContext context) => AppBackground(
        child: Scaffold(
          backgroundColor: Colors.transparent,
          body: Column(children: [
            SafeArea(
                bottom: false,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 8, 20, 8),
                  child: Row(children: [
                    GlassCircle(CupertinoIcons.back, onTap: () => Navigator.of(context).maybePop()),
                    Expanded(child: Center(child: Text(title, style: T.h3))),
                    SizedBox(width: 44, child: actions.isEmpty ? null : actions.first),
                  ]),
                )),
            Expanded(child: MediaQuery.removePadding(context: context, removeTop: true, child: body)),
            if (bottom != null)
              ClipRRect(
                  borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
                  child: BackdropFilter(
                      filter: ImageFilter.blur(sigmaX: 24, sigmaY: 24),
                      child: Container(
                          color: const Color(0xFF070908).withValues(alpha: .42),
                          padding: EdgeInsets.fromLTRB(20, 14, 20, 14 + MediaQuery.paddingOf(context).bottom),
                          child: bottom))),
          ]),
        ),
      );
}

Future<T?> showGlassSheet<T>(BuildContext context, Widget Function(BuildContext) builder) =>
    showModalBottomSheet<T>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      barrierColor: Colors.black54,
      builder: (ctx) => ClipRRect(
        borderRadius: const BorderRadius.vertical(top: Radius.circular(30)),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 30, sigmaY: 30),
          child: Container(
            constraints: BoxConstraints(maxHeight: MediaQuery.sizeOf(ctx).height * .88),
            decoration: BoxDecoration(
                color: const Color(0xFF0A0D0C).withValues(alpha: .78),
                border: Border(top: BorderSide(color: Colors.white.withValues(alpha: .22)))),
            padding: EdgeInsets.fromLTRB(22, 10, 22, 22 + MediaQuery.viewInsetsOf(ctx).bottom),
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              Container(
                  width: 40,
                  height: 5,
                  margin: const EdgeInsets.only(bottom: 16),
                  decoration: BoxDecoration(color: Colors.white24, borderRadius: BorderRadius.circular(3))),
              Flexible(child: builder(ctx)),
            ]),
          ),
        ),
      ),
    );

class KV extends StatelessWidget {
  final String k, v;
  final Color? vc;
  const KV(this.k, this.v, {super.key, this.vc});
  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 6),
        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          SizedBox(width: 118, child: Text(k, style: T.cap.copyWith(fontSize: 13))),
          Expanded(child: Text(v, style: T.bodyW.copyWith(color: vc, fontWeight: FontWeight.w600))),
        ]),
      );
}

/// Fades and gently zooms its child depending on how close it is to the centre of the
/// scroll viewport: the item in the main view is full size and fully visible.
class Focusable extends StatefulWidget {
  final Widget child;
  const Focusable({super.key, required this.child});
  @override
  State<Focusable> createState() => _FocusableState();
}

class _FocusableState extends State<Focusable> {
  ScrollPosition? _pos;
  ScrollableState? _scrollable;

  void _tick() {
    if (mounted) setState(() {});
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _pos?.removeListener(_tick);
    var s = Scrollable.maybeOf(context);
    // skip non-scrolling nested lists (shrink-wrapped grids) and use the real outer scrollable
    while (s != null && s.widget.physics is NeverScrollableScrollPhysics) {
      s = Scrollable.maybeOf(s.context);
    }
    _scrollable = s;
    _pos = s?.position;
    _pos?.addListener(_tick);
    WidgetsBinding.instance.addPostFrameCallback((_) => _tick());
  }

  @override
  void dispose() {
    _pos?.removeListener(_tick);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    var focus = 1.0; // 1 = centre of the viewport, 0 = edge
    final ro = context.findRenderObject();
    final vp = _scrollable?.context.findRenderObject();
    if (ro is RenderBox && ro.attached && ro.hasSize && vp is RenderBox && vp.attached && vp.hasSize) {
      final vertical = axisDirectionToAxis(_scrollable!.axisDirection) == Axis.vertical;
      final p = ro.localToGlobal(ro.size.center(Offset.zero), ancestor: vp);
      final extent = vertical ? vp.size.height : vp.size.width;
      final d = (((vertical ? p.dy : p.dx) - extent / 2).abs() / (extent / 2)).clamp(0.0, 1.0);
      focus = 1 - d * d;
    }
    return Opacity(
      opacity: .7 + .3 * focus,
      child: Transform.scale(scale: .94 + .07 * focus, child: widget.child),
    );
  }
}
