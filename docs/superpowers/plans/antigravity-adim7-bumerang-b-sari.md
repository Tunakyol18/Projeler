TheShield (Godot 4.7) projesindesin. Önce CLAUDE.md'yi ve docs/superpowers/plans/2026-12-14-uzun-oyun-taslak.md
(madde 2, Bumerang) dosyalarını oku. `uzun-oyun` dalındasın (`git branch --show-current` ile doğrula);
dal değiştirme, commit atma, push yapma.

Bumerang alt adımları: 5a ok döngüsü (**bitti**, `scriptler/bumerang.gd`, `ok.gd`, `testler/test_bumerang.gd`),
**5b sarı/okunurluk (bu adım)**, 5c rüzgar görüntüsü, 5d saldırı tanımı. Saldırı tanımı ve rüzgar çizimi YOK.

## Görev 5b: "Sıradaki ok" rengi (sarı) bumerangla doğru ve okunur çalışsın

Mevcut yapı:
- `Ok.siradaki(oklar)` (ok.gd): kalbe ilk varacak ok; Aldatmaca'da `yalanci` ok varsa sarı ona gider.
- `oyun.gd` → `_siradaki_oku_isaretle()` (~1624): `ok.siradaki_mi` atar; `Ok.renk_anahtari()` sıradaki oku
  `"siradaki_ok_<kademe>"` tema rengiyle çizer (oyunda "sarı" denen işaret bu).

Kullanıcı kararları:
1. **Yalancı sarı bumerangda kalır** (Aldatmaca gibi): bumerang saldırısında sarı, yoldaki/bekleyen
   bumeranga gider; onu sollayıp önce varacak hızlı düz oklar beyaz kalır. Yalan yalnızca bumerang
   saldırısının kendi oklarını kapsar (Aldatmaca'daki `aldatmaca` bayrağı mantığı); başka bir saldırının
   oku önce varacaksa sarı dürüst olur. Bunu `Ok`'ta bumerang için bir bayrakla (ör. mevcut `yalanci`/`aldatmaca`
   yeniden kullanılabiliyorsa onları, değilse yeni bir bayrak) yap; 5d saldırı tanımı bu bayrağı açacak
   (`"yalanci_sari": true` benzeri, `Saldiri.ac()` içinde bumerang adımlarına uygulanacak şekilde hazırla).
2. **Bekleyen bumeranglar soluk sarı:** BEKLIYOR (ve SEKIYOR) durumundaki bumeranglar sıradaki rengini
   **soluk** (düşük saydamlık / düşük nabız) taşır — "4 sarı" görüntüsü kabul edildi ve saldırının kimliği.
   Hareket eden sıradaki ok **tam parlak**. Yani aynı anda: 1 tam parlak + birkaç soluk sarı olabilir.
   Soluk hâl de tema renginden türetilir (aynı anahtar, düşük alfa); yeni renk sabiti yazma.
3. Dönen (DONUYOR, rüzgarsız) bumerang normal ok gibi sıralanır (yalancı kuralı saldırı bitene dek sürer).

Dikkat:
- Mevcut Aldatmaca ve normal sarı davranışı **değişmemeli** (mevcut testler aynen geçmeli).
- `_siradaki_oku_isaretle` her karede çalışıyor; ek maliyet küçük olsun (ok başına sabit iş).
- Ayar sayıları (soluk alfa vb.) `bumerang.gd`'de.

Testler (`testler/test_bumerang.gd` ya da ilgili test dosyası, önce kırmızı):
- Bumerang yalancı iken: daha önce varacak hızlı düz ok varken sarı bumerangda.
- Başka saldırının oku önce varacaksa sarı dürüst (o okta).
- Bekleyen bumeranglar "soluk sıradaki" hâlinde, hareket eden sıradaki ok tam hâlde; ikisi aynı anda olabilir.
- Yalancı bayrağı kapalı bumerangda sarı normal (önce varacak okta).
- Aldatmaca ve mevcut sarı testleri aynen geçer.

Doğrulama (godot = `C:\Users\tunak\Downloads\Godot_v4.7.2-stable_win64.exe\Godot_v4.7.2-stable_win64_console.exe`):
- Çalışırken: `"<godot>" --headless --path . --script res://testler/calistir.gd -- test_bumerang test_ok`
- Sonda bir kez: tam koşu → `TUMU GECTI`; `duman_oyun.gd` → `DUMAN GECTI`; `duman_durum.gd` → `DUMAN DURUM GECTI`.
  (Duman testlerini paralel değil **sırayla** çalıştır.)

Bitince: kısa özet, `docs/PLAN.md` → "İlerleme"ye bir satır. Oyunda henüz görünmez (saldırı 5d'de).
