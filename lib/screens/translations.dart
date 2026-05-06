import '../main.dart'; // Nöqtələrə diqqət: '..' bir qovluq yuxarı çıxmaq üçündür

class Transitions {
  static String tr(String key) {
    // İndi 'localeNotifier' tapılacaq, çünki yolu düzəltdik
    String lang = localeNotifier.value.languageCode;

    const Map<String, Map<String, String>> localizedValues = {
      'az': {
        'settings': 'Tətbiq Ayarları',
        'notifications': 'Bildirişlər',
        'dark_mode': 'Qaranlıq Rejim',
        'language': 'Dil Seçimi',
        'about': 'Haqqımızda',
        'history': 'Fəaliyyət Tarixçəsi',
        'health_data': 'Sağlamlıq Məlumatları',
        'logout': 'Hesabdan Çıxış Et',
        'save': 'Yadda Saxla',
      },
      'tr': {
        'settings': 'Uygulama Ayarları',
        'notifications': 'Bildirimler',
        'dark_mode': 'Karanlık Mod',
        'language': 'Dil Seçimi',
        'about': 'Hakkımızda',
        'history': 'Etkinlik Geçmişi',
        'health_data': 'Sağlık Bilgileri',
        'logout': 'Hesaptan Çıkış Yap',
        'save': 'Kaydet',
      },
      'en': {
        'settings': 'App Settings',
        'notifications': 'Notifications',
        'dark_mode': 'Dark Mode',
        'language': 'Language Selection',
        'about': 'About Us',
        'history': 'Activity History',
        'health_data': 'Health Data',
        'logout': 'Logout',
        'save': 'Save',
      },
      'ru': {
        'settings': 'Настройки',
        'notifications': 'Уведомления',
        'dark_mode': 'Темный режим',
        'language': 'Выбор языка',
        'about': 'О нас',
        'history': 'История активности',
        'health_data': 'Данные о здоровье',
        'logout': 'Выйти из аккаунта',
        'save': 'Сохранить',
      },
    };

    return localizedValues[lang]?[key] ?? key;
  }
}