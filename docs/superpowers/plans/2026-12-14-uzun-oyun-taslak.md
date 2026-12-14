# Uzun oyun paketi — taslak (2026-12-14)

Durum: **fikir/karar taslağı**, henüz uygulama planı değil. Tatmin paketi bitince buradan
devam edilecek; her madde için Claude ayrıntılı plan yazar, Antigravity kodlar.
Dal: tatmin-paketi main'e birleşince yeni dal (ör. `uzun-oyun`).

## Önerilen sıra
1 → 4 → 6 → 3+5 → 2 (Bumerang)

## 1. Ölüm ekranı yazısı küçülsün
- Söz hâlâ büyük, bazen sığmıyor. Sabit küçültme yerine **kutuya sığana kadar küçülen**
  boyut kuralı (uzun söz + İngilizce dahil). Tek dosyalık iş.

## 2. Bumerang saldırısı (250. sn'den sonra)
Kararlar:
- Her okun önünde şeffaf, rüzgarımsı kendi kalkanı (kodla çizilir, renk temadan).
- Oyuncu kalkanına çarpınca: rüzgar kalkanı dağılır, ok yok olmaz, **geldiği kenara** geri
  seker, yavaşlar, durur, tekrar çekirdeğe yönelir.
- İlk geliş normal ok hızında. Dönüşte **biraz yavaş**.
- Çekirdeğe değerse oyun biter (normal ok gibi).
- 25 okta bir kazanılan **çevre kalkanı** (çekirdeği saran, 1 ok bloklayan) bumeranga
  değerse onu da sektirir (yok etmez).
- İkinci gelişinde (rüzgarsız) oyuncu kalkanına çarpınca normal ok gibi yok olur.
- ~~Kalkan Savurması rüzgarlı bumerangı yok eder~~ — 2026-12-14: mağaza eşyaları (Savurma dahil) kaldırıldı.
- Skor/seri/çevre kalkanı sayacı: bumerangın iki vuruşu **2 ok** sayılır.
- ~~Dönüşe çıkış anı sabit (sekme + bekleme toplam süresi sabit), hızlı oklar her cihazda kesin sollar.~~ — 2026-12-15 tablet geri bildirimi: bekleme yok, kesintisiz sekme+dönüş (`DONUS_GECIKMESI = 0.85 sn`, `DONUS_SURE_CARPANI = 1.20`), hızlı oklar kaldırıldı.
- Seken (`SEKIYOR`) bumeranglar sarıyı soluk tutar; **hareket eden** sıradaki ok tam parlak sarı.
- ~~**Yalancı sarı** bumerangda kalır (Aldatmaca'daki gibi).~~ — 2026-12-15: sollayan ok kalmadığı için sarı **dürüst** (her zaman gerçekten önce varacak okta).

~~Eski kalıp (250–500, 4 bumerang + 8 hızlı düz ok — 2026-12-15 tablet geri bildirimiyle kaldırıldı):~~
~~- 1. tur: Saat yönünde 4 kenardan birer rüzgarlı ok; her biri sekip kenarında durur.~~
~~- 2. tur: Her bumerangın arkasından 2 hızlı düz ok çıkar, onu sollar (toplam 4 bumerang + 8 düz ok).~~

Yeni kalıp (2026-12-15 — 3 kesintisiz figür, başlangıç kenarı ve saat/ters yönü rastgele):
| Figür | Kalıp |
|---|---|
| **A – Çağrı/cevap** | `yan1(B) → yan2(düz) → yan1(B döner)`, sonra sıradaki kenarda tekrar (`yan3(B) → yan4(düz) → yan3(B döner)`). |
| **B – Örgü** | Karşılıklı iki bumerang: `X(B1) → karşı(B2) → X(B1 döner) → karşı(B2 döner)`, sonra diğer eksen. |
| **C – Yankı** | Aynı kenardan peş peşe iki bumerang: `X(B1) → X(B2) → X(B1 döner) → X(B2 döner)`, sonra sıradaki kenar. |

- ~~250–500: tek figür; 500+: 2–3 figür~~ → 2026-12-15 tablet geri bildirimi (Kuşatma kadar kalkan hareketi, hibrit):
  **250–500: 2–3 figür, 500+: 3–4 figür.** Figürler ve figür yarıları **iç içe**: yeni bumerang, öncekiler
  hâlâ yoldayken başka kenardan çıkar (bekleme/nefes payı yok; çakışan varışları adillik sınırı erteler).
  Ayarlar: `bumerang.gd` (`ORGU_ARASI` 0.46, `YANKI_ARASI` 0.30, `HIBRIT_ARASI` 0.46), `saldirilar.gd` (`bumerang_figur_sayisi`, `BUMERANG_500`).

Dokunulacak yerler: ok yaşam döngüsü (rüzgarlı → sekiyor → duruyor → dönüyor),
çarpışma (ilk vuruşta silme yerine durum değişimi), saldırı akışı (sarı/varış hesapları
okun iki kez geldiğini bilmeli — en kritik nokta), çizim, testler (çift vuruş, sarı sırası,
çevre kalkanı, aynı anda çok bumerang). Uygulama sırası: önce ok döngüsü + testler,
saldırı tanımı en son.

## 3. 500. sn kilometre taşı — **RAFTA (2026-12-14)**
Kullanıcı: 500'deki metin ve yetenek seçimi şimdilik ertelendi. Notlar ileride için:
- Yavaşlama: saldırı bitince oyun tamamen durmaz, çok yavaşlar; "öğrenme aşamasını geride bıraktın".
- Diyalog durumları: 500'e 1./2./3+ geliş, 1 / 2+ kalkan kaybı, bazı skinlere özel, son yenilen
  boss, rekor.
- Sürpriz = yetenek seçimi (2 rastgele seçenek). Kullanıcının fikirleri: çevre kalkanı 2 ok tutar,
  zaman yavaşlatma, mavi ok ×3, oyunun devamından 1 saldırıyı kaldırma (bu mağazaya konmaz).

Eski not:
- Genel **kilometre taşı sistemi** (500, 1000, sonra yenileri tek satırla).
- Akış: o anki saldırı biter → yeni ok çıkmaz → merkezde yazılar → (gerekirse) 2–3
  seçenek → sürpriz → oyun sürer.
- **Açık sorular (kullanıcı):** ne söyleyecek? oyuncu cevap mı seçecek, dokunup mu
  geçecek? sürpriz ne?

## 4. 500 sonrası saldırıların rastgele halleri
Mevcut "haller" yapısı (`"den": 500.0`) üzerine:
- **Ping-Pong:** 2 karşılıklı kenar yerine 4 yön. Duyuru ışıkları/sesleri 2 kenara göre
  mi, kontrol edilmeli.
- **Girdap:** bölüm savaşlarındaki gibi çeşitli; kural: dönüş yönü saldırı boyunca aynı,
  başlangıç kenarı ve adım sayısı rastgele.
- **Aldatmaca:** elle yazılı adımlar yerine aynı mantıkla rastgele üretici (yavaş ok +
  sollayan hızlılar + 2. tur; taraflar, sayılar, yavaş okun hızı rastgele).

## 5. 1000. sn: tebrik + tehdit mesajı
- 3'teki sistemi kullanır. Metin kullanıcıdan.

## 6. Arka plan ızgarası zamanla değişsin
- `izgara_arka_plan.gd`; süreye bağlı kademeler (dalgalanma, nabız, kırılma, renk kayması).
  Renkler temadan.
