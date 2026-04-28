import 'package:flutter/material.dart';

/// Generic bottom sheet for any JSON-backed mesh metadata.
class InfoPanel extends StatelessWidget {
  final String itemKey;
  final Map<String, dynamic> data;
  final VoidCallback onClose;

  const InfoPanel({
    super.key,
    required this.itemKey,
    required this.data,
    required this.onClose,
  });

  static const _headerKeys = ['name_ar', 'name_en', 'title'];
  static const _numberKeys = ['capacity', 'count', 'area_m2', 'width_cm'];
  static const _bodyKeys = ['description'];
  static const _chipListKeys = ['facilities', 'features', 'tags', 'appliances'];
  static const _imageKeys = ['image_url'];

  @override
  Widget build(BuildContext context) {
    final header = _resolveHeader();
    final numbers = _collectNumbers();
    final description = _firstString(_bodyKeys);
    final chipLists = _collectChipLists();
    final imageUrl = _firstString(_imageKeys);
    final extraRows = _remainingFields();

    return Align(
      alignment: Alignment.bottomCenter,
      child: AnimatedSlide(
        offset: Offset.zero,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOutCubic,
        child: Container(
          margin: const EdgeInsets.all(16),
          constraints: const BoxConstraints(maxHeight: 420),
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.surface,
            borderRadius: BorderRadius.circular(20),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.2),
                blurRadius: 20,
                offset: const Offset(0, -4),
              ),
            ],
          ),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                _buildHandle(),
                _buildHeader(context, header),
                const Divider(height: 1, indent: 20, endIndent: 20),
                if (imageUrl != null) _buildImage(context, imageUrl),
                if (numbers.isNotEmpty) _buildNumberBadges(context, numbers),
                if (chipLists.isNotEmpty) _buildChipsSection(context, chipLists),
                if (description != null) _buildDescription(context, description),
                if (extraRows.isNotEmpty) _buildKeyValueRows(context, extraRows),
                const SizedBox(height: 16),
              ],
            ),
          ),
        ),
      ),
    );
  }

  String _resolveHeader() {
    for (final k in _headerKeys) {
      final v = data[k];
      if (v is String && v.trim().isNotEmpty) return v.trim();
    }
    return itemKey;
  }

  String? _subtitle() {
    final ar = data['name_ar'] as String?;
    final en = data['name_en'] as String?;
    if (ar != null && en != null && ar != en) return en;
    final title = data['title'] as String?;
    if (title != null && title != _resolveHeader()) return title;
    return null;
  }

  String? _firstString(List<String> keys) {
    for (final k in keys) {
      final v = data[k];
      if (v is String && v.trim().isNotEmpty) return v.trim();
    }
    return null;
  }

  List<MapEntry<String, num>> _collectNumbers() {
    final out = <MapEntry<String, num>>[];
    for (final k in _numberKeys) {
      final v = data[k];
      if (v is num) out.add(MapEntry(k, v));
    }
    return out;
  }

  List<MapEntry<String, List<String>>> _collectChipLists() {
    final out = <MapEntry<String, List<String>>>[];
    for (final k in _chipListKeys) {
      final raw = data[k];
      if (raw is List) {
        final strings = raw.map((e) => e.toString()).where((s) => s.isNotEmpty).toList();
        if (strings.isNotEmpty) out.add(MapEntry(k, strings));
      }
    }
    return out;
  }

  Map<String, String> _remainingFields() {
    final used = <String>{
      ..._headerKeys,
      ..._numberKeys,
      ..._bodyKeys,
      ..._chipListKeys,
      ..._imageKeys,
      'selectable',
    };
    final out = <String, String>{};
    data.forEach((key, value) {
      if (used.contains(key)) return;
      if (value == null) return;
      if (value is Map || value is List) return;
      out[key] = value.toString();
    });
    return out;
  }

  Widget _buildHandle() => Container(
        margin: const EdgeInsets.only(top: 12),
        width: 40,
        height: 4,
        decoration: BoxDecoration(
          color: Colors.grey.shade300,
          borderRadius: BorderRadius.circular(2),
        ),
      );

  Widget _buildHeader(BuildContext context, String title) => Padding(
        padding: const EdgeInsets.fromLTRB(20, 16, 12, 8),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.primary.withOpacity(0.12),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(Icons.view_in_ar, color: Theme.of(context).colorScheme.primary, size: 24),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                  ),
                  if (_subtitle() != null)
                    Text(
                      _subtitle()!,
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            color: Colors.grey.shade600,
                          ),
                    ),
                ],
              ),
            ),
            IconButton(
              onPressed: onClose,
              icon: const Icon(Icons.close_rounded),
            ),
          ],
        ),
      );

  Widget _buildImage(BuildContext context, String url) => Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(12),
          child: AspectRatio(
            aspectRatio: 16 / 9,
            child: Image.network(
              url,
              fit: BoxFit.cover,
              errorBuilder: (_, __, ___) => Container(
                color: Colors.grey.shade800,
                alignment: Alignment.center,
                child: const Icon(Icons.broken_image_outlined, color: Colors.white54),
              ),
              loadingBuilder: (context, child, progress) {
                if (progress == null) return child;
                return const Center(child: CircularProgressIndicator(strokeWidth: 2));
              },
            ),
          ),
        ),
      );

  Widget _buildNumberBadges(BuildContext context, List<MapEntry<String, num>> numbers) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
      child: Wrap(
        spacing: 8,
        runSpacing: 8,
        children: numbers.map((e) {
          return _StatChip(
            icon: _iconForNumberKey(e.key),
            label: '${_labelForKey(e.key)}: ${_formatNum(e.value)}',
            color: Colors.blue,
          );
        }).toList(),
      ),
    );
  }

  Widget _buildChipsSection(
    BuildContext context,
    List<MapEntry<String, List<String>>> lists,
  ) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (final e in lists) ...[
            Text(
              _labelForKey(e.key),
              style: Theme.of(context).textTheme.labelMedium?.copyWith(
                    color: Colors.grey.shade600,
                  ),
            ),
            const SizedBox(height: 6),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: e.value
                  .map(
                    (f) => Chip(
                      label: Text(f, style: const TextStyle(fontSize: 12)),
                      padding: EdgeInsets.zero,
                      visualDensity: VisualDensity.compact,
                    ),
                  )
                  .toList(),
            ),
            const SizedBox(height: 8),
          ],
        ],
      ),
    );
  }

  Widget _buildDescription(BuildContext context, String text) => Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 4),
        child: Text(
          text,
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: Colors.grey.shade700,
              ),
        ),
      );

  Widget _buildKeyValueRows(BuildContext context, Map<String, String> rows) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 0),
      child: Column(
        children: rows.entries.map((e) {
          return Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  flex: 2,
                  child: Text(
                    _labelForKey(e.key),
                    style: Theme.of(context).textTheme.labelMedium?.copyWith(
                          color: Colors.grey.shade600,
                        ),
                  ),
                ),
                Expanded(
                  flex: 3,
                  child: Text(
                    e.value,
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                ),
              ],
            ),
          );
        }).toList(),
      ),
    );
  }

  IconData _iconForNumberKey(String key) => switch (key) {
        'capacity' => Icons.people_outline,
        'area_m2' => Icons.square_foot_outlined,
        'width_cm' => Icons.straighten,
        _ => Icons.numbers,
      };

  String _labelForKey(String key) => switch (key) {
        'capacity' => 'السعة',
        'area_m2' => 'المساحة (م²)',
        'count' => 'العدد',
        'width_cm' => 'العرض (سم)',
        'facilities' => 'المرافق',
        'features' => 'المميزات',
        'tags' => 'الوسوم',
        'appliances' => 'الأجهزة',
        _ => key,
      };

  String _formatNum(num n) {
    if (n == n.roundToDouble()) return n.round().toString();
    return n.toString();
  }
}

class _StatChip extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;

  const _StatChip({
    required this.icon,
    required this.label,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: color.withOpacity(0.08),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withOpacity(0.2)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: color),
          const SizedBox(width: 6),
          Text(
            label,
            style: TextStyle(
              color: color,
              fontSize: 13,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}
