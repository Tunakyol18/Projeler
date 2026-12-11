Merhaba. TheShield projesinde (Godot 4.7, `C:\Users\tunak\Projeler`) bir uygulama işi vereceğim. Planı ve
tasarımı Claude yazdı; sen kodu yazıp testleri çalıştıracaksın, sonunda Claude değişikliği inceleyecek.
Her yanıtın Türkçe olsun.

## 0. Hazırlık
1. Çalışma ağacında commitlenmemiş değişiklik var mı bak (`git status`). Varsa dokunma, bana listele ve devam et.
2. Plan dosyalarını uzak daldan al (dal değiştirmeden yalnızca bu iki dosya):
   ```
   git fetch origin claude/compassionate-meitner-n0poae
   git checkout FETCH_HEAD -- docs/superpowers/specs/2026-12-11-ogreticiler-design.md docs/superpowers/plans/2026-12-11-ogreticiler.md
   ```
   (Dosyalar zaten varsa bu adımı atla.)
3. Sırayla oku: `AGENTS.md`, `CLAUDE.md`, `docs/PLAN.md` §25, §26, §31 ve §5.3, sonra **tasarım**
   `docs/superpowers/specs/2026-12-11-ogreticiler-design.md`, sonra **plan**
   `docs/superpowers/plans/2026-12-11-ogreticiler.md`.

## 1. İş (özet — ayrıntı plandadır)
- "Kademe Atla" butonu tamamen kalkar.
- Tüm öğretici metinleri daha resmî, daha açık, daha kısa cümlelerle yeniden yazılır (metinler tasarımın §4
  tablolarında hazır; birebir kullan).
- Öğretici kartları artık süreyle kapanmaz; altında "Geç" / "Skip" tuşu olur.
- İlk ana oyunda, oklar başlamadan önce 3 sayfalık **Temel öğretici** (kalbi koru → dört yöne kaydırma denemesi →
  önce parlayan oku karşıla → hayalet gösterim → "Sıra sende!").

## 2. Nasıl çalışacaksın
- `.agents/skills/executing-plans` becerisini uygula. Planı **Görev 1'den 6'ya sırayla** yap; her adımın
  "Beklenen" satırını gerçek çıktıyla karşılaştır. **Test önce:** testi yaz → kaldığını gör → uygula → geçtiğini gör.
- Bir görev bitince 3-5 satırlık ara rapor yaz ve **onay beklemeden sonraki göreve geç**. Yalnızca gerçekten
  takılırsan (aynı hata 3 denemede çözülmüyorsa ya da bir zevk kararı gerekiyorsa) dur ve sor.
- Plan bir yerde koda uymuyorsa en küçük makul çözümü seç, devam et, rapora "(uygulayıcı)" diye yaz.
- Hata ayıklarken `.agents/skills/systematic-debugging` becerisini kullan; tahminle kod değiştirme.
- Kurallar (AGENTS.md): sabit piksel yok (kısa kenar oranı), renk yalnızca `Tema.renk(...)`, ekrandaki her metin
  `tr()` + `ceviri/metinler.csv` (TR + EN), PNG yok, Türkçe adlar/yorumlar, LF satır sonu, sayılar dosya başında `const`.
- Duman testi çıktısını her zaman `grep -E "^\s+-|DUMAN|SCRIPT ERROR"` ile oku.
- **Commit, push, merge, rebase YAPMA.** Değişiklikler çalışma ağacında kalsın; Claude inceleyecek.

## 3. Bitince (son rapor)
Şunları tek mesajda ver:
1. Görev görev ne yaptın (değişen dosyalar listesi ile).
2. Tam koşu çıktılarının son satırları: `calistir.gd` (`TUMU GECTI` + test sayısı), `duman_oyun.gd`, `duman_durum.gd`;
   SCRIPT ERROR olup olmadığı.
3. "(uygulayıcı)" kararların ve planda atladığın/uymayan her şey, nedeniyle.
4. Ekran görüntülerinin yolları (`build/ogretici_goruntuler/`).
5. APK tablete yüklendi mi.
6. `git status` ve `git diff --stat` çıktısı.
