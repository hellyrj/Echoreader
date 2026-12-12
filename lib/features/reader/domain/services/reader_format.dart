enum ReaderFormat {
  pdf,
  epub;

  static ReaderFormat? fromString(String value) {
    switch (value.trim().toUpperCase()) {
      case 'PDF':
        return ReaderFormat.pdf;
      case 'EPUB':
        return ReaderFormat.epub;
      default:
        return null;
    }
  }
}
