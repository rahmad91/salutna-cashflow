int getWeekOfYear(DateTime date) {
  // Dapatkan tanggal hari pertama tahun itu
  DateTime firstDayOfYear = DateTime(date.year, 1, 1);

  // Hitung jumlah hari yang telah berlalu dari tahun baru
  int daysPassed = date.difference(firstDayOfYear).inDays;

  // Dapatkan hari dalam minggu dari hari pertama tahun itu
  int firstDayOfWeek = firstDayOfYear.weekday;

  // Hitung nomor minggu
  return ((daysPassed + firstDayOfWeek - 1) ~/ 7) + 1;
}
