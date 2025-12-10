# Depom Cepte

**Deponuzu cebinize taşıyan akıllı çözüm ortağınız!**

Depom Cepte, küçük ve orta ölçekli işletmelerin stok yönetimi süreçlerini dijitalleştiren, kullanıcı dostu bir mobil ve web uygulamasıdır. Geleneksel kağıt-kalem yöntemlerinden kurtularak, stoklarınızı gerçek zamanlı olarak takip edin, raporlayın ve yönetin.

## 📸 Ekran Görüntüleri

![alt text](image.png)
![alt text](image-1.png)
![alt text](image-2.png)



## �📱 Özellikler

### Stok Yönetimi
- **Gerçek Zamanlı Takip**: Depo ve tezgah stoklarınızı anlık olarak görüntüleyin
- **Barkod Desteği**: Mobil kamera ile hızlı ürün okuma ve kayıt
- **Toplu İçe Aktarma**: Excel dosyaları ile yüzlerce ürünü tek seferde sisteme aktarın
- **Kritik Stok Uyarıları**: Minimum stok seviyelerinin altına düşen ürünler için otomatik bildirimler
- **Kategori Bazlı Organizasyon**: Ürünlerinizi kategorilere ayırarak düzenli tutun

### Talep Yönetimi
- **Tezgah Talepleri**: Tezgah personeli depodan malzeme talep edebilir
- **Toplu Transfer**: Birden fazla ürünü tek seferde transfer edin
- **Onay Sistemi**: Depo personeli talepleri onaylayarak stok hareketlerini kontrol eder
- **Sayım Özellikleri**: Tezgah stoklarını kolayca sayın ve kaydedin

### Raporlama ve Analiz
- **Detaylı Raporlar**: Stok durumu, maliyet analizi ve işlem geçmişi raporları
- **PDF Dışa Aktarma**: Raporlarınızı PDF formatında kaydedin ve paylaşın
- **Grafik Gösterimler**: Syncfusion Charts ile görsel stok analizleri
- **Şube Bazlı Raporlama**: Çoklu şube desteği ile şubelere özel raporlar

### Kullanıcı Yönetimi
- **Rol Tabanlı Erişim**: Admin, Depo ve Tezgah personeli için farklı yetkilendirme
- **Çoklu Kullanıcı Desteği**: Ekip üyelerinizi sisteme ekleyin ve yönetin
- **Güvenli Kimlik Doğrulama**: Supabase Auth ile güvenli giriş sistemi
- **Şifre Yönetimi**: İlk girişte zorunlu şifre değiştirme ve şifre sıfırlama

### Bildirimler
- **Push Bildirimleri**: Firebase Cloud Messaging ile anlık bildirimler
- **Stok Uyarıları**: Kritik stok seviyeleri için otomatik uyarılar
- **Talep Bildirimleri**: Yeni tezgah talepleri için anında haberdar olun
- **Uygulama İçi Bildirim Merkezi**: Tüm bildirimlerinizi tek yerden yönetin

## 🛠️ Teknoloji Yığını

### Frontend
- **Flutter 3.2.3+**: Çapraz platform mobil ve web geliştirme
- **Provider**: State management
- **Syncfusion Charts**: Profesyonel grafik ve veri görselleştirme
- **Lottie**: Animasyonlu kullanıcı deneyimi
- **Mobile Scanner**: Barkod okuma desteği

### Backend & Veritabanı
- **Supabase**: Backend-as-a-Service
  - PostgreSQL veritabanı
  - Realtime subscriptions
  - Row Level Security (RLS)
  - Authentication & Authorization
- **Firebase**: Push bildirimleri için FCM

### Yerel Depolama
- **Hive**: Hızlı ve hafif NoSQL veritabanı
- **Shared Preferences**: Kullanıcı tercihleri

### Diğer Kütüphaneler
- **PDF**: Rapor oluşturma ve dışa aktarma
- **Excel**: Toplu veri içe aktarma
- **Share Plus**: Dosya paylaşımı
- **Connectivity Plus**: Çevrimdışı mod desteği
- **In-App Purchase**: Abonelik yönetimi

## 🚀 Kurulum

### Gereksinimler
- Flutter SDK 3.2.3 veya üzeri
- Dart SDK 3.0+
- Android Studio / Xcode (mobil geliştirme için)
- Supabase hesabı
- Firebase projesi (FCM için)

### Adımlar

1. **Projeyi klonlayın**
```bash
git clone https://github.com/ns-koroglu/depom_cepte.git
cd depom_cepte
```

2. **Bağımlılıkları yükleyin**
```bash
flutter pub get
```

3. **Hive adaptörlerini oluşturun**
```bash
flutter packages pub run build_runner build --delete-conflicting-outputs
```

4. **Supabase yapılandırması**
   - `lib/core/config/supabase_config.dart` dosyasını oluşturun
   - Supabase URL ve Anon Key'inizi ekleyin:
```dart
class SupabaseConfig {
  static const String url = 'YOUR_SUPABASE_URL';
  static const String anonKey = 'YOUR_SUPABASE_ANON_KEY';
}
```

5. **Firebase yapılandırması**
   - Firebase Console'dan `google-services.json` (Android) ve `GoogleService-Info.plist` (iOS) dosyalarını indirin
   - İlgili platformlara yerleştirin
   - FlutterFire CLI ile yapılandırın:
```bash
flutterfire configure
```

6. **Uygulamayı çalıştırın**
```bash
flutter run
```

## 📊 Veritabanı Şeması

Proje aşağıdaki ana tablolardan oluşur:

- **users**: Kullanıcı bilgileri ve rolleri
- **branches**: Şube bilgileri
- **categories**: Ürün kategorileri
- **products**: Ürün envanteri
- **transactions**: Stok giriş/çıkış hareketleri
- **requisitions**: Tezgah talepleri
- **notifications**: Bildirim kayıtları

Detaylı şema ve RLS politikaları için `supabase/migrations` klasörüne bakın.

## 👥 Kullanıcı Rolleri

### 🔴 Admin
- Tüm sistem yetkilerine sahip
- Kullanıcı yönetimi
- Şube yönetimi
- Tüm raporlara erişim
- Fiyat güncelleme
- Web ve mobil erişim

### 🔵 Depo Personeli
- Stok giriş/çıkış işlemleri
- Ürün ekleme/düzenleme
- Tezgah taleplerini onaylama
- Depo raporlarına erişim
- Mobil erişim

### 🟢 Tezgah Personeli
- Tezgah stoku görüntüleme
- Depodan malzeme talep etme
- Tezgah sayımı yapma
- Sınırlı raporlama
- Mobil erişim

## 📱 Platform Desteği

- ✅ Android (API 21+)
- ✅ iOS (iOS 12+)
- ✅ Web (Chrome, Safari, Firefox, Edge)
- ✅ Windows
- ✅ macOS
- ✅ Linux

## 🎨 Temalar

Uygulama hem açık hem de koyu tema desteği sunar. Kullanıcılar ayarlar menüsünden tercihlerini değiştirebilir.

## 🔒 Güvenlik

- Supabase Row Level Security (RLS) politikaları ile veri güvenliği
- Rol tabanlı erişim kontrolü
- Güvenli kimlik doğrulama
- HTTPS üzerinden şifreli veri iletimi
- İlk girişte zorunlu şifre değiştirme

## 📈 Performans

- Hive ile hızlı yerel veri önbellekleme
- Supabase Realtime ile anlık veri senkronizasyonu
- Lazy loading ile optimize edilmiş liste görünümleri
- Verimli state management
- Çevrimdışı mod desteği

## 🤝 Katkıda Bulunma

Katkılarınızı bekliyoruz! Lütfen şu adımları izleyin:

1. Projeyi fork edin
2. Feature branch oluşturun (`git checkout -b feature/harika-ozellik`)
3. Değişikliklerinizi commit edin (`git commit -m 'Harika özellik eklendi'`)
4. Branch'inizi push edin (`git push origin feature/harika-ozellik`)
5. Pull Request oluşturun

## 📝 Lisans

Bu proje özel lisans altındadır. Kullanım için lütfen iletişime geçin.

## 📧 İletişim

Sorularınız veya önerileriniz için:
- **Email**: info@depomcepte.com
- **Website**: [asyazilim.tech/depomcepte](https://asyazilim.tech/depomcepte)


---

**Depom Cepte** ile stok yönetimi artık çok daha kolay! 🚀
