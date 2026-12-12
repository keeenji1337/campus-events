// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'weather.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

City _$CityFromJson(Map<String, dynamic> json) => City(
  name: json['name'] as String,
  country: json['country'] as String? ?? '',
  latitude: (json['latitude'] as num).toDouble(),
  longitude: (json['longitude'] as num).toDouble(),
);

Map<String, dynamic> _$CityToJson(City instance) => <String, dynamic>{
  'name': instance.name,
  'country': instance.country,
  'latitude': instance.latitude,
  'longitude': instance.longitude,
};

CitySearchDto _$CitySearchDtoFromJson(Map<String, dynamic> json) =>
    CitySearchDto(
      results:
          (json['results'] as List<dynamic>?)
              ?.map((e) => City.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const [],
    );

ForecastDto _$ForecastDtoFromJson(Map<String, dynamic> json) => ForecastDto(
  daily: json['daily'] == null
      ? null
      : DailyDto.fromJson(json['daily'] as Map<String, dynamic>),
);

DailyDto _$DailyDtoFromJson(Map<String, dynamic> json) => DailyDto(
  (json['time'] as List<dynamic>).map((e) => e as String).toList(),
  (json['weather_code'] as List<dynamic>).map((e) => e as num?).toList(),
  (json['temperature_2m_max'] as List<dynamic>).map((e) => e as num?).toList(),
  (json['temperature_2m_min'] as List<dynamic>).map((e) => e as num?).toList(),
  (json['precipitation_probability_max'] as List<dynamic>)
      .map((e) => e as num?)
      .toList(),
  (json['wind_speed_10m_max'] as List<dynamic>).map((e) => e as num?).toList(),
);
