
class Validators {
  static String? validateName(String? value) {
    final name = value?.trim() ?? '';

    if (name.isEmpty) {
      return 'Nama wajib diisi';
    }

    if (name.length < 2) {
      return 'Nama minimal 2 karakter';
    }

    return null;
  }

  static String? validatePhone(String? value) {
    final phone = value?.trim() ?? '';

    if (phone.isEmpty) {
      return 'Nomor HP wajib diisi';
    }

    if (!RegExp(r'^(08|628)[0-9]{8,11}$').hasMatch(phone)) {
      return 'Nomor HP tidak valid';
    }

    return null;
  }
}
