# 🏠 Lokal Whisper API bilan Ishlash

## ✅ Sozlandi!

Ilova endi lokal Whisper API bilan ishlaydi - OpenAI API kaliti kerak emas!

## 🔧 Sozlash

### 1. Lokal Whisper Server Ishga Tushirish

Serveringiz `http://localhost:8000` da ishlayotganini tasdiqlang:

```bash
# Health check
curl http://localhost:8000/health
```

### 2. Platform Bo'yicha URL Sozlash

`lib/config/api_config.dart` faylida:

#### iOS Simulator:
```dart
static const String localHost = 'localhost';
```

#### Android Emulator:
```dart
static const String localHost = '10.0.2.2';
```

#### Real Qurilma (iPhone/Android):
```dart
static const String localHost = '192.168.1.XXX'; // Kompyuter IP manzili
```

**IP manzilni topish:**

macOS/Linux:
```bash
ifconfig | grep "inet " | grep -v 127.0.0.1
```

Windows:
```bash
ipconfig
```

### 3. Lokal Serverdan OpenAI ga O'tish (Agar Kerak Bo'lsa)

`lib/config/api_config.dart` da:

```dart
static const bool useLocalApi = false; // true o'rniga false
static const String openAiApiKey = 'YOUR_API_KEY';
```

## 📡 API Endpoints

Lokal server 3 ta endpoint taklif qiladi:

| Endpoint | Vazifasi | Parametrlar |
|----------|----------|-------------|
| `POST /transcribe` | Oddiy transkriptsiya | `language` (query), `initial_prompt` (query) |
| `POST /transcribe/with-timestamps` | Vaqt belgilari bilan | `language`, `initial_prompt` |
| `POST /transcribe/translate` | Tarjima qilish | - |

### Yangi: Initial Prompt

`initial_prompt` parametri model sifatini oshiradi:
- Kontekst beradi
- So'z xatolarini kamaytiradi  
- Maxsus terminologiya uchun
- O'zbek tilida texnik so'zlar uchun

**Misol:**
```
initial_prompt=O'zbek tili, texnik so'zlar, dasturlash
```

## 🚀 Ishga Tushirish

```bash
flutter run
```

## 🐛 Muammolarni Hal Qilish

### ❌ "Server bilan bog'lanib bo'lmadi"

1. **Server ishga tushganini tekshiring:**
   ```bash
   curl http://localhost:8000/health
   ```

2. **Platform bo'yicha URL to'g'ri:**
   - iOS Simulator: `localhost`
   - Android Emulator: `10.0.2.2`
   - Real qurilma: Kompyuter IP manzili

3. **Firewall tekshirish:**
   - macOS: System Preferences → Security → Firewall
   - Port 8000 ochiq ekanligini tekshiring

4. **Server va qurilma bir xil Wi-Fi da:**
   - Real qurilma uchun kerak

### ⚠️ "Network Security Error" (Android)

`android/app/src/main/res/xml/network_security_config.xml` da IP manzil qo'shilganiga ishonch hosil qiling:

```xml
<domain includeSubdomains="true">192.168.1.XXX</domain>
```

### 🍎 iOS HTTP Error

`ios/Runner/Info.plist` da `NSAppTransportSecurity` sozlamalari borligini tekshiring.

## 📊 Lokal API vs OpenAI API

| Xususiyat | Lokal API | OpenAI API |
|-----------|-----------|------------|
| Narx | 🆓 Bepul | 💰 $0.006/daqiqa |
| Tezlik | ⚡ Tezroq | 🐢 Internet ga bog'liq |
| Maxfiylik | 🔒 100% maxfiy | ☁️ Bulutda |
| Internet | 📴 Kerak emas | 🌐 Kerak |
| API Kalit | ❌ Kerak emas | ✅ Kerak |

## 📝 Misol So'rov (cURL)

Lokal server bilan qo'lda test qilish:

```bash
# Oddiy transkriptsiya
curl -X POST "http://localhost:8000/transcribe?language=uz" \
  -F "file=@audio.wav"

# Initial prompt bilan
curl -X POST "http://localhost:8000/transcribe?language=uz&initial_prompt=O'zbek%20tili" \
  -F "file=@audio.wav"
```

**Response format:**
```json
{
  "success": true,
  "text": "transkriptsiya natijasi",
  "language": "uz",
  "filename": "audio.wav",
  "model": "medium"
}
```

## ⚙️ Qo'shimcha Sozlamalar

### Timestamps bilan ishlash:

`lib/config/api_config.dart` da endpoint o'zgartiring:

```dart
static String get transcriptionEndpoint => 
    useLocalApi ? localTranscriptionWithTimestampsEndpoint : openAiTranscriptionEndpoint;
```

### Tarjima funksiyasi:

```dart
static String get transcriptionEndpoint => 
    useLocalApi ? localTranslateEndpoint : openAiTranscriptionEndpoint;
```

---

**💡 Maslahat:** Development vaqtida lokal API ishlatish kredit sarflamaydi va tezroq ishlaydi!
