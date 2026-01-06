# Whisper STT Flutter Ilovasi

Bu ilova OpenAI ning Whisper STT (Speech-to-Text) modelidan foydalanib, ovozni textga o'giruvchi mobil ilovadir.

## Xususiyatlar

- 🎤 Audio yozib olish
- 🔄 OpenAI Whisper API orqali transkriptsiya
- 📱 O'zbek tili uchun maxsus sozlangan
- 💬 Real-time natija ko'rsatish

## O'rnatish

### 1. Paketlarni o'rnatish

```bash
flutter pub get
```

### 2. OpenAI API kalitini qo'shish

`lib/main.dart` faylida 45-qatorda API kalitingizni qo'ying:

```dart
final String _apiKey = 'YOUR_OPENAI_API_KEY';
```

OpenAI API kalitini olish uchun: https://platform.openai.com/api-keys

### 3. Platform sozlamalari

#### Android

Android uchun ruxsatlar `android/app/src/main/AndroidManifest.xml` da allaqachon qo'shilgan.

#### iOS

iOS uchun ruxsatlar `ios/Runner/Info.plist` da allaqachon qo'shilgan.

## Ishga tushirish

```bash
flutter run
```

## Foydalanish

1. Ilovani oching
2. "Yozib olishni boshlash" tugmasini bosing
3. Gapiring
4. "To'xtatish" tugmasini bosing
5. Ilova avtomatik tarzda ovozni Whisper API ga yuboradi va natijani ko'rsatadi

## Kerakli paketlar

- `record` - Audio yozib olish uchun
- `permission_handler` - Ruxsatlarni boshqarish uchun
- `path_provider` - Fayl yo'llarini olish uchun
- `http` - API so'rovlari uchun
- `audioplayers` - Audio ijro etish uchun

## Muammolar va yechimlar

### Mikrofon ruxsati berilmayapti

- Android: Sozlamalardan ilovaga mikrofon ruxsatini qo'lda bering
- iOS: Birinchi ishga tushirganda ruxsat so'raladi

### API xatolik qaytaryapti

- API kalitingiz to'g'ri ekanligini tekshiring
- OpenAI hisobingizda kredit borligini tekshiring
- Internet ulanishini tekshiring

## Litsenziya

MIT License

