class ResultSearchResponse {
  final List<ResultItem> results;
  final Pagination pagination;
  final ResultSearchParams params;

  ResultSearchResponse({
    required this.results,
    required this.pagination,
    required this.params,
  });

  factory ResultSearchResponse.fromJson(Map<String, dynamic> json) {
    final resultsRaw = json['results'];

    return ResultSearchResponse(
      results: resultsRaw is List
          ? resultsRaw
                .whereType()
                .map(
                  (item) =>
                      ResultItem.fromJson(Map<String, dynamic>.from(item)),
                )
                .toList()
          : [],
      pagination: Pagination.fromJson(
        json['pagination'] is Map
            ? Map<String, dynamic>.from(json['pagination'])
            : {},
      ),
      params: ResultSearchParams.fromJson(
        json['search_params'] is Map
            ? Map<String, dynamic>.from(json['search_params'])
            : {},
      ),
    );
  }
}

class ResultItem {
  final int id;
  final String name;
  final String? slug;
  final int starRating;
  final String address;
  final String? city;
  final String? description;
  final String pmsMode;
  final String propertyType;
  final String avgRating;
  final int reviewCount;
  final List<String> imageUrls;
  final List<String> thumbUrls;
  final int? cheapestPrice;
  final dynamic cheapestPriceSummary;
  final int totalAvailable;
  final bool isFull;
  final bool hasAvailability;
  final int roomTypesCount;
  final int villaTypesCount;

  ResultItem({
    required this.id,
    required this.name,
    required this.slug,
    required this.starRating,
    required this.address,
    required this.city,
    required this.description,
    required this.pmsMode,
    required this.propertyType,
    required this.avgRating,
    required this.reviewCount,
    required this.imageUrls,
    required this.thumbUrls,
    required this.cheapestPrice,
    required this.cheapestPriceSummary,
    required this.totalAvailable,
    required this.isFull,
    required this.hasAvailability,
    required this.roomTypesCount,
    required this.villaTypesCount,
  });

  factory ResultItem.fromJson(Map<String, dynamic> json) {
    final rawImages = (json['hotel_images'] as List?) ?? const [];

    final parsedImages = rawImages.whereType().map((raw) {
      final map = Map<String, dynamic>.from(raw);
      return (
        sortOrder: _toInt(map['sort_order'], 999999),
        imageUrl: _toStr(map['image_url']).trim(),
        thumbUrl: _toStr(map['thumb_url']).trim(),
      );
    }).toList()..sort((a, b) => a.sortOrder.compareTo(b.sortOrder));

    // Fallback kalau suatu saat backend mengirim list of String
    final List<String> fallbackStrings = rawImages
        .where((e) => e is! Map)
        .map((e) => _toStr(e).trim())
        .where((e) => e.isNotEmpty)
        .toList();

    final List<String> imageUrls = List<String>.from(
      parsedImages.isNotEmpty
          ? parsedImages
                .map((e) => e.imageUrl.isNotEmpty ? e.imageUrl : e.thumbUrl)
                .where((u) => u.isNotEmpty)
          : fallbackStrings,
    );

    final List<String> thumbUrls = List<String>.from(
      parsedImages.isNotEmpty
          ? parsedImages
                .map((e) => e.thumbUrl.isNotEmpty ? e.thumbUrl : e.imageUrl)
                .where((u) => u.isNotEmpty)
          : fallbackStrings,
    );

    return ResultItem(
      id: _toInt(json['id']),
      name: _toStr(json['name']),
      slug: _toStr(json['slug']),
      starRating: _toInt(json['star_rating']),
      address: _toStr(json['address']),
      city: _toStr(json['city']),
      description: _toStr(json['description']),
      pmsMode: _toStr(json['pms_mode']),
      propertyType: _toStr(json['property_type']),
      avgRating: _toStr(json['avg_rating']),
      reviewCount: _toInt(json['review_count']),
      imageUrls: imageUrls,
      thumbUrls: thumbUrls,
      cheapestPrice: _toInt(json['cheapest_price']),
      cheapestPriceSummary: json['cheapest_price_summary'],
      totalAvailable: _toInt(json['total_available']),
      isFull: _toBool(json['is_full'] ?? json['isFull']),
      hasAvailability: _toBool(
        json['has_availability'] ?? json['hasAvailability'],
      ),
      roomTypesCount: _toInt(json['room_types_count']),
      villaTypesCount: _toInt(json['villa_types_count']),
    );
  }

  String get displayImage => imageUrls.isNotEmpty ? imageUrls.first : '';
  String get displayThumb =>
      thumbUrls.isNotEmpty ? thumbUrls.first : displayImage;
}

class BranchItem {}

class RatePlanItem {}

class Pagination {
  final int currentPage;
  final int lastPage;
  final int perPage;
  final int total;
  final int from;
  final int to;

  Pagination({
    required this.currentPage,
    required this.lastPage,
    required this.perPage,
    required this.total,
    required this.from,
    required this.to,
  });

  bool get hasNext => currentPage < lastPage;

  factory Pagination.fromJson(Map<String, dynamic> json) {
    return Pagination(
      currentPage: _toInt(json['current_page']),
      lastPage: _toInt(json['last_page']),
      perPage: _toInt(json['per_page']),
      total: _toInt(json['total']),
      from: _toInt(json['from']),
      to: _toInt(json['to']),
    );
  }
}

class ResultSearchParams {
  final String location;
  final String checkIn;
  final String checkOut;
  final int rooms;
  final int adults;
  final int children;

  ResultSearchParams({
    this.location = '',
    this.checkIn = '',
    this.checkOut = '',
    this.rooms = 1,
    this.adults = 2,
    this.children = 0,
  });

  Map<String, dynamic> toJson() {
    final data = <String, dynamic>{
      'rooms': rooms,
      'adults': adults,
      'children': children,
    };
    if (location.isNotEmpty) data['location'] = location;
    if (checkIn.isNotEmpty) data['check_in'] = checkIn;
    if (checkOut.isNotEmpty) data['check_out'] = checkOut;
    return data;
  }

  factory ResultSearchParams.fromJson(Map<String, dynamic> json) {
    return ResultSearchParams(
      location: _toStr(json['location']),
      checkIn: _toStr(json['check_in']),
      checkOut: _toStr(json['check_out']),
      rooms: _toInt(json['rooms']),
      adults: _toInt(json['adults']),
      children: _toInt(json['children']),
    );
  }
}

// ==========================================================
// Helper konversi tipe — JSON backend bisa kirim
// int/String/bool/null untuk field yang sama.
// ==========================================================
int _toInt(dynamic v, [int fallback = 0]) {
  if (v is int) return v;
  if (v is double) return v.toInt();
  if (v is bool) return v ? 1 : 0;
  if (v is String) return int.tryParse(v) ?? fallback;
  return fallback;
}

double _toDouble(dynamic v, [double fallback = 0]) {
  if (v is double) return v;
  if (v is int) return v.toDouble();
  if (v is String) return double.tryParse(v) ?? fallback;
  return fallback;
}

bool _toBool(dynamic v, {bool fallback = false}) {
  if (v is bool) return v;
  if (v is int) return v == 1;
  if (v is String) {
    return v == '1' ||
        v.toLowerCase() == 'true' ||
        v.toLowerCase() == 'available';
  }
  return fallback;
}

String _toStr(dynamic v, [String fallback = '']) {
  if (v == null) return fallback;
  if (v is String) return v;
  return v.toString();
}

/// Format harga dalam format IDR (Rp.1.000.000)
String formatIdr(double price) {
  final text = price.toStringAsFixed(0);
  final buffer = StringBuffer();
  for (var i = 0; i < text.length; i++) {
    final reverseIndex = text.length - i;
    buffer.write(text[i]);
    if (reverseIndex > 1 && reverseIndex % 3 == 1) buffer.write('.');
  }
  return 'Rp$buffer';
}
