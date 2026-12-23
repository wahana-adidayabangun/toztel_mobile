class HomeLatestBranchesResponse {
  final List<LatestBranchItem> branches;

  HomeLatestBranchesResponse({required this.branches});

  factory HomeLatestBranchesResponse.fromJson(Map<String, dynamic> json) {
    final dataRaw = json['data'];

    return HomeLatestBranchesResponse(
      branches: dataRaw is List
          ? dataRaw
                .whereType()
                .map(
                  (item) =>
                      LatestBranchItem.fromJson(Map<String, dynamic>.from(item)),
                )
                .toList()
          : [],
    );
  }
}

class LatestBranchItem {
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
  final List<HotelImage> hotelImages;
  final int? cheapestPrice;
  final int roomTypesCount;
  final int villaTypesCount;

  LatestBranchItem({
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
    required this.hotelImages,
    required this.cheapestPrice,
    required this.roomTypesCount,
    required this.villaTypesCount,
  });

  factory LatestBranchItem.fromJson(Map<String, dynamic> json) {
    final rawImages = (json['hotel_images'] as List?) ?? const [];

    final parsedImages = rawImages.whereType().map((raw) {
      final map = Map<String, dynamic>.from(raw);
      return HotelImage.fromJson(map);
    }).toList()..sort((a, b) => a.sortOrder.compareTo(b.sortOrder));

    final fallbackStrings = rawImages
        .where((e) => e is! Map)
        .map((e) => e.toString().trim())
        .where((e) => e.isNotEmpty)
        .toList();

    final List<String> imageUrls = parsedImages.isNotEmpty
        ? parsedImages
              .map((e) => e.imageUrl.isNotEmpty ? e.imageUrl : e.thumbUrl)
              .where((u) => u.isNotEmpty)
              .toList()
        : fallbackStrings;

    final List<String> thumbUrls = parsedImages.isNotEmpty
        ? parsedImages
              .map((e) => e.thumbUrl.isNotEmpty ? e.thumbUrl : e.imageUrl)
              .where((u) => u.isNotEmpty)
              .toList()
        : fallbackStrings;

    return LatestBranchItem(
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
      hotelImages: parsedImages,
      cheapestPrice: _toInt(json['cheapest_price']),
      roomTypesCount: _toInt(json['room_types_count']),
      villaTypesCount: _toInt(json['villa_types_count']),
    );
  }

  String get displayImage => imageUrls.isNotEmpty ? imageUrls.first : '';
  String get displayThumb =>
      thumbUrls.isNotEmpty ? thumbUrls.first : displayImage;
  List<String> get imageUrls => hotelImages.map((e) => e.imageUrl).toList();
  List<String> get thumbUrls => hotelImages.map((e) => e.thumbUrl).toList();
}

class HotelImage {
  final int id;
  final String imageUrl;
  final String thumbUrl;
  final int sortOrder;

  HotelImage({
    required this.id,
    required this.imageUrl,
    required this.thumbUrl,
    required this.sortOrder,
  });

  factory HotelImage.fromJson(Map<String, dynamic> json) {
    return HotelImage(
      id: _toInt(json['id']),
      imageUrl: _toStr(json['image_url']).trim(),
      thumbUrl: _toStr(json['thumb_url']).trim(),
      sortOrder: _toInt(json['sort_order'], 999999),
    );
  }
}

class HomePromotionsResponse {
  final List<PromotionItem> promotions;

  HomePromotionsResponse({required this.promotions});

  factory HomePromotionsResponse.fromJson(Map<String, dynamic> json) {
    final dataRaw = json['data'];

    return HomePromotionsResponse(
      promotions: dataRaw is List
          ? dataRaw
                .whereType()
                .map(
                  (item) =>
                      PromotionItem.fromJson(Map<String, dynamic>.from(item)),
                )
                .toList()
          : [],
    );
  }
}

class PromotionItem {
  final int id;
  final String code;
  final String name;
  final String description;
  final String type;
  final int discountValue;
  final int? maxDiscount;
  final int minBooking;
  final String validFrom;
  final String validUntil;
  final String? image;
  final String? imageThumb;

  PromotionItem({
    required this.id,
    required this.code,
    required this.name,
    required this.description,
    required this.type,
    required this.discountValue,
    required this.maxDiscount,
    required this.minBooking,
    required this.validFrom,
    required this.validUntil,
    required this.image,
    required this.imageThumb,
  });

  factory PromotionItem.fromJson(Map<String, dynamic> json) {
    return PromotionItem(
      id: _toInt(json['id']),
      code: _toStr(json['code']),
      name: _toStr(json['name']),
      description: _toStr(json['description']),
      type: _toStr(json['type']),
      discountValue: _toInt(json['discount_value']),
      maxDiscount: json['max_discount'] == null
          ? null
          : _toInt(json['max_discount']),
      minBooking: _toInt(json['min_booking']),
      validFrom: _toStr(json['valid_from']),
      validUntil: _toStr(json['valid_until']),
      image: _toStr(json['image']),
      imageThumb: _toStr(json['image_thumb']),
    );
  }

  bool get isPercentage => type == 'percentage';

  String get discountLabel {
    if (isPercentage) return '$discountValue%';
    return formatIdr(discountValue.toDouble());
  }

  String get validUntilLabel {
    final date = DateTime.tryParse(validUntil);
    if (date == null) return validUntil;
    const months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'Mei', 'Jun',
      'Jul', 'Agu', 'Sep', 'Okt', 'Nov', 'Des',
    ];
    return '${date.day} ${months[date.month - 1]} ${date.year}';
  }

  String get minBookingLabel =>
      minBooking > 0 ? 'Min. ${formatIdr(minBooking.toDouble())}' : '';
}

int _toInt(dynamic v, [int fallback = 0]) {
  if (v is int) return v;
  if (v is double) return v.toInt();
  if (v is bool) return v ? 1 : 0;
  if (v is String) return int.tryParse(v) ?? fallback;
  return fallback;
}

String _toStr(dynamic v, [String fallback = '']) {
  if (v == null) return fallback;
  if (v is String) return v;
  return v.toString();
}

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