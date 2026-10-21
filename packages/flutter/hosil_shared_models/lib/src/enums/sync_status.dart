/// Client offline synchronization status per docs/07_offline_strategy.md.
enum SyncStatus {
  synced('SYNCED', 'Sinxronlangan'),
  pending('PENDING', 'Navbatda'),
  syncing('SYNCING', 'Sinxronlanmoqda'),
  conflict('CONFLICT', 'Ziddiyat'),
  offline('OFFLINE', 'Oflayn');

  final String code;
  final String labelUz;

  const SyncStatus(this.code, this.labelUz);
}
