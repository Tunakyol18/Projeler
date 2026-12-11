"""`analiz.json` (sürüm 1, 2 ve 3) şeması: doğrulama ve yazma.

Sürüm 2 (1b): bölümlerde `kume` (müzikal olarak aynı bölümler aynı numara) ve
şarkıda `vurgular` (ızgaraya oturtulmuş perkusif/melodik tepeler). Sürüm 1 hâlâ
geçerlidir (eski dosyalar okunabilsin).

Sürüm 3 (uzun notalar): şarkıda `uzunlar` — harmonik sinyalde süren, ¼ ızgaraya
oturmuş ses bölgeleri (`bas`, `bit`, `guc`); B aşamasında isteğe bağlı `egim`
(-1/0/1: uzun notanın perde eğimi). Sürüm 1 ve 2 hâlâ geçerlidir.

Tasarım: docs/superpowers/specs/2026-12-11-ritim-modu-design.md §7.1, §7.2.1.
"""

import json

# All-In-One'ın etiket kümesi; başka modelin etiketleri bu kümeye eşlenir.
ETIKETLER = {
    "intro", "verse", "chorus", "bridge", "inst", "solo", "break", "outro", "start", "end",
}

# Zaman karşılaştırmalarında yuvarlama payı (saniye).
TOLERANS = 0.001
# Son bölümün bitişi şarkı süresine bu kadar yakın olmalı (saniye).
SON_TOLERANS = 0.5
# Enerji uzunluğu `sure / adim`dan bu kadar sapabilir (örnek sayısı).
ENERJI_TOLERANS = 2
# Vurgu türleri (sürüm 2).
VURGU_TURLERI = {"perkusif", "melodik"}


def _sayi(deger) -> bool:
    """Sonlu bir sayı mı (bool hariç)?"""
    return isinstance(deger, (int, float)) and not isinstance(deger, bool) and deger == deger


def dogrula(analiz: dict) -> list[str]:
    """Şemaya uymayan her şey için bir hata metni döndürür (boş liste = geçerli)."""
    hatalar: list[str] = []
    if not isinstance(analiz, dict):
        return ["analiz bir sözlük değil"]

    surum = analiz.get("surum")
    if surum not in (1, 2, 3):
        hatalar.append(f"surum 1, 2 veya 3 olmalı, {analiz.get('surum')!r} bulundu")

    sure = analiz.get("sure")
    if not _sayi(sure) or sure <= 0:
        hatalar.append(f"sure > 0 olmalı, {sure!r} bulundu")
        return hatalar  # süre olmadan diğer denetimler anlamsız

    bpm = analiz.get("bpm")
    if not _sayi(bpm) or bpm <= 0:
        hatalar.append(f"bpm > 0 olmalı, {bpm!r} bulundu")

    # --- vuruşlar ---
    vuruslar = analiz.get("vuruslar")
    if not isinstance(vuruslar, list) or not vuruslar:
        hatalar.append("vuruslar boş olmayan bir liste olmalı")
        vuruslar = []
    else:
        onceki = None
        for i, t in enumerate(vuruslar):
            if not _sayi(t):
                hatalar.append(f"vuruslar[{i}] sayı değil: {t!r}")
                continue
            if t < 0 or t > sure + TOLERANS:
                hatalar.append(f"vuruslar[{i}] = {t} aralık dışında (0..{sure})")
            if onceki is not None and t <= onceki:
                hatalar.append(f"vuruslar artan değil: vuruslar[{i}] = {t} ≤ {onceki}")
            onceki = t

    # --- ölçü başları: vuruşların alt kümesi (±1 ms) ---
    olcu_baslari = analiz.get("olcu_baslari")
    if not isinstance(olcu_baslari, list):
        hatalar.append("olcu_baslari bir liste olmalı")
    else:
        for i, t in enumerate(olcu_baslari):
            if not _sayi(t):
                hatalar.append(f"olcu_baslari[{i}] sayı değil: {t!r}")
                continue
            if not any(abs(t - v) <= TOLERANS for v in vuruslar if _sayi(v)):
                hatalar.append(f"olcu_baslari[{i}] = {t} bir vuruş değil (vuruslar alt kümesi olmalı)")
        if len(olcu_baslari) > 1 and any(
            b <= a for a, b in zip(olcu_baslari, olcu_baslari[1:]) if _sayi(a) and _sayi(b)
        ):
            hatalar.append("olcu_baslari artan değil")

    # --- bölümler ---
    bolumler = analiz.get("bolumler")
    if not isinstance(bolumler, list) or not bolumler:
        hatalar.append("bolumler boş olmayan bir liste olmalı")
    else:
        onceki_bit = None
        for i, bolum in enumerate(bolumler):
            if not isinstance(bolum, dict):
                hatalar.append(f"bolumler[{i}] sözlük değil")
                continue
            bas, bit, etiket = bolum.get("bas"), bolum.get("bit"), bolum.get("etiket")
            if not (_sayi(bas) and _sayi(bit)):
                hatalar.append(f"bolumler[{i}] bas/bit sayı olmalı")
                continue
            if bit <= bas:
                hatalar.append(f"bolumler[{i}] bit ({bit}) > bas ({bas}) olmalı")
            if etiket not in ETIKETLER:
                hatalar.append(f"bolumler[{i}] etiket {etiket!r} bilinmiyor (ETIKETLER içinde değil)")
            if surum >= 2:
                kume = bolum.get("kume")
                if not isinstance(kume, int) or isinstance(kume, bool) or kume < 0:
                    hatalar.append(
                        f"bolumler[{i}] kume 0 veya daha büyük tamsayı olmalı, {kume!r} bulundu"
                    )
            if i == 0:
                if vuruslar and _sayi(vuruslar[0]) and bas > vuruslar[0] + TOLERANS:
                    hatalar.append(f"ilk bölüm ilk vuruştan sonra başlıyor ({bas} > {vuruslar[0]})")
            else:
                if onceki_bit is not None and abs(bas - onceki_bit) > TOLERANS:
                    hatalar.append(
                        f"bolumler[{i}] başlangıcı ({bas}) önceki bitişe ({onceki_bit}) eşit değil: boşluk/örtüşme"
                    )
            onceki_bit = bit
        if _sayi(onceki_bit) and abs(onceki_bit - sure) > SON_TOLERANS:
            hatalar.append(f"son bölüm {onceki_bit}'de bitiyor, şarkı süresi {sure} (fark ≤ {SON_TOLERANS} olmalı)")

    # --- enerji ---
    enerji = analiz.get("enerji")
    if not isinstance(enerji, dict):
        hatalar.append("enerji bir sözlük olmalı")
    else:
        adim = enerji.get("adim")
        degerler = enerji.get("degerler")
        if not _sayi(adim) or adim <= 0:
            hatalar.append(f"enerji.adim > 0 olmalı, {adim!r} bulundu")
        if not isinstance(degerler, list):
            hatalar.append("enerji.degerler bir liste olmalı")
        else:
            for i, d in enumerate(degerler):
                if not _sayi(d) or not 0.0 <= d <= 1.0:
                    hatalar.append(f"enerji.degerler[{i}] = {d!r} 0..1 aralığında değil")
                    break
            if _sayi(adim) and adim > 0:
                beklenen = sure / adim
                if abs(len(degerler) - beklenen) > ENERJI_TOLERANS:
                    hatalar.append(
                        f"enerji.degerler uzunluğu {len(degerler)}, beklenen ≈ {beklenen:.0f} "
                        f"(sure/adim, ±{ENERJI_TOLERANS})"
                    )

    # --- vurgular (sürüm 2 ve sonrası) ---
    if surum >= 2:
        vurgular = analiz.get("vurgular")
        if not isinstance(vurgular, list):
            hatalar.append("vurgular bir liste olmalı (sürüm 2)")
        else:
            onceki_t = None
            for i, vurgu in enumerate(vurgular):
                if not isinstance(vurgu, dict):
                    hatalar.append(f"vurgular[{i}] sözlük değil")
                    continue
                t, guc, tur = vurgu.get("t"), vurgu.get("guc"), vurgu.get("tur")
                if not _sayi(t):
                    hatalar.append(f"vurgular[{i}] t sayı olmalı, {t!r} bulundu")
                else:
                    if t < 0 or t > sure + TOLERANS:
                        hatalar.append(f"vurgular[{i}] t = {t} aralık dışında (0..{sure})")
                    if onceki_t is not None and t < onceki_t:
                        hatalar.append(f"vurgular zamana göre artan değil: vurgular[{i}] = {t} < {onceki_t}")
                    onceki_t = t
                if not _sayi(guc) or not 0.0 <= guc <= 1.0:
                    hatalar.append(f"vurgular[{i}] guc 0..1 aralığında olmalı, {guc!r} bulundu")
                if tur not in VURGU_TURLERI:
                    hatalar.append(
                        f"vurgular[{i}] tur {tur!r} bilinmiyor (perkusif|melodik olmalı)"
                    )

    # --- uzun notalar (sürüm 3) ---
    if surum >= 3:
        uzunlar = analiz.get("uzunlar")
        if not isinstance(uzunlar, list):
            hatalar.append("uzunlar bir liste olmalı (sürüm 3)")
        else:
            onceki_bas = None
            for i, uzun in enumerate(uzunlar):
                if not isinstance(uzun, dict):
                    hatalar.append(f"uzunlar[{i}] sözlük değil")
                    continue
                bas, bit, guc = uzun.get("bas"), uzun.get("bit"), uzun.get("guc")
                if not (_sayi(bas) and _sayi(bit)):
                    hatalar.append(f"uzunlar[{i}] bas/bit sayı olmalı")
                    continue
                if bas < 0 or bit > sure + TOLERANS:
                    hatalar.append(f"uzunlar[{i}] aralık dışında (0 ≤ bas, bit ≤ {sure})")
                if bit <= bas:
                    hatalar.append(f"uzunlar[{i}] bit ({bit}) > bas ({bas}) olmalı")
                if onceki_bas is not None and bas < onceki_bas:
                    hatalar.append(f"uzunlar bas artan değil: uzunlar[{i}] = {bas} < {onceki_bas}")
                onceki_bas = bas
                if not _sayi(guc) or not 0.0 <= guc <= 1.0:
                    hatalar.append(f"uzunlar[{i}] guc 0..1 aralığında olmalı, {guc!r} bulundu")
                # `egim` isteğe bağlıdır (eski sürüm 3 dosyaları); varsa -1, 0 veya 1 olmalı.
                egim = uzun.get("egim", 0)
                if not isinstance(egim, int) or isinstance(egim, bool) or egim not in (-1, 0, 1):
                    hatalar.append(
                        f"uzunlar[{i}] egim -1, 0 veya 1 olmalı, {egim!r} bulundu"
                    )

    return hatalar


def yaz(analiz: dict, yol: str) -> None:
    """Analizi UTF-8, okunaklı (2 boşluk girinti) JSON olarak yazar."""
    with open(yol, "w", encoding="utf-8", newline="\n") as dosya:
        json.dump(analiz, dosya, ensure_ascii=False, indent=2)
        dosya.write("\n")
