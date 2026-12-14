import 'package:flutter/foundation.dart';

enum Role { renter, rep, admin }

enum Cat {
  photo('Photo & Video'),
  audio('Audio'),
  events('Events'),
  tech('Tech'),
  sports('Sports');

  final String label;
  const Cat(this.label);
}

/// Accessories / variants from the deferred inventory reference. These have no
/// 3D model of their own; they are shown as add-ons and package inclusions.
const Map<Cat, List<String>> accessoryCatalog = {
  Cat.photo: [
    'Wide-angle lens', 'Telephoto lens', 'Prime lens', 'Zoom lens', 'Drone controller', 'Drone battery',
    'Drone charging hub', 'Landing pad', 'Propeller guards', 'Monopod', 'Mini tripod', 'Camera rig',
    'Camera cage', 'Ring light', 'Softbox', 'Portable light panel', 'Shotgun mic', 'Lavalier mic',
    'Camera battery', 'Memory card', 'Camera bag', 'Lens filter',
  ],
  Cat.audio: [
    'Passive speaker', 'Subwoofer', 'Wired mic', 'Headset mic', 'Digital mixer', 'Audio interface',
    'Power amplifier', 'Mic stand', 'Speaker stand', 'XLR cable', 'Audio cable', 'Megaphone',
    'Bluetooth speaker', 'Field recorder',
  ],
  Cat.events: [
    'Poster stand', 'Display board', 'Easel stand', 'Exhibition panel', 'Portable display wall',
    'Queue barrier', 'Stanchion pole', 'Registration table', 'Tablecloth', 'Table skirting',
    'Backdrop stand', 'A-frame sign', 'Welcome board', 'Red carpet', 'Portable trolley', 'Rope barrier',
  ],
  Cat.tech: [
    'Mini PC', 'Portable monitor', 'LED display', 'Projection screen', 'Presentation clicker', 'Keyboard',
    'Mouse', 'Webcam', 'External hard drive', 'HDMI adapter', 'USB hub', 'USB-C dock', 'Wi-Fi router',
    'Network switch', 'LAN cable', 'Extension socket', 'UPS',
  ],
  Cat.sports: [
    'Shuttlecocks', 'Portable badminton net', 'Portable basketball hoop', 'Scoreboard', 'Volleyball net',
    'Net poles', 'Goalpost', 'Training cones', 'Table tennis balls', 'Portable TT net', 'Exercise mat',
    'Resistance band', 'Sleeping bag', 'Sports bibs', 'Whistle', 'Stopwatch', 'Training hurdles',
  ],
};

class Club {
  final String id, name;
  const Club(this.id, this.name);
}

const clubs = {
  'photo': Club('photo', 'UNITEN Photography Club'),
  'events': Club('events', 'Events & Audio Crew'),
  'tech': Club('tech', 'Media & Tech Club'),
  'sports': Club('sports', 'Sports & Outdoor Club'),
};

class Item {
  final String id, name, club, asset, desc, pickup;
  final Cat cat;
  String cond;
  int value;
  bool listed;
  List<String> includes;
  Item(this.id, this.name, this.club, this.asset, this.cat, this.cond, this.value, this.listed, this.desc,
      this.includes,
      {this.pickup = 'Club storeroom, Block B'});
}

enum RStatus { requested, approved, active, returned, damageReported, disputed, completed, declined, cancelled }

enum Damage { none, minor, major, missing }

class Rental {
  final String id, renter, renterClub;
  final Item item;
  final bool mine;
  DateTime start, end;
  String purpose;
  RStatus status;
  bool pickupRep, pickupRenter;
  DateTime? agreedAt;
  Damage damage;
  String damageNote, disputeReason, resolution;
  int charge;
  final List<(String, DateTime)> log;
  Rental(this.id, this.item, this.renter, this.renterClub, this.mine, this.start, this.end, this.purpose,
      this.status,
      {this.pickupRep = false,
      this.pickupRenter = false,
      this.damage = Damage.none,
      this.damageNote = '',
      this.disputeReason = '',
      this.resolution = '',
      this.charge = 0,
      DateTime? agreed,
      List<(String, DateTime)>? log})
      : agreedAt = agreed ??
            (log != null && log.isNotEmpty
                ? log.first.$2.subtract(const Duration(hours: 1))
                : DateTime.now().subtract(const Duration(days: 4))),
        log = log ?? [];
}

class Notice {
  final String title, body, when;
  final String kind;
  bool unread;
  Notice(this.title, this.body, this.when, this.kind, {this.unread = true});
}

class VerifyReq {
  final String name, club, role;
  String status;
  VerifyReq(this.name, this.club, this.role, {this.status = 'pending'});
}

const termsVersion = 'v0.1-draft';

class AppState extends ChangeNotifier {
  Role role = Role.renter;
  final String userName = 'Aiman Hakim', email = 'aiman@uniten.edu.my', myClub = 'photo';

  late final List<Item> items = _seedItems();
  late final List<Rental> rentals = _seedRentals();
  final List<Notice> notices = [
    Notice('Request approved', 'Events & Audio Crew approved your PA Speaker booking. Pickup tomorrow.', '2h ago', 'ok'),
    Notice('Damage report', 'Events & Audio Crew reported minor damage on the Wireless Microphone.', '5h ago', 'warn'),
    Notice('Reminder', 'Return the Carbon Tripod by 6 PM today.', '1d ago', 'info', unread: false),
  ];
  final List<VerifyReq> verifications = [
    VerifyReq('Nurul Aina', 'Robotics Society', 'Club representative'),
    VerifyReq('Farid Zain', 'Sports & Outdoor Club', 'Club representative'),
    VerifyReq('Tan Mei Ling', 'Media & Tech Club', 'Student organiser'),
  ];

  int get unread => notices.where((n) => n.unread).length;

  List<Item> get myClubItems => items.where((i) => i.club == myClub).toList();
  List<Item> get browseItems => items.where((i) => i.listed && i.club != myClub).toList();
  List<Rental> get myRentals => rentals.where((r) => r.mine).toList();
  List<Rental> get clubRentals => rentals.where((r) => r.item.club == myClub).toList();
  List<Rental> get disputes => rentals.where((r) => r.status == RStatus.disputed).toList();

  bool bannerDismissed = false;
  void dismissBanner() {
    bannerDismissed = true;
    notifyListeners();
  }

  /// Days on which [i] is already requested, approved or out.
  Set<DateTime> bookedDays(Item i) {
    final s = <DateTime>{};
    for (final r in rentals.where((r) =>
        r.item == i && (r.status == RStatus.approved || r.status == RStatus.active || r.status == RStatus.requested))) {
      for (var d = r.start; !d.isAfter(r.end); d = d.add(const Duration(days: 1))) {
        s.add(DateTime(d.year, d.month, d.day));
      }
    }
    return s;
  }

  bool freeFor(Item i, DateTime start, DateTime end) {
    final b = bookedDays(i);
    for (var d = DateTime(start.year, start.month, start.day);
        !d.isAfter(end);
        d = d.add(const Duration(days: 1))) {
      if (b.contains(DateTime(d.year, d.month, d.day))) return false;
    }
    return true;
  }

  bool isOut(Item i) => rentals.any((r) => r.item == i && r.status == RStatus.active);

  void setRole(Role r) {
    role = r;
    notifyListeners();
  }

  static int suggestedCharge(Item i, Damage d) => switch (d) {
        Damage.none => 0,
        Damage.minor => (i.value * .15).round(),
        Damage.major => (i.value * .6).round(),
        Damage.missing => i.value,
      };

  void _log(Rental r, String t) => r.log.add((t, DateTime.now()));

  Rental submitRequest(Item i, DateTime s, DateTime e, String purpose) {
    final r = Rental('r${rentals.length + 1}', i, userName, clubs[myClub]!.name, true, s, e,
        purpose.isEmpty ? 'Club event' : purpose, RStatus.requested,
        agreed: DateTime.now());
    _log(r, 'Request submitted · terms $termsVersion accepted');
    rentals.insert(0, r);
    notifyListeners();
    return r;
  }

  void approve(Rental r) {
    r.status = RStatus.approved;
    _log(r, 'Approved by ${clubs[r.item.club]!.name}');
    notifyListeners();
  }

  void decline(Rental r) {
    r.status = RStatus.declined;
    _log(r, 'Declined by owner');
    notifyListeners();
  }

  void cancel(Rental r) {
    r.status = RStatus.cancelled;
    _log(r, 'Cancelled by renter');
    notifyListeners();
  }

  void confirmPickup(Rental r, {required bool asRep}) {
    asRep ? r.pickupRep = true : r.pickupRenter = true;
    _log(r, asRep ? 'Owner confirmed handover' : 'Renter confirmed pickup & condition');
    if (r.pickupRep && r.pickupRenter) {
      r.status = RStatus.active;
      _log(r, 'Item is now out on rental');
    }
    notifyListeners();
  }

  void markReturned(Rental r) {
    r.status = RStatus.returned;
    _log(r, 'Renter returned the item');
    notifyListeners();
  }

  void inspect(Rental r, Damage d, String note, int charge) {
    r.damage = d;
    r.damageNote = note;
    r.charge = charge;
    if (d == Damage.none) {
      r.status = RStatus.completed;
      _log(r, 'Return inspected · no issues');
    } else {
      r.status = RStatus.damageReported;
      _log(r, 'Owner reported ${d.name} damage · charge ${charge == 0 ? 'TBD' : 'RM $charge'}');
    }
    notifyListeners();
  }

  void respondDamage(Rental r, {required bool accept, String reason = ''}) {
    if (accept) {
      r.status = RStatus.completed;
      _log(r, 'Renter accepted the report · settled offline per club policy');
    } else {
      r.status = RStatus.disputed;
      r.disputeReason = reason;
      _log(r, 'Renter disputed the report');
    }
    notifyListeners();
  }

  void resolve(Rental r, String how, int newCharge) {
    r.charge = newCharge;
    r.resolution = how;
    r.status = RStatus.completed;
    _log(r, 'Support resolved: $how');
    notifyListeners();
  }

  void setListed(Item i, bool v) {
    i.listed = v;
    notifyListeners();
  }

  void addItem(Item i) {
    items.insert(0, i);
    notifyListeners();
  }

  void decideVerify(VerifyReq v, bool ok) {
    v.status = ok ? 'approved' : 'rejected';
    notifyListeners();
  }

  void readAll() {
    for (final n in notices) {
      n.unread = false;
    }
    notifyListeners();
  }

  // ───────────── seed data ─────────────

  List<Item> _seedItems() {
    Item mk(String id, String name, String club, Cat cat, int value, bool listed, String desc, List<String> inc,
            {String cond = 'Good'}) =>
        Item(id, name, club, id, cat, cond, value, listed, desc, inc);
    return [
      mk('camera', 'Mirrorless Camera Kit', 'photo', Cat.photo, 3200, true,
          'Full-frame mirrorless body for event coverage, portraits and short films.',
          ['Camera body', 'Zoom lens', 'Camera battery ×2', 'Memory card 64GB', 'Camera bag'],
          cond: 'Excellent'),
      mk('camera_gimbal', '3-Axis Gimbal Stabiliser', 'photo', Cat.photo, 900, true,
          'Smooth handheld video for walk-throughs and event footage.',
          ['Gimbal', 'Quick-release plate', 'Charging cable', 'Carry case']),
      mk('drone', 'Camera Drone', 'photo', Cat.photo, 2400, false,
          'Compact 4K drone. Currently kept private by the club.',
          ['Drone', 'Controller', 'Battery ×3', 'Charging hub', 'Propeller guards', 'Landing pad']),
      mk('tripod', 'Carbon Tripod', 'photo', Cat.photo, 350, true,
          'Lightweight carbon tripod with a fluid head.', ['Tripod legs', 'Fluid head', 'Carry bag']),
      mk('video_light', 'LED Video Light', 'photo', Cat.photo, 280, true,
          'Dimmable panel light for interviews and stage shots.',
          ['Light panel', 'Light stand', 'Power adapter', 'Softbox'],
          cond: 'Fair'),
      mk('audio_mixer', '8-Channel Audio Mixer', 'events', Cat.audio, 1200, true,
          'Analog mixer for talks, band nights and club events.', ['Mixer', 'Power cable', '2× XLR cables']),
      mk('microphone', 'Wireless Microphone', 'events', Cat.audio, 450, true,
          'Handheld wireless mic with a receiver.', ['Handheld mic', 'Receiver', 'Batteries ×4', 'Mic stand'],
          cond: 'Excellent'),
      mk('pa_speaker', 'PA Speaker (Active)', 'events', Cat.audio, 1500, true,
          'Powered speaker, ideal for a 100-person room.', ['Speaker', 'Speaker stand', 'Power cable', 'Audio cable']),
      mk('canopy_tent', 'Canopy Tent 3×3 m', 'events', Cat.events, 600, true,
          'Pop-up canopy for booths and outdoor registration.',
          ['Canopy frame', 'Canopy top', 'Sandbag weights ×4', 'Carry bag']),
      mk('event_table', 'Folding Event Table', 'events', Cat.events, 180, true,
          'Sturdy 1.8 m folding table.', ['Table', 'Tablecloth', 'Table skirting']),
      mk('event_chair', 'Event Chair (Set of 10)', 'events', Cat.events, 400, false,
          'Stackable chairs for talks and workshops.', ['10 chairs', 'Portable trolley']),
      mk('banner_stand', 'Roll-up Banner Stand', 'events', Cat.events, 150, true,
          'Retractable banner stand with a carry tube.', ['Stand', 'Carry tube']),
      mk('portable_booth', 'Portable Exhibition Booth', 'events', Cat.events, 800, true,
          'Quick-assembly booth with a backdrop wall.', ['Booth frame', 'Backdrop panels', 'Spotlights ×2', 'Poster stand']),
      mk('projector', 'HD Projector', 'tech', Cat.tech, 2200, true,
          'Bright 4000-lumen projector for halls and classrooms.',
          ['Projector', 'HDMI cable', 'Extension socket', 'Projection screen'],
          cond: 'Excellent'),
      mk('laptop', 'Presentation Laptop', 'tech', Cat.tech, 3000, false,
          'Laptop for presentations and live demos.', ['Laptop', 'Charger', 'Presentation clicker', 'HDMI adapter']),
      mk('tablet', 'Tablet 10-inch', 'tech', Cat.tech, 1100, true,
          'Tablet for registration and check-in.', ['Tablet', 'Charger', 'Stand']),
      mk('computer_monitor', '24-inch Monitor', 'tech', Cat.tech, 500, true,
          'Full-HD monitor for displays and demos.', ['Monitor', 'HDMI cable', 'Power cable']),
      mk('desktop_computer', 'Desktop PC', 'tech', Cat.tech, 2800, false,
          'Desktop for editing and gaming events.', ['Tower', 'Keyboard', 'Mouse', 'Monitor']),
      mk('basketball', 'Basketball', 'sports', Cat.sports, 80, true, 'Official-size indoor/outdoor ball.',
          ['Ball', 'Pump', 'Training cones']),
      mk('football', 'Football (Size 5)', 'sports', Cat.sports, 70, true, 'Match-quality football.',
          ['Ball', 'Pump', 'Sports bibs ×10']),
      mk('volleyball', 'Volleyball', 'sports', Cat.sports, 70, true, 'Soft-touch volleyball.',
          ['Ball', 'Volleyball net', 'Net poles']),
      mk('badminton_racket', 'Badminton Racket Set', 'sports', Cat.sports, 160, true,
          'Four rackets for a social game or tournament.',
          ['Rackets ×4', 'Shuttlecocks ×12', 'Portable badminton net']),
      mk('table_tennis_set', 'Table Tennis Set', 'sports', Cat.sports, 120, true,
          'Paddles and balls for a quick tournament.', ['Paddles ×4', 'Balls ×12', 'Portable TT net']),
      mk('dumbbell', 'Dumbbell Set', 'sports', Cat.sports, 220, false, 'Hex dumbbells for fitness days.',
          ['Dumbbells ×2', 'Exercise mat']),
      mk('camping_tent', '4-Person Camping Tent', 'sports', Cat.sports, 380, true,
          'Easy-pitch tent for camps and retreats.', ['Tent', 'Pegs & poles', 'Sleeping bags ×4', 'Carry bag']),
    ];
  }

  List<Rental> _seedRentals() {
    Item i(String id) => items.firstWhere((e) => e.id == id);
    final now = DateTime.now();
    DateTime d(int n) => DateTime(now.year, now.month, now.day).add(Duration(days: n));
    final myClubName = clubs[myClub]!.name;
    return [
      Rental('r1', i('projector'), userName, myClubName, true, d(3), d(4), 'Robotics Demo Night',
          RStatus.requested, log: [('Request submitted · terms $termsVersion accepted', now.subtract(const Duration(hours: 3)))]),
      Rental('r2', i('pa_speaker'), userName, myClubName, true, d(1), d(2), 'Club AGM', RStatus.approved, log: [
        ('Request submitted · terms $termsVersion accepted', now.subtract(const Duration(days: 1))),
        ('Approved by Events & Audio Crew', now.subtract(const Duration(hours: 2))),
      ]),
      Rental('r8', i('microphone'), userName, myClubName, true, d(-6), d(-4), 'Open Mic Night',
          RStatus.damageReported,
          damage: Damage.minor,
          damageNote: 'Foam windscreen torn and a scratch on the handle.',
          charge: 68,
          log: [
            ('Request submitted · terms $termsVersion accepted', now.subtract(const Duration(days: 8))),
            ('Approved by Events & Audio Crew', now.subtract(const Duration(days: 7))),
            ('Item is now out on rental', now.subtract(const Duration(days: 6))),
            ('Renter returned the item', now.subtract(const Duration(days: 4))),
            ('Owner reported minor damage · charge RM 68', now.subtract(const Duration(hours: 5))),
          ]),
      Rental('r3', i('camping_tent'), userName, myClubName, true, d(-20), d(-18), 'Freshmen Camp',
          RStatus.completed, log: [('Return inspected · no issues', now.subtract(const Duration(days: 18)))]),
      Rental('r4', i('camera'), 'Nurul Aina', 'Robotics Society', false, d(2), d(3), 'Product launch coverage',
          RStatus.requested, log: [('Request submitted · terms $termsVersion accepted', now.subtract(const Duration(hours: 6)))]),
      Rental('r5', i('camera_gimbal'), 'Farid Zain', 'Sports & Outdoor Club', false, d(1), d(2),
          'Sports day highlight reel', RStatus.approved, log: [
            ('Request submitted · terms $termsVersion accepted', now.subtract(const Duration(days: 2))),
            ('Approved by UNITEN Photography Club', now.subtract(const Duration(days: 1))),
          ]),
      Rental('r6', i('tripod'), 'Tan Mei Ling', 'Media & Tech Club', false, d(-2), d(0), 'Alumni dinner',
          RStatus.active, pickupRep: true, pickupRenter: true, log: [
            ('Request submitted · terms $termsVersion accepted', now.subtract(const Duration(days: 5))),
            ('Item is now out on rental', now.subtract(const Duration(days: 2))),
          ]),
      Rental('r7', i('video_light'), 'Haziq Rahman', 'Events & Audio Crew', false, d(-8), d(-6), 'Stage rehearsal',
          RStatus.disputed,
          damage: Damage.minor,
          damageNote: 'Dimmer knob loose after return.',
          charge: 42,
          disputeReason: 'The knob was already loose at pickup. Photos attached.',
          log: [
            ('Owner reported minor damage · charge RM 42', now.subtract(const Duration(days: 3))),
            ('Renter disputed the report', now.subtract(const Duration(days: 2))),
          ]),
    ];
  }
}

final app = AppState();
