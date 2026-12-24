<!DOCTYPE html>
<html lang="id">
<head>
  <meta charset="UTF-8">
  <meta name="viewport" content="width=device-width, initial-scale=1">
  <meta name="description" content="REIONIA — independent unisex apparel label.">
  <title>Pembayaran — REIONIA</title>
  <link rel="preconnect" href="https://fonts.googleapis.com">
  <link rel="preconnect" href="https://fonts.gstatic.com" crossorigin>
  <link href="https://fonts.googleapis.com/css2?family=Anton&family=Inter:wght@400;500;600;700&family=Space+Grotesk:wght@400;500;700&display=swap" rel="stylesheet">
  <link rel="stylesheet" href="css/style.css">
</head>
<body data-page="payment">
<div class="announce">GRATIS ONGKIR UNTUK PEMBELIAN DI ATAS RP 500.000 — BEYOND THE ORDINARY.</div>
<header class="nav">
  <a href="index.php" class="logo">REIONIA</a>
  <nav id="menu" aria-label="Navigasi utama">
    <a href="index.php">Home</a>
    <a href="shop.php">Shop</a>
    <a href="cart.php" class="nav-cart" aria-label="Keranjang belanja" title="Keranjang belanja"><svg viewBox="0 0 24 24" aria-hidden="true" focusable="false"><circle cx="9" cy="20" r="1.5"></circle><circle cx="18" cy="20" r="1.5"></circle><path d="M2 3h3l2.7 12.4h11.6L22 7H6"></path></svg><span id="cartCount">0</span></a>
    <a href="login.php" id="navAcc" class="nav-login"><svg viewBox="0 0 24 24" aria-hidden="true" focusable="false"><circle cx="12" cy="8" r="3.5"></circle><path d="M4.8 20a7.2 7.2 0 0 1 14.4 0"></path></svg><span id="navAccText">Masuk</span></a>
    <a href="register.php" id="navReg">Daftar</a>
  </nav>
  <button class="burger" id="menuToggle" type="button" aria-label="Buka menu" aria-expanded="false">☰</button>
</header>
<main><section class="wrap"><div class="sec-head"><h2>Pembayaran</h2><span id="paymentStatus"></span></div><div class="box form"><p class="muted">Kode pesanan</p><h3 id="paymentOrderId">-</h3><div class="row total"><span>Total bayar</span><span id="paymentTotal">Rp0</span></div><p class="muted payment-note" id="paymentBank"></p>
  <form id="paymentForm"><label for="proofFile">Unggah bukti transfer</label><input type="file" id="proofFile" accept="image/*,.pdf" required><br><button class="btn">Kirim Bukti</button></form>
  <div id="paymentDone" hidden><p>Bukti pembayaran sudah dikirim atau pesanan sedang diproses.</p><br><a class="btn" id="paymentOrderLink" href="account.php">Lihat Pesanan</a></div></div></section></main>
<footer>
  <div class="foot-grid">
    <div><div class="logo">REIONIA</div><p>An independent apparel label exploring identity, individuality, and contemporary street culture.</p></div>
    <div><h4>Toko</h4><a href="shop.php">Semua Produk</a><a href="cart.php">Keranjang</a><a href="account.php">Pesanan Saya</a></div>
    <div><h4>Info</h4><a href="about.php">Tentang</a><a href="help.php">Help Center</a><a href="privacy.php">Privacy Policy</a><a href="cookies.php">Cookie Policy</a><a href="terms.php">Terms &amp; Conditions</a></div>
    <div><h4>Sosial</h4><a href="about.php">Instagram</a><a href="about.php">TikTok</a><a href="about.php">WhatsApp</a></div>
  </div>
  <p class="copy">© 2026 REIONIA — Proyek UAS Pemrograman Web Dasar.</p>
</footer>
<div id="toast" role="status" aria-live="polite"></div>
<script src="js/script.js" defer></script>
</body>
</html>
