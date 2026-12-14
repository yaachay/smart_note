enum SyncOperationType {
  upsert,
  delete;

  bool get isUpsert => this == upsert;
  bool get isDelete => this == delete;
}
