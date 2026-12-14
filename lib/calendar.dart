import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'theme.dart';
import 'ui.dart';

const _monthNames = [
  'January', 'February', 'March', 'April', 'May', 'June',
  'July', 'August', 'September', 'October', 'November', 'December'
];
const _wd = ['M', 'T', 'W', 'T', 'F', 'S', 'S'];

DateTime _d(DateTime x) => DateTime(x.year, x.month, x.day);
bool _same(DateTime a, DateTime b) => a.year == b.year && a.month == b.month && a.day == b.day;

/// Glass bottom-sheet calendar for choosing a rental period (one day or a range).
Future<DateTimeRange?> pickRentalDates(BuildContext context,
    {required DateTimeRange initial, DateTime? first, DateTime? last}) {
  final f = _d(first ?? DateTime.now());
  final l = _d(last ?? f.add(const Duration(days: 120)));
  return showGlassSheet<DateTimeRange>(context, (_) => _CalendarSheet(initial: initial, first: f, last: l));
}

class _CalendarSheet extends StatefulWidget {
  final DateTimeRange initial;
  final DateTime first, last;
  const _CalendarSheet({required this.initial, required this.first, required this.last});
  @override
  State<_CalendarSheet> createState() => _CalendarSheetState();
}

class _CalendarSheetState extends State<_CalendarSheet> {
  late DateTime start = _d(widget.initial.start);
  DateTime? end;
  late DateTime month;
  late final int months;
  late final PageController pc;

  @override
  void initState() {
    super.initState();
    end = _d(widget.initial.end);
    month = DateTime(start.year, start.month);
    months = (widget.last.year - widget.first.year) * 12 + widget.last.month - widget.first.month + 1;
    pc = PageController(initialPage: (start.year - widget.first.year) * 12 + start.month - widget.first.month);
  }

  @override
  void dispose() {
    pc.dispose();
    super.dispose();
  }

  DateTime _monthAt(int page) => DateTime(widget.first.year, widget.first.month + page);

  void _tap(DateTime day) {
    HapticFeedback.selectionClick();
    setState(() {
      if (end != null) {
        start = day;
        end = null;
      } else if (day.isBefore(start)) {
        start = day;
      } else {
        end = day;
      }
    });
  }

  int get _days => (end ?? start).difference(start).inDays + 1;

  @override
  Widget build(BuildContext context) {
    final e = end ?? start;
    return Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
      Row(children: [
        Expanded(child: Text('Select dates', style: T.h2)),
        Pill('$_days ${_days == 1 ? 'day' : 'days'}', color: C.lime),
      ]),
      const SizedBox(height: 14),
      Row(children: [
        Expanded(child: _DateChip(label: 'Pickup', date: start, active: end == null)),
        const Padding(
            padding: EdgeInsets.symmetric(horizontal: 10),
            child: Icon(CupertinoIcons.arrow_right, size: 16, color: C.faint)),
        Expanded(child: _DateChip(label: 'Return', date: end == null ? null : e, active: false)),
      ]),
      const SizedBox(height: 18),
      Row(children: [
        _Arrow(CupertinoIcons.chevron_left, () => pc.previousPage(duration: const Duration(milliseconds: 280), curve: Curves.easeOutCubic)),
        Expanded(
            child: Center(
                child: Text('${_monthNames[month.month - 1]} ${month.year}',
                    style: T.h3.copyWith(fontWeight: FontWeight.w600)))),
        _Arrow(CupertinoIcons.chevron_right, () => pc.nextPage(duration: const Duration(milliseconds: 280), curve: Curves.easeOutCubic)),
      ]),
      const SizedBox(height: 10),
      Row(children: [
        for (final w in _wd)
          Expanded(child: Center(child: Text(w, style: T.cap.copyWith(fontWeight: FontWeight.w600)))),
      ]),
      const SizedBox(height: 6),
      SizedBox(
        height: 6 * 46.0,
        child: PageView.builder(
          controller: pc,
          itemCount: months,
          onPageChanged: (p) => setState(() => month = _monthAt(p)),
          itemBuilder: (_, p) => _MonthGrid(
            month: _monthAt(p),
            first: widget.first,
            last: widget.last,
            start: start,
            end: end,
            onTap: _tap,
          ),
        ),
      ),
      const SizedBox(height: 14),
      GlassButton('Confirm ${fmtRange(start, e)}',
          icon: CupertinoIcons.check_mark,
          onTap: () => Navigator.pop(context, DateTimeRange(start: start, end: e))),
      const SizedBox(height: 4),
    ]);
  }
}

class _DateChip extends StatelessWidget {
  final String label;
  final DateTime? date;
  final bool active;
  const _DateChip({required this.label, required this.date, required this.active});
  @override
  Widget build(BuildContext context) => AnimatedContainer(
        duration: const Duration(milliseconds: 220),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: active ? .14 : .07),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: Colors.white.withValues(alpha: active ? .4 : .14)),
        ),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(label.toUpperCase(), style: T.label.copyWith(fontSize: 11)),
          const SizedBox(height: 3),
          Text(date == null ? 'Select' : fmtDate(date!),
              style: T.h3.copyWith(color: date == null ? C.faint : C.text)),
        ]),
      );
}

class _Arrow extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;
  const _Arrow(this.icon, this.onTap);
  @override
  Widget build(BuildContext context) => Pressable(
        onTap: onTap,
        child: Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(shape: BoxShape.circle, color: Colors.white.withValues(alpha: .08)),
            child: Icon(icon, size: 16, color: C.text)),
      );
}

class _MonthGrid extends StatelessWidget {
  final DateTime month, first, last, start;
  final DateTime? end;
  final ValueChanged<DateTime> onTap;
  const _MonthGrid(
      {required this.month, required this.first, required this.last, required this.start, required this.end, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final lead = DateTime(month.year, month.month, 1).weekday - 1; // Monday-first
    final count = DateUtils.getDaysInMonth(month.year, month.month);
    final today = _d(DateTime.now());
    final rangeEnd = end ?? start;
    return Column(children: [
      for (var r = 0; r < 6; r++)
        SizedBox(
          height: 46,
          child: Row(children: [
            for (var c = 0; c < 7; c++)
              Expanded(child: () {
                final n = r * 7 + c - lead + 1;
                if (n < 1 || n > count) return const SizedBox.shrink();
                final day = DateTime(month.year, month.month, n);
                final disabled = day.isBefore(first) || day.isAfter(last);
                final isStart = _same(day, start);
                final isEnd = _same(day, rangeEnd);
                final inRange = !day.isBefore(start) && !day.isAfter(rangeEnd);
                final edge = isStart || isEnd;
                // soft band behind the range, rounded at its ends
                final bandLeft = inRange && !(isStart) && (c != 0 || true);
                final bandRight = inRange && !(isEnd);
                return GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: disabled ? null : () => onTap(day),
                  child: SizedBox.expand(child: Stack(alignment: Alignment.center, children: [
                    if (inRange && !(isStart && isEnd))
                      Positioned.fill(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(vertical: 5),
                          child: Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                            Expanded(child: ColoredBox(color: bandLeft ? Colors.white.withValues(alpha: .16) : Colors.transparent)),
                            Expanded(child: ColoredBox(color: bandRight ? Colors.white.withValues(alpha: .16) : Colors.transparent)),
                          ]),
                        ),
                      ),
                    AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      curve: Curves.easeOutBack,
                      width: edge ? 40 : 36,
                      height: edge ? 40 : 36,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: edge
                            ? const LinearGradient(
                                begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [C.lime, C.sage])
                            : null,
                        border: (!edge && _same(day, today))
                            ? Border.all(color: Colors.white.withValues(alpha: .45))
                            : null,
                      ),
                      child: Text('$n',
                          style: T.body.copyWith(
                              fontSize: 17,
                              fontWeight: edge ? FontWeight.w700 : FontWeight.w500,
                              color: edge ? C.ink : (disabled ? Colors.white24 : C.text))),
                    ),
                  ])),
                );
              }()),
          ]),
        ),
    ]);
  }
}
