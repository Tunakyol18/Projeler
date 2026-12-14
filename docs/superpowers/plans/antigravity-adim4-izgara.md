TheShield (Godot 4.7) projesindesin. Önce CLAUDE.md'yi ve docs/superpowers/plans/2026-12-14-uzun-oyun-taslak.md
(madde 6) dosyasını oku. Yalnızca **madde 6'yı** yapacaksın. `uzun-oyun` dalındasın
(`git branch --show-current` ile doğrula); dal değiştirme, commit atma, push yapma.

## Görev: Arka plandaki ızgara oyun ilerledikçe değişsin

Kod: `scriptler/izgara_arka_plan.gd` (206 satır, `_draw()` ile çiziliyor). Zaten var olanlar:
katmanlı halkalar (`EN_YUKSEK_KATMAN` 3), blok dalgası (`dalga_baslat`), çöküş (`cokus_baslat`),
halka nabzı. Bunların üstüne **sonsuz modda oyun saniyesine bağlı kademeler** eklenecek.

Kademeler (öneri; sayıları dosyanın başındaki sabitlerde topla, ince ayar kolay olsun):
| Saniye | Izgaraya olan |
|---|---|
| < 100 | Bugünkü hâl, değişiklik yok |
| 100+ | Izgara çizgileri hafifçe **dalgalanır** (merkezden dışa yavaş sinüs kayması, çok az genlik) |
| 250+ | Dalgalanmaya ek, ızgara oyunun temposuyla **nabız** atar (parlaklık hafifçe artıp azalır) |
| 500+ | Izgarada yer yer **kırılmalar/kaymalar** (kısa süreli, rastgele bir hücre bloğu kayar ya da titrer) |
| 1000+ | Izgara rengi temanın iki rengi arasında yavaşça **kayar** (ör. "izgara" ↔ "uyari" ya da "vurgu") |

**Kullanıcı şartları (önemli):**
- **Geri alınabilir olsun:** dosyanın başında tek bir `IZGARA_KADEMELERI_ACIK := true` sabiti ve bir
  `IZGARA_ETKI_GUCU := 1.0` çarpanı olsun. `false` / `0.0` yapınca ızgara tam olarak bugünkü hâline döner
  (bunu bir testle garanti et). Kademe kodu mevcut çizimi değiştirmesin, üstüne eklensin.
- **Göz yormasın:** hiçbir etki yanıp sönme/flaş/hızlı titreme olmasın; değişimler yavaş (≥1 sn'lik
  geçişler), düşük saydamlık. 500+ "kırılma"yı titreme olarak değil, yavaş ve nadir bir kayma olarak yap.
- İleride ızgara yerine **çekirdeğin atışı** değiştirilebilir; bu yüzden kademe hesabını (saniye → kademe)
  ızgaradan ayrı, küçük bir fonksiyon olarak yaz ki başka görseller de kullanabilsin.

Kurallar:
- **Oyunu zorlaştırmamalı ve okları okumayı bozmamalı.** Etkiler hep düşük genlikli/saydam kalsın; kalkan
  ve çekirdek çevresinde (kalkan yarıçapının içi) etki olmasın ya da çok zayıf olsun.
- Renkler yalnızca `Tema.renk(...)`'ten; yeni renk sabiti yok. Tema yeni anahtar gerektiriyorsa
  `Tema.TEMALAR`'daki **tüm** temalara ekle (`test_tema` denetler).
- Sabit piksel yok: genlikler kısa kenara oranla.
- Yalnızca sonsuz modda. Bölümler, öğretici ve menü arka planı değişmesin (ızgara menüde de kullanılıyorsa
  kontrol et).
- Performans: tablet (Poco Pad) ve telefonda akıcı kalmalı. Izgara her karede yeniden çiziliyorsa
  maliyeti artırma; gerekirse çizgi başına az nokta, kademe yokken ek hesap yapma.
- Oyun saniyesini ızgaraya nasıl ilettiğine dikkat: `oyun.gd` zaten `ayarla()`/`dalga_baslat()` çağırıyor;
  benzer bir `kademe_ayarla(saniye)` ya da `sure_ayarla(t)` ekle, ölünce/yeniden başlayınca sıfırlansın.
- Adlar ve yorumlar Türkçe.

Testler (`testler/`, önce kırmızı):
- Saniyeye göre doğru kademe seçiliyor (99 → 0, 100 → 1, 250 → 2, 500 → 3, 1000 → 4).
- Kademe 0'da çizim davranışı bugünküyle aynı (ek etki parametreleri sıfır).
- Bölüm modunda ve yeniden başlatmada kademe 0'a dönüyor.
- Renk kayması yalnızca tema renklerinden üretiliyor.

Doğrulama (godot = `C:\Users\tunak\Downloads\Godot_v4.7.2-stable_win64.exe\Godot_v4.7.2-stable_win64_console.exe`):
- Çalışırken ilgili testler: `"<godot>" --headless --path . --script res://testler/calistir.gd -- <test_dosyalari>`
- Sonda bir kez: tam koşu → `TUMU GECTI`; `duman_oyun.gd` → `DUMAN GECTI`; `duman_durum.gd` → `DUMAN DURUM GECTI`.

Bitince: kısa özet, `docs/PLAN.md` → "İlerleme"ye bir satır, kullanıcının nasıl test edeceği
(kademeleri hızlı görmek için geçici olarak hangi sabiti değiştireceğini söyle).
