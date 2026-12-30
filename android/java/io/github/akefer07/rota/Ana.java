package io.github.akefer07.rota;

import android.Manifest;
import android.app.Activity;
import android.content.ActivityNotFoundException;
import android.content.ClipData;
import android.content.ContentValues;
import android.content.Intent;
import android.content.pm.PackageManager;
import android.graphics.Canvas;
import android.graphics.Color;
import android.graphics.Insets;
import android.graphics.Paint;
import android.graphics.RectF;
import android.net.Uri;
import android.os.Build;
import android.os.Bundle;
import android.os.Environment;
import android.print.PrintAttributes;
import android.print.PrintManager;
import android.provider.MediaStore;
import android.util.Base64;
import android.view.DisplayCutout;
import android.view.Gravity;
import android.view.View;
import android.view.ViewGroup;
import android.view.WindowInsets;
import android.view.WindowInsetsController;
import android.view.WindowManager;
import android.webkit.*;
import android.widget.Button;
import android.widget.FrameLayout;
import android.widget.LinearLayout;
import android.widget.TextView;
import android.widget.Toast;
import android.window.OnBackInvokedDispatcher;
import java.io.OutputStream;

/** ROTA: siteyi kenardan kenara tam ekran açan kabuk. İçerik siteden gelir ve kendiliğinden güncellenir. */
public class Ana extends Activity {
  static final String KOK = "https://akefer07.github.io/rota-gezi-rehberi/", ADRES = KOK + "harita/?app=1";
  static final int ZEMIN = 0xFF0E3A63;
  FrameLayout cerceve; WebView web; View perde; View hataK;
  volatile String kesim = "0,0,0,0"; boolean yuklendi = false, hatali = false, acikTema = false;
  GeolocationPermissions.Callback konumCevap; String konumKok; ValueCallback<Uri[]> dosyaCevap;

  @Override protected void onCreate(Bundle b) {
    super.onCreate(b);
    WindowManager.LayoutParams p = getWindow().getAttributes();
    p.layoutInDisplayCutoutMode = Build.VERSION.SDK_INT >= 30 ? WindowManager.LayoutParams.LAYOUT_IN_DISPLAY_CUTOUT_MODE_ALWAYS : WindowManager.LayoutParams.LAYOUT_IN_DISPLAY_CUTOUT_MODE_SHORT_EDGES;
    getWindow().setAttributes(p);
    cerceve = new FrameLayout(this); cerceve.setBackgroundColor(ZEMIN); setContentView(cerceve);
    webKur(); perde = new Perde(this); cerceve.addView(perde, dolu());
    tamEkran();
    if (Build.VERSION.SDK_INT >= 31) getSplashScreen().setOnExitAnimationListener(v -> v.remove());
    if (Build.VERSION.SDK_INT >= 33) getOnBackInvokedDispatcher().registerOnBackInvokedCallback(OnBackInvokedDispatcher.PRIORITY_DEFAULT, this::geri);
    cerceve.setOnApplyWindowInsetsListener((v, i) -> { olc(i); return Build.VERSION.SDK_INT >= 30 ? WindowInsets.CONSUMED : i.consumeSystemWindowInsets(); });
    cerceve.requestApplyInsets();
    cerceve.postDelayed(this::ac, 250);
  }

  static FrameLayout.LayoutParams dolu() { return new FrameLayout.LayoutParams(ViewGroup.LayoutParams.MATCH_PARENT, ViewGroup.LayoutParams.MATCH_PARENT); }
  void ac() { if (!yuklendi) { yuklendi = true; web.loadUrl(ADRES); } }

  /** Durum çubuğu gizli, gezinme çubuğu saydam: sayfa ikisinin de altına uzanır. Gezinme de gizlenirse Android uyarı kutusu çıkarır ve geri hareketi iki kez gerekir. */
  void tamEkran() {
    if (Build.VERSION.SDK_INT >= 30) {
      getWindow().setDecorFitsSystemWindows(false);
      WindowInsetsController c = getWindow().getDecorView().getWindowInsetsController();
      if (c != null) { c.setSystemBarsBehavior(WindowInsetsController.BEHAVIOR_SHOW_TRANSIENT_BARS_BY_SWIPE); c.hide(WindowInsets.Type.statusBars()); }
      getWindow().setNavigationBarContrastEnforced(false);
      if (c != null) c.setSystemBarsAppearance(acikTema ? WindowInsetsController.APPEARANCE_LIGHT_NAVIGATION_BARS : 0, WindowInsetsController.APPEARANCE_LIGHT_NAVIGATION_BARS);
    } else getWindow().getDecorView().setSystemUiVisibility(View.SYSTEM_UI_FLAG_IMMERSIVE_STICKY | View.SYSTEM_UI_FLAG_FULLSCREEN | (acikTema ? View.SYSTEM_UI_FLAG_LIGHT_NAVIGATION_BAR : 0) | View.SYSTEM_UI_FLAG_LAYOUT_STABLE | View.SYSTEM_UI_FLAG_LAYOUT_FULLSCREEN | View.SYSTEM_UI_FLAG_LAYOUT_HIDE_NAVIGATION);
  }
  @Override public void onWindowFocusChanged(boolean o) { super.onWindowFocusChanged(o); if (o) tamEkran(); }

  /** Kameranın yeri sayfaya bildirilir (düğmeler altında kalmasın); klavye açılınca sayfa kısalır. */
  void olc(WindowInsets i) {
    float d = getResources().getDisplayMetrics().density; DisplayCutout k = i.getDisplayCutout();
    int u = 0, s = 0, a = 0, l = 0; if (k != null) { u = k.getSafeInsetTop(); s = k.getSafeInsetRight(); a = k.getSafeInsetBottom(); l = k.getSafeInsetLeft(); }
    int kl = 0;
    if (Build.VERSION.SDK_INT >= 30) { Insets m = i.getInsets(WindowInsets.Type.ime()), g = i.getInsets(WindowInsets.Type.navigationBars()); kl = m.bottom; s = Math.max(s, g.right); a = Math.max(a, g.bottom); l = Math.max(l, g.left); }
    else if (i.getSystemWindowInsetBottom() > 150 * d) kl = i.getSystemWindowInsetBottom();
    else { a = Math.max(a, i.getSystemWindowInsetBottom()); s = Math.max(s, i.getSystemWindowInsetRight()); l = Math.max(l, i.getSystemWindowInsetLeft()); }
    if (kl > 0) a = 0;
    kesim = Math.round(u / d) + "," + Math.round(s / d) + "," + Math.round(a / d) + "," + Math.round(l / d);
    cerceve.setPadding(0, 0, 0, kl);
    if (web != null) web.evaluateJavascript("window.ROTA_KESIM&&ROTA_KESIM('" + kesim + "')", null);
  }

  void webKur() {
    web = new WebView(this); web.setBackgroundColor(ZEMIN); web.setOverScrollMode(View.OVER_SCROLL_NEVER); web.setVerticalScrollBarEnabled(false); web.setHorizontalScrollBarEnabled(false);
    WebSettings s = web.getSettings(); s.setJavaScriptEnabled(true); s.setDomStorageEnabled(true); s.setGeolocationEnabled(true); s.setTextZoom(100); s.setSupportZoom(false); s.setAllowFileAccess(false); s.setAllowContentAccess(false); s.setMixedContentMode(WebSettings.MIXED_CONTENT_NEVER_ALLOW);
    s.setUserAgentString(s.getUserAgentString() + " ROTAApp/1");
    web.addJavascriptInterface(new Kopru(), "ROTAKabuk");
    web.setWebViewClient(new WebViewClient() {
      @Override public boolean shouldOverrideUrlLoading(WebView v, WebResourceRequest r) { Uri u = r.getUrl(); if (u.toString().startsWith(KOK)) return false; disari(u); return true; }
      @Override public void onPageStarted(WebView v, String u, android.graphics.Bitmap f) { hatali = false; }
      @Override public void onPageCommitVisible(WebView v, String u) { if (!hatali) v.postVisualStateCallback(1, new WebView.VisualStateCallback() { @Override public void onComplete(long n) { cerceve.postDelayed(() -> { if (perde != null && !hatali) { cerceve.removeView(perde); perde = null; } }, 60); } }); }
      @Override public void onReceivedError(WebView v, WebResourceRequest r, WebResourceError h) { if (r.isForMainFrame()) { hatali = true; hataGoster(); } }
      @Override public boolean onRenderProcessGone(WebView v, RenderProcessGoneDetail d) { cerceve.removeView(web); web.destroy(); web = null; webKur(); web.loadUrl(ADRES); return true; }
    });
    web.setWebChromeClient(new WebChromeClient() {
      @Override public void onGeolocationPermissionsShowPrompt(String k, GeolocationPermissions.Callback c) {
        if (!k.startsWith("https://akefer07.github.io")) { c.invoke(k, false, false); return; }
        if (checkSelfPermission(Manifest.permission.ACCESS_COARSE_LOCATION) == PackageManager.PERMISSION_GRANTED) { c.invoke(k, true, false); return; }
        konumCevap = c; konumKok = k; requestPermissions(new String[]{Manifest.permission.ACCESS_FINE_LOCATION, Manifest.permission.ACCESS_COARSE_LOCATION}, 7);
      }
      @Override public boolean onShowFileChooser(WebView v, ValueCallback<Uri[]> c, FileChooserParams p) {
        if (dosyaCevap != null) dosyaCevap.onReceiveValue(null); dosyaCevap = c;
        Intent i = new Intent(Intent.ACTION_GET_CONTENT).addCategory(Intent.CATEGORY_OPENABLE).setType("image/*").putExtra(Intent.EXTRA_ALLOW_MULTIPLE, p.getMode() == FileChooserParams.MODE_OPEN_MULTIPLE);
        try { startActivityForResult(Intent.createChooser(i, "Fotoğraf seç"), 8); return true; } catch (ActivityNotFoundException e) { dosyaCevap = null; return false; }
      }
    });
    cerceve.addView(web, 0, dolu());
  }

  void disari(Uri u) { String s = u.getScheme(); if (s == null || !(s.equals("https") || s.equals("http") || s.equals("tel") || s.equals("mailto") || s.equals("geo"))) return;
    try { startActivity(new Intent(s.equals("tel") ? Intent.ACTION_DIAL : Intent.ACTION_VIEW, u).addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)); } catch (ActivityNotFoundException e) { Toast.makeText(this, "Bu bağlantıyı açacak uygulama yok.", Toast.LENGTH_SHORT).show(); } }

  @Override public void onRequestPermissionsResult(int k, String[] p, int[] r) { if (k == 7 && konumCevap != null) { konumCevap.invoke(konumKok, checkSelfPermission(Manifest.permission.ACCESS_COARSE_LOCATION) == PackageManager.PERMISSION_GRANTED, false); konumCevap = null; } }
  @Override protected void onActivityResult(int k, int s, Intent d) {
    if (k != 8 || dosyaCevap == null) return; Uri[] o = null;
    if (s == RESULT_OK && d != null) { ClipData c = d.getClipData(); if (c != null) { o = new Uri[c.getItemCount()]; for (int i = 0; i < o.length; i++) o[i] = c.getItemAt(i).getUri(); } else if (d.getData() != null) o = new Uri[]{d.getData()}; }
    dosyaCevap.onReceiveValue(o); dosyaCevap = null;
  }

  /** Geri: önce sayfada açık olanı kapatır, kapatacak bir şey yoksa uygulamadan çıkar. */
  void geri() { if (web == null || hataK != null) { moveTaskToBack(true); return; } web.evaluateJavascript("!!(window.UYG&&UYG.geriTus&&UYG.geriTus())", c -> { if (!"true".equals(c)) moveTaskToBack(true); }); }
  @SuppressWarnings("deprecation") @Override public void onBackPressed() { geri(); }

  void hataGoster() {
    if (hataK != null) return; float d = getResources().getDisplayMetrics().density; LinearLayout l = new LinearLayout(this); l.setOrientation(LinearLayout.VERTICAL); l.setGravity(Gravity.CENTER); l.setBackgroundColor(ZEMIN); int b = Math.round(32 * d); l.setPadding(b, b, b, b);
    TextView t = new TextView(this); t.setText("ROTA'yı ilk kez açmak için internet gerekiyor. Bağlantını kontrol edip yeniden dene."); t.setTextColor(Color.WHITE); t.setTextSize(18); t.setGravity(Gravity.CENTER); l.addView(t);
    Button y = new Button(this); y.setText("Yeniden dene"); y.setAllCaps(false); LinearLayout.LayoutParams m = new LinearLayout.LayoutParams(-2, -2); m.topMargin = Math.round(22 * d); l.addView(y, m);
    y.setOnClickListener(v -> { cerceve.removeView(hataK); hataK = null; web.loadUrl(ADRES); }); hataK = l; cerceve.addView(l, dolu());
  }

  @Override protected void onPause() { super.onPause(); if (web != null) web.onPause(); CookieManager.getInstance().flush(); }
  @Override protected void onResume() { super.onResume(); if (web != null) web.onResume(); tamEkran(); }
  @Override protected void onDestroy() { if (web != null) { cerceve.removeView(web); web.destroy(); web = null; } super.onDestroy(); }

  /** Sayfanın kullanabildiği telefon işleri. WebView yalnız kendi sitemizi açar, başka adresler dışarıda açılır. */
  class Kopru {
    @JavascriptInterface public void tema(boolean acik) { runOnUiThread(() -> { acikTema = acik; tamEkran(); }); }
    @JavascriptInterface public String kesim() { return kesim; }
    @JavascriptInterface public void yazdir(String ad) { runOnUiThread(() -> { PrintManager p = (PrintManager) getSystemService(PRINT_SERVICE); p.print("ROTA", web.createPrintDocumentAdapter("ROTA"), new PrintAttributes.Builder().build()); }); }
    @JavascriptInterface public void paylas(String metin) { runOnUiThread(() -> startActivity(Intent.createChooser(new Intent(Intent.ACTION_SEND).setType("text/plain").putExtra(Intent.EXTRA_TEXT, metin), "Paylaş"))); }
    @JavascriptInterface public boolean kaydet(String ad, String tur, String veri) {
      try {
        ad = ad.replaceAll("[\\\\/:*?\"<>|\\p{Cntrl}]", "_"); if (ad.length() > 120) ad = ad.substring(ad.length() - 120); if (!ad.matches("(?i).+\\.(pdf|docx|ics)")) return false;
        ContentValues c = new ContentValues(); c.put(MediaStore.MediaColumns.DISPLAY_NAME, ad); c.put(MediaStore.MediaColumns.MIME_TYPE, tur); c.put(MediaStore.MediaColumns.RELATIVE_PATH, Environment.DIRECTORY_DOWNLOADS + "/ROTA");
        Uri u = getContentResolver().insert(MediaStore.Downloads.EXTERNAL_CONTENT_URI, c); if (u == null) return false;
        try (OutputStream o = getContentResolver().openOutputStream(u)) { o.write(Base64.decode(veri, Base64.DEFAULT)); }
        String a = ad; runOnUiThread(() -> { Toast.makeText(Ana.this, a + " İndirilenler/ROTA klasörüne kaydedildi.", Toast.LENGTH_LONG).show(); try { startActivity(new Intent(Intent.ACTION_VIEW).setDataAndType(u, tur).addFlags(Intent.FLAG_GRANT_READ_URI_PERMISSION)); } catch (ActivityNotFoundException e) { } });
        return true;
      } catch (Exception e) { return false; }
    }
  }

  /** Sayfa çizilene kadar duran açılış: sayfadaki ilk kareyle aynı yerde, aynı boyda O. */
  static class Perde extends View {
    final Paint c = new Paint(Paint.ANTI_ALIAS_FLAG), n = new Paint(Paint.ANTI_ALIAS_FLAG);
    Perde(Activity a) { super(a); setBackgroundColor(ZEMIN); c.setColor(Color.WHITE); c.setStyle(Paint.Style.STROKE); n.setColor(0xFFFF7F6B); setClickable(true); }
    @Override protected void onDraw(Canvas t) {
      float d = getResources().getDisplayMetrics().density, w = getWidth(), h = getHeight(), D = Math.min(Math.min(w * .58f, h * .42f), 400 * d) * .5f, o = D / 80f, x = w / 2, y = h / 2;
      c.setStrokeWidth(13 * o); float r = 33 * o; t.drawArc(new RectF(x - r, y - r, x + r, y + r), -17, 304, false, c); t.drawCircle(x + 23.3f * o, y - 23.3f * o, 10 * o, n);
    }
  }
}
