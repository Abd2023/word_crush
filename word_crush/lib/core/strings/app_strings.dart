/// All user-visible Turkish strings in one place.
/// Keep sorted alphabetically by key name.
class AppStrings {
  AppStrings._();

  // General
  static const appName = 'Kelime Ezme';
  static const cancel = 'İptal';
  static const confirm = 'Evet, Çık';

  // Splash / loading
  static const loadingDictionary = 'Sözlük yükleniyor…';

  // Username screen
  static const usernameTitle = 'Hoş Geldin!';
  static const usernameHint = 'Kullanıcı adın';
  static const usernameContinue = 'Devam Et';
  static const usernameEmpty = 'Lütfen bir isim gir.';

  // Home screen
  static const homeGreeting = 'Merhaba,';
  static const homeNewGame = 'Yeni Oyun';
  static const homeScoreTable = 'Skor Tablosu';
  static const homeMarket = 'Mağaza';

  // New game screen
  static const newGameTitle = 'Yeni Oyun';
  static const newGameGridSize = 'Izgara Boyutu';
  static const newGameMoves = 'Hamle Sayısı';
  static const newGameStart = 'Oyunu Başlat';

  // Game screen / HUD
  static const gameTitle = 'Oyun Alanı';
  static const hudScore = 'Puan';
  static const hudMoves = 'Hamle';
  static const hudWords = 'Bulunacak';

  // Confirm-exit dialog
  static const exitTitle = 'Çıkmak İstiyor musun?';
  static const exitBody =
      'İlerlemen kaydedilecek. Daha sonra skor tablosundan detaylarını görebilirsin.';

  // Score table
  static const scoreTableTitle = 'Skor Tablosu';
  static const scoresSummaryTitle = 'Performans Özeti';
  static const scoresHighScore = 'En Yüksek Puan';
  static const scoresGames = 'Oyun Sayısı';
  static const scoresTotalTime = 'Toplam Süre';
  static const scoresAvgScore = 'Ort. Puan';
  static const scoresTotalWords = 'Toplam Kelime';
  static const scoresLongestWord = 'En Uzun Kelime';
  static const scoresRecentGames = 'Son Oyunlar';
  static const scoresEmpty = 'Henüz oyun yok.';
  static const scoresScoreLabel = 'SKOR';

  // Market
  static const marketTitle = 'Mağaza';
  static const marketBalance = 'Altın';
  static const marketBuy = 'Satın Al';
  static const marketNotEnoughGold = 'Yetersiz Altın';

  // Jokers
  static const jokerBalik = 'Balık';
  static const jokerTekerlek = 'Tekerlek';
  static const jokerLolipop = 'Lolipop';
  static const jokerSerbest = 'Serbest\nDeğiştirme';
  static const jokerKaristirma = 'Harf\nKarıştırma';
  static const jokerParti = 'Parti\nGüçlendiricisi';

  // Game over
  static const gameOver = 'Oyun Bitti!';
  static const gameOverScore = 'Puanın:';
  static const gameOverWordsFound = 'Bulunan Kelimeler:';
  static const gameOverLongest = 'En Uzun:';
  static const gameOverBackHome = 'Ana Menüye Dön';
}
