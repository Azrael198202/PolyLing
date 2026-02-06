class Language {
  const Language(this.code, this.name);

  final String code;
  final String name;

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    return other is Language && other.code == code;
  }

  @override
  int get hashCode => code.hashCode;
}
