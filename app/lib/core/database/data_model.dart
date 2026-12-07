/// Base contract for feature data models persisted in SQLite.
///
/// Feature models remain strictly decoupled from UI code and implement [toMap]
/// for persistence.
abstract interface class DataModel {
  /// Serializes this model into a column-to-value map for SQLite storage.
  Map<String, Object?> toMap();
}
