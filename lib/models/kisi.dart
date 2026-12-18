class Kisi {
  int? id;
  String ad;
  String soyad;
  String unvanVeyaBolum;
  String rol; // 'Ogretmen' veya 'Ogrenci'

  Kisi({
    this.id,
    required this.ad,
    required this.soyad,
    required this.unvanVeyaBolum,
    required this.rol,
  });

  // SQLite veritabanına yazmak için nesneyi Map'e çevirir
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'ad': ad,
      'soyad': soyad,
      'unvanVeyaBolum': unvanVeyaBolum,
      'rol': rol,
    };
  }

  // SQLite veritabanından okunan Map'i Kisi nesnesine çevirir
  factory Kisi.fromMap(Map<String, dynamic> map) {
    return Kisi(
      id: map['id'],
      ad: map['ad'],
      soyad: map['soyad'],
      unvanVeyaBolum: map['unvanVeyaBolum'],
      rol: map['rol'],
    );
  }
}