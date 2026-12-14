import 'package:flutter/material.dart';
import '../data.dart';
import '../theme.dart';
import '../ui.dart';
import 'rental.dart';
import 'renter.dart';
import 'shared.dart';

class _SelChip extends StatelessWidget {
  final String label;
  final bool sel;
  final VoidCallback onTap;
  const _SelChip(this.label, this.sel, this.onTap);
  @override
  Widget build(BuildContext context) => Pressable(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 240),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
          decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(20),
              color: Colors.white.withValues(alpha: sel ? .22 : .08),
              border: Border.all(color: Colors.white.withValues(alpha: sel ? .5 : .16))),
          child: Row(mainAxisSize: MainAxisSize.min, children: [
            if (sel) const Padding(padding: EdgeInsets.only(right: 6), child: Icon(CupertinoIcons.checkmark_alt, size: 13, color: C.lime)),
            Text(label, style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13, color: sel ? C.lime : C.muted)),
          ]),
        ),
      );
}

// ───────────────────────── dashboard ─────────────────────────

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) => ListenableBuilder(
        listenable: app,
        builder: (context, _) {
          final rs = app.clubRentals;
          final pending = rs.where((r) => r.status == RStatus.requested).length;
          final out = rs.where((r) => r.status == RStatus.active).length;
          final inspect = rs.where((r) => r.status == RStatus.returned).length;
          final listed = app.myClubItems.where((i) => i.listed).length;
          final todo = rs
              .where((r) =>
                  r.status == RStatus.requested ||
                  r.status == RStatus.returned ||
                  r.status == RStatus.active ||
                  (r.status == RStatus.approved && !r.pickupRep))
              .toList();
          final tiles = [
            ('Pending requests', pending, CupertinoIcons.tray_arrow_down_fill, C.warn),
            ('Items out', out, CupertinoIcons.arrow_up_right_square_fill, C.lime),
            ('To inspect', inspect, CupertinoIcons.search, C.info),
            ('Listed items', listed, CupertinoIcons.eye_fill, C.ok),
          ];
          return Scroller(children: [
            FadeSlide(
              child: Row(children: [
                Expanded(
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(clubs[app.myClub]!.name.toUpperCase(), style: T.label),
                  const SizedBox(height: 6),
                  const Text('Dashboard', style: T.h1),
                ])),
                GlassCircle(CupertinoIcons.bell, badge: app.unread, onTap: () => push(context, const NotificationsScreen())),
              ]),
            ),
            const SizedBox(height: 20),
            GridView(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2, mainAxisSpacing: 12, crossAxisSpacing: 12, mainAxisExtent: 156),
              children: [
                for (var i = 0; i < tiles.length; i++)
                  FadeSlide(
                    index: i + 1,
                    child: Glass(
                      padding: const EdgeInsets.all(16),
                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                        Icon(tiles[i].$3, color: tiles[i].$4, size: 22),
                        CountUp(tiles[i].$2, style: T.h1.copyWith(fontSize: 34)),
                        Text(tiles[i].$1, style: T.cap.copyWith(fontSize: 13), maxLines: 2, overflow: TextOverflow.ellipsis),
                      ]),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 14),
            FadeSlide(
              index: 5,
              child: GlassButton('Add item to inventory', icon: CupertinoIcons.plus_circle_fill, onTap: () => push(context, const AddItemScreen())),
            ),
            const SectionTitle('Needs your action'),
            if (todo.isEmpty)
              const Padding(padding: EdgeInsets.symmetric(vertical: 24), child: Center(child: Row(mainAxisSize: MainAxisSize.min, children: [Icon(CupertinoIcons.checkmark_seal, size: 18, color: C.sage), SizedBox(width: 8), Text('All caught up', style: T.body)])))
            else
              for (var i = 0; i < todo.length; i++) RentalCard(todo[i], index: i + 6, asRep: true),
          ]);
        },
      );
}

// ───────────────────────── inventory ─────────────────────────

class InventoryScreen extends StatefulWidget {
  const InventoryScreen({super.key});
  @override
  State<InventoryScreen> createState() => _InventoryScreenState();
}

class _InventoryScreenState extends State<InventoryScreen> {
  int tab = 0;
  @override
  Widget build(BuildContext context) => ListenableBuilder(
        listenable: app,
        builder: (context, _) {
          final all = app.myClubItems;
          final list = all.where((i) => tab == 0 || (tab == 1 ? i.listed : !i.listed)).toList();
          return Scroller(children: [
            FadeSlide(
              child: Row(children: [
                const Expanded(child: Text('Inventory', style: T.h1)),
                GlassCircle(CupertinoIcons.plus, onTap: () => push(context, const AddItemScreen())),
              ]),
            ),
            const SizedBox(height: 6),
            FadeSlide(index: 1, child: Text('${all.length} items · ${all.where((i) => i.listed).length} listed for rent', style: T.body)),
            const SizedBox(height: 16),
            FadeSlide(
                index: 2,
                child: Segmented(
                    labels: const ['All', 'Listed', 'Private'], index: tab, onChanged: (i) => setState(() => tab = i))),
            const SizedBox(height: 14),
            const FadeSlide(
                index: 3,
                child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Icon(CupertinoIcons.lock_shield, size: 15, color: C.sage),
                  SizedBox(width: 8),
                  Expanded(child: Text('Items are private by default. Only items you list are visible to other clubs.', style: T.cap)),
                ])),
            const SizedBox(height: 16),
            AnimatedSwitcher(
              duration: const Duration(milliseconds: 300),
              child: Column(key: ValueKey(tab), children: [
                for (var n = 0; n < list.length; n++)
                  FadeSlide(
                    index: n,
                    child: Focusable(
                     child: Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: Glass(
                        onTap: () => push(context, ItemDetailScreen(list[n])),
                        padding: const EdgeInsets.all(14),
                        child: Row(children: [
                          ItemThumb(list[n].asset, size: 62),
                          const SizedBox(width: 14),
                          Expanded(
                              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                            Text(list[n].name, style: T.h3.copyWith(fontSize: 16), maxLines: 1, overflow: TextOverflow.ellipsis),
                            const SizedBox(height: 4),
                            Text('${list[n].cond} · ${rm(list[n].value)}', style: T.cap.copyWith(fontSize: 13), maxLines: 1, overflow: TextOverflow.ellipsis),
                            const SizedBox(height: 7),
                            Wrap(spacing: 8, runSpacing: 4, crossAxisAlignment: WrapCrossAlignment.center, children: [
                              if (app.isOut(list[n])) const Pill('Out now', color: C.warn) else Pill(list[n].listed ? 'Listed' : 'Private', color: list[n].listed ? C.ok : C.muted, icon: list[n].listed ? CupertinoIcons.eye_fill : CupertinoIcons.eye_slash_fill),
                              Text('${list[n].includes.length} inclusions', style: T.cap),
                            ]),
                          ])),
                          GlassSwitch(list[n].listed, (v) {
                            app.setListed(list[n], v);
                            toast(context, v ? '${list[n].name} is now visible to renters' : '${list[n].name} is private again',
                                icon: v ? CupertinoIcons.eye_fill : CupertinoIcons.eye_slash_fill);
                          }),
                        ]),
                      ),
                    ),
                    ),
                  ),
              ]),
            ),
          ]);
        },
      );
}

// ───────────────────────── add item ─────────────────────────

class AddItemScreen extends StatefulWidget {
  const AddItemScreen({super.key});
  @override
  State<AddItemScreen> createState() => _AddItemScreenState();
}

class _AddItemScreenState extends State<AddItemScreen> {
  final _name = TextEditingController();
  final _value = TextEditingController();
  final _desc = TextEditingController();
  late String asset = app.items.first.asset;
  Cat cat = Cat.photo;
  String cond = 'Good';
  bool listed = false;
  final Set<String> inc = {};

  @override
  Widget build(BuildContext context) {
    final assets = app.items.map((e) => e.asset).toList();
    return SubPage(
      title: 'Add item',
      bottom: GlassButton('Save to inventory', icon: CupertinoIcons.checkmark_alt, onTap: () {
        final name = _name.text.trim().isEmpty ? 'New item' : _name.text.trim();
        app.addItem(Item(DateTime.now().millisecondsSinceEpoch.toString(), name, app.myClub, asset, cat, cond,
            int.tryParse(_value.text.trim()) ?? 100, listed,
            _desc.text.trim().isEmpty ? 'Added by the club.' : _desc.text.trim(), inc.isEmpty ? [name] : inc.toList()));
        Navigator.pop(context);
        toast(context, listed ? '$name added and listed' : '$name added privately');
      }),
      body: Scroller(bottom: 30, children: [
        const Text('PICK A PHOTO', style: T.label),
        const SizedBox(height: 10),
        SizedBox(
          height: 84,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            physics: const BouncingScrollPhysics(),
            itemCount: assets.length,
            separatorBuilder: (_, __) => const SizedBox(width: 10),
            itemBuilder: (_, i) => Pressable(
              onTap: () => setState(() => asset = assets[i]),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 250),
                width: 84,
                decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(20),
                    color: Colors.white.withValues(alpha: asset == assets[i] ? .22 : .08),
                    border: Border.all(color: Colors.white.withValues(alpha: asset == assets[i] ? .6 : .16), width: asset == assets[i] ? 2 : 1)),
                child: Padding(padding: const EdgeInsets.all(8), child: Image.asset('assets/items/${assets[i]}.png')),
              ),
            ),
          ),
        ),
        const SizedBox(height: 20),
        GlassField(controller: _name, hint: 'Item name', icon: CupertinoIcons.tag),
        const SizedBox(height: 12),
        GlassField(controller: _value, hint: 'Replacement value (RM)', icon: CupertinoIcons.money_dollar_circle, keyboard: TextInputType.number),
        const SizedBox(height: 12),
        GlassField(controller: _desc, hint: 'Short description', maxLines: 3),
        const SizedBox(height: 20),
        const Text('CATEGORY', style: T.label),
        const SizedBox(height: 10),
        Wrap(spacing: 8, runSpacing: 8, children: [
          for (final c in Cat.values) _SelChip(c.label, cat == c, () => setState(() {
                cat = c;
                inc.clear();
              })),
        ]),
        const SizedBox(height: 20),
        const Text('CONDITION', style: T.label),
        const SizedBox(height: 10),
        Wrap(spacing: 8, children: [for (final c in ['Excellent', 'Good', 'Fair']) _SelChip(c, cond == c, () => setState(() => cond = c))]),
        const SizedBox(height: 20),
        const Text('WHAT RENTERS GET (ADD-ONS)', style: T.label),
        const SizedBox(height: 6),
        const Text('Tap accessories that come with this item.', style: T.cap),
        const SizedBox(height: 10),
        AnimatedSwitcher(
          duration: const Duration(milliseconds: 300),
          child: Wrap(key: ValueKey(cat), spacing: 8, runSpacing: 8, children: [
            for (final a in accessoryCatalog[cat]!)
              _SelChip(a, inc.contains(a), () => setState(() => inc.contains(a) ? inc.remove(a) : inc.add(a))),
          ]),
        ),
        const SizedBox(height: 22),
        Glass(
          child: Row(children: [
            Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              const Text('Make available for rental', style: T.h3),
              const SizedBox(height: 3),
              Text(listed ? 'Visible to verified renters.' : 'Stays private to your club.', style: T.cap.copyWith(fontSize: 13)),
            ])),
            GlassSwitch(listed, (v) => setState(() => listed = v)),
          ]),
        ),
      ]),
    );
  }
}

// ───────────────────────── requests ─────────────────────────

class RequestsScreen extends StatefulWidget {
  const RequestsScreen({super.key});
  @override
  State<RequestsScreen> createState() => _RequestsScreenState();
}

class _RequestsScreenState extends State<RequestsScreen> {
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
          final list = app.clubRentals.where((r) => _groups[tab].contains(r.status)).toList();
          return Scroller(children: [
            const FadeSlide(child: Text('Requests', style: T.h1)),
            const SizedBox(height: 6),
            const FadeSlide(index: 1, child: Text('Approve who borrows your club\'s gear and track it out and back.', style: T.body)),
            const SizedBox(height: 16),
            FadeSlide(
                index: 2,
                child: Segmented(labels: const ['New', 'Upcoming', 'Out', 'History'], index: tab, onChanged: (i) => setState(() => tab = i))),
            const SizedBox(height: 18),
            AnimatedSwitcher(
              duration: const Duration(milliseconds: 300),
              child: Column(
                key: ValueKey(tab),
                children: list.isEmpty
                    ? [
                        const SizedBox(height: 50),
                        const Icon(CupertinoIcons.tray, size: 54, color: C.faint),
                        const SizedBox(height: 12),
                        const Text('Nothing here', style: T.h3),
                      ]
                    : [for (var i = 0; i < list.length; i++) RentalCard(list[i], index: i, asRep: true)],
              ),
            ),
          ]);
        },
      );
}
