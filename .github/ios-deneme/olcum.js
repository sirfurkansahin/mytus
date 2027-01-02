// iPhone denemesi: sayfaya yalnız deneme sunucusu tarafından eklenir, canlı siteye GİTMEZ.
(function () {
  var V = '__VARYANT__', TOHUM = '__TOHUM__';
  var basla = Date.now();
  try {
    if (TOHUM === 'yok') localStorage.clear();
    else if (TOHUM !== 'birak') localStorage.setItem('mytus_data.json', __VERI__);
  } catch (e) {}
  // V5 ve V6: çizim süreci, uygulama ilk çizim bağlantısını kurarken gerçekten kapatılır.
  // Gerçek iPhone'da bellek azalınca olan şey. Sayfa yenilenirse bir daha kapatılmaz.
  if ((V === 'V5' || V === 'V6') && !sessionStorage.getItem('_bozuldu' + V)) {
    var gc = HTMLCanvasElement.prototype.getContext;
    HTMLCanvasElement.prototype.getContext = function (t) {
      var g = gc.apply(this, arguments);
      if (g && /^webgl/.test(t) && arguments.length > 1 && !sessionStorage.getItem('_bozuldu' + V)) {
        sessionStorage.setItem('_bozuldu' + V, '1');
        var x = new XMLHttpRequest();
        x.open('GET', '/_cizimioldur', false);
        x.send();
      }
      return g;
    };
  }
  function gonder(o) {
    o.v = V; o.t = Date.now() - basla; o.sa = navigator.standalone === true;
    try { fetch('/_log', { method: 'POST', body: JSON.stringify(o), keepalive: true }); } catch (e) {}
  }
  window.onerror = function (m, k, l) { gonder({ tur: 'hata', m: String(m), k: k + ':' + l }); };
  window.addEventListener('unhandledrejection', function (e) { gonder({ tur: 'hata', m: 'söz: ' + String(e.reason) }); });
  window._olcu = function (ad) {
    var d = document.documentElement, b = document.body, vv = window.visualViewport;
    var p = document.getElementById('_env');
    if (!p && b) {
      p = document.createElement('div'); p.id = '_env';
      p.style.cssText = 'position:fixed;left:0;top:0;width:0;height:0;visibility:hidden;padding:env(safe-area-inset-top,0px) env(safe-area-inset-right,0px) env(safe-area-inset-bottom,0px) env(safe-area-inset-left,0px)';
      b.appendChild(p);
    }
    var cs = p ? getComputedStyle(p) : null, m = document.querySelector('meta[name=viewport]');
    var fv = document.querySelector('flutter-view'), r = fv ? fv.getBoundingClientRect() : null;
    gonder({
      tur: 'olcu', ad: ad, ekran: [screen.width, screen.height], ic: [innerWidth, innerHeight],
      belge: [d.clientWidth, d.clientHeight],
      gv: vv ? [vv.width, vv.height, vv.offsetLeft, vv.offsetTop, vv.pageTop, vv.scale].map(function (x) { return Math.round(x * 100) / 100; }) : null,
      kaydirma: [scrollX, scrollY], pay: cs ? [cs.paddingTop, cs.paddingRight, cs.paddingBottom, cs.paddingLeft] : null,
      flutter: r ? [r.left, r.top, r.width, r.height] : null, meta: m ? m.content : null,
      odak: document.activeElement ? document.activeElement.tagName : null,
      zemin: b ? getComputedStyle(b).backgroundColor : null,
      tema: [].map.call(document.querySelectorAll('meta[name=theme-color]'), function (x) { return x.content; })
    });
  };
  // Flutter'ın tuvalleri ekran kartıyla mı (webgl) yoksa yavaş yedek yolla mı (2d) çiziyor?
  window._tuval = function (ad) {
    var l = [];
    (function gez(k) {
      k.querySelectorAll('*').forEach(function (e) {
        if (e.tagName === 'CANVAS') {
          var g = e.getContext('webgl2') || e.getContext('webgl');
          l.push((g ? (g.isContextLost() ? 'webgl KOPUK' : 'webgl') : '2d YEDEK') + ' ' + e.width + 'x' + e.height);
        }
        if (e.shadowRoot) gez(e.shadowRoot);
      });
    })(document);
    gonder({ tur: 'tuval', ad: ad, l: l });
  };
  ['pointerdown', 'pointerup', 'pointercancel', 'touchend', 'touchcancel'].forEach(function (n) {
    window.addEventListener(n, function (e) {
      var p = e.changedTouches ? (e.changedTouches[0] || {}) : e;
      gonder({ tur: n, x: p.clientX, y: p.clientY, oy: e.offsetY, sy: p.screenY, hedef: e.target && e.target.tagName });
    }, { capture: true, passive: true });
  });
  ['focusin', 'focusout'].forEach(function (n) {
    window.addEventListener(n, function (e) { gonder({ tur: n, hedef: e.target && e.target.tagName }); }, true);
  });
  // Kare sayısı ve ana iş parçacığının gecikmesi (2 sn'lik dilimlerle).
  var kare = 0, kareMs = 0, gecikme = 0, enUzun = 0, raf = window.requestAnimationFrame;
  window.requestAnimationFrame = function (cb) {
    return raf.call(window, function (ts) { kare++; var a = performance.now(); try { cb(ts); } finally { kareMs += performance.now() - a; } });
  };
  (function tik() { var a = performance.now(); setTimeout(function () { var g = performance.now() - a - 10; if (g > 0) { gecikme += g; if (g > enUzun) enUzun = g; } tik(); }, 10); })();
  setInterval(function () {
    gonder({ tur: 'nabiz', kare: kare, kareMs: Math.round(kareMs), gecikmeMs: Math.round(gecikme), enUzunMs: Math.round(enUzun) });
    kare = 0; kareMs = 0; gecikme = 0; enUzun = 0;
  }, 2000);
  // Deneme, sayfada komut çalıştırabilsin diye sunucuyu yoklar.
  var son = -1;
  setInterval(function () {
    fetch('/_komut?son=' + son).then(function (r) { return r.json(); }).then(function (k) {
      k.forEach(function (s) { son = s[0]; var c; try { c = (0, eval)(s[1]); } catch (e) { c = 'HATA ' + e; } gonder({ tur: 'komut', no: s[0], sonuc: c === undefined ? null : String(c) }); });
    }).catch(function () {});
  }, 400);
  // Yer işareti: 300 piksel aşağıda, 24x24 eflatun kare. Dokunmayı engellemez.
  function isaret() {
    if (!document.body) return;
    if (!document.getElementById('_isaret')) {
      var i = document.createElement('div'); i.id = '_isaret';
      i.style.cssText = 'position:absolute;left:0;top:300px;width:24px;height:24px;background:#f0f;z-index:99999;pointer-events:none';
      document.body.appendChild(i);
    }
  }
  setInterval(isaret, 500);
  window.addEventListener('flutter-first-frame', function () { gonder({ tur: 'ilkKare' }); setTimeout(function () { window._olcu('ilkKareden 1 sn sonra'); }, 1000); });
  window.addEventListener('load', function () { gonder({ tur: 'load' }); });
  // İlk kare gecikirse: hangi dosyalar geldi, hangileri hâlâ bekleniyor?
  var istekler = {}, asilFetch = window.fetch, geldi = false;
  window.fetch = function (k) {
    var ad = String((k && k.url) || k), no = ad + '#' + Object.keys(istekler).length, t = Date.now();
    if (ad.indexOf('/_') === 0) return asilFetch.apply(window, arguments);
    istekler[no] = 'BEKLİYOR';
    return asilFetch.apply(window, arguments).then(
      function (y) { istekler[no] = y.status + ' ' + (Date.now() - t) + ' ms'; return y; },
      function (h) { istekler[no] = 'HATA ' + h + ' ' + (Date.now() - t) + ' ms'; throw h; });
  };
  window.addEventListener('flutter-first-frame', function () { geldi = true; });
  [12000, 40000].forEach(function (ms) {
    setTimeout(function () {
      if (geldi) return;
      gonder({
        tur: 'bekleyen', cevrimici: navigator.onLine, istekler: istekler,
        gelen: performance.getEntriesByType('resource').filter(function (r) { return r.name.indexOf('/_') < 0; })
          .map(function (r) { return r.name.slice(-46) + ' ' + Math.round(r.startTime) + '+' + Math.round(r.duration) + ' ms'; }),
        betikler: [].map.call(document.scripts, function (b) { return b.src.slice(-46); }).filter(Boolean)
      });
    }, ms);
  });
  document.addEventListener('visibilitychange', function () { gonder({ tur: 'gorunurluk', d: document.visibilityState }); });
  if (window.visualViewport) ['resize', 'scroll'].forEach(function (n) {
    visualViewport.addEventListener(n, function () { gonder({ tur: 'gv-' + n, h: Math.round(visualViewport.height), ust: Math.round(visualViewport.offsetTop), sy: Math.round(scrollY), olcek: visualViewport.scale }); });
  });
  gonder({ tur: 'basladi', ua: navigator.userAgent });
})();
