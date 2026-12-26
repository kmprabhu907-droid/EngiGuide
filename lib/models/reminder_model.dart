import 'dart:convert';

enum ReminderTargetType {
  deadline,
  revisionTask;

  static ReminderTargetType fromString(String? value) {
    switch (value) {
      case 'deadline':
        return ReminderTargetType.deadline;
      case 'revisionTask':
      case 'revision_task':
        return ReminderTargetType.revisionTask;
      default:
        return ReminderTargetType.deadline;
    }
  }
}

/// Notification tap payload encoded as compact JSON.
class ReminderPayload {
  final String userId;
  final ReminderTargetType targetType;
  final String itemId;
  final String? planId;

  const ReminderPayload({
    required this.userId,
    required this.targetType,
    required this.itemId,
    this.planId,
  });

  Map<String, dynamic> toMap() {
    return {
      'userId': userId,
      'targetType': targetType.name,
      'itemId': itemId,
      if (planId != null) 'planId': planId,
    };
  }

  String toJson() => jsonEncode(toMap());

  static ReminderPayload? fromJson(String? raw) {
    if (raw == null || raw.trim().isEmpty) return null;
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! Map) return null;
      final userId = decoded['userId']?.toString() ?? '';
      final itemId = decoded['itemId']?.toString() ?? '';
      if (userId.isEmpty || itemId.isEmpty) return null;
      return ReminderPayload(
        userId: userId,
        targetType: ReminderTargetType.fromString(decoded['targetType']?.toString()),
        itemId: itemId,
        planId: decoded['planId']?.toString(),
      );
    } catch (_) {
      return null;
    }
  }
}

/// Generates deterministic 32-bit positive Android notification IDs so that
/// editing an item's reminder replaces its previous notification instead of
/// creating duplicates.
class ReminderIdGenerator {
  static int stableId({
    required String userId,
    required ReminderTargetType targetType,
    required String itemId,
  }) {
    final key = 'engiguide|v1|$userId|${targetType.name}|$itemId';
    // FNV-1a 32-bit hash
    int hash = 0x811c9dc5;
    for (int i = 0; i < key.length; i++) {
      hash ^= key.codeUnitAt(i);
      hash = (hash * 0x01000193) & 0xFFFFFFFF;
    }
    // Positive non-zero 31-bit signed int range [1, 0x7FFFFFFF]
    return (hash & 0x7FFFFFFE) + 1;
  }
}

/// Lightweight descriptor for pending/scheduled notifications (used by
/// diagnostics and deterministic unit/integration tests).
class PendingReminderInfo {
  final int id;
  final String? title;
  final String? body;
  final String? payload;
  final DateTime? scheduledAt;

  const PendingReminderInfo({
    required this.id,
    this.title,
    this.body,
    this.payload,
    this.scheduledAt,
  });
}
