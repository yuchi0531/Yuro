enum MarkStatus {
  wantToListen('聞きたい'),
  listening('再生中'),
  listened('聴いた'),
  relistening('再聴'),
  onHold('保留');

  final String label;
  const MarkStatus(this.label);
} 