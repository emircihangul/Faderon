import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';

import '../../utils/dates.dart';

const _uuid = Uuid();

String newId() => _uuid.v4();

/// Kullanıcı verisi tutan her tabloda olan sütunlar:
/// UUID id + created_at / updated_at / deleted_at (soft delete), hepsi UTC epoch ms.
/// Tablolar ayrıca `primaryKey => {id}` tanımlamalı.
mixin SyncColumns on Table {
  TextColumn get id => text().clientDefault(newId)();
  IntColumn get createdAt => integer().clientDefault(nowMs)();
  IntColumn get updatedAt => integer().clientDefault(nowMs)();
  IntColumn get deletedAt => integer().nullable()();
}
