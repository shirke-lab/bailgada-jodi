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
  final String? pincode;
  final String? district;
  final String? taluka;
  Profile({required this.id, required this.mobile, required this.role,
           this.fullName, required this.preferredLanguage, this.name,
           this.village, this.address, this.pincode, this.district, this.taluka});
  factory Profile.fromJson(Map<String, dynamic> j) => Profile(
        id: j['id'], mobile: j['mobile'] ?? '', role: j['role'] ?? 'OWNER',
        fullName: j['fullName'], preferredLanguage: j['preferredLanguage'] ?? 'mr',
        name: j['name'], village: j['village'], address: j['address'],
        pincode: j['pincode'], district: j['district'], taluka: j['taluka'],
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
  final int totalUsers, newUsersToday, newUsers30d, premiumUsers, likes, dislikes,
      contacts, pageViews, paymentsSuccessToday, paymentsFailedToday;
  final double avgPageSeconds;
  AdminReport({
    required this.totalUsers, required this.newUsersToday, required this.newUsers30d,
    required this.premiumUsers,
    required this.likes, required this.dislikes, required this.contacts,
    required this.pageViews, required this.avgPageSeconds,
    required this.paymentsSuccessToday, required this.paymentsFailedToday,
  });
  factory AdminReport.fromJson(Map<String, dynamic> j) => AdminReport(
        totalUsers: j['totalUsers'] ?? 0, newUsersToday: j['newUsersToday'] ?? 0,
        newUsers30d: j['newUsers30d'] ?? 0,
        premiumUsers: j['premiumUsers'] ?? 0, likes: j['likes'] ?? 0,
        dislikes: j['dislikes'] ?? 0, contacts: j['contacts'] ?? 0,
        pageViews: j['pageViews'] ?? 0,
        avgPageSeconds: (j['avgPageSeconds'] ?? 0).toDouble(),
        paymentsSuccessToday: j['paymentsSuccessToday'] ?? 0,
        paymentsFailedToday: j['paymentsFailedToday'] ?? 0,
      );
}

/// खरेदी-विक्री कार्ड — सर्वांना फोटो, किंमत, वय, प्रकार.
class SaleCard {
  final int id;
  final int age;
  final String? color;
  final String side;
  final String type;
  final int pricePaise;
  final bool sold;
  final num? approxDistanceKm;
  final List<Photo> photos;
  SaleCard({required this.id, required this.age, this.color,
            required this.side, required this.type, required this.pricePaise,
            required this.sold, this.approxDistanceKm, required this.photos});
  factory SaleCard.fromJson(Map<String, dynamic> j) => SaleCard(
        id: j['id'] ?? 0, age: j['age'] ?? 0, color: j['color'],
        side: j['side'] ?? 'LEFT', type: j['type'] ?? 'AADAT',
        pricePaise: j['pricePaise'] ?? 0, sold: j['sold'] ?? false,
        approxDistanceKm: j['approxDistanceKm'],
        photos: ((j['photos'] ?? []) as List).map((p) => Photo.fromJson(p)).toList(),
      );
  String get priceText => '₹${(pricePaise / 100).toStringAsFixed(0)}';
}

/// सब्सक्राइबरला दिसणारा संपूर्ण तपशील.
class SaleDetail {
  final int id;
  final String? bullName;
  final int age;
  final String? ownerName;
  final String? mobile;
  final String? address;
  final String? road;
  final int pricePaise;
  final String? district;
  final String? village;
  final num? exactLat;
  final num? exactLng;
  final int? distanceKm;
  SaleDetail({required this.id, this.bullName, required this.age, this.ownerName,
              this.mobile, this.address, this.road, required this.pricePaise,
              this.district, this.village, this.exactLat, this.exactLng, this.distanceKm});
  factory SaleDetail.fromJson(Map<String, dynamic> j) => SaleDetail(
        id: j['id'] ?? 0, bullName: j['bullName'], age: j['age'] ?? 0,
        ownerName: j['ownerName'], mobile: j['mobile'], address: j['address'],
        road: j['road'], pricePaise: j['pricePaise'] ?? 0,
        district: j['district'], village: j['village'],
        exactLat: j['exactLat'], exactLng: j['exactLng'], distanceKm: j['distanceKm'],
      );
}

/// विक्री-जाहिरात (कार्ड + पर्यायी तपशील).
class SaleItem {
  final int id;
  final String status;
  final SaleCard? card;
  final SaleDetail? detail;
  SaleItem({required this.id, required this.status, this.card, this.detail});
  factory SaleItem.fromJson(Map<String, dynamic> j) => SaleItem(
        id: j['id'] ?? 0, status: j['status'] ?? 'PENDING',
        card: j['card'] == null ? null : SaleCard.fromJson(j['card']),
        detail: j['detail'] == null ? null : SaleDetail.fromJson(j['detail']),
      );
}

/// डॉक्टर सल्ला.
class DoctorAdvice {
  final int id;
  final String title;
  final String body;
  final String? doctorName;
  final String? createdAt;
  DoctorAdvice({required this.id, required this.title, required this.body,
                this.doctorName, this.createdAt});
  factory DoctorAdvice.fromJson(Map<String, dynamic> j) => DoctorAdvice(
        id: j['id'] ?? 0, title: j['title'] ?? '', body: j['body'] ?? '',
        doctorName: j['doctorName'], createdAt: j['createdAt'],
      );
}

/// घोषणा.
class Announcement {
  final int id;
  final String title;
  final String body;
  final String? createdAt;
  Announcement({required this.id, required this.title, required this.body, this.createdAt});
  factory Announcement.fromJson(Map<String, dynamic> j) => Announcement(
        id: j['id'] ?? 0, title: j['title'] ?? '', body: j['body'] ?? '',
        createdAt: j['createdAt'],
      );
}

/// ॲप अपडेट माहिती.
class AppUpdateInfo {
  final String latestVersion;
  final String minVersion;
  final String? url;
  final String? notes;
  AppUpdateInfo({required this.latestVersion, required this.minVersion, this.url, this.notes});
  factory AppUpdateInfo.fromJson(Map<String, dynamic> j) => AppUpdateInfo(
        latestVersion: j['latestVersion'] ?? '1.0.0',
        minVersion: j['minVersion'] ?? '1.0.0',
        url: j['url'], notes: j['notes'],
      );
}

/// Admin व्यवस्थापनासाठी वापरकर्ता.
class AdminUser {
  final int id;
  final String mobile;
  final String role;
  final String? fullName;
  final bool blocked;
  final bool approved;
  AdminUser({required this.id, required this.mobile, required this.role,
             this.fullName, required this.blocked, required this.approved});
  factory AdminUser.fromJson(Map<String, dynamic> j) => AdminUser(
        id: j['id'] ?? 0, mobile: j['mobile'] ?? '', role: j['role'] ?? 'OWNER',
        fullName: j['fullName'], blocked: j['blocked'] ?? false,
        approved: j['approved'] ?? true,
      );
}

/// Admin मंजुरीच्या प्रतीक्षेतील खाते (डॉक्टर इ.).
class PendingApproval {
  final int id;
  final String mobile;
  final String role;
  final String? fullName;
  final String? createdAt;
  PendingApproval({required this.id, required this.mobile, required this.role,
                   this.fullName, this.createdAt});
  factory PendingApproval.fromJson(Map<String, dynamic> j) => PendingApproval(
        id: j['id'] ?? 0, mobile: j['mobile'] ?? '', role: j['role'] ?? '',
        fullName: j['fullName'], createdAt: j['createdAt'],
      );
}

/// कोणी कोणाशी संपर्क केला (Admin अहवाल).
class ContactLog {
  final int id;
  final int? userId;
  final String? mobile;
  final int? targetBullId;
  final String? createdAt;
  ContactLog({required this.id, this.userId, this.mobile,
              this.targetBullId, this.createdAt});
  factory ContactLog.fromJson(Map<String, dynamic> j) => ContactLog(
        id: j['id'] ?? 0, userId: j['userId'], mobile: j['mobile'],
        targetBullId: j['targetBullId'], createdAt: j['createdAt'],
      );
}

/// वापरकर्त्याची तक्रार (Admin दृश्य).
class UserReport {
  final int id;
  final int? reporterUserId;
  final String targetType;
  final int? targetId;
  final String reason;
  final String? details;
  final String status;
  final String? createdAt;
  UserReport({required this.id, this.reporterUserId, required this.targetType,
              this.targetId, required this.reason, this.details,
              required this.status, this.createdAt});
  factory UserReport.fromJson(Map<String, dynamic> j) => UserReport(
        id: j['id'] ?? 0, reporterUserId: j['reporterUserId'],
        targetType: j['targetType'] ?? '', targetId: j['targetId'],
        reason: j['reason'] ?? '', details: j['details'],
        status: j['status'] ?? 'OPEN', createdAt: j['createdAt'],
      );
}

/// Admin सदस्यता-प्लॅन दृश्य.
class AdminPlan {
  final int id;
  final String code;
  final String title;
  final int pricePaise;
  final int durationDays;
  final bool active;
  AdminPlan({required this.id, required this.code, required this.title,
             required this.pricePaise, required this.durationDays,
             required this.active});
  factory AdminPlan.fromJson(Map<String, dynamic> j) => AdminPlan(
        id: j['id'] ?? 0, code: j['code'] ?? '', title: j['title'] ?? '',
        pricePaise: j['pricePaise'] ?? 0, durationDays: j['durationDays'] ?? 0,
        active: j['active'] ?? true,
      );
}
