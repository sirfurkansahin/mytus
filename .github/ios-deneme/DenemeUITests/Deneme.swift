import UIKit
import XCTest

/// Gerçek iOS Safari'de ve ana ekrana eklenmiş uygulamada dokunma, klavye ve donma denemesi.
@MainActor
final class Deneme: XCTestCase {
    let adres = "http://localhost:8080"
    lazy var safari = XCUIApplication(bundleIdentifier: "com.apple.mobilesafari")
    lazy var evEkrani = XCUIApplication(bundleIdentifier: "com.apple.springboard")
    lazy var ekran: CGSize = evEkrani.frame.size
    var en: CGFloat { ekran.width }
    var boy: CGFloat { ekran.height }

    final class Kutu: @unchecked Sendable { var metin = "" }

    // MARK: sunucu

    @discardableResult
    func iste(_ yol: String, govde: Data? = nil) -> String {
        let bekle = DispatchSemaphore(value: 0)
        let kutu = Kutu()
        var r = URLRequest(url: URL(string: adres + yol)!)
        r.timeoutInterval = 15
        if let g = govde { r.httpMethod = "POST"; r.httpBody = g }
        URLSession.shared.dataTask(with: r) { d, _, h in
            kutu.metin = d.flatMap { String(data: $0, encoding: .utf8) } ?? "HATA \(String(describing: h))"
            bekle.signal()
        }.resume()
        _ = bekle.wait(timeout: .now() + 20)
        return kutu.metin
    }

    func yaz(_ m: String) { iste("/_not", govde: m.data(using: .utf8)) }

    func kod(_ s: String) -> String {
        let izinli = CharacterSet(charactersIn: "abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789-_")
        return s.addingPercentEncoding(withAllowedCharacters: izinli)!
    }

    func ayarla(_ v: String, tohum: String = "var") { iste("/_ayar?v=\(v)&tohum=\(tohum)") }

    func js(_ s: String) { iste("/_calistir?js=" + kod(s)); uyu(1.0) }

    func son(_ tur: String) -> [String: Any]? {
        let m = iste("/_son?tur=" + kod(tur))
        return (try? JSONSerialization.jsonObject(with: Data(m.utf8))) as? [String: Any]
    }

    func bekle(_ tur: String, _ sure: TimeInterval = 40) -> Bool {
        let bitis = Date().addingTimeInterval(sure)
        while Date() < bitis { if son(tur) != nil { return true }; uyu(0.5) }
        yaz("BEKLENEN OLAY GELMEDİ: \(tur)")
        return false
    }

    func uyu(_ s: TimeInterval) { Thread.sleep(forTimeInterval: s) }

    // MARK: ekran

    func resim(_ ad: String) {
        iste("/_resim?ad=" + kod(ad), govde: XCUIScreen.main.screenshot().pngRepresentation)
    }

    /// Ekranın o noktasına parmakla dokunur (hangi uygulama açıksa).
    func dokun(_ x: CGFloat, _ y: CGFloat, basili: TimeInterval = 0) {
        let k = evEkrani.coordinate(withNormalizedOffset: .zero).withOffset(CGVector(dx: x, dy: y))
        if basili > 0 { k.press(forDuration: basili) } else { k.tap() }
    }

    /// Ekran görüntüsünde eflatun işaretin yeri (nokta cinsinden).
    func isaret() -> CGRect? {
        guard let cg = XCUIScreen.main.screenshot().image.cgImage else { return nil }
        let w = cg.width, h = cg.height
        var px = [UInt8](repeating: 0, count: w * h * 4)
        px.withUnsafeMutableBytes { bellek in
            let c = CGContext(data: bellek.baseAddress, width: w, height: h, bitsPerComponent: 8, bytesPerRow: w * 4,
                              space: CGColorSpaceCreateDeviceRGB(),
                              bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)
            c?.draw(cg, in: CGRect(x: 0, y: 0, width: w, height: h))
        }
        var x0 = w, x1 = -1, y0 = h, y1 = -1
        for y in 0..<h {
            for x in 0..<min(w, 400) {
                let i = (y * w + x) * 4
                if px[i] > 200 && px[i + 1] < 90 && px[i + 2] > 200 {
                    x0 = min(x0, x); x1 = max(x1, x); y0 = min(y0, y); y1 = max(y1, y)
                }
            }
        }
        if x1 < 0 { return nil }
        let o = CGFloat(w) / en
        return CGRect(x: CGFloat(x0) / o, y: CGFloat(y0) / o, width: CGFloat(x1 - x0 + 1) / o, height: CGFloat(y1 - y0 + 1) / o)
    }

    func bul(_ u: XCUIApplication, _ adlar: [String], _ sure: TimeInterval = 5) -> XCUIElement? {
        let bitis = Date().addingTimeInterval(sure)
        repeat {
            for a in adlar {
                let e = u.descendants(matching: .any)
                    .matching(NSPredicate(format: "label ==[c] %@ OR identifier ==[c] %@", a, a)).firstMatch
                if e.exists { return e }
            }
            uyu(0.3)
        } while Date() < bitis
        return nil
    }

    func dokum(_ u: XCUIApplication, _ ad: String) {
        let turler = ["Button", "Cell", "MenuItem", "Switch", "TextField", "Icon", "SearchField", "NavigationBar"]
        let satirlar = u.debugDescription.components(separatedBy: "\n")
            .map { $0.trimmingCharacters(in: .whitespaces) }
            .filter { satir in turler.contains { tur in satir.hasPrefix(tur) } }
        yaz("DÖKÜM \(ad)\n" + satirlar.prefix(70).joined(separator: "\n"))
    }

    // MARK: ölçümler

    /// İşaretin göründüğü yer ile dokunmanın sayfaya ulaştığı yeri karşılaştırır.
    @discardableResult
    func dokunmaSapmasi(_ ad: String) -> CGFloat? {
        js("_olcu('\(ad)')")
        guard let i = isaret() else { yaz("SAPMA \(ad): işaret görünmüyor"); resim(ad + "-isaretsiz"); return nil }
        iste("/_temizle")
        dokun(i.midX, i.midY)
        uyu(0.8)
        guard let p = son("pointerdown"), let y = p["y"] as? Double else {
            yaz("SAPMA \(ad): işaret ekranda y=\(i.midY), DOKUNMA SAYFAYA HİÇ ULAŞMADI"); return nil
        }
        let sapma = CGFloat(y) - 312
        yaz("SAPMA \(ad): işaret ekranda y=\(i.midY) (sayfada 312), dokunma sayfada y=\(y) → \(sapma) nokta kayma")
        return sapma
    }

    /// Dokunur ve dokunmanın sayfaya nereden ulaştığını yazar.
    func dokunVeYaz(_ ad: String, _ x: CGFloat, _ y: CGFloat) {
        iste("/_temizle")
        dokun(x, y)
        uyu(1.8)
        if let p = son("pointerdown") {
            yaz("DOKUNUŞ \(ad): ekranda (\(Int(x)), \(Int(y))) → sayfada (\(p["x"] ?? "?"), \(p["y"] ?? "?"))")
        } else { yaz("DOKUNUŞ \(ad): ekranda (\(Int(x)), \(Int(y))) → SAYFAYA ULAŞMADI") }
    }

    /// Alt menüde [sira]. sekmenin GÖRÜNDÜĞÜ yere dokunur.
    func sekme(_ sira: Int, altBosluk: CGFloat) {
        dokun(en * (CGFloat(sira) + 0.5) / 5, boy - altBosluk - 36)
        uyu(1.5)
    }

    func nabiz(_ ad: String, _ sure: TimeInterval = 5) {
        uyu(sure)
        if let n = son("nabiz") {
            yaz("YÜK \(ad): 2 sn'de \(n["kare"] ?? "?") kare, kare işi \(n["kareMs"] ?? "?") ms, toplam gecikme \(n["gecikmeMs"] ?? "?") ms, en uzun takılma \(n["enUzunMs"] ?? "?") ms")
        }
    }

    // MARK: Safari'den ana ekrana ekleme

    func safariAc() {
        XCUIDevice.shared.system.open(URL(string: adres + "/mytus/")!)
        _ = safari.wait(for: .runningForeground, timeout: 20)
    }

    func anaEkranaEkle(_ ad: String) -> Bool {
        if let p = bul(safari, ["ShareButton", "Share"], 2), p.isHittable {
            p.tap()
        } else if let d = bul(safari, ["MoreMenuButton", "More", "PageFormatMenuButton", "Page Menu"], 4) {
            d.tap(); uyu(1.5)
            guard let p = bul(safari, ["Share", "Share…", "ShareButton"], 4) else { dokum(safari, "menü"); resim(ad + "-menu"); return false }
            p.tap()
        } else { dokum(safari, "paylaş yok"); resim(ad + "-paylasyok"); return false }
        uyu(2)
        var hedef = bul(safari, ["Add to Home Screen"], 2)
        if hedef == nil || !hedef!.isHittable {
            // iOS 26 ve sonrası: eylemler "View More" altında. iOS 18: listede aşağıda.
            if let d = bul(safari, ["View More"], 2), d.isHittable { d.tap(); uyu(1.5) }
            hedef = bul(safari, ["Add to Home Screen"], 2)
            var n = 0
            while (hedef == nil || !hedef!.isHittable) && n < 4 { dokunKaydir(); hedef = bul(safari, ["Add to Home Screen"], 1); n += 1 }
        }
        guard let h = hedef, h.isHittable else { dokum(safari, "ana ekrana ekle yok"); resim(ad + "-ekleyok"); return false }
        h.tap(); uyu(2.5)
        if let s = bul(safari, ["Open as Web App"], 1) { yaz("Web uygulaması anahtarı: \(String(describing: s.value))") }
        guard let e = bul(safari, ["Add"], 5) else { dokum(safari, "Ekle düğmesi yok"); return false }
        var n = 0
        while !e.isEnabled && n < 40 { uyu(0.5); n += 1 }
        uyu(0.5)
        resim(ad + "-ekleme")
        e.tap(); uyu(3)
        return true
    }

    func dokunKaydir() {
        let a = evEkrani.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.85))
        a.press(forDuration: 0.05, thenDragTo: evEkrani.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.35)))
        uyu(1)
    }

    func simgeyiAc(_ ad: String) -> Bool {
        XCUIDevice.shared.press(.home); uyu(1.5)
        for _ in 0..<4 {
            for s in evEkrani.icons.matching(identifier: ad).allElementsBoundByIndex where s.isHittable {
                s.tap()
                return true
            }
            evEkrani.swipeLeft(); uyu(1.2)
        }
        dokum(evEkrani, "simge yok \(ad)"); resim("simgeyok-\(ad)")
        return false
    }

    /// Açık web uygulamasını tümüyle kapatır ki sonraki açılış sayfayı yeniden yüklesin.
    func webUygulamasiniKapat() {
        for b in ["com.apple.webapp", "com.apple.webapp1"] {
            let u = XCUIApplication(bundleIdentifier: b)
            if u.state != .notRunning && u.state != .unknown { u.terminate() }
        }
        uyu(1)
    }

    /// Ana ekran uygulamasında: kayma, alt menü, sağ üstteki Ayarlar ve geri oku.
    func evUygulamasiniDene(_ ad: String) {
        guard bekle("ilkKare", 90) else { resim(ad + "-acilmadi"); return }
        uyu(3)
        resim(ad + "-1-acilis")
        dokunmaSapmasi(ad)
        sekme(1, altBosluk: 20)
        resim(ad + "-2-dersler-sekmesine-dokundu")
        sekme(0, altBosluk: 20)
        uyu(1)
        // Ayarlar simgesi: "Bugün" başlığının sağında; göründüğü yere dokunulur.
        let ust = ustBosluk()
        dokunVeYaz(ad + " Ayarlar simgesi", en - 20 - 20, ust + 28 + 20)
        resim(ad + "-3-ayarlara-dokundu")
        dokunVeYaz(ad + " geri oku", 28, ust + 28)
        resim(ad + "-4-geri-okuna-dokundu")
    }

    /// Flutter içeriğinin başladığı yer: işaretin ekrandaki yeri + uygulamanın kendi üst payı.
    func ustBosluk() -> CGFloat {
        let kayma = (isaret()?.minY ?? 300) - 300
        guard let o = son("olcu"), let pay = (o["pay"] as? [String])?.first, let p = Double(pay.replacingOccurrences(of: "px", with: "")) else { return kayma }
        let meta = (o["meta"] as? String) ?? ""
        // Yalnız yeni Flutter kenar payını uygular.
        return kayma + ((o["v"] as? String ?? "") >= "V3" && meta.contains("cover") ? CGFloat(p) : 0)
    }

    // MARK: denemeler

    func test1_SafariSekmesi() {
        yaz("EKRAN \(en)x\(boy), iOS \(UIDevice.current.systemVersion)")
        for v in ["V0", "V4"] {
            ayarla(v)
            safariAc()
            guard bekle("ilkKare", 120) else { resim("safari-\(v)-acilmadi"); dokum(safari, "açılmadı"); continue }
            uyu(3)
            resim("safari-\(v)-1-acilis")
            dokunmaSapmasi("safari-\(v)")
        }
    }

    func test2_AnaEkran() {
        for v in ["V0", "V3", "V4"] {
            ayarla(v)
            safariAc()
            guard bekle("ilkKare", 120) else { resim("ev-\(v)-safari-acilmadi"); continue }
            uyu(2)
            guard anaEkranaEkle("ev-\(v)") else { yaz("EKLENEMEDİ \(v)"); continue }
            ayarla(v)
            guard simgeyiAc(v) else { continue }
            evUygulamasiniDene("ev-\(v)")
            webUygulamasiniKapat()
        }
        // Eskiden eklenmiş simge (V0) yeni sürümleri açınca ne oluyor?
        ayarla("V4")
        if simgeyiAc("V0") {
            evUygulamasiniDene("eskisimge-V4")
            webUygulamasiniKapat()
        }
    }

    /// Klavye açılıp kapanınca sayfa yerine dönüyor mu, dokunmalar tutuyor mu?
    func test3_Klavye() {
        for v in ["V0", "V4"] {
            ayarla(v, tohum: "yok")
            safariAc()
            guard bekle("ilkKare", 120) else { continue }
            uyu(4)
            klavyeDene("klavye-safari-\(v)")
            ayarla(v, tohum: "yok")
            guard simgeyiAc(v) else { continue }
            guard bekle("ilkKare", 90) else { continue }
            uyu(4)
            klavyeDene("klavye-ev-\(v)")
            webUygulamasiniKapat()
        }
    }

    /// Giriş ekranı: E-posta kutusunun GÖRÜNDÜĞÜ yere dokunur, klavyeyi kapatır,
    /// sonra "Hesap Açmadan Devam Et" düğmesine göründüğü yerde dokunur.
    func klavyeDene(_ ad: String) {
        js("_olcu('\(ad)')")
        resim(ad + "-1-giris")
        guard let o = son("olcu"), let b = o["belge"] as? [Double], let i = isaret() else { yaz("KLAVYE \(ad): ölçü yok"); return }
        let yeni = (o["v"] as? String ?? "") >= "V3"
        let alt = Double(((o["pay"] as? [String])?[2] ?? "0").replacingOccurrences(of: "px", with: "")) ?? 0
        let ust = i.minY - 300
        let orta = CGFloat((b[1] - (yeni ? alt : 0)) / 2)
        dokunVeYaz(ad + " E-posta kutusu", en * 0.45, ust + orta - 71)
        uyu(2)
        js("_olcu('\(ad) klavye açık')")
        resim(ad + "-2-epostaya-dokundu")
        // Boş bir yere dokununca klavye kapanır.
        dokun(en * 0.5, ust + 12); uyu(2.5)
        js("_olcu('\(ad) klavye kapandı')")
        resim(ad + "-3-klavye-kapandi")
        dokunmaSapmasi(ad + " klavyeden sonra")
        dokunVeYaz(ad + " Misafir düğmesi", en * 0.5, ust + orta + 252)
        uyu(1)
        resim(ad + "-4-misafir-dugmesine-dokundu")
    }

    /// Gizli sekmede çalışan canlandırma ve arka plandan dönüş.
    func test4_Donma() {
        for v in ["V0", "V4"] {
            ayarla(v)
            safariAc()
            guard bekle("ilkKare", 120) else { continue }
            uyu(3)
            let alt: CGFloat = altBosluk()
            nabiz("\(v) Bugün (boşta)")
            iste("/_islemci?ad=" + kod("\(v) Bugün (boşta)"))
            sekme(4, altBosluk: alt)
            resim("donma-\(v)-1-odak")
            dokun(en * 0.73, (isaret()?.minY ?? 300) - 300 + 56 + 8 + 24); uyu(1)
            resim("donma-\(v)-2-istatistik")
            nabiz("\(v) Odak > İstatistik açık")
            iste("/_islemci?ad=" + kod("\(v) Odak > İstatistik açık"))
            // Tam ekran odak sayacı.
            let ust = (isaret()?.minY ?? 300) - 300
            dokun(en * 0.27, ust + 56 + 8 + 24); uyu(1)
            dokun(en - 78, ust + 186); uyu(2)
            resim("donma-\(v)-2b-sayac")
            nabiz("\(v) Odak sayacı (tam ekran)")
            iste("/_islemci?ad=" + kod("\(v) Odak sayacı (tam ekran)"))
            dokun(en * 0.83, boy - alt - 42); uyu(2)
            dokun(en * 0.73, ust + 56 + 8 + 24); uyu(1)
            sekme(0, altBosluk: alt)
            resim("donma-\(v)-3-bugune-dondu")
            nabiz("\(v) Bugün (Odak arkada)")
            sekme(1, altBosluk: alt)
            nabiz("\(v) Dersler (Odak arkada)")
            iste("/_islemci?ad=" + kod("\(v) Dersler (Odak arkada)"))
            // Çizim süreci öndeyken kapanırsa ekran kendine geliyor mu?
            sekme(0, altBosluk: alt)
            iste("/_cizimioldur"); uyu(3)
            resim("donma-\(v)-4-cizim-sureci-kapaninca")
            // Arka plandayken kapanırsa?
            XCUIDevice.shared.press(.home); uyu(3)
            iste("/_cizimioldur"); uyu(3)
            safari.activate(); uyu(4)
            resim("donma-\(v)-5-arkada-kapanip-donunce")
        }
    }

    /// Safari'de sayfanın alt kenarı ile ekranın alt kenarı arası.
    func altBosluk() -> CGFloat {
        js("_olcu('alt boşluk')")
        guard let i = isaret(), let o = son("olcu"), let b = o["belge"] as? [Double] else { return 80 }
        return boy - (i.minY - 300 + CGFloat(b[1]))
    }
}
