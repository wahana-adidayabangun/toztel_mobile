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

// ==========================================================
// Detail models — GET /result/{id}
// ==========================================================

class ResultDetailResponse {
  final BranchDetail branch;
  final List<RoomTypeDetail> filteredRoomTypes;
  final List<VillaTypeDetail> filteredVillaTypes;
  final bool hasFilter;
  final SearchParams params;
  final String? periodError;
  final ReviewSummary reviewSummary;
  final int cheapestPrice;

  ResultDetailResponse({
    required this.branch,
    required this.filteredRoomTypes,
    required this.filteredVillaTypes,
    required this.hasFilter,
    required this.params,
    required this.periodError,
    required this.reviewSummary,
    required this.cheapestPrice,
  });

  factory ResultDetailResponse.fromJson(Map<String, dynamic> json) {
    return ResultDetailResponse(
      branch: BranchDetail.fromJson(
        json['branch'] is Map<String, dynamic>
            ? json['branch'] as Map<String, dynamic>
            : const <String, dynamic>{},
      ),
      filteredRoomTypes: json['filtered_room_types'] is List
          ? (json['filtered_room_types'] as List)
                .whereType<Map>()
                .map(
                  (e) => RoomTypeDetail.fromJson(Map<String, dynamic>.from(e)),
                )
                .toList()
          : const [],
      filteredVillaTypes: json['filtered_villa_types'] is List
          ? (json['filtered_villa_types'] as List)
                .whereType<Map>()
                .map(
                  (e) => VillaTypeDetail.fromJson(Map<String, dynamic>.from(e)),
                )
                .toList()
          : const [],
      hasFilter: _toBool(json['has_filter']),
      params: SearchParams.fromJson(
        json['params'] is Map<String, dynamic>
            ? json['params'] as Map<String, dynamic>
            : const <String, dynamic>{},
      ),
      periodError: _toStrOrNull(json['period_error']),
      reviewSummary: ReviewSummary.fromJson(
        json['review_summary'] is Map<String, dynamic>
            ? json['review_summary'] as Map<String, dynamic>
            : const <String, dynamic>{},
      ),
      cheapestPrice: _toInt(json['cheapest_price']),
    );
  }
}

class BranchDetail {
  final int id;
  final String name;
  final String? slug;
  final String? propertyType;
  final String? pmsMode;
  final String? timeZone;
  final String? baseCurrencyCode;
  final String? avgRating;
  final int reviewCount;
  final String? checkInTime;
  final String? checkOutTime;
  final String? dayUseCutoff;
  final int? countryId;
  final int? provinceId;
  final int? cityId;
  final String? address;
  final double? latitude;
  final double? longitude;
  final String? mapEmbed;
  final int? starRating;
  final String? phone;
  final String? email;
  final String? description;
  final bool hasPrivatePool;
  final int bedroomCount;
  final int bathroomCount;
  final int maxOccupancy;
  final double? landArea;
  final bool hasGarden;
  final bool hasBeachfront;
  final bool hasRestaurant;
  final bool hasSpa;
  final bool hasGym;
  final bool hasSwimmingPool;
  final int totalUnits;
  final bool hasMeetingRoom;
  final DateTime? createdAt;
  final DateTime? updatedAt;
  final CityDetail? city;
  final List<ImageItem> hotelImages;
  final List<FacilityItem> facilities;
  final List<RoomTypeDetail> roomTypes;
  final List<VillaTypeDetail> villaTypes;

  BranchDetail({
    required this.id,
    required this.name,
    required this.slug,
    required this.propertyType,
    required this.pmsMode,
    required this.timeZone,
    required this.baseCurrencyCode,
    required this.avgRating,
    required this.reviewCount,
    required this.checkInTime,
    required this.checkOutTime,
    required this.dayUseCutoff,
    required this.countryId,
    required this.provinceId,
    required this.cityId,
    required this.address,
    required this.latitude,
    required this.longitude,
    required this.mapEmbed,
    required this.starRating,
    required this.phone,
    required this.email,
    required this.description,
    required this.hasPrivatePool,
    required this.bedroomCount,
    required this.bathroomCount,
    required this.maxOccupancy,
    required this.landArea,
    required this.hasGarden,
    required this.hasBeachfront,
    required this.hasRestaurant,
    required this.hasSpa,
    required this.hasGym,
    required this.hasSwimmingPool,
    required this.totalUnits,
    required this.hasMeetingRoom,
    required this.createdAt,
    required this.updatedAt,
    required this.city,
    required this.hotelImages,
    required this.facilities,
    required this.roomTypes,
    required this.villaTypes,
  });

  factory BranchDetail.fromJson(Map<String, dynamic> json) {
    return BranchDetail(
      id: _toInt(json['id']),
      name: _toStr(json['name']),
      slug: _toStrOrNull(json['slug']),
      propertyType: _toStrOrNull(json['property_type']),
      pmsMode: _toStrOrNull(json['pms_mode']),
      timeZone: _toStrOrNull(json['time_zone']),
      baseCurrencyCode: _toStrOrNull(json['base_currency_code']),
      avgRating: _toStrOrNull(json['avg_rating']),
      reviewCount: _toInt(json['review_count']),
      checkInTime: _toStrOrNull(json['check_in_time']),
      checkOutTime: _toStrOrNull(json['check_out_time']),
      dayUseCutoff: _toStrOrNull(json['day_use_cutoff']),
      countryId: _toIntOrNull(json['country_id']),
      provinceId: _toIntOrNull(json['province_id']),
      cityId: _toIntOrNull(json['city_id']),
      address: _toStrOrNull(json['address']),
      latitude: _toDoubleOrNull(json['latitude']),
      longitude: _toDoubleOrNull(json['longitude']),
      mapEmbed: _toStrOrNull(json['map_embed']),
      starRating: _toIntOrNull(json['star_rating']),
      phone: _toStrOrNull(json['phone']),
      email: _toStrOrNull(json['email']),
      description: _toStrOrNull(json['description']),
      hasPrivatePool: _toBool(json['has_private_pool']),
      bedroomCount: _toInt(json['bedroom_count']),
      bathroomCount: _toInt(json['bathroom_count']),
      maxOccupancy: _toInt(json['max_occupancy']),
      landArea: _toDoubleOrNull(json['land_area']),
      hasGarden: _toBool(json['has_garden']),
      hasBeachfront: _toBool(json['has_beachfront']),
      hasRestaurant: _toBool(json['has_restaurant']),
      hasSpa: _toBool(json['has_spa']),
      hasGym: _toBool(json['has_gym']),
      hasSwimmingPool: _toBool(json['has_swimming_pool']),
      totalUnits: _toInt(json['total_units']),
      hasMeetingRoom: _toBool(json['has_meeting_room']),
      createdAt: _toDateTime(json['created_at']),
      updatedAt: _toDateTime(json['updated_at']),
      city: json['city'] is Map<String, dynamic>
          ? CityDetail.fromJson(json['city'] as Map<String, dynamic>)
          : null,
      hotelImages: json['hotel_images'] is List
          ? (json['hotel_images'] as List)
                .whereType<Map>()
                .map((e) => ImageItem.fromJson(Map<String, dynamic>.from(e)))
                .toList()
          : const [],
      facilities: json['facilities'] is List
          ? (json['facilities'] as List)
                .whereType<Map>()
                .map((e) => FacilityItem.fromJson(Map<String, dynamic>.from(e)))
                .toList()
          : const [],
      roomTypes: json['room_types'] is List
          ? (json['room_types'] as List)
                .whereType<Map>()
                .map(
                  (e) => RoomTypeDetail.fromJson(Map<String, dynamic>.from(e)),
                )
                .toList()
          : const [],
      villaTypes: json['villa_types'] is List
          ? (json['villa_types'] as List)
                .whereType<Map>()
                .map(
                  (e) => VillaTypeDetail.fromJson(Map<String, dynamic>.from(e)),
                )
                .toList()
          : const [],
    );
  }
}

class CityDetail {
  final int id;
  final int? provinceId;
  final String? name;
  final String? code;
  final String? slug;
  final String? description;
  final String? keywords;
  final String? imageUrl;
  final String? imageThumbUrl;
  final ProvinceDetail? province;

  CityDetail({
    required this.id,
    required this.provinceId,
    required this.name,
    required this.code,
    required this.slug,
    required this.description,
    required this.keywords,
    required this.imageUrl,
    required this.imageThumbUrl,
    required this.province,
  });

  factory CityDetail.fromJson(Map<String, dynamic> json) {
    return CityDetail(
      id: _toInt(json['id']),
      provinceId: _toIntOrNull(json['province_id']),
      name: _toStrOrNull(json['name']),
      code: _toStrOrNull(json['code']),
      slug: _toStrOrNull(json['slug']),
      description: _toStrOrNull(json['description']),
      keywords: _toStrOrNull(json['keywords']),
      imageUrl: _toStrOrNull(json['image_url']),
      imageThumbUrl: _toStrOrNull(json['image_thumb_url']),
      province: json['province'] is Map<String, dynamic>
          ? ProvinceDetail.fromJson(json['province'] as Map<String, dynamic>)
          : null,
    );
  }
}

class ProvinceDetail {
  final int id;
  final int? countryId;
  final String? name;
  final String? code;
  final String? slug;
  final String? description;
  final String? keywords;
  final CountryDetail? country;

  ProvinceDetail({
    required this.id,
    required this.countryId,
    required this.name,
    required this.code,
    required this.slug,
    required this.description,
    required this.keywords,
    required this.country,
  });

  factory ProvinceDetail.fromJson(Map<String, dynamic> json) {
    return ProvinceDetail(
      id: _toInt(json['id']),
      countryId: _toIntOrNull(json['country_id']),
      name: _toStrOrNull(json['name']),
      code: _toStrOrNull(json['code']),
      slug: _toStrOrNull(json['slug']),
      description: _toStrOrNull(json['description']),
      keywords: _toStrOrNull(json['keywords']),
      country: json['country'] is Map<String, dynamic>
          ? CountryDetail.fromJson(json['country'] as Map<String, dynamic>)
          : null,
    );
  }
}

class CountryDetail {
  final int id;
  final String? name;
  final String? code;
  final String? slug;

  CountryDetail({
    required this.id,
    required this.name,
    required this.code,
    required this.slug,
  });

  factory CountryDetail.fromJson(Map<String, dynamic> json) {
    return CountryDetail(
      id: _toInt(json['id']),
      name: _toStrOrNull(json['name']),
      code: _toStrOrNull(json['code']),
      slug: _toStrOrNull(json['slug']),
    );
  }
}

class ImageItem {
  final int id;
  final int? branchId;
  final int? roomTypeId;
  final int? villaTypeId;
  final String? title;
  final String? imageUrl;
  final String? thumbUrl;
  final bool isPrimary;
  final int sortOrder;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  ImageItem({
    required this.id,
    required this.branchId,
    required this.roomTypeId,
    required this.villaTypeId,
    required this.title,
    required this.imageUrl,
    required this.thumbUrl,
    required this.isPrimary,
    required this.sortOrder,
    required this.createdAt,
    required this.updatedAt,
  });

  factory ImageItem.fromJson(Map<String, dynamic> json) {
    return ImageItem(
      id: _toInt(json['id']),
      branchId: _toIntOrNull(json['branch_id']),
      roomTypeId: _toIntOrNull(json['room_type_id']),
      villaTypeId: _toIntOrNull(json['villa_type_id']),
      title: _toStrOrNull(json['title']),
      imageUrl: _toStrOrNull(json['image_url']),
      thumbUrl: _toStrOrNull(json['thumb_url']),
      isPrimary: _toBool(json['is_primary']),
      sortOrder: _toInt(json['sort_order']),
      createdAt: _toDateTime(json['created_at']),
      updatedAt: _toDateTime(json['updated_at']),
    );
  }

  String get displayUrl => imageUrl ?? thumbUrl ?? '';
}

class FacilityItem {
  final int id;
  final String? name;
  final String? icon;
  final String? description;
  final String? type;
  final int? categoryId;

  FacilityItem({
    required this.id,
    required this.name,
    required this.icon,
    required this.description,
    required this.type,
    required this.categoryId,
  });

  factory FacilityItem.fromJson(Map<String, dynamic> json) {
    return FacilityItem(
      id: _toInt(json['id']),
      name: _toStrOrNull(json['name']),
      icon: _toStrOrNull(json['icon']),
      description: _toStrOrNull(json['description']),
      type: _toStrOrNull(json['type']),
      categoryId: _toIntOrNull(json['category_id']),
    );
  }
}

class RoomTypeDetail {
  final int id;
  final int branchId;
  final String? name;
  final bool isActive;
  final String? description;
  final int? capacityAdults;
  final int? capacityChildren;
  final int? defaultAllotmentRooms;
  final double? roomSize;
  final String? smokingPolicy;
  final String? avgRating;
  final int reviewCount;
  final String? point;
  final DateTime? createdAt;
  final DateTime? updatedAt;
  final int? availableCount;
  final bool availabilityDateSpecific;
  final bool isFull;
  final PriceSummary? priceSummary;
  final int? minPrice;
  final List<Bed> beds;
  final List<FacilityItem> facilities;
  final List<ImageItem> images;
  final List<RatePlanDetail> ratePlans;

  RoomTypeDetail({
    required this.id,
    required this.branchId,
    required this.name,
    required this.isActive,
    required this.description,
    required this.capacityAdults,
    required this.capacityChildren,
    required this.defaultAllotmentRooms,
    required this.roomSize,
    required this.smokingPolicy,
    required this.avgRating,
    required this.reviewCount,
    required this.point,
    required this.createdAt,
    required this.updatedAt,
    this.availableCount,
    this.availabilityDateSpecific = false,
    this.isFull = false,
    this.priceSummary,
    this.minPrice,
    this.beds = const [],
    required this.facilities,
    required this.images,
    required this.ratePlans,
  });

  factory RoomTypeDetail.fromJson(Map<String, dynamic> json) {
    return RoomTypeDetail(
      id: _toInt(json['id']),
      branchId: _toInt(json['branch_id']),
      name: _toStrOrNull(json['name']),
      isActive: _toBool(json['is_active']),
      description: _toStrOrNull(json['description']),
      capacityAdults: _toIntOrNull(json['capacity_adults']),
      capacityChildren: _toIntOrNull(json['capacity_children']),
      defaultAllotmentRooms: _toIntOrNull(json['default_allotment_rooms']),
      roomSize: _toDoubleOrNull(json['room_size']),
      smokingPolicy: _toStrOrNull(json['smoking_policy']),
      avgRating: _toStrOrNull(json['avg_rating']),
      reviewCount: _toInt(json['review_count']),
      point: _toStrOrNull(json['point']),
      createdAt: _toDateTime(json['created_at']),
      updatedAt: _toDateTime(json['updated_at']),
      availableCount: _toIntOrNull(json['available_count']),
      availabilityDateSpecific: _toBool(json['availability_date_specific']),
      isFull: _toBool(json['is_full']),
      priceSummary: json['price_summary'] is Map<String, dynamic>
          ? PriceSummary.fromJson(json['price_summary'] as Map<String, dynamic>)
          : null,
      minPrice: _toIntOrNull(json['min_price']),
      beds: json['beds'] is List
          ? (json['beds'] as List)
                .whereType<Map>()
                .map((e) => Bed.fromJson(Map<String, dynamic>.from(e)))
                .toList()
          : const [],
      facilities: json['facilities'] is List
          ? (json['facilities'] as List)
                .whereType<Map>()
                .map((e) => FacilityItem.fromJson(Map<String, dynamic>.from(e)))
                .toList()
          : const [],
      images: json['images'] is List
          ? (json['images'] as List)
                .whereType<Map>()
                .map((e) => ImageItem.fromJson(Map<String, dynamic>.from(e)))
                .toList()
          : const [],
      ratePlans: json['rate_plans'] is List
          ? (json['rate_plans'] as List)
                .whereType<Map>()
                .map(
                  (e) => RatePlanDetail.fromJson(Map<String, dynamic>.from(e)),
                )
                .toList()
          : const [],
    );
  }

  ImageItem? get primaryImage {
    try {
      return images.firstWhere((img) => img.isPrimary);
    } catch (_) {
      return images.isNotEmpty ? images.first : null;
    }
  }
}

class PriceSummary {
  final int? basePrice;
  final int? effectivePrice;
  final int? inclusivePrice;
  final int? discountPrice;

  PriceSummary({
    required this.basePrice,
    required this.effectivePrice,
    required this.inclusivePrice,
    required this.discountPrice,
  });

  factory PriceSummary.fromJson(Map<String, dynamic> json) {
    return PriceSummary(
      basePrice: _toIntOrNull(json['base_price']),
      effectivePrice: _toIntOrNull(json['effective_price']),
      inclusivePrice: _toIntOrNull(json['inclusive_price']),
      discountPrice: _toIntOrNull(json['discount_price']),
    );
  }
}

class Bed {
  final int? id;
  final String? name;
  final int? count;
  final String? type;

  Bed({
    required this.id,
    required this.name,
    required this.count,
    required this.type,
  });

  factory Bed.fromJson(Map<String, dynamic> json) {
    return Bed(
      id: _toIntOrNull(json['id']),
      name: _toStrOrNull(json['name']),
      count: _toIntOrNull(json['count']),
      type: _toStrOrNull(json['type']),
    );
  }
}

class RatePlanDetail {
  final int id;
  final String? rateableType;
  final int? rateableId;
  final String? name;
  final String? code;
  final String? description;
  final String? mealPlan;
  final int? cancellationPolicyId;
  final String? icon;
  final bool isActive;
  final int sortOrder;
  final DateTime? createdAt;
  final DateTime? updatedAt;
  final int? searchDisplayPrice;
  final List<PriceItem> prices;
  final List<TaxItem> taxes;
  final List<BreakfastItem> breakfasts;
  final List<ExtraBedItem> extraBeds;
  final CancellationPolicy? cancellationPolicy;

  RatePlanDetail({
    required this.id,
    required this.rateableType,
    required this.rateableId,
    required this.name,
    required this.code,
    required this.description,
    required this.mealPlan,
    required this.cancellationPolicyId,
    required this.icon,
    required this.isActive,
    required this.sortOrder,
    required this.createdAt,
    required this.updatedAt,
    this.searchDisplayPrice,
    required this.prices,
    required this.taxes,
    required this.breakfasts,
    required this.extraBeds,
    required this.cancellationPolicy,
  });

  factory RatePlanDetail.fromJson(Map<String, dynamic> json) {
    return RatePlanDetail(
      id: _toInt(json['id']),
      rateableType: _toStrOrNull(json['rateable_type']),
      rateableId: _toIntOrNull(json['rateable_id']),
      name: _toStrOrNull(json['name']),
      code: _toStrOrNull(json['code']),
      description: _toStrOrNull(json['description']),
      mealPlan: _toStrOrNull(json['meal_plan']),
      cancellationPolicyId: _toIntOrNull(json['cancellation_policy_id']),
      icon: _toStrOrNull(json['icon']),
      isActive: _toBool(json['is_active']),
      sortOrder: _toInt(json['sort_order']),
      searchDisplayPrice: _toIntOrNull(json['search_display_price']),
      createdAt: _toDateTime(json['created_at']),
      updatedAt: _toDateTime(json['updated_at']),
      prices: json['prices'] is List
          ? (json['prices'] as List)
                .whereType<Map>()
                .map((e) => PriceItem.fromJson(Map<String, dynamic>.from(e)))
                .toList()
          : const [],
      taxes: json['taxes'] is List
          ? (json['taxes'] as List)
                .whereType<Map>()
                .map((e) => TaxItem.fromJson(Map<String, dynamic>.from(e)))
                .toList()
          : const [],
      breakfasts: json['breakfasts'] is List
          ? (json['breakfasts'] as List)
                .whereType<Map>()
                .map(
                  (e) => BreakfastItem.fromJson(Map<String, dynamic>.from(e)),
                )
                .toList()
          : const [],
      extraBeds: json['extra_beds'] is List
          ? (json['extra_beds'] as List)
                .whereType<Map>()
                .map((e) => ExtraBedItem.fromJson(Map<String, dynamic>.from(e)))
                .toList()
          : const [],
      cancellationPolicy: json['cancellation_policy'] is Map<String, dynamic>
          ? CancellationPolicy.fromJson(
              json['cancellation_policy'] as Map<String, dynamic>,
            )
          : null,
    );
  }

  int? get basePrice {
    if (prices.isEmpty) return null;
    return _toInt(prices.first.basePrice);
  }
}

class PriceItem {
  final int id;
  final int? ratePlanId;
  final DateTime? startDate;
  final DateTime? endDate;
  final int? basePrice;
  final int? discountPrice;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  PriceItem({
    required this.id,
    required this.ratePlanId,
    required this.startDate,
    required this.endDate,
    required this.basePrice,
    required this.discountPrice,
    required this.createdAt,
    required this.updatedAt,
  });

  factory PriceItem.fromJson(Map<String, dynamic> json) {
    return PriceItem(
      id: _toInt(json['id']),
      ratePlanId: _toIntOrNull(json['rate_plan_id']),
      startDate: _toDateTime(json['start_date']),
      endDate: _toDateTime(json['end_date']),
      basePrice: _toIntOrNull(json['base_price']),
      discountPrice: _toIntOrNull(json['discount_price']),
      createdAt: _toDateTime(json['created_at']),
      updatedAt: _toDateTime(json['updated_at']),
    );
  }
}

class TaxItem {
  final int id;
  final int? ratePlanId;
  final int? taxId;
  final int? value;
  final bool isInclusive;
  final bool showToCustomer;
  final bool isActive;
  final int sortOrder;
  final TaxDetail? tax;

  TaxItem({
    required this.id,
    required this.ratePlanId,
    required this.taxId,
    required this.value,
    required this.isInclusive,
    required this.showToCustomer,
    required this.isActive,
    required this.sortOrder,
    required this.tax,
  });

  factory TaxItem.fromJson(Map<String, dynamic> json) {
    return TaxItem(
      id: _toInt(json['id']),
      ratePlanId: _toIntOrNull(json['rate_plan_id']),
      taxId: _toIntOrNull(json['tax_id']),
      value: _toIntOrNull(json['value']),
      isInclusive: _toBool(json['is_inclusive']),
      showToCustomer: _toBool(json['show_to_customer']),
      isActive: _toBool(json['is_active']),
      sortOrder: _toInt(json['sort_order']),
      tax: json['tax'] is Map<String, dynamic>
          ? TaxDetail.fromJson(json['tax'] as Map<String, dynamic>)
          : null,
    );
  }
}

class TaxDetail {
  final int id;
  final int? branchId;
  final String? name;
  final String? code;
  final String? description;
  final String? type;
  final int? value;
  final bool isActive;
  final int sortOrder;

  TaxDetail({
    required this.id,
    required this.branchId,
    required this.name,
    required this.code,
    required this.description,
    required this.type,
    required this.value,
    required this.isActive,
    required this.sortOrder,
  });

  factory TaxDetail.fromJson(Map<String, dynamic> json) {
    return TaxDetail(
      id: _toInt(json['id']),
      branchId: _toIntOrNull(json['branch_id']),
      name: _toStrOrNull(json['name']),
      code: _toStrOrNull(json['code']),
      description: _toStrOrNull(json['description']),
      type: _toStrOrNull(json['type']),
      value: _toIntOrNull(json['value']),
      isActive: _toBool(json['is_active']),
      sortOrder: _toInt(json['sort_order']),
    );
  }
}

class BreakfastItem {
  final int id;
  final int? ratePlanId;
  final int? chargeId;
  final bool isActive;
  final int sortOrder;
  final ChargeDetail? charge;

  BreakfastItem({
    required this.id,
    required this.ratePlanId,
    required this.chargeId,
    required this.isActive,
    required this.sortOrder,
    required this.charge,
  });

  factory BreakfastItem.fromJson(Map<String, dynamic> json) {
    return BreakfastItem(
      id: _toInt(json['id']),
      ratePlanId: _toIntOrNull(json['rate_plan_id']),
      chargeId: _toIntOrNull(json['charge_id']),
      isActive: _toBool(json['is_active']),
      sortOrder: _toInt(json['sort_order']),
      charge: json['charge'] is Map<String, dynamic>
          ? ChargeDetail.fromJson(json['charge'] as Map<String, dynamic>)
          : null,
    );
  }
}

class ChargeDetail {
  final int id;
  final int? branchId;
  final String? name;
  final String? code;
  final String? description;
  final String? unitType;
  final String? category;
  final String? image;
  final bool isActive;
  final bool isBookable;
  final int? unitPrice;
  final int sortOrder;

  ChargeDetail({
    required this.id,
    required this.branchId,
    required this.name,
    required this.code,
    required this.description,
    required this.unitType,
    required this.category,
    required this.image,
    required this.isActive,
    required this.isBookable,
    required this.unitPrice,
    required this.sortOrder,
  });

  factory ChargeDetail.fromJson(Map<String, dynamic> json) {
    return ChargeDetail(
      id: _toInt(json['id']),
      branchId: _toIntOrNull(json['branch_id']),
      name: _toStrOrNull(json['name']),
      code: _toStrOrNull(json['code']),
      description: _toStrOrNull(json['description']),
      unitType: _toStrOrNull(json['unit_type']),
      category: _toStrOrNull(json['category']),
      image: _toStrOrNull(json['image']),
      isActive: _toBool(json['is_active']),
      isBookable: _toBool(json['is_bookable']),
      unitPrice: _toIntOrNull(json['unit_price']),
      sortOrder: _toInt(json['sort_order']),
    );
  }
}

class ExtraBedItem {
  final int id;
  final int? ratePlanId;
  final int? chargeId;
  final bool isActive;
  final int sortOrder;
  final ChargeDetail? charge;

  ExtraBedItem({
    required this.id,
    required this.ratePlanId,
    required this.chargeId,
    required this.isActive,
    required this.sortOrder,
    required this.charge,
  });

  factory ExtraBedItem.fromJson(Map<String, dynamic> json) {
    return ExtraBedItem(
      id: _toInt(json['id']),
      ratePlanId: _toIntOrNull(json['rate_plan_id']),
      chargeId: _toIntOrNull(json['charge_id']),
      isActive: _toBool(json['is_active']),
      sortOrder: _toInt(json['sort_order']),
      charge: json['charge'] is Map<String, dynamic>
          ? ChargeDetail.fromJson(json['charge'] as Map<String, dynamic>)
          : null,
    );
  }
}

class CancellationPolicy {
  final int id;
  final String? name;
  final String? code;
  final String? description;
  final String? type;
  final int? freeCancellationDays;
  final String? penaltyType;
  final int? penaltyValue;
  final bool noShowAllowed;
  final String? noShowPenaltyType;
  final int? noShowPenaltyValue;
  final bool isActive;
  final int sortOrder;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  CancellationPolicy({
    required this.id,
    required this.name,
    required this.code,
    required this.description,
    required this.type,
    required this.freeCancellationDays,
    required this.penaltyType,
    required this.penaltyValue,
    required this.noShowAllowed,
    required this.noShowPenaltyType,
    required this.noShowPenaltyValue,
    required this.isActive,
    required this.sortOrder,
    required this.createdAt,
    required this.updatedAt,
  });

  factory CancellationPolicy.fromJson(Map<String, dynamic> json) {
    return CancellationPolicy(
      id: _toInt(json['id']),
      name: _toStrOrNull(json['name']),
      code: _toStrOrNull(json['code']),
      description: _toStrOrNull(json['description']),
      type: _toStrOrNull(json['type']),
      freeCancellationDays: _toIntOrNull(json['free_cancellation_days']),
      penaltyType: _toStrOrNull(json['penalty_type']),
      penaltyValue: _toIntOrNull(json['penalty_value']),
      noShowAllowed: _toBool(json['no_show_allowed']),
      noShowPenaltyType: _toStrOrNull(json['no_show_penalty_type']),
      noShowPenaltyValue: _toIntOrNull(json['no_show_penalty_value']),
      isActive: _toBool(json['is_active']),
      sortOrder: _toInt(json['sort_order']),
      createdAt: _toDateTime(json['created_at']),
      updatedAt: _toDateTime(json['updated_at']),
    );
  }
}

class VillaTypeDetail {
  final int id;
  final int branchId;
  final String? name;
  final bool isActive;
  final String? description;
  final int? capacityAdults;
  final int? capacityChildren;
  final String? point;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  VillaTypeDetail({
    required this.id,
    required this.branchId,
    required this.name,
    required this.isActive,
    required this.description,
    required this.capacityAdults,
    required this.capacityChildren,
    required this.point,
    required this.createdAt,
    required this.updatedAt,
  });

  factory VillaTypeDetail.fromJson(Map<String, dynamic> json) {
    return VillaTypeDetail(
      id: _toInt(json['id']),
      branchId: _toInt(json['branch_id']),
      name: _toStrOrNull(json['name']),
      isActive: _toBool(json['is_active']),
      description: _toStrOrNull(json['description']),
      capacityAdults: _toIntOrNull(json['capacity_adults']),
      capacityChildren: _toIntOrNull(json['capacity_children']),
      point: _toStrOrNull(json['point']),
      createdAt: _toDateTime(json['created_at']),
      updatedAt: _toDateTime(json['updated_at']),
    );
  }
}

class SearchParams {
  final String? checkIn;
  final String? checkOut;
  final int adults;
  final int children;
  final int rooms;
  final int? branchId;
  final int? cityId;

  SearchParams({
    required this.checkIn,
    required this.checkOut,
    required this.adults,
    required this.children,
    required this.rooms,
    required this.branchId,
    required this.cityId,
  });

  factory SearchParams.fromJson(Map<String, dynamic> json) {
    return SearchParams(
      checkIn: _toStrOrNull(json['check_in']),
      checkOut: _toStrOrNull(json['check_out']),
      adults: _toInt(json['adults']),
      children: _toInt(json['children']),
      rooms: _toInt(json['rooms']),
      branchId: _toIntOrNull(json['branch_id']),
      cityId: _toIntOrNull(json['city_id']),
    );
  }
}

class ReviewSummary {
  final int avgRating;
  final int reviewCount;

  ReviewSummary({required this.avgRating, required this.reviewCount});

  factory ReviewSummary.fromJson(Map<String, dynamic> json) {
    return ReviewSummary(
      avgRating: _toInt(json['avg_rating']),
      reviewCount: _toInt(json['review_count']),
    );
  }
}

// ==========================================================
// Helper konversi tambahan untuk detail
// ==========================================================

int? _toIntOrNull(dynamic value) {
  if (value == null) return null;
  if (value is int) return value;
  if (value is double) return value.toInt();
  if (value is bool) return value ? 1 : 0;
  if (value is String) {
    final trimmed = value.trim();
    return trimmed.isEmpty ? null : int.tryParse(trimmed);
  }
  return null;
}

double? _toDoubleOrNull(dynamic value) {
  if (value == null) return null;
  if (value is double) return value;
  if (value is int) return value.toDouble();
  if (value is String) {
    final trimmed = value.trim();
    return trimmed.isEmpty ? null : double.tryParse(trimmed);
  }
  return null;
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

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        other is ResultSearchParams &&
            other.location == location &&
            other.checkIn == checkIn &&
            other.checkOut == checkOut &&
            other.rooms == rooms &&
            other.adults == adults &&
            other.children == children;
  }

  @override
  int get hashCode =>
      Object.hash(location, checkIn, checkOut, rooms, adults, children);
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
