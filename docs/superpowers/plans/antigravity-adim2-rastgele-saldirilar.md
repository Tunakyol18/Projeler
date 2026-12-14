TheShield (Godot 4.7) projesindesin. Önce CLAUDE.md ve docs/superpowers/plans/2026-12-14-uzun-oyun-taslak.md
(madde 4) dosyalarını oku. Yalnızca **madde 4'ü** yapacaksın. `uzun-oyun` dalındasın
(`git branch --show-current` ile doğrula); dal değiştirme, commit atma, push yapma.

## Görev: Sonsuz modda 500. saniyeden sonra Ping-Pong, Girdap, Aldatmaca daha çeşitli gelsin

Şu an sonsuz modda (`scriptler/saldirilar.gd` → `LISTE`) bu üç saldırı hep aynı kalıpla geliyor.
**Bölümler modunda bu çeşitlilik zaten var**, yeniden yazma, onu kullan:
- `scriptler/bolum_tablolari.gd`: `_pingpong("dort", ...)`, `_girdap(n, carpan, sure, "sag"|"sol"|"karisik"|"zikzak")`,
  `_aldatmaca(...)` üreticileri ve kademe tabloları (satır ~110-190).
- `scriptler/saldiri.gd` → `ac()`: `"kenar": "dort"` alanı her adımı dört kenardan rastgele seçtirir.
- `Saldiri.hal()`: `"haller": [{ "den": sn, ...alanlar }]` ile saniyeye göre tanım değişir.

İstenen (kullanıcı kararları):
1. **Ping-Pong:** 500'den sonra 2 karşılıklı kenar yerine **4 yönden**. Duyuru ışıkları/ping-pong sesleri
   4 yönde doğru çalışmalı (bölüm modunda nasıl çalışıyorsa öyle).
2. **Girdap:** 500'den sonra bölüm savaşlarındaki gibi çeşitli. **Şart: bir girdap saldırısı boyunca dönüş
   yönü değişmez** (saat yönü ya da tersi, saldırı başında rastgele). Bu yüzden "karisik" ve "zikzak"
   türleri yön değiştiriyorsa sonsuz modda **kullanma** ya da yön koruyan bir türe uyarla; ne yaptığını
   raporda açıkla. Başlangıç kenarı ve adım sayısı rastgele.
3. **Aldatmaca:** 500'den sonra aynı mantık (yavaş ok + onu sollayan hızlılar + 2. tur), ama her
   gelişinde farklı (taraflar, hızlı ok sayısı, yavaş okun hızı rastgele).

Önemli: çeşitlilik **her saldırı gelişinde yeniden** seçilmeli (her oyunda/her seferde aynı varyant değil).
`haller` statik sözlük olduğundan bu yetmeyebilir: gerekirse saldırı seçildiği anda (ör. `SaldiriAkisi.saldiri_kur`
ya da `Saldiri.sec`) bir "varyant üretici" çağıran küçük bir alan ekle (ör. `"cesitli_den": 500.0`).
Bölüm modunun davranışını **değiştirme**.

Zorluk: sonsuz moddaki 500. sn temposuna uygun, bölüm tablolarının orta kademeleri civarı başla;
ayar sayılarını tek yerde topla (saldirilar.gd ya da bolum_tablolari.gd'deki sabitler).

Kurallar: sabit piksel yok, renk sabiti yok, adlar/yorumlar Türkçe, yeni metin yoksa çeviriye dokunma.

Testler (`testler/`, TDD: önce kırmızı):
- t < 500: üç saldırı bugünkü gibi (mevcut testler bozulmamalı).
- t ≥ 500: Ping-Pong oklarında 4 kenarın hepsi görülebiliyor (çok tohumla).
- t ≥ 500: Girdap'ın her saldırısında ardışık kenar farkı hep aynı yönde (+1 ya da hep −1).
- t ≥ 500: Aldatmaca'nın iki farklı tohumda farklı adımlar üretmesi; her varyantta en az bir yavaş
  (süre > 1) ok ve onu sollayan hızlı oklar.
- Bölüm modu testleri aynen geçmeli.

Doğrulama (godot = `C:\Users\tunak\Downloads\Godot_v4.7.2-stable_win64.exe\Godot_v4.7.2-stable_win64_console.exe`):
- Çalışırken ilgili testler: `"<godot>" --headless --path . --script res://testler/calistir.gd -- <test_dosyalari>`
- Sonda bir kez: tam koşu → `TUMU GECTI`; `--script res://testler/duman_oyun.gd` → `DUMAN GECTI`.

Bitince: kısa özet, `docs/PLAN.md` → "İlerleme"ye bir satır, kullanıcının nasıl test edeceği
(500'e gelmek uzun sürer: varsa deneme/hile kısayolunu söyle, yoksa nasıl ulaşılacağını öner).
