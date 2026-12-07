# TheShield'i iPhone'da oynamak (web sürümü)

Oyun, web sürümü olarak GitHub Pages'te yayınlanır. iPhone'da Safari'den açılır ve ana ekrana
eklenince uygulama gibi, tam ekran çalışır. Mac, Apple geliştirici hesabı ya da ücret gerekmez.

**Adres (kurulumdan sonra):** https://tunakyol18.github.io/theshield-web/

> Not: Repo herkese açıktır; linki bilen herkes oynayabilir. Play Store zamanı gelince repoyu
> silebilir ya da gizleyebilirsin.

Claude'un yaptıkları (hazır):
- Godot'ya Web şablonları kuruldu, projeye "Web" dışa aktarma ayarı eklendi (tek iş parçacıklı,
  uygulama gibi açılan PWA modu).
- Oyun `build/web/` klasörüne dışa aktarıldı, bilgisayarda denendi.
- `build/web/` içinde gönderilmeye hazır bir git deposu kuruldu (hedef: `theshield-web`).
- Güncelleme betiği: `araclar/web_yayinla.ps1`.

---

## 1. GitHub'da boş repo aç (2 dk)

1. Bilgisayarda tarayıcıdan **https://github.com/new** adresine git (GitHub hesabınla giriş yap).
2. **Repository name:** `theshield-web`
3. **Public** seçili olsun (ücretsiz GitHub Pages yalnızca herkese açık repoda çalışır).
4. **README, .gitignore, license EKLEME** — repo tamamen boş olmalı.
5. **Create repository** düğmesine bas.

## 2. Oyunu repoya gönder (1 dk)

PowerShell'i aç ve şu iki komutu sırayla çalıştır:

```powershell
cd C:\Users\tunak\Projeler\build\web
```

```powershell
git push -u origin main
```

- GitHub giriş penceresi açılırsa tarayıcıyla giriş yap ("Sign in with your browser").
- Sonunda `main -> main` satırını görürsen tamam.

## 3. GitHub Pages'i aç (1 dk)

1. https://github.com/Tunakyol18/theshield-web/settings/pages adresine git.
2. **Source:** `Deploy from a branch`.
3. **Branch:** `main`, klasör `/ (root)` → **Save**.
4. 1–2 dakika bekle. Sayfayı yenileyince üstte **"Your site is live at …"** yazısı çıkar.
5. Bilgisayarda o linki açıp oyunun yüklendiğini gör (ilk açılış birkaç saniye sürer).

## 4. iPhone'a kur (1 dk)

1. iPhone'da **Safari** ile (Chrome değil) şu adresi aç:
   **https://tunakyol18.github.io/theshield-web/**
2. Oyun yüklenince alttaki **Paylaş** düğmesine (kare + yukarı ok) bas.
3. Aşağı kaydır → **Ana Ekrana Ekle** → **Ekle**.
4. Ana ekrandaki **TheShield** simgesinden aç. Artık Safari çubukları olmadan tam ekran açılır.

### Ses için önemli
- iPhone'un yan tarafındaki **sessiz mod anahtarı açıksa web oyunlarında ses çıkmaz.** Sesi duymak
  için sessiz modu kapat (turuncu çizgi görünmesin).
- Ses, ekrana ilk dokunuştan sonra başlar (iOS kuralı).

## 5. Güncelleme (yeni sürüm çıkınca)

Claude bunu kendisi yapabilir; sen yapmak istersen:

```powershell
powershell -ExecutionPolicy Bypass -File C:\Users\tunak\Projeler\araclar\web_yayinla.ps1
```

Betik oyunu yeniden dışa aktarır ve GitHub'a gönderir. Site 1–2 dakikada güncellenir.
iPhone'da yeni sürümü görmek için uygulamayı **tamamen kapatıp** (uygulama değiştiricide yukarı
kaydır) yeniden aç; eski sürüm görünürse bir kez daha kapat-aç (oyun çevrimdışı çalışmak için
eski sürümü önbellekte tutar).

## Sorun çıkarsa

| Belirti | Çözüm |
|---|---|
| Siyah ekran / "loading" takılı | Wi-Fi'ı kontrol et, uygulamayı kapatıp aç. İlk açılış ~10 MB indirir. |
| Ses yok | Sessiz mod anahtarını kapat, ekrana bir kez dokun. |
| Rekor sıfırlandı | Ana ekran uygulaması ile Safari ayrı kayıt tutar; hep ana ekran simgesinden aç. iPhone'da "Safari geçmişini temizle" kayıtları da silebilir. |
| 404 sayfası | Pages'in açılması 1–2 dk sürer; 3. adımda `main` ve `/ (root)` seçili mi bak. |
| Sesler dokunuşa göre gecikmeli | Web'de iPhone ses gecikmesi Android'den fazladır; Claude'a not et, ayarlanabilir. |
