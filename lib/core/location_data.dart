import 'dart:convert';
import 'dart:io' show gzip;

import 'package:flutter/services.dart' show rootBundle;

part 'countries_data.dart';

/// Données de localisation : tous les pays du monde (noms en français, le
/// Togo en tête) et toutes leurs villes de plus de 1 000 habitants
/// (GeoNames, CC BY 4.0), rangées de la plus peuplée à la moins peuplée.
/// Les villes sont dans `assets/geo/cities.gz`, lues à la demande, hors
/// connexion.
abstract final class LocationData {
  static const countries = _allCountries;

  static Map<String, String>? _rawCities;
  static final _cache = <String, List<String>>{};

  /// Villes du pays (nom français ou code ISO), les plus peuplées d'abord.
  static Future<List<String>> citiesFor(String country) async {
    final code = (findByName(country) ?? findByCode(country))?.code;
    if (code == null) return const [];
    final cached = _cache[code];
    if (cached != null) return cached;
    _rawCities ??= await _load();
    final line = _rawCities![code];
    return _cache[code] = line == null || line.isEmpty ? const [] : line.split('|');
  }

  static Future<Map<String, String>> _load() async {
    final data = await rootBundle.load('assets/geo/cities.gz');
    final text = utf8.decode(gzip.decode(data.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes)));
    final map = <String, String>{};
    for (final line in const LineSplitter().convert(text)) {
      final tab = line.indexOf('\t');
      if (tab > 0) map[line.substring(0, tab)] = line.substring(tab + 1);
    }
    return map;
  }

  static Country? findByName(String? name) {
    if (name == null) return null;
    final n = normalize(name);
    for (final c in countries) {
      if (normalize(c.name) == n) return c;
    }
    return null;
  }

  /// Recherche sans tenir compte des accents ni des majuscules.
  static List<String> searchCities(List<String> cities, String query) {
    if (query.trim().isEmpty) return cities;
    final q = normalize(query.trim());
    final starts = <String>[];
    final contains = <String>[];
    for (final c in cities) {
      final n = normalize(c);
      if (n.startsWith(q)) {
        starts.add(c);
      } else if (n.contains(q)) {
        contains.add(c);
      }
    }
    return [...starts, ...contains];
  }

  static Country? findByCode(String? code) {
    if (code == null) return null;
    for (final c in countries) {
      if (c.code == code) return c;
    }
    return null;
  }

  static List<Country> search(String query) {
    if (query.isEmpty) return countries;
    final q = normalize(query);
    return countries.where((c) => normalize(c.name).contains(q)).toList();
  }

  static String normalize(String s) => s
      .toLowerCase()
      .replaceAll(RegExp('[éèêë]'), 'e')
      .replaceAll(RegExp('[àâä]'), 'a')
      .replaceAll(RegExp('[ùûü]'), 'u')
      .replaceAll(RegExp('[ôö]'), 'o')
      .replaceAll(RegExp('[îï]'), 'i')
      .replaceAll(RegExp('[ç]'), 'c');
}

class Country {
  const Country(this.code, this.name, this.flag);

  final String code;
  final String name;
  final String flag;

  @override
  bool operator ==(Object other) => other is Country && other.code == code;

  @override
  int get hashCode => code.hashCode;
}
