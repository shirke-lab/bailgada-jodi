/// मॉडेल वर्ग — JSON वरून.
class Photo {
  final int id;
  final String? url;
  Photo({required this.id, this.url});
  factory Photo.fromJson(Map<String, dynamic> j) =>
      Photo(id: j['id'] ?? 0, url: j['url']);
}

class BullCard {
  final int id;
  final int age;
  final String? color;
  final String side;
  final String type;
  final num? approxDistanceKm;
  final bool isMine;
  final List<Photo> photos;
  BullCard({
    required this.id, required this.age, this.color,
    required this.side, required this.type,
    this.approxDistanceKm, required this.isMine, required this.photos,
  });
  factory BullCard.fromJson(Map<String, dynamic> j) => BullCard(
        id: j['id'] ?? 0,
        age: j['age'] ?? 0,
        color: j['color'],
        side: j['side'] ?? 'LEFT',
        type: j['type'] ?? 'AADAT',
        approxDistanceKm: j['approxDistanceKm'],
        isMine: j['isMine'] ?? false,
        photos: ((j['photos'] ?? []) as List)
            .map((p) => Photo.fromJson(p))
            .toList(),
      );
}

class BullDetail {
  final int id;
  final String name;
  final int age;
  final String? color;
  final String side;
  final String type;
  final String? ownerName;
  final String? mobile;
  final String? address;
  final String? district;
  final String? village;
  final num? exactLat;
  final num? exactLng;
  final int? distanceKm;
  BullDetail({
    required this.id, required this.name, required this.age, this.color,
    required this.side, required this.type, this.ownerName, this.mobile,
    this.address, this.district, this.village, this.exactLat, this.exactLng,
    this.distanceKm,
  });
  factory BullDetail.fromJson(Map<String, dynamic> j) => BullDetail(
        id: j['id'], name: j['name'] ?? '', age: j['age'] ?? 0,
        color: j['color'], side: j['side'] ?? 'LEFT', type: j['type'] ?? 'AADAT',
        ownerName: j['ownerName'], mobile: j['mobile'], address: j['address'],
        district: j['district'], village: j['village'],
        exactLat: j['exactLat'], exactLng: j['exactLng'], distanceKm: j['distanceKm'],
      );
}

class Plan {
  final int id;
  final String code;
  final String title;
  final int pricePaise;
  final int durationDays;
  Plan({required this.id, required this.code, required this.title,
        required this.pricePaise, required this.durationDays});
  factory Plan.fromJson(Map<String, dynamic> j) => Plan(
        id: j['id'], code: j['code'], title: j['title'],
        pricePaise: j['pricePaise'] ?? 0, durationDays: j['durationDays'] ?? 0,
      );
  String get priceText => '₹${(pricePaise / 100).toStringAsFixed(0)}';
}

class MatchView {
  final int otherBullId;
  final BullCard card;
  final BullDetail? detail;
  final String matchedAt;
  MatchView({required this.otherBullId, required this.card, this.detail,
             required this.matchedAt});
  factory MatchView.fromJson(Map<String, dynamic> j) => MatchView(
        otherBullId: j['otherBullId'],
        card: BullCard.fromJson(j['card']),
        detail: j['detail'] == null ? null : BullDetail.fromJson(j['detail']),
        matchedAt: j['matchedAt'] ?? '',
      );
}

class Profile {
  final int id;
  final String mobile;
  final String role;
  final String? fullName;
  final String preferredLanguage;
  final String? name;
  final String? village;
  final String? address;
  final String? district;
  Profile({required this.id, required this.mobile, required this.role,
           this.fullName, required this.preferredLanguage, this.name,
           this.village, this.address, this.district});
  factory Profile.fromJson(Map<String, dynamic> j) => Profile(
        id: j['id'], mobile: j['mobile'] ?? '', role: j['role'] ?? 'OWNER',
        fullName: j['fullName'], preferredLanguage: j['preferredLanguage'] ?? 'mr',
        name: j['name'], village: j['village'], address: j['address'],
        district: j['district'],
      );
}

class SwipeResult {
  final bool matched;
  final String message;
  final BullDetail? detail;
  SwipeResult({required this.matched, required this.message, this.detail});
  factory SwipeResult.fromJson(Map<String, dynamic> j) => SwipeResult(
        matched: j['matched'] ?? false,
        message: j['message'] ?? '',
        detail: j['detail'] == null ? null : BullDetail.fromJson(j['detail']),
      );
}

class AdminReport {
  final int totalUsers, newUsers30d, premiumUsers, likes, dislikes,
      contacts, pageViews, paymentsSuccessToday, paymentsFailedToday;
  AdminReport({
    required this.totalUsers, required this.newUsers30d, required this.premiumUsers,
    required this.likes, required this.dislikes, required this.contacts,
    required this.pageViews, required this.paymentsSuccessToday,
    required this.paymentsFailedToday,
  });
  factory AdminReport.fromJson(Map<String, dynamic> j) => AdminReport(
        totalUsers: j['totalUsers'] ?? 0, newUsers30d: j['newUsers30d'] ?? 0,
        premiumUsers: j['premiumUsers'] ?? 0, likes: j['likes'] ?? 0,
        dislikes: j['dislikes'] ?? 0, contacts: j['contacts'] ?? 0,
        pageViews: j['pageViews'] ?? 0,
        paymentsSuccessToday: j['paymentsSuccessToday'] ?? 0,
        paymentsFailedToday: j['paymentsFailedToday'] ?? 0,
      );
}
