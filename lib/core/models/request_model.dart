import 'package:cloud_firestore/cloud_firestore.dart';
import 'enums.dart';

class AddressModel {
  final String text;
  final String? floor;
  final String? apartment;
  const AddressModel({required this.text, this.floor, this.apartment});

  factory AddressModel.fromMap(Map<String, dynamic> m) => AddressModel(
        text: m['text'] ?? '',
        floor: m['floor'],
        apartment: m['apartment'],
      );

  Map<String, dynamic> toMap() =>
      {'text': text, 'floor': floor, 'apartment': apartment};
}

DateTime? _ts(dynamic v) => (v as Timestamp?)?.toDate();

class RequestModel {
  final String id;
  final String customerId;
  final String customerName;
  final String customerPhone;
  final ServiceType serviceType;
  final String problemType;
  final String description;
  final List<String> photoUrls;
  final GeoPoint location;
  final String geohash;
  final AddressModel address;
  final DateTime? scheduledAt;
  final RequestStatus status;
  final List<String> candidateIds;
  final List<String> declinedBy;
  final String? technicianId;
  final String? technicianName;
  final String? technicianPhone;
  final num? offeredPrice;
  final num? finalPrice;
  final bool reviewed;
  final DateTime? createdAt;
  final DateTime? offeredAt;
  final DateTime? confirmedAt;
  final DateTime? arrivedAt;
  final DateTime? startedAt;
  final DateTime? completedAt;
  final DateTime? cancelledAt;
  final String? cancelledBy;
  final String? cancelReason;

  const RequestModel({
    required this.id,
    required this.customerId,
    required this.customerName,
    required this.customerPhone,
    required this.serviceType,
    required this.problemType,
    required this.description,
    this.photoUrls = const [],
    required this.location,
    required this.geohash,
    required this.address,
    this.scheduledAt,
    this.status = RequestStatus.pending,
    this.candidateIds = const [],
    this.declinedBy = const [],
    this.technicianId,
    this.technicianName,
    this.technicianPhone,
    this.offeredPrice,
    this.finalPrice,
    this.reviewed = false,
    this.createdAt,
    this.offeredAt,
    this.confirmedAt,
    this.arrivedAt,
    this.startedAt,
    this.completedAt,
    this.cancelledAt,
    this.cancelledBy,
    this.cancelReason,
  });

  factory RequestModel.fromMap(String id, Map<String, dynamic> m) =>
      RequestModel(
        id: id,
        customerId: m['customerId'],
        customerName: m['customerName'] ?? '',
        customerPhone: m['customerPhone'] ?? '',
        serviceType: ServiceType.values.byName(m['serviceType']),
        problemType: m['problemType'] ?? 'other',
        description: m['description'] ?? '',
        photoUrls: List<String>.from(m['photoUrls'] ?? []),
        location: m['location'] as GeoPoint,
        geohash: m['geohash'] ?? '',
        address: AddressModel.fromMap(Map<String, dynamic>.from(m['address'] ?? {})),
        scheduledAt: _ts(m['scheduledAt']),
        status: RequestStatus.fromValue(m['status']),
        candidateIds: List<String>.from(m['candidateIds'] ?? []),
        declinedBy: List<String>.from(m['declinedBy'] ?? []),
        technicianId: m['technicianId'],
        technicianName: m['technicianName'],
        technicianPhone: m['technicianPhone'],
        offeredPrice: m['offeredPrice'],
        finalPrice: m['finalPrice'],
        reviewed: m['reviewed'] ?? false,
        createdAt: _ts(m['createdAt']),
        offeredAt: _ts(m['offeredAt']),
        confirmedAt: _ts(m['confirmedAt']),
        arrivedAt: _ts(m['arrivedAt']),
        startedAt: _ts(m['startedAt']),
        completedAt: _ts(m['completedAt']),
        cancelledAt: _ts(m['cancelledAt']),
        cancelledBy: m['cancelledBy'],
        cancelReason: m['cancelReason'],
      );

  /// الحقول دي بالظبط هي اللي الـ Rules بتقبلها عند إنشاء الطلب.
  Map<String, dynamic> toCreateMap() => {
        'customerId': customerId,
        'customerName': customerName,
        'customerPhone': customerPhone,
        'serviceType': serviceType.name,
        'problemType': problemType,
        'description': description,
        'photoUrls': photoUrls,
        'location': location,
        'geohash': geohash,
        'address': address.toMap(),
        'scheduledAt': scheduledAt == null ? null : Timestamp.fromDate(scheduledAt!),
        'status': RequestStatus.pending.value,
        'candidateIds': <String>[],
        'declinedBy': <String>[],
        'technicianId': null,
        'technicianName': null,
        'technicianPhone': null,
        'offeredPrice': null,
        'finalPrice': null,
        'reviewed': false,
        'createdAt': FieldValue.serverTimestamp(),
      };
}