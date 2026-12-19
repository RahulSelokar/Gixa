/// Shared classifier for college `institute_type` values across Prediction,
/// College List, and Search modules.
class InstituteTypeClassifier {
  InstituteTypeClassifier._();

  static String normalize(String rawType) => rawType.trim().toLowerCase();

  static bool isGovernment(String rawType) {
    final normalized = normalize(rawType);
    return normalized.contains('government') ||
        normalized.contains('govt') ||
        normalized.contains('public');
  }

  static bool isDeemed(String rawType) {
    final normalized = normalize(rawType);
    return normalized.contains('deemed') || normalized.contains('deem');
  }

  static bool isPrivate(String rawType) {
    final normalized = normalize(rawType);
    if (normalized.isEmpty) return false;
    return normalized.contains('private') ||
        normalized.contains('pvt') ||
        normalized.contains('self finance') ||
        normalized.contains('self financed') ||
        normalized.contains('self financing') ||
        normalized.contains('unaided') ||
        normalized.contains('minority') ||
        normalized.contains('trust') ||
        normalized.contains('society');
  }

  /// Maps a raw backend `institute_type` string into its canonical tab/bucket
  /// name so non-Deemed types (e.g. `Central University`, `ESIC`) stay in their
  /// own buckets instead of leaking into `Deemed` or `Private`.
  static String bucketLabel(String rawType) {
    final trimmed = rawType.trim();
    if (trimmed.isEmpty) return '';
    if (isGovernment(trimmed)) return 'Government';
    if (isDeemed(trimmed)) return 'Deemed';
    if (isPrivate(trimmed)) return 'Private';

    final lower = trimmed.toLowerCase();
    if (lower.contains('central university') || lower == 'central') {
      return 'Central University';
    }
    if (lower.contains('esic')) return 'ESIC';
    return trimmed;
  }

  /// Builds ordered filter tabs (`All`, `Government`, `Deemed`/`Private`, plus
  /// any additional types like `Central University` or `ESIC` when present).
  static List<Map<String, dynamic>> buildPredictionTabs(
    Iterable<String> rawTypes, {
    required bool isMcc,
  }) {
    final totalCount = rawTypes.length;
    final Map<String, int> counts = {};
    for (final rawType in rawTypes) {
      final bucket = bucketLabel(rawType);
      if (bucket.isEmpty) continue;
      counts[bucket] = (counts[bucket] ?? 0) + 1;
    }

    final tabs = <Map<String, dynamic>>[
      {'label': 'All', 'count': totalCount},
      {'label': 'Government', 'count': counts['Government'] ?? 0},
    ];

    if (isMcc) {
      tabs.add({'label': 'Deemed', 'count': counts['Deemed'] ?? 0});
      if ((counts['Private'] ?? 0) > 0) {
        tabs.add({'label': 'Private', 'count': counts['Private']!});
      }
    } else {
      tabs.add({'label': 'Private', 'count': counts['Private'] ?? 0});
      if ((counts['Deemed'] ?? 0) > 0) {
        tabs.add({'label': 'Deemed', 'count': counts['Deemed']!});
      }
    }

    for (final entry in counts.entries) {
      if (entry.key == 'Government' ||
          entry.key == 'Deemed' ||
          entry.key == 'Private') {
        continue;
      }
      tabs.add({'label': entry.key, 'count': entry.value});
    }

    return tabs;
  }

  /// Checks whether [rawType] matches any of the selected filter labels.
  static bool matchesAnySelectedType(
    String rawType,
    Iterable<String> selectedTypes,
  ) {
    final selectedList = selectedTypes
        .map((e) => e.trim().toLowerCase())
        .where((e) => e.isNotEmpty)
        .toList();
    if (selectedList.isEmpty) return true;

    final normalizedType = normalize(rawType);
    if (normalizedType.isEmpty) return false;

    for (final selected in selectedList) {
      switch (selected) {
        case 'government':
          if (isGovernment(rawType)) return true;
          break;
        case 'private':
          if (isPrivate(rawType)) return true;
          break;
        case 'deemed':
          if (isDeemed(rawType)) return true;
          break;
        default:
          if (normalizedType.contains(selected)) return true;
      }
    }
    return false;
  }
}
