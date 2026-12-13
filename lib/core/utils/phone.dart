String normalizeEgyptPhone(String input) {
  var s = input.replaceAll(RegExp(r'[\s\-()]'), '');
  if (s.startsWith('+')) return s;
  if (s.startsWith('00')) return '+${s.substring(2)}';
  if (s.startsWith('0')) s = s.substring(1);
  if (s.startsWith('20') && s.length >= 12) return '+$s';
  return '+20$s';
}