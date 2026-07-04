enum CompletionSound {
  softBell('softBell', 'Soft Bell', 'audio/soft_bell.wav'),
  digitalPing('digitalPing', 'Digital Ping', 'audio/digital_ping.wav'),
  calmChime('calmChime', 'Calm Chime', 'audio/calm_chime.wav'),
  silent('silent', 'Silent', null);

  const CompletionSound(this.storageValue, this.label, this.assetPath);

  final String storageValue;
  final String label;
  final String? assetPath;

  bool get isSilent => this == CompletionSound.silent;

  static CompletionSound fromStorageValue(String? value) =>
      CompletionSound.values.firstWhere(
        (sound) => sound.storageValue == value,
        orElse: () => CompletionSound.softBell,
      );
}
