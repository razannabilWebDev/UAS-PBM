/// Validasi form terpusat agar pesan & aturan konsisten di semua halaman.
class Validators {
  const Validators._();

  static String? required(String? value, {String label = 'Field'}) {
    if (value == null || value.trim().isEmpty) return '$label wajib diisi.';
    return null;
  }

  static String? email(String? value) {
    final v = value?.trim() ?? '';
    if (v.isEmpty) return 'Email wajib diisi.';
    final re = RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$');
    if (!re.hasMatch(v)) return 'Format email tidak valid.';
    return null;
  }

  static String? username(String? value) {
    final v = value?.trim() ?? '';
    if (v.isEmpty) return 'Username wajib diisi.';
    if (v.length < 3) return 'Username minimal 3 karakter.';
    return null;
  }

  static String? password(String? value) {
    final v = value ?? '';
    if (v.isEmpty) return 'Password wajib diisi.';
    if (v.length < 6) return 'Password minimal 6 karakter.';
    return null;
  }

  static String? positiveInt(String? value, {String label = 'Nilai'}) {
    final v = value?.trim() ?? '';
    if (v.isEmpty) return '$label wajib diisi.';
    final n = int.tryParse(v);
    if (n == null) return '$label harus berupa angka bulat.';
    if (n <= 0) return '$label harus lebih dari 0.';
    return null;
  }

  static String? nonNegativeInt(String? value, {String label = 'Nilai'}) {
    final v = value?.trim() ?? '';
    if (v.isEmpty) return '$label wajib diisi.';
    final n = int.tryParse(v);
    if (n == null) return '$label harus berupa angka bulat.';
    if (n < 0) return '$label tidak boleh negatif.';
    return null;
  }

  static String? otp(String? value) {
    final v = value?.trim() ?? '';
    if (v.isEmpty) return 'Kode OTP wajib diisi.';
    if (!RegExp(r'^\d{6}$').hasMatch(v)) return 'Kode OTP harus 6 digit angka.';
    return null;
  }
}
