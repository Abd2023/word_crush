enum JokerType {
  balik,
  tekerlek,
  lolipop,
  serbestDegistirme,
  harfKaristirma,
  partiGuclendiricisi
}

class JokerInfo {
  final JokerType id;
  final String name;
  final int price;

  const JokerInfo({required this.id, required this.name, required this.price});
}

const List<JokerInfo> jokerCatalog = [
  JokerInfo(id: JokerType.balik, name: 'Balık', price: 100),
  JokerInfo(id: JokerType.tekerlek, name: 'Tekerlek', price: 200),
  JokerInfo(id: JokerType.lolipop, name: 'Lolipop Kırıcı', price: 75),
  JokerInfo(id: JokerType.serbestDegistirme, name: 'Serbest Değiştirme', price: 125),
  JokerInfo(id: JokerType.harfKaristirma, name: 'Harf Karıştırma', price: 300),
  JokerInfo(id: JokerType.partiGuclendiricisi, name: 'Parti Güçlendiricisi', price: 400),
];
