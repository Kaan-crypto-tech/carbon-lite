// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Turkish (`tr`).
class AppLocalizationsTr extends AppLocalizations {
  AppLocalizationsTr([String locale = 'tr']) : super(locale);

  @override
  String get appName => 'CarbonLite';

  @override
  String get tabHome => 'Ana sayfa';

  @override
  String get tabLog => 'Kayıt';

  @override
  String get tabAnalytics => 'Analiz';

  @override
  String get tabRecommendations => 'Öneriler';

  @override
  String get tabProfile => 'Profil';

  @override
  String get placeholderAnalyticsTitle => 'Analiz';

  @override
  String get placeholderAnalyticsBody =>
      'Grafikler için kaydedilmiş etkinlik gerekir. O zamana kadar gösterilecek bir şey yok; uydurma sayı göstermiyoruz.';

  @override
  String get placeholderRecommendationsTitle => 'Öneriler';

  @override
  String get placeholderRecommendationsBody =>
      'Öneriler kendi geçmişine dayanır; biraz etkinlik kaydettikten sonra başlar.';

  @override
  String get loading => 'Yükleniyor…';

  @override
  String get retry => 'Tekrar dene';

  @override
  String get cancel => 'Vazgeç';

  @override
  String get save => 'Kaydet';

  @override
  String get continueAction => 'Devam';

  @override
  String get back => 'Geri';

  @override
  String get errorNetwork =>
      'Sunucuya ulaşılamadı. Bağlantını kontrol edip tekrar dene.';

  @override
  String get errorUnauthenticated =>
      'Oturumun sona erdi. Lütfen tekrar giriş yap.';

  @override
  String get errorInvalidCredentials => 'E-posta veya parola doğru değil.';

  @override
  String get errorEmailNotConfirmed => 'Bu e-posta adresi henüz doğrulanmadı.';

  @override
  String get errorInvalidCode =>
      'Kod yanlış ya da süresi dolmuş. Yeni bir kod iste.';

  @override
  String get errorWeakPassword =>
      'Bu parola çok zayıf. En az 8 karakter kullan.';

  @override
  String get errorRateLimited =>
      'Çok fazla deneme yapıldı. Biraz bekleyip tekrar dene.';

  @override
  String get errorConflict =>
      'Bu bilgi başka bir yerde değişmiş. Son hali yüklendi; kontrol edip tekrar dene.';

  @override
  String get errorValidation =>
      'Bilgilerin bir kısmı geçerli değil. Lütfen kontrol et.';

  @override
  String get errorUnavailable =>
      'Hizmet şu anda kullanılamıyor. Lütfen sonra tekrar dene.';

  @override
  String get errorCancelled => 'Giriş iptal edildi.';

  @override
  String get errorNotConfigured => 'Bu giriş yöntemi bu sürümde kurulu değil.';

  @override
  String get errorOther => 'Bir şeyler ters gitti. Lütfen tekrar dene.';

  @override
  String errorReference(String requestId) {
    return 'Başvuru kodu: $requestId';
  }

  @override
  String get welcomeTagline =>
      'Karbon ayak izini anla, günlük seçimlerle birlikte.';

  @override
  String get welcomeHonesty =>
      'CarbonLite\'taki sayılar, bize anlattıklarından hesaplanan tahminlerdir. Ne kadar emin olduğumuzu gösteririz, veri uydurmayız.';

  @override
  String get createAccount => 'Hesap oluştur';

  @override
  String get signIn => 'Giriş yap';

  @override
  String get signOut => 'Çıkış yap';

  @override
  String get signInWithGoogle => 'Google ile devam et';

  @override
  String get noAccount => 'Hesabın yok mu? Oluştur';

  @override
  String get haveAccount => 'Zaten hesabın var mı? Giriş yap';

  @override
  String get email => 'E-posta';

  @override
  String get emailInvalid => 'Geçerli bir e-posta adresi gir.';

  @override
  String get password => 'Parola';

  @override
  String get passwordHelp => 'En az 8 karakter';

  @override
  String get passwordRequired => 'Parolanı gir.';

  @override
  String get showPassword => 'Parolayı göster';

  @override
  String get hidePassword => 'Parolayı gizle';

  @override
  String get signUpPrivacyNote =>
      'Verilerini yalnızca uygulamayı çalıştırmak için kullanırız. Araştırma kullanımı ve veri paylaşımı isteğe bağlıdır, varsayılan olarak kapalıdır ve profilinden istediğin zaman değiştirilebilir.';

  @override
  String get ageGateTitle => 'Kaç yaşındasın?';

  @override
  String get ageGateBody =>
      'Hiçbir şey kaydetmeden önce soruyoruz. Cevabın uygulamayı kullanıp kullanamayacağını belirler.';

  @override
  String get ageUnder13 => '13 yaşından küçük';

  @override
  String get ageBand1317 => '13–17';

  @override
  String get ageBand18Plus => '18 veya üstü';

  @override
  String get ageBlocked =>
      'Üzgünüz, CarbonLite 13 yaş ve üzeri içindir. Hiçbir şey kaydedilmedi.';

  @override
  String get verifyTitle => 'E-postanı kontrol et';

  @override
  String verifyBody(String email) {
    return '$email adresine 6 haneli bir kod gönderdik. Adresini doğrulamak için gir.';
  }

  @override
  String get verifyCodeLabel => '6 haneli kod';

  @override
  String get verifyAction => 'Doğrula';

  @override
  String get verifyResend => 'Yeni kod gönder';

  @override
  String get verifyResent => 'Yeni bir kod gönderildi.';

  @override
  String get backToSignIn => 'Girişe dön';

  @override
  String get enterCode => 'E-postandaki kodu gir';

  @override
  String get setupTitle => 'Senin hakkında';

  @override
  String get setupBody =>
      'Tarih, birim ve dilin sana uysun diye birkaç bilgi. Sonra değiştirebilirsin.';

  @override
  String get fieldLanguage => 'Dil';

  @override
  String get languageTr => 'Türkçe';

  @override
  String get languageEn => 'English';

  @override
  String get fieldCountry => 'Ülke';

  @override
  String get fieldCountryHint => 'Ülkeni seç';

  @override
  String get fieldCity => 'Şehir (isteğe bağlı)';

  @override
  String get fieldTimezone => 'Saat dilimi';

  @override
  String get fieldAgeBand => 'Yaş';

  @override
  String get under13DialogTitle => '13 yaşından küçük';

  @override
  String get under13DialogBody =>
      'CarbonLite 13 yaş ve üzeri içindir. Devam edersen az önce oluşturduğun hesap silinir.';

  @override
  String get under13DialogConfirm => 'Hesabı sil';

  @override
  String get editProfile => 'Profili düzenle';

  @override
  String get settingsAppearance => 'Görünüm';

  @override
  String get themeSystem => 'Sistem';

  @override
  String get themeLight => 'Açık';

  @override
  String get themeDark => 'Koyu';

  @override
  String get settingsReminders => 'Hatırlatmalar';

  @override
  String get reminderWeekly => 'Haftalık hatırlatma';

  @override
  String get reminderNote =>
      'Tercihin kaydedilir. Bildirimlerin kendisi sonraki sürümde gelecek.';

  @override
  String get reminderDay => 'Gün';

  @override
  String get reminderTime => 'Saat';

  @override
  String get reminderDefault => 'Varsayılan';

  @override
  String get consentsTitle => 'Gizlilik ve izinler';

  @override
  String get consentsIntro =>
      'CarbonLite\'ı kullanmak bunlara bağlı değildir. Her biri ayrıdır, varsayılan olarak kapalıdır ve istediğin zaman geri çekebilirsin.';

  @override
  String get consentResearch => 'Araştırma çalışması';

  @override
  String get consentResearchBody => 'Okul araştırma çalışmasına katıl.';

  @override
  String get consentSharedTraining => 'Tahminleri iyileştirmeye yardım et';

  @override
  String get consentSharedTrainingBody =>
      'Kimliksizleştirilmiş verilerin modelleri eğitmesine izin ver.';

  @override
  String get consentTelemetry => 'Kullanım istatistikleri';

  @override
  String get consentTelemetryBody =>
      'Sorunları bulmak için anonim kullanım bilgisi paylaş.';

  @override
  String get consentUnavailable => 'Henüz kullanılamıyor.';

  @override
  String get consentAllow => 'İzin ver';

  @override
  String get deleteTitle => 'Hesabı sil';

  @override
  String get deleteBody =>
      'Hesabın ve onunla kaydedilen her şey kalıcı olarak silinir. Bu geri alınamaz.';

  @override
  String get deleteConfirm => 'Her şeyi sil';

  @override
  String get surveyTitle => 'Alışkanlıkların';

  @override
  String get surveyIntro =>
      'Yaklaşık cevaplar yeterli. Emin değilsen “Bilmiyorum”u seç.';

  @override
  String surveyProgress(int current, int total) {
    return 'Soru $current / $total';
  }

  @override
  String surveySection(String name, int index, int total) {
    return '$name · bölüm $index / $total';
  }

  @override
  String get surveyUnknown => 'Bilmiyorum';

  @override
  String get surveyNone => 'Hiçbiri';

  @override
  String get surveyNext => 'İleri';

  @override
  String get surveyBack => 'Geri';

  @override
  String get surveySubmit => 'Gönder';

  @override
  String surveyRange(String minimum, String maximum) {
    return '$minimum ile $maximum arasında bir sayı gir';
  }

  @override
  String get surveyWholeNumber => 'Tam sayı gir';

  @override
  String get surveyNumberLabel => 'Cevabın';

  @override
  String get surveyOutdated =>
      'Anket güncellendi. Hâlâ geçerli olan cevapların korundu; lütfen diğerlerini kontrol et.';

  @override
  String get surveySaved => 'Alışkanlıkların kaydedildi.';

  @override
  String get surveyClose => 'Kapat';

  @override
  String get habitsUpdate => 'Alışkanlıklarını güncelle';

  @override
  String get habitsUpdateBody => 'Yemek ve ulaşım cevaplarını gözden geçir';

  @override
  String get unitPerWeek => 'kez / hafta';

  @override
  String get unitKm => 'km';

  @override
  String get unitLPer100km => 'L / 100 km';

  @override
  String get unitKwhPer100km => 'kWh / 100 km';

  @override
  String get unitPeople => 'kişi';

  @override
  String get unitPerYear => 'uçuş / yıl';

  @override
  String get errorAlreadySaved =>
      'İlk denemen zaten kaydedilmiş. Yeniden eklemeden önce listeyi kontrol et.';

  @override
  String get errorDuplicateConsumption =>
      'Bu yiyecek bu gün için zaten kayıtlı. Günlük toplam ve öğün birlikte iki kez sayılır. Bunun yerine mevcut kaydı düzelt.';

  @override
  String get errorEditWindowClosed =>
      'Yalnızca son yedi günün kayıtları eklenebilir veya değiştirilebilir. Daha eskileri silebilirsin.';

  @override
  String get errorNotFound => 'Bu kayıt artık yok.';

  @override
  String get logTitle => 'Yemek kaydı';

  @override
  String get logToday => 'Bugün';

  @override
  String get logYesterday => 'Dün';

  @override
  String get logPreviousDay => 'Önceki gün';

  @override
  String get logNextDay => 'Sonraki gün';

  @override
  String get logEmpty =>
      'Bu gün için kayıt yok. Bu, sıfır değil, bilinmiyor demektir.';

  @override
  String get logAdd => 'Yemek ekle';

  @override
  String get logNoFactors =>
      'Emisyonlar henüz hesaplanamıyor, çünkü emisyon faktörleri hâlâ inceleniyor. Kayıtların saklanır ve sonra hesaplanır.';

  @override
  String get foodNewTitle => 'Yemek ekle';

  @override
  String get foodEditTitle => 'Kaydı düzelt';

  @override
  String get foodField => 'Yiyecek';

  @override
  String get foodChoose => 'Yiyecek seç';

  @override
  String get foodSearch => 'Yiyecek ara';

  @override
  String get foodNoMatch =>
      'Eşleşen yiyecek yok. En yakın grubu seç, örneğin “Sebze (karışık veya bilmiyorum)”.';

  @override
  String get foodDate => 'Tarih';

  @override
  String get mealField => 'Öğün';

  @override
  String get mealBreakfast => 'Kahvaltı';

  @override
  String get mealLunch => 'Öğle';

  @override
  String get mealDinner => 'Akşam';

  @override
  String get mealSnack => 'Ara öğün';

  @override
  String get mealWholeDay => 'Tüm gün (toplam)';

  @override
  String get unitGrams => 'Gram';

  @override
  String get unitPortions => 'Porsiyon';

  @override
  String get amountField => 'Miktar';

  @override
  String amountInvalid(String maximum) {
    return '0\'dan büyük, en fazla $maximum olan bir sayı gir; en çok iki ondalık.';
  }

  @override
  String portionMass(String grams) {
    return '1 porsiyon = $grams g';
  }

  @override
  String get gramsOnly =>
      'Bu yiyecek için henüz kaynaklı bir porsiyon ölçüsü yok; gram gir.';

  @override
  String get basisRaw =>
      'Çiğ olarak tart; yemediğin kemik, kabuk gibi kısımları katma.';

  @override
  String get basisCooked => 'Pişmiş ağırlığını kullan, kemiksiz.';

  @override
  String get basisAsSold =>
      'Yediğin veya satın aldığın haldeki ağırlığını kullan.';

  @override
  String get amountApproximate => 'Bu tahmini bir miktar';

  @override
  String get amountUnusualTitle => 'Bu miktar doğru mu?';

  @override
  String amountUnusualBody(String amount) {
    return '$amount tek bir kayıt için alışılmadık derecede büyük.';
  }

  @override
  String get amountUnusualConfirm => 'Evet, kaydet';

  @override
  String amountGrams(String amount) {
    return '$amount g';
  }

  @override
  String amountPortions(num count, String amount) {
    return '$amount porsiyon';
  }

  @override
  String entrySummary(String amount, String meal) {
    return '$amount · $meal';
  }

  @override
  String resultEstimate(String kg) {
    return '≈ $kg kg CO₂e (tahmin)';
  }

  @override
  String get resultMissingFactor => 'Henüz hesaplanamıyor';

  @override
  String get resultUnspecified =>
      'Hesaplanamıyor: yiyecek yeterince belirli değil';

  @override
  String get resultUnapprovedPortion =>
      'Henüz hesaplanamıyor: porsiyon ölçüsü hâlâ inceleniyor';

  @override
  String resultSource(String source, String geography, String year) {
    return 'Kaynak: $source ($geography, $year)';
  }

  @override
  String get openExisting => 'Mevcut kaydı aç';

  @override
  String get deleteEntry => 'Kaydı sil';

  @override
  String get deleteEntryBody => 'Bu, kaydı ve sonucunu siler.';

  @override
  String get delete => 'Sil';

  @override
  String get mealChoose => 'Bir öğün seç';

  @override
  String get logAddTrip => 'Yolculuk ekle';

  @override
  String get tripNewTitle => 'Yolculuk ekle';

  @override
  String get tripEditTitle => 'Yolculuğu düzelt';

  @override
  String get tripMode => 'Nasıl gittin?';

  @override
  String get tripModeChoose => 'Nasıl gittiğini seç';

  @override
  String get tripDistance => 'Mesafe (km)';

  @override
  String tripDistanceInvalid(String maximum) {
    return '0\'dan büyük, en fazla $maximum km gir; en çok iki ondalık.';
  }

  @override
  String get tripDistanceApproximate => 'Mesafe tahmini';

  @override
  String get tripFuel => 'Yakıt';

  @override
  String get tripFuelChoose => 'Yakıtı seç';

  @override
  String get tripConsumptionLitres => 'Yakıt tüketimi (L / 100 km)';

  @override
  String get tripConsumptionKwh => 'Enerji tüketimi (kWh / 100 km)';

  @override
  String tripConsumptionInvalid(String minimum, String maximum) {
    return '$minimum ile $maximum arasında bir sayı gir.';
  }

  @override
  String get tripConsumptionUnknown => 'Yakıt tüketimini bilmiyorum';

  @override
  String get tripConsumptionHelp =>
      'Aracının yol bilgisayarında görünür. Bu olmadan yolculuk hesaplanamaz.';

  @override
  String get tripFromSurvey =>
      'Alışkanlık anketinden dolduruldu. Bu yolculuk farklıysa değiştir.';

  @override
  String get tripOccupants => 'Sen dahil araçtaki kişi sayısı';

  @override
  String get tripRiders => 'Sen dahil motosikletteki kişi sayısı';

  @override
  String get tripShared => 'Emisyon araçtaki herkese eşit paylaştırılır.';

  @override
  String get tripActive =>
      'Yürüme ve bisiklet yakıt kullanmaz, bu yüzden sayılan sonuç sıfırdır. Bisikletin üretimi veya yediklerin bu sayıya dahil değildir.';

  @override
  String get resultNoOperationalEmissions => 'Yakıt emisyonu yok';

  @override
  String get resultUnsupportedMode =>
      'Henüz hesaplanamıyor: bu ulaşım türü için Türkiye\'de güvenilir bir faktör yok';

  @override
  String get resultMissingConsumption =>
      'Hesaplanamıyor: yakıt tüketimi bilinmiyor';

  @override
  String get resultMissingChargingEfficiency =>
      'Henüz hesaplanamıyor: şarj kayıpları için hâlâ güvenilir bir kaynak gerekiyor';

  @override
  String distanceKm(String km) {
    return '$km km';
  }

  @override
  String get homeTitle => 'Ayak izine genel bakış';

  @override
  String get homeEmpty =>
      'Bu gün için kayıt yok; yani ayak izi sıfır değil, bilinmiyor.';

  @override
  String get homePartial => 'Kısmi toplam';

  @override
  String get homeUncomputable => 'Henüz toplam yok';

  @override
  String get homeTotal => 'Kayıtlarının toplamı';

  @override
  String homeMissing(int missing, int count) {
    return '$count kaydın $missing tanesi hesaplanamadı. Bunların emisyonu toplamda yok.';
  }

  @override
  String homeReason(int count, String reason) {
    return '$count × $reason';
  }

  @override
  String homeApproximate(int count) {
    return '$count kayıtta miktar senin tahminin.';
  }

  @override
  String get homeScope =>
      'Yalnızca kaydettiğin yemek ve yolculukları sayar. Enerji, su, atık, giyim ve dijital kullanım henüz dahil değil.';

  @override
  String get homeCategories => 'Kategorilere göre';

  @override
  String get categoryFood => 'Yemek';

  @override
  String get categoryTransport => 'Ulaşım';

  @override
  String get homeCategoryEmpty => 'Kayıt yok';

  @override
  String homeEntries(int count) {
    return '$count kayıt';
  }

  @override
  String homeShare(String percent) {
    return 'Toplamın %$percent kadarı';
  }

  @override
  String get homeOpenLog => 'Bu günün kayıtlarını gör';

  @override
  String get homeSources => 'Bu nasıl tahmin ediliyor?';

  @override
  String get homeMethod =>
      'Her kaydın miktarı yayımlanmış bir emisyon faktörüyle çarpılır. Sonuç bir tahmindir, ölçüm değildir.';

  @override
  String get historyTitle => 'Geçmiş';

  @override
  String get historyAll => 'Hepsi';

  @override
  String get historyEmpty => 'Henüz kayıt yok.';

  @override
  String get historyEnd => 'Bütün kayıtların bu kadar.';

  @override
  String get entryTitle => 'Kayıt';

  @override
  String get entryReadOnly =>
      'Bu kayıt yedi günden eski, bu yüzden artık değiştirilemez. İstersen silebilirsin.';

  @override
  String get flightFrom => 'Kalkış';

  @override
  String get flightTo => 'Varış';

  @override
  String get flightChooseAirport => 'Havalimanı seç';

  @override
  String get flightSearch => 'Şehir, havalimanı veya kod';

  @override
  String get flightSearchHelp =>
      'En az iki harf yaz. Yurt dışı için İngilizce adını ya da üç harfli kodu dene.';

  @override
  String get flightNoAirport => 'Eşleşen havalimanı yok.';

  @override
  String get flightSameAirport => 'İki farklı havalimanı seç';

  @override
  String get flightCabin => 'Kabin sınıfı';

  @override
  String get flightCabinChoose => 'Kabin sınıfını seç';

  @override
  String get flightNote =>
      'Mesafe, havalimanları arasındaki kuş uçuşu uzaklıktır. Aktarmalı yolculukta her uçuşu ayrı kaydet. Uçmanın yoğuşma izleri gibi diğer iklim etkileri dahil değildir.';

  @override
  String get comparisonField => 'Yoksa neyle giderdin? (isteğe bağlı)';

  @override
  String get comparisonNone => 'Karşılaştırma yok';

  @override
  String get comparisonHelp =>
      'Aynı mesafenin ne kadar emisyona yol açacağını gösterir. Ayak izini hiç değiştirmez.';

  @override
  String get comparisonCar =>
      'Anketteki arabanı, içinde yalnızca sen varmışsın gibi kullanır.';

  @override
  String comparisonShort(String mode, String result) {
    return '$mode olsaydı: $result';
  }

  @override
  String get comparisonNote => 'Varsayımsaldır. Ayak izinden düşülmez.';

  @override
  String get errorRoutineLimit =>
      '50 favorin var; daha fazlası kaydedilemiyor. Önce birini sil.';

  @override
  String get entryRepeat => 'Tekrarla';

  @override
  String get routineAdd => 'Favorilere ekle';

  @override
  String get routinesTitle => 'Favoriler ve rutinler';

  @override
  String get routinesEmpty =>
      'Henüz bir şey yok. Sık kaydettiğin bir yemeği veya yolculuğu sakla, sonra birkaç dokunuşla ekle.';

  @override
  String get routinesHelp =>
      'Kaydetmek için birine dokun. Kaydetmeden önce değiştirebilirsin.';

  @override
  String get routineNewFood => 'Yeni yemek favorisi';

  @override
  String get routineNewTrip => 'Yeni yolculuk favorisi';

  @override
  String get routineEdit => 'Favoriyi düzenle';

  @override
  String get routineNew => 'Yeni favori';

  @override
  String get routineName => 'Ad';

  @override
  String get routineNameInvalid => 'En fazla 60 karakterlik bir ad gir.';

  @override
  String get routineContent => 'Kayıt';

  @override
  String get routineDays => 'Şu günlerde öner (isteğe bağlı)';

  @override
  String get routineDaysHelp =>
      'Gün seçersen rutin olur: Kayıt sekmesi önerir, sen onaylamadan hiçbir şey kaydedilmez.';

  @override
  String get routineDelete => 'Favoriyi sil';

  @override
  String get routineDeleteBody => 'Bununla daha önce yaptığın kayıtlar kalır.';

  @override
  String get suggestionTitle => 'Bu günün rutinleri';

  @override
  String get suggestionHelp => 'Henüz kaydedilmedi ve sayılmıyor.';

  @override
  String get suggestionEdit => 'Düzenle';

  @override
  String get routinesFailed => 'Rutinlerin yüklenemedi.';

  @override
  String offlineNotice(String time) {
    return 'Bağlantı yok. Son güncelleme: $time';
  }

  @override
  String get homeNotOnPhone =>
      'Bağlantı yok ve bu günün toplamı telefonda bulunmuyor.';

  @override
  String get logNotOnPhone =>
      'Bağlantı yok; bu gün için önceden gönderilmiş kayıtlar gösterilemiyor.';

  @override
  String get historyOffline => 'Daha eski kayıtlar için bağlantı gerekiyor.';

  @override
  String get pendingTitle => 'Gönderilmeyi bekleyenler';

  @override
  String get pendingHelp =>
      'Bu kayıtlar yalnızca bu telefonda. Uygulama açıkken gönderilir ve sunucuya ulaşınca sayılırlar.';

  @override
  String get pendingEmpty => 'Her şey gönderildi.';

  @override
  String get pendingSend => 'Şimdi gönder';

  @override
  String pendingWaiting(int count) {
    return '$count kayıt gönderilmeyi bekliyor ve henüz sayılmıyor.';
  }

  @override
  String pendingRefused(int count) {
    return '$count kayıt kabul edilmedi. Bakmak için dokun.';
  }

  @override
  String get pendingState => 'Gönderilmeyi bekliyor, henüz sayılmıyor';

  @override
  String pendingDeadline(String date) {
    return 'Gönderilmeyi bekliyor. $date gününe kadar bağlan, yoksa artık eklenemez.';
  }

  @override
  String get pendingNotSent => 'Kabul edilmedi.';

  @override
  String get pendingKept =>
      'Bu telefona kaydedildi. Bağlantı olunca gönderilecek.';

  @override
  String pendingSignOut(int count) {
    return '$count kayıt gönderilmedi. Çıkış yaparsan bu telefondan silinirler.';
  }
}
