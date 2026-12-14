TheShield (Godot 4.7) projesindesin. Önce CLAUDE.md'yi ve docs/superpowers/plans/2026-12-14-uzun-oyun-taslak.md
(madde 2, Bumerang — tüm kararlar orada) dosyalarını oku. `uzun-oyun` dalındasın
(`git branch --show-current` ile doğrula); dal değiştirme, commit atma, push yapma.

Bumerang dört alt adımda yapılıyor: **5a ok döngüsü (bu adım)**, 5b sarı/okunurluk, 5c rüzgar görüntüsü,
5d saldırı tanımı. Bu adımda **yalnızca okun davranışı ve testleri**; saldırı tanımı, yeni çizim, sarı
görünüm değişikliği YOK (5b–5d'nin işi).

## Görev 5a: Bumerang okunun yaşam döngüsü

Mevcut yapı (oku, değiştirmeden önce anla):
- `scriptler/ok.gd`: `oran` 1'den 0'a azalır (`ilerle`), `kalan_sure()`, `siradaki()`, `mesafe()`.
- `scriptler/carpisma.gd`: `ok_kontrol()` → `BLOK` / `KARSI_BLOK` / `VURUS` / yok.
- `scriptler/oyun.gd` ~1325-1375: ok döngüsü; BLOK'ta ok silinir ve `_blok_say()`; VURUS'ta
  çevre kalkanı (`cifte.hakki_kullan()`) varsa yutar, yoksa oyun biter.

Yeni: `Ok`'a bumerang özelliği ve bir durum:
| Durum | Ne olur |
|---|---|
| RUZGARLI | Normal ok gibi gelir (ilk geliş normal hızda). |
| SEKIYOR | Kalkana (ya da çevre kalkanına) çarpınca: silinmez; aynı yönde **dışarı** (oran artar) geri seker, yavaşlayarak geldiği kenara yakın bir orana kadar gider. |
| BEKLIYOR | Orada durur. |
| DONUYOR | Tekrar çekirdeğe gelir, **rüzgarsız**, ilk gelişinden **biraz yavaş** (çarpan sabit). Artık normal ok: kalkana çarpınca silinir. |

Kararlar (kullanıcı):
- **Sekme + bekleme toplam süresi SABİT** (tek sabit, ör. `BUMERANG_DONUS_GECIKMESI`): her cihazda ve kare
  hızında 5d'deki "arkadan gelen hızlı oklar bumerangı sollar" zamanlaması kesin tutmalı. Sekme hareketi
  bu süreye göre hesaplansın (kare hızına bağlı birikim hatası olmasın; delta toplamıyla, bitişte tam değere otur).
- Dönüş **geldiği kenardan** (aynı `yon`, aynı yol).
- **Çekirdeğe değerse** (rüzgarlı ya da dönerken) normal ok gibi: çevre kalkanı yoksa oyun biter.
- **Çevre kalkanı** (25 okta bir kazanılan, `cifte.hakki_kullan()`): rüzgarlı bumerang ona değerse çevre kalkanı
  harcanır ama bumerang **yok olmaz, seker** (kalkana çarpmış gibi SEKIYOR'a geçer). Dönen (rüzgarsız)
  bumerang çevre kalkanına değerse normal ok gibi yutulur.
- **Sayım:** her iki vuruş da ayrı ok sayılır → ilk çarpmada da `_blok_say()` çağrılır (skor, seri, çevre
  kalkanı sayacı 2 kez artar). Kıl payı kuralı her iki vuruşta da normal oktaki gibi.
- SEKIYOR/BEKLIYOR sırasında çarpışma kontrolü yapılmaz.
- Ayna kalkanı (`KARSI_BLOK`) da kalkan gibi davranır (rüzgarlıyı sektirir, döneni siler).
- Mavi ok ve Kıskaç ısırık okları bumerang olmaz.

**En kritik nokta — varış hesabı:** `kalan_sure()` bumerang için doğru olmalı:
RUZGARLI → normal; SEKIYOR/BEKLIYOR → (kalan sekme+bekleme süresi) + (dönüşte kalbe varış süresi);
DONUYOR → yavaş hızla normal hesap. `Ok.siradaki()` ve saldırı akışının "kalan varış" hesapları
(`SaldiriAkisi.kalan_varis` / `saldiri_kalan_varis`, adillik `Saldiri.gereken_gecikme`) bumerangın ikinci
gelişini **saldırı bitmiş sanmamalı**: saldırı, sahnede bekleyen/dönen bumerang varken bitmiş sayılmasın.
Bu sistemi araştır ve gereken yerde düzelt; ne yaptığını raporla.

Ayar sayıları tek yerde (ör. `ok.gd` başında ya da yeni `Bumerang` sabitleri): sekme durma oranı,
dönüş gecikmesi, dönüş yavaşlık çarpanı. Sabit piksel yok, renk sabiti yok, Türkçe adlar.

Testler (`testler/`, önce kırmızı):
- Rüzgarlı bumerang kalkana çarpınca silinmez, SEKIYOR → BEKLIYOR → DONUYOR sırasıyla geçer.
- Sekme+bekleme toplamı farklı delta dizilerinde (60 fps, 30 fps, düzensiz) aynı sabite eşit.
- Dönen bumerang ilkinden yavaş ve kalkana çarpınca silinir.
- İki vuruş = 2 `_blok_say` (skor +2).
- Çevre kalkanı: rüzgarlı bumerangı sektirir (halka harcanır, ok yaşar); dönen bumerangı yutar.
- Kalkan yokken çekirdeğe değerse oyun biter.
- `kalan_sure()` her durumda doğru; `siradaki()` duran bumerangı, ondan önce varacak normal oka göre doğru sıralar.
- Mevcut testler aynen geçer.

Doğrulama (godot = `C:\Users\tunak\Downloads\Godot_v4.7.2-stable_win64.exe\Godot_v4.7.2-stable_win64_console.exe`):
- Çalışırken ilgili testler: `"<godot>" --headless --path . --script res://testler/calistir.gd -- <test_dosyalari>`
- Sonda bir kez: tam koşu → `TUMU GECTI`; `duman_oyun.gd` → `DUMAN GECTI`; `duman_durum.gd` → `DUMAN DURUM GECTI`.

Bitince: kısa özet, `docs/PLAN.md` → "İlerleme"ye bir satır. Saldırı henüz yok, oyunda görünmeyecek;
bunu raporda belirt.
