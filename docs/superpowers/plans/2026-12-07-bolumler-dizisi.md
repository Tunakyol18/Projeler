# Bölümler dizisi ve saldırı sayfası — uygulama planı

> **For agentic workers:** REQUIRED SUB-SKILL: superpowers:executing-plans (kullanıcı satır içi uygulamayı
> seçti: "Sen"). Adımlar `- [ ]` ile izlenir.

**Goal:** Bölümler ekranını kaydırmalı saldırı dizisi + kademe seçilen saldırı sayfası yapmak; saldırı ve
kademeleri ana oyunda görüldükçe açmak; bölümde kutuda "–" göstermek.

**Architecture:** `Kayit` görülen saldırı/kademeleri tutar; `oyun.gd` saldırı/kademe başlayınca kaydeder.
`BolumlerEkrani` baştan yazılır: kodla kurulan iki görünüm (dizi, sayfa). Dizi kartları `SaldiriGorseli`;
kayma `_kayma` (ondalık odak) tween'iyle. Dokunma/kaydırmayı ekran kendi `_input`'unda yakalar (butonlar
dokunuşu yutmasın, oyunun algılayıcısıyla çift sayılmasın); ok tuşları `oyun._yon_girdisi`'nden gelir.

**Tech Stack:** Godot 4.7 GDScript; testler `testler/calistir.gd`, dumanlar `duman_durum.gd`/`duman_oyun.gd`.

**Spec:** `docs/PLAN.md` §20.

## Global Constraints
- Sabit piksel yok: ölçüler kısa kenar S'ye oranla (§20.3 sayıları).
- Renkler yalnızca `Tema`'dan; metinler `tr()` (TR+EN); görseller `_draw()`.
- Türkçe adlar/yorumlar; commit yalnızca kullanıcı isteyince; tablet en sonda bir kez.
- Tema'ya bağlı betikler testlerde yolla yüklenir (sınıf adıyla değil).

## Review Focus
1. Eski kayıt (`[bolumler]` yok) → hiçbir şey açık değil, çökmez.
2. Bozuk kayıt değeri (`gorulen` sözlük değil / değer 9) → yok sayılır ya da 1–4'e kırpılır.
3. Sayfa açıkken kaydırma/ok tuşu diziyi oynatmaz.
4. Bitiş/pause → "Bölümler" o saldırının sayfasını açar; geri tuşu sayfa → dizi → ana menü.
5. Ekran döner/boyut değişir (dizi ve sayfa yeniden yerleşir, odak korunur).

---

### Task 1: Görülen saldırılar, sıra, Fırtına 30 sn
**Files:** `autoload/kayit.gd`, `scriptler/saldirilar.gd`, `scriptler/oyun.gd`; Test: `testler/test_kayit.gd`,
`testler/test_saldiri.gd`.
**Produces:** `Kayit.gorulen: Dictionary`, `saldiri_gordu(ad: String, kademe: int) -> bool`,
`saldiri_acik(ad) -> bool`, `kademe_acik(ad, kademe: int) -> bool` (kademe 1–4); `Saldirilar.SIRA`.
- [ ] Testler: `test_saldiri_gordu_yukseltir` (1→true, 1 tekrar→false, 3→true, 2→false, gorulen 3; kademe_acik
  1..3 true, 4 false), `test_gorulen_kaydet_yukle`, `test_bozuk_gorulen` (dosyada `gorulen = 5` ve
  `{"YAGMUR": 9, 3: 1}` → yükleme çökmez, YAGMUR 4'e kırpılır, sayı anahtar atlanır); test_saldiri:
  `test_sira_her_saldiriyi_bir_kez_icerir`; 90. sn havuz testi Fırtına 30'a göre (`adlar(30)` Fırtına içerir).
  → KALDI.
- [ ] Uygula; `oyun.gd`: ana oyunda saldırı başlayınca `Kayit.saldiri_gordu(ad, HizOku.kademe_bul(gecen_sure))`,
  `_kademe_basladi`'da `Kayit.saldiri_gordu(bolum_adi, kademe + 1)`. → GECTI.

### Task 2: Bölümde kutuda "–"
**Files:** `arayuz/skor_kutusu.gd`, `arayuz/hud.gd`, `scriptler/oyun.gd`; Test: `testler/test_skor_kutusu.gd`,
`testler/duman_durum.gd` (`_bolumde_kutu_bolum_adi`).
**Produces:** `SkorKutusu.bolumde_goster()`, `Hud.bolumde_goster()`; `bolum_etiketi`, `bolum_goster`,
`_bolum_yazisi` kalkar.
- [ ] Test `test_bolumde_tire`: `bolumde_goster()` → iki etiket "–", görünür; `skor_goster(3, 5)` → "5"/"3".
  Duman: bölümde iki etiket "–". → KALDI. Uygula → GECTI.

### Task 3: Saldırı dizisi
**Files:** Rewrite `arayuz/bolumler_ekrani.gd` + `.tscn` (yalnızca kök); `arayuz/saldiri_gorseli.gd`
(`kilitli`, `yakinda`); Create `arayuz/kilit_simgesi.gd`; `scriptler/oyun.gd`; `ceviri/metinler.csv`
(`YAKINDA`, `KILITLI_IPUCU`, `KADEME_IPUCU`); Test: Create `testler/test_bolumler_ekrani.gd`; duman.
**Produces:** `BolumlerEkrani`: sinyaller `bolum_secildi(ad, kademe)`, `ana_menu_istendi`;
`goster(odak_ad := "")`, `gizle()`, `yerlesimi_uygula(ekran)`, `kaydir(adim: int)`, `dokun(konum: Vector2)`,
`geri() -> bool`, `odak: int`, `sayfa_acik: bool`, static `kart_adlari() -> Array` (SIRA + 3 × "YAKINDA"),
`ana_menu_butonu`.
- [ ] Test (yolla): `kart_adlari` = SIRA + 3 YAKINDA; `odak_sinirla(-1, n) == 0`, `(n, n) == n-1`.
  Duman `_bolumler_dizisi`: aç → odak 0 (YAGMUR); `kaydir(1)` → 1; ilk kartta `kaydir(-1)` kalır; kilitli
  kartta `dokun(merkez)` sayfa açmaz; açık kartta açar; YAKINDA kartında açmaz; `_yon_girdisi(SOL)` odak +1;
  geri tuşu dizide ana menüye. → KALDI. Uygula (§20.3 ölçüleri) → GECTI.

### Task 4: Saldırı sayfası, tuşlar, dönüşler
**Files:** `arayuz/bolumler_ekrani.gd`, `scriptler/oyun.gd`; duman_durum (eski `kademe_butonu`, `liste`,
`sutun` kullanımları).
**Produces:** `BolumlerEkrani.kademe_butonu(kademe: int) -> Button` (sayfadaki), `geri_butonu`.
- [ ] Duman: sayfada görülmemiş kademe butonu `disabled`; açık kademe → bölüm başlar; sayfada `kaydir`
  odak değiştirmez; geri tuşu sayfa → dizi (odak aynı) → ana menü; bölümde pause → Menü → o saldırının
  sayfası. → KALDI. Uygula → GECTI.
- [ ] Tam koşu, iki duman, APK, tablet; PLAN §20.6; kullanıcıya nasıl test edeceğini söyle.
