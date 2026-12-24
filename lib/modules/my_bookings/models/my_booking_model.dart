import '../../../core/exports/core.dart';
import '../../../core/theme/app_colors.dart';

class MyBookingResponse {
  final List<MyBooking> data;
  final Pagination pagination;

  const MyBookingResponse({required this.data, required this.pagination});

  factory MyBookingResponse.fromJson(Map<String, dynamic> json) {
    final rawData = json['data'];

    return MyBookingResponse(
      data: rawData is List
          ? rawData
                .whereType<Map>()
                .map((e) => MyBooking.fromJson(Map<String, dynamic>.from(e)))
                .toList()
          : const [],
      pagination: Pagination.fromJson(
        json['pagination'] is Map<String, dynamic>
            ? json['pagination'] as Map<String, dynamic>
            : const <String, dynamic>{},
      ),
    );
  }
}

class MyBooking {
  final int id;
  final String uuid;
  final int branchId;
  final String bookingType;
  final String bookingCode;
  final int userId;
  final int? partnerId;
  final String guestName;
  final String guestEmail;
  final String guestPhone;
  final String? guestIdCardNumber;
  final DateTime? checkIn;
  final DateTime? checkOut;
  final int basePrice;
  final int discountAmount;
  final int serviceFeeAmount;
  final int totalTax;
  final int totalPrice;
  final String? promoCode;
  final String status;
  final String bookingMode;
  final int? roomTypeId;
  final int? villaTypeId;
  final int? ratePlanId;
  final String? ratePlanName;
  final int? roomsCount;
  final int? unitsCount;
  final String checkInStatus;
  final DateTime? noShowAt;
  final String? noShowReason;
  final int? noShowMarkedBy;
  final String source;
  final DateTime? cancelledAt;
  final String? cancellationReason;
  final String? cancellationSource;
  final String notes;
  final bool payoutHold;
  final String? payoutHoldReason;
  final DateTime createdAt;
  final DateTime updatedAt;
  final Branch branch;
  final RoomType? roomType;
  final List<Payment> payments;
  final Map<String, dynamic>? review;

  const MyBooking({
    required this.id,
    required this.uuid,
    required this.branchId,
    required this.bookingType,
    required this.bookingCode,
    required this.userId,
    required this.partnerId,
    required this.guestName,
    required this.guestEmail,
    required this.guestPhone,
    required this.guestIdCardNumber,
    required this.checkIn,
    required this.checkOut,
    required this.basePrice,
    required this.discountAmount,
    required this.serviceFeeAmount,
    required this.totalTax,
    required this.totalPrice,
    required this.promoCode,
    required this.status,
    required this.bookingMode,
    required this.roomTypeId,
    required this.villaTypeId,
    required this.ratePlanId,
    required this.ratePlanName,
    required this.roomsCount,
    required this.unitsCount,
    required this.checkInStatus,
    required this.noShowAt,
    required this.noShowReason,
    required this.noShowMarkedBy,
    required this.source,
    required this.cancelledAt,
    required this.cancellationReason,
    required this.cancellationSource,
    required this.notes,
    required this.payoutHold,
    required this.payoutHoldReason,
    required this.createdAt,
    required this.updatedAt,
    required this.branch,
    required this.roomType,
    required this.payments,
    required this.review,
  });

  factory MyBooking.fromJson(Map<String, dynamic> json) {
    return MyBooking(
      id: _toInt(json['id']),
      uuid: _toStr(json['uuid']),
      branchId: _toInt(json['branch_id']),
      bookingType: _toStr(json['booking_type']),
      bookingCode: _toStr(json['booking_code']),
      userId: _toInt(json['user_id']),
      partnerId: _toIntOrNull(json['partner_id']),
      guestName: _toStr(json['guest_name']),
      guestEmail: _toStr(json['guest_email']),
      guestPhone: _toStr(json['guest_phone']),
      guestIdCardNumber: _toStrOrNull(json['guest_id_card_number']),
      checkIn: _toDateTime(json['check_in']),
      checkOut: _toDateTime(json['check_out']),
      basePrice: _toInt(json['base_price']),
      discountAmount: _toInt(json['discount_amount']),
      serviceFeeAmount: _toInt(json['service_fee_amount']),
      totalTax: _toInt(json['total_tax']),
      totalPrice: _toInt(json['total_price']),
      promoCode: _toStrOrNull(json['promo_code']),
      status: _toStr(json['status']),
      bookingMode: _toStr(json['booking_mode']),
      roomTypeId: _toIntOrNull(json['room_type_id']),
      villaTypeId: _toIntOrNull(json['villa_type_id']),
      ratePlanId: _toIntOrNull(json['rate_plan_id']),
      ratePlanName: _toStrOrNull(json['rate_plan_name']),
      roomsCount: _toIntOrNull(json['rooms_count']),
      unitsCount: _toIntOrNull(json['units_count']),
      checkInStatus: _toStr(json['check_in_status']),
      noShowAt: _toDateTime(json['no_show_at']),
      noShowReason: _toStrOrNull(json['no_show_reason']),
      noShowMarkedBy: _toIntOrNull(json['no_show_marked_by']),
      source: _toStr(json['source']),
      cancelledAt: _toDateTime(json['cancelled_at']),
      cancellationReason: _toStrOrNull(json['cancellation_reason']),
      cancellationSource: _toStrOrNull(json['cancellation_source']),
      notes: _toStr(json['notes']),
      payoutHold: _toBool(json['payout_hold']),
      payoutHoldReason: _toStrOrNull(json['payout_hold_reason']),
      createdAt:
          _toDateTime(json['created_at']) ??
          DateTime.fromMillisecondsSinceEpoch(0),
      updatedAt:
          _toDateTime(json['updated_at']) ??
          DateTime.fromMillisecondsSinceEpoch(0),
      branch: Branch.fromJson(
        json['branch'] is Map<String, dynamic>
            ? json['branch'] as Map<String, dynamic>
            : const <String, dynamic>{},
      ),
      roomType: json['room_type'] is Map<String, dynamic>
          ? RoomType.fromJson(json['room_type'] as Map<String, dynamic>)
          : null,
      payments: json['payments'] is List
          ? (json['payments'] as List)
                .whereType<Map>()
                .map((e) => Payment.fromJson(Map<String, dynamic>.from(e)))
                .toList()
          : const [],
      review: json['review'] is Map<String, dynamic>
          ? json['review'] as Map<String, dynamic>
          : null,
    );
  }

  String get statusLabel {
    switch (status.toLowerCase()) {
      case 'confirmed':
        return 'Dikonfirmasi';
      case 'pending':
        return 'Menunggu';
      case 'cancelled':
        return 'Dibatalkan';
      case 'completed':
        return 'Selesai';
      case 'no_show':
        return 'Tidak Hadir';
      case 'expired':
        return 'Kadaluarsa';
      default:
        return status;
    }
  }

  String get bookingTypeLabel =>
      bookingType.toLowerCase() == 'villa' ? 'Villa' : 'Hotel';

  String get bookingModeLabel =>
      bookingMode.toLowerCase() == 'listing_only' ? 'Listing Only' : 'Full PMS';

  String get checkInStatusLabel {
    switch (checkInStatus.toLowerCase()) {
      case 'pending':
        return 'Menunggu';
      case 'checked_in':
        return 'Sudah Check-in';
      case 'checked_out':
        return 'Sudah Check-out';
      case 'no_show':
        return 'Tidak Hadir';
      case 'cancelled':
        return 'Dibatalkan';
      default:
        return checkInStatus;
    }
  }

  String get accommodationLabel {
    final room = roomType?.name;
    final ratePlan = ratePlanName;
    final parts = <String>[
      if (room != null && room.isNotEmpty) room,
      if (ratePlan != null && ratePlan.isNotEmpty) ratePlan,
    ];
    return parts.isEmpty ? 'Paket PMS' : parts.join(' • ');
  }

  int get nights {
    if (checkIn == null || checkOut == null) return 0;
    final days = checkOut!.difference(checkIn!).inDays;
    return days > 0 ? days : 0;
  }

  bool get isCancelled =>
      status.toLowerCase() == 'cancelled' || cancelledAt != null;

  bool get isPaid => payments.any((payment) => payment.isPaid);

  bool get hasPendingPayment => payments.any((payment) => !payment.isPaid);

  String get paymentLabel {
    if (payments.isEmpty) return 'Belum ada pembayaran';
    if (isPaid) return 'Lunas';
    if (hasPendingPayment) return 'Menunggu pembayaran';
    return 'Belum lunas';
  }

  Color get paymentLabelColor {
    if (payments.isEmpty) return AppColors.muted;
    if (isPaid) return AppColors.success;
    if (hasPendingPayment) return AppColors.warning;
    return AppColors.danger;
  }

  Payment? get paidPayment {
    for (final payment in payments) {
      if (payment.isPaid) return payment;
    }
    return null;
  }

  DateTime? get lastPaymentDate {
    final dates = payments
        .map((payment) => payment.paidAt ?? payment.createdAt)
        .whereType<DateTime>()
        .toList();
    if (dates.isEmpty) return null;
    dates.sort((a, b) => b.compareTo(a));
    return dates.first;
  }

  String get guestDisplay =>
      guestName.trim().isNotEmpty ? guestName.trim() : 'Tamu';
}

class Branch {
  final int id;
  final String name;
  final String? slug;
  final String? city;

  const Branch({
    required this.id,
    required this.name,
    required this.slug,
    required this.city,
  });

  factory Branch.fromJson(Map<String, dynamic> json) {
    return Branch(
      id: _toInt(json['id']),
      name: _toStr(json['name']),
      slug: _toStrOrNull(json['slug']),
      city: _toStrOrNull(json['city']),
    );
  }
}

class RoomType {
  final int id;
  final String name;
  final int? branchId;

  const RoomType({
    required this.id,
    required this.name,
    required this.branchId,
  });

  factory RoomType.fromJson(Map<String, dynamic> json) {
    return RoomType(
      id: _toInt(json['id']),
      name: _toStr(json['name']),
      branchId: _toIntOrNull(json['branch_id']),
    );
  }
}

class Payment {
  final int id;
  final int bookingId;
  final String? transactionId;
  final String? bookingCode;
  final String? paymentUrl;
  final int amount;
  final int serviceFeeAmount;
  final String paymentMethod;
  final String? invoice;
  final String paymentStatus;
  final DateTime? paymentDue;
  final String? vaNumber;
  final String? bank;
  final String paymentTypeDetail;
  final String? billerKey;
  final String? qrUrl;
  final String? promoCode;
  final DateTime? paidAt;
  final String? externalId;
  final String? reference;
  final Map<String, dynamic>? payloadResponse;
  final DateTime createdAt;
  final DateTime updatedAt;
  final int? eventAllotmentId;
  final bool isAdvance;
  final DateTime? dueDate;

  const Payment({
    required this.id,
    required this.bookingId,
    required this.transactionId,
    required this.bookingCode,
    required this.paymentUrl,
    required this.amount,
    required this.serviceFeeAmount,
    required this.paymentMethod,
    required this.invoice,
    required this.paymentStatus,
    required this.paymentDue,
    required this.vaNumber,
    required this.bank,
    required this.paymentTypeDetail,
    required this.billerKey,
    required this.qrUrl,
    required this.promoCode,
    required this.paidAt,
    required this.externalId,
    required this.reference,
    required this.payloadResponse,
    required this.createdAt,
    required this.updatedAt,
    required this.eventAllotmentId,
    required this.isAdvance,
    required this.dueDate,
  });

  factory Payment.fromJson(Map<String, dynamic> json) {
    return Payment(
      id: _toInt(json['id']),
      bookingId: _toInt(json['booking_id']),
      transactionId: _toStrOrNull(json['transaction_id']),
      bookingCode: _toStrOrNull(json['booking_code']),
      paymentUrl: _toStrOrNull(json['payment_url']),
      amount: _toInt(json['amount']),
      serviceFeeAmount: _toInt(json['service_fee_amount']),
      paymentMethod: _toStr(json['payment_method']),
      invoice: _toStrOrNull(json['invoice']),
      paymentStatus: _toStr(json['payment_status']),
      paymentDue: _toDateTime(json['payment_due']),
      vaNumber: _toStrOrNull(json['va_number']),
      bank: _toStrOrNull(json['bank']),
      paymentTypeDetail: _toStr(json['payment_type_detail']),
      billerKey: _toStrOrNull(json['biller_key']),
      qrUrl: _toStrOrNull(json['qr_url']),
      promoCode: _toStrOrNull(json['promo_code']),
      paidAt: _toDateTime(json['paid_at']),
      externalId: _toStrOrNull(json['external_id']),
      reference: _toStrOrNull(json['reference']),
      payloadResponse: json['payload_response'] is Map<String, dynamic>
          ? json['payload_response'] as Map<String, dynamic>
          : null,
      createdAt:
          _toDateTime(json['created_at']) ??
          DateTime.fromMillisecondsSinceEpoch(0),
      updatedAt:
          _toDateTime(json['updated_at']) ??
          DateTime.fromMillisecondsSinceEpoch(0),
      eventAllotmentId: _toIntOrNull(json['event_allotment_id']),
      isAdvance: _toBool(json['is_advance']),
      dueDate: _toDateTime(json['due_date']),
    );
  }

  bool get isPaid =>
      ['paid', 'settlement', 'success'].contains(paymentStatus.toLowerCase());

  String get statusLabel {
    switch (paymentStatus.toLowerCase()) {
      case 'paid':
      case 'settlement':
      case 'success':
        return 'Lunas';
      case 'pending':
        return 'Menunggu';
      case 'failed':
      case 'failure':
        return 'Gagal';
      case 'expired':
        return 'Kadaluarsa';
      case 'cancelled':
      case 'canceled':
        return 'Dibatalkan';
      default:
        return paymentStatus;
    }
  }

  Color get statusColor {
    if (isPaid) return AppColors.success;
    switch (paymentStatus.toLowerCase()) {
      case 'pending':
        return AppColors.warning;
      case 'failed':
      case 'failure':
      case 'expired':
      case 'cancelled':
      case 'canceled':
        return AppColors.danger;
      default:
        return AppColors.muted;
    }
  }

  String get methodLabel {
    final method = paymentMethod.toLowerCase();
    final type = paymentTypeDetail.toLowerCase();

    if (method == 'bank_transfer') return 'Transfer Bank';
    if (method == 'qris') return 'QRIS';
    if (method == 'shopeepay') return 'ShopeePay';
    if (method == 'credit_card') return 'Kartu Kredit';
    if (method == 'cstore') return 'Minikupat';
    if (method == 'ewallet') return 'E-Wallet';
    if (method == 'payment_gateway') {
      return switch (type) {
        'cstore' => 'Minikupat',
        'qris' => 'QRIS',
        'bank_transfer' => 'Transfer Bank',
        'shopeepay' => 'ShopeePay',
        _ => 'Pembayaran',
      };
    }

    final label = method.replaceAll('_', ' ');
    return label.isEmpty ? 'Pembayaran' : label.toUpperCase();
  }

  String? get transferInfo {
    if (vaNumber != null && vaNumber!.isNotEmpty) {
      final bankLabel = bank == null ? '' : ' ${bank!.toUpperCase()}';
      return 'VA $vaNumber$bankLabel';
    }
    if (bank != null && bank!.isNotEmpty) return bank!.toUpperCase();
    return null;
  }

  String get paidAtLabel {
    final date = paidAt ?? createdAt;
    return formatDateTime(date);
  }
}

class Pagination {
  final int currentPage;
  final int lastPage;
  final int perPage;
  final int total;

  const Pagination({
    required this.currentPage,
    required this.lastPage,
    required this.perPage,
    required this.total,
  });

  bool get hasNext => currentPage < lastPage;

  factory Pagination.fromJson(Map<String, dynamic> json) {
    return Pagination(
      currentPage: _toInt(json['current_page'], 1),
      lastPage: _toInt(json['last_page'], 1),
      perPage: _toInt(json['per_page'], 10),
      total: _toInt(json['total']),
    );
  }
}

String formatIdr(double price) {
  final value = price.round();
  final isNegative = value < 0;
  final text = (isNegative ? -value : value).toString();
  final buffer = StringBuffer();

  for (var i = 0; i < text.length; i++) {
    final reverseIndex = text.length - i;
    buffer.write(text[i]);
    if (reverseIndex > 1 && reverseIndex % 3 == 1) buffer.write('.');
  }

  return 'Rp${isNegative ? '-' : ''}${buffer.toString()}';
}

String formatDate(DateTime date) {
  const months = [
    'Januari',
    'Februari',
    'Maret',
    'April',
    'Mei',
    'Juni',
    'Juli',
    'Agustus',
    'September',
    'Oktober',
    'November',
    'Desember',
  ];
  return '${_two(date.day)} ${months[date.month - 1]} ${date.year}';
}

String formatDateTime(DateTime date) =>
    '$formatDate(date), ${formatTime(date)}';

String formatTime(DateTime date) => '${_two(date.hour)}:${_two(date.minute)}';

String formatShortDate(DateTime date) =>
    '${_two(date.day)}/${_two(date.month)}/${date.year}';

Color statusBadgeColor(String status) {
  switch (status.toLowerCase()) {
    case 'confirmed':
    case 'completed':
      return AppColors.success;
    case 'pending':
      return AppColors.warning;
    case 'cancelled':
    case 'no_show':
    case 'expired':
      return AppColors.danger;
    default:
      return AppColors.muted;
  }
}

int _toInt(dynamic value, [int fallback = 0]) {
  if (value is int) return value;
  if (value is double) return value.toInt();
  if (value is bool) return value ? 1 : 0;
  if (value is String) return int.tryParse(value) ?? fallback;
  return fallback;
}

int? _toIntOrNull(dynamic value) {
  if (value == null) return null;
  if (value is bool) return value ? 1 : 0;
  if (value is int) return value;
  if (value is double) return value.toInt();
  if (value is String) {
    final trimmed = value.trim();
    return trimmed.isEmpty ? null : int.tryParse(trimmed);
  }
  return null;
}

bool _toBool(dynamic value, {bool fallback = false}) {
  if (value is bool) return value;
  if (value is int) return value == 1;
  if (value is String) {
    final lower = value.toLowerCase();
    return lower == '1' || lower == 'true' || lower == 'yes';
  }
  return fallback;
}

String _toStr(dynamic value, [String fallback = '']) {
  if (value == null) return fallback;
  if (value is String) return value;
  return value.toString();
}

String? _toStrOrNull(dynamic value) {
  if (value == null) return null;
  if (value is String) return value.isEmpty ? null : value;
  return value.toString();
}

DateTime? _toDateTime(dynamic value) {
  if (value is DateTime) return value;
  if (value is String && value.isNotEmpty) return DateTime.tryParse(value);
  return null;
}

String _two(int value) => value.toString().padLeft(2, '0');
