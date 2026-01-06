# 🎤 Whisper STT Flutter Application

Professional architektуrа bilan qurilgan OpenAI Whisper STT (Speech-to-Text) mobil ilovasi.

## 📁 Loyiha Strukturasi

```
lib/
├── main.dart                          # Ilova kirish nuqtasi
├── config/
│   └── api_config.dart               # API konfiguratsiyasi
├── models/
│   └── recording_state.dart          # State management modellari
├── services/
│   ├── audio_service.dart            # Audio yozish logikasi
│   ├── permission_service.dart       # Ruxsatlar boshqaruvi
│   └── transcription_service.dart    # Whisper API integratsiyasi
├── screens/
│   └── home_screen.dart              # Asosiy ekran
├── widgets/
│   ├── microphone_button.dart        # Mikrofon tugmasi komponenti
│   └── transcription_display.dart    # Natija ko'rsatish komponenti
└── utils/
    └── constants.dart                # Global konstantalar
```

## ✨ Xususiyatlar

- 🎯 **Clean Architecture** - Separation of concerns
- 🔧 **Service Layer** - Business logika alohida
- 📦 **Model Layer** - Type-safe state management
- 🎨 **Widget Composition** - Qayta ishlatiladigan komponentlar
- 🔒 **Type Safety** - Dart ning kuchli typing sistemasi
- 📝 **Documentation** - Har bir fayl va funksiya hujjatlashtirilgan
- ⚡ **Error Handling** - Professional xatolik boshqaruvi
- 🔍 **Logging** - Debug uchun batafsil loglar

## 🚀 O'rnatish

### 1. Paketlarni o'rnatish
```bash
flutter pub get
```

### 2. OpenAI API Kalitini Sozlash

`lib/config/api_config.dart` faylidagi `openAiApiKey` ga API kalitingizni qo'ying:

```dart
static const String openAiApiKey = 'YOUR_API_KEY_HERE';
```

🔑 API kalit olish: https://platform.openai.com/api-keys

### 3. Ishga Tushirish
```bash
flutter run
```

## 🏗️ Arxitektura Printsiplari

### Single Responsibility Principle (SRP)
Har bir klass va modul bitta vazifaga javobgar:
- `AudioRecordingService` - faqat audio yozish
- `TranscriptionService` - faqat API bilan aloqa
- `PermissionService` - faqat ruxsatlar

### Separation of Concerns
- **Models** - Data strukturalari
- **Services** - Business logika
- **Screens** - UI va state management
- **Widgets** - Qayta ishlatiladigan UI komponentlari
- **Utils** - Yordamchi funksiyalar va konstantalar

### Dependency Injection
Service larning birdan oshiq instance i yaratilmaydi, bitta joyda boshqariladi.

### Error Handling
Har bir service o'z xatolarini to'g'ri qaytaradi, UI layer foydalanuvchiga tushunarli ko'rsatadi.

## 📝 Foydalanish

1. Ilovani oching
2. **"Yozib olishni boshlash"** tugmasini bosing
3. Gapiring
4. **"To'xtatish"** tugmasini bosing
5. Natija avtomatik ko'rsatiladi

## 🔧 Texnologiyalar

| Paket | Vazifasi |
|-------|----------|
| `record` | Professional audio recording |
| `permission_handler` | Runtime permissions |
| `path_provider` | File system access |
| `http` | RESTful API calls |

## 🎯 Code Quality

- ✅ Strong typing
- ✅ Const constructors
- ✅ Immutable models
- ✅ Descriptive naming
- ✅ DRY principle
- ✅ SOLID principles
- ✅ Error handling
- ✅ Logging & debugging

## 🐛 Muammolarni Hal Qilish

### 401 Error - API Kalit
```
❌ API kalit noto'g'ri
✓ lib/config/api_config.dart ni tekshiring
✓ OpenAI hisobingiz faolligini tekshiring
```

### 429 Error - Kredit
```
⚠️ Kredit yetarli emas
✓ billing.openai.com ga kiring
✓ Payment method qo'shing
```

### Mikrofon Ruxsati
```
🎤 Permission denied
✓ iOS: Info.plist da ruxsat qo'shilgan
✓ Android: AndroidManifest.xml da ruxsat qo'shilgan
```

## 🔐 Xavfsizlik

**DIQQAT:** API kalitlarni version control ga commit qilmang!

`.gitignore` ga qo'shing:
```
lib/config/api_config.dart
```

Environment variables yoki secure storage ishlating production da.

## 📄 Litsenziya

MIT License

## 👨‍💻 Muallif

Senior Flutter Developer
- Clean Architecture
- SOLID Principles
- Production-ready code

---

**Built with ❤️ using Flutter & Dart**
