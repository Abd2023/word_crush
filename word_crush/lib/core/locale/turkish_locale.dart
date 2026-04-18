String trLower(String s) {
  return s.replaceAll('I', 'ı').replaceAll('İ', 'i').toLowerCase();
}

String trUpper(String s) {
  return s.replaceAll('i', 'İ').replaceAll('ı', 'I').toUpperCase();
}
