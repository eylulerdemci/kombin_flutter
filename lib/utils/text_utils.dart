/// Aramada Türkçe karakterleri doğru eşleştirmek için metni sadeleştirir.
///
/// Dart'ın toLowerCase() fonksiyonu Türkçe kurallarını bilmez: "I" harfini
/// "ı" yerine "i" yapar, "İ" harfini ise "i̇" (noktalı iki karakter) yapar.
/// Bu yüzden "IŞIK" araması "ışık" kelimesini bulamazdı.
String normalizeForSearch(String text) {
  return text.replaceAll('I', 'ı').replaceAll('İ', 'i').toLowerCase().trim();
}
