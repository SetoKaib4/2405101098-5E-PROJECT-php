<?php
// API REIONIA <-> PostgreSQL. Dipanggil oleh js/script.js via fetch().
require __DIR__ . '/config/koneksi.php';
session_start();
header('Content-Type: application/json; charset=utf-8');

const SIZES   = ['XS', 'S', 'M', 'L', 'XL', 'XXL'];
const COURIER = ['JNE' => 20000, 'J&T' => 18000, 'SiCepat' => 15000];
const FREE_SHIPPING_MIN = 500000;
const STATUSES = ['Menunggu Pembayaran', 'Menunggu Verifikasi', 'Diproses', 'Dikirim', 'Selesai', 'Ditolak'];

class UserError extends RuntimeException {}

function out(array $data, int $code = 200): never
{
    http_response_code($code);
    echo json_encode($data, JSON_UNESCAPED_UNICODE | JSON_INVALID_UTF8_SUBSTITUTE);
    exit;
}
function body(): array
{
    $json = json_decode(file_get_contents('php://input') ?: '', true);
    return is_array($json) ? $json : [];
}
function currentUser(PDO $pdo): ?array
{
    if (empty($_SESSION['uid'])) return null;
    $st = $pdo->prepare('SELECT id, name, email, phone, role FROM users WHERE id = ?');
    $st->execute([$_SESSION['uid']]);
    return $st->fetch() ?: null;
}
function placeholders(array $items): string
{
    return implode(',', array_fill(0, count($items), '?'));
}

/* ---------------- LOAD: bentuk data sama seperti objek db di JavaScript ---------------- */
function loadState(PDO $pdo, ?array $user): array
{
    $cats = $pdo->query('SELECT name FROM categories ORDER BY id')->fetchAll(PDO::FETCH_COLUMN);

    $products = [];
    foreach ($pdo->query('SELECT * FROM products ORDER BY id') as $r) {
        $id = (int)$r['id'];
        $products[$id] = [
            'id' => $id, 'name' => $r['name'], 'cat' => $r['category'], 'price' => (int)$r['price'],
            'desc' => $r['description'], 'active' => (bool)$r['active'], 'sold' => (int)$r['sold'],
            'colors' => [], 'stockByColor' => new stdClass(), 'photoByColor' => new stdClass(),
        ];
        if ($r['photo'] !== '') $products[$id]['photo'] = $r['photo'];
    }
    $stockMap = [];
    $photoMap = [];
    foreach ($pdo->query('SELECT product_id, color, photo FROM product_colors ORDER BY product_id, sort_order, color') as $r) {
        $pid = (int)$r['product_id'];
        if (!isset($products[$pid])) continue;
        $products[$pid]['colors'][] = $r['color'];
        $photoMap[$pid][$r['color']] = $r['photo'];
        $stockMap[$pid][$r['color']] = array_fill_keys(SIZES, 0);
    }
    foreach ($pdo->query('SELECT product_id, color, size, qty FROM product_stock') as $r) {
        $stockMap[(int)$r['product_id']][$r['color']][$r['size']] = (int)$r['qty'];
    }
    foreach ($products as $pid => &$p) {
        $p['stockByColor'] = $stockMap[$pid] ?? new stdClass();
        $p['photoByColor'] = $photoMap[$pid] ?? new stdClass();
    }
    unset($p);

    // users + alamat (admin: semua, customer: dirinya sendiri, tamu: kosong)
    $users = [];
    if ($user) {
        if ($user['role'] === 'admin') {
            $rows = $pdo->query('SELECT id, name, email, phone, role FROM users ORDER BY id')->fetchAll();
        } else {
            $rows = [$user];
        }
        foreach ($rows as $r) {
            $users[(int)$r['id']] = ['id' => (int)$r['id'], 'name' => $r['name'], 'email' => $r['email'],
                'phone' => $r['phone'], 'role' => $r['role'], 'addresses' => []];
        }
        foreach ($pdo->query('SELECT user_id, nama, hp, alamat, kota, prov, pos FROM addresses ORDER BY id') as $a) {
            $uid = (int)$a['user_id'];
            if (isset($users[$uid])) {
                unset($a['user_id']);
                $users[$uid]['addresses'][] = $a;
            }
        }
    }

    // orders
    $orders = [];
    if ($user) {
        if ($user['role'] === 'admin') {
            $st = $pdo->query('SELECT * FROM orders ORDER BY order_date, id');
        } else {
            $st = $pdo->prepare('SELECT * FROM orders WHERE user_id = ? ORDER BY order_date, id');
            $st->execute([$user['id']]);
        }
        foreach ($st as $r) {
            $orders[$r['id']] = [
                'id' => $r['id'], 'uid' => (int)$r['user_id'], 'date' => $r['order_date'],
                'addr' => ['nama' => $r['addr_nama'], 'hp' => $r['addr_hp'], 'alamat' => $r['addr_alamat'],
                           'kota' => $r['addr_kota'], 'prov' => $r['addr_prov'], 'pos' => $r['addr_pos']],
                'kurir' => $r['kurir'], 'bayar' => $r['bayar'], 'ongkir' => (int)$r['ongkir'], 'total' => (int)$r['total'],
                'status' => $r['status'], 'resi' => $r['resi'], 'proof' => $r['proof_name'], 'proofData' => $r['proof_data'],
                'items' => [],
            ];
        }
        if ($orders) {
            foreach ($pdo->query('SELECT order_id, product_id, name, price, size, color, qty FROM order_items ORDER BY id') as $i) {
                if (isset($orders[$i['order_id']])) {
                    $orders[$i['order_id']]['items'][] = ['pid' => $i['product_id'] === null ? null : (int)$i['product_id'],
                        'name' => $i['name'], 'price' => (int)$i['price'], 'size' => $i['size'], 'color' => $i['color'], 'qty' => (int)$i['qty']];
                }
            }
        }
    }

    return [
        'cats' => $cats, 'products' => array_values($products), 'users' => array_values($users),
        'orders' => array_values($orders), 'session' => $user ? (int)$user['id'] : null,
    ];
}

/* ---------------- SAVE: ADMIN ---------------- */
function saveAdmin(PDO $pdo, array $b): void
{
    $cats = array_values(array_unique(array_filter(array_map(fn($c) => trim((string)$c), $b['cats'] ?? []))));
    $ins = $pdo->prepare('INSERT INTO categories (name) VALUES (?) ON CONFLICT (name) DO NOTHING');
    foreach ($cats as $c) $ins->execute([$c]);

    $upProduct = $pdo->prepare(
        'INSERT INTO products (id, name, category, price, description, photo, active, sold)
         VALUES (:id, :name, :cat, :price, :desc, :photo, :active, :sold)
         ON CONFLICT (id) DO UPDATE SET name = EXCLUDED.name, category = EXCLUDED.category, price = EXCLUDED.price,
           description = EXCLUDED.description, photo = EXCLUDED.photo, active = EXCLUDED.active'
    );
    $upColor = $pdo->prepare(
        'INSERT INTO product_colors (product_id, color, photo, sort_order) VALUES (?, ?, ?, ?)
         ON CONFLICT (product_id, color) DO UPDATE SET photo = EXCLUDED.photo, sort_order = EXCLUDED.sort_order'
    );
    $upStock = $pdo->prepare(
        'INSERT INTO product_stock (product_id, color, size, qty) VALUES (?, ?, ?, ?)
         ON CONFLICT (product_id, color, size) DO UPDATE SET qty = EXCLUDED.qty'
    );

    $keepIds = [];
    foreach ($b['products'] ?? [] as $p) {
        $id = (int)($p['id'] ?? 0);
        $colors = array_values(array_unique(array_filter(array_map(fn($c) => trim((string)$c), $p['colors'] ?? []))));
        if ($id <= 0 || !$colors || trim((string)($p['name'] ?? '')) === '') throw new UserError('Data produk tidak valid.');
        if (!in_array($p['cat'] ?? '', $cats, true)) throw new UserError('Kategori produk tidak valid.');
        $keepIds[] = $id;
        $upProduct->execute([
            ':id' => $id, ':name' => trim($p['name']), ':cat' => $p['cat'], ':price' => max(0, (int)$p['price']),
            ':desc' => (string)($p['desc'] ?? ''), ':photo' => (string)($p['photo'] ?? ''),
            ':active' => !empty($p['active']) ? 'true' : 'false', ':sold' => max(0, (int)($p['sold'] ?? 0)),
        ]);
        $del = $pdo->prepare('DELETE FROM product_colors WHERE product_id = ? AND color NOT IN (' . placeholders($colors) . ')');
        $del->execute(array_merge([$id], $colors));
        foreach ($colors as $idx => $color) {
            $upColor->execute([$id, $color, (string)($p['photoByColor'][$color] ?? ''), $idx]);
            foreach (SIZES as $size) {
                $qty = max(0, (int)($p['stockByColor'][$color][$size] ?? 0));
                $upStock->execute([$id, $color, $size, $qty]);
            }
        }
    }
    if ($keepIds) {
        $pdo->prepare('DELETE FROM products WHERE id NOT IN (' . placeholders($keepIds) . ')')->execute($keepIds);
    } else {
        $pdo->exec('DELETE FROM products');
    }
    if ($cats) {
        $pdo->prepare('DELETE FROM categories WHERE name NOT IN (' . placeholders($cats) . ')')->execute($cats);
    }

    // Admin hanya boleh mengubah status, resi, dan bukti bayar pesanan yang sudah ada
    $upOrder = $pdo->prepare('UPDATE orders SET status = ?, resi = ?, proof_name = ?, proof_data = ? WHERE id = ?');
    foreach ($b['orders'] ?? [] as $o) {
        if (!in_array($o['status'] ?? '', STATUSES, true)) continue;
        $upOrder->execute([$o['status'], trim((string)($o['resi'] ?? '')), (string)($o['proof'] ?? ''), (string)($o['proofData'] ?? ''), (string)($o['id'] ?? '')]);
    }
}

/* ---------------- SAVE: CUSTOMER ---------------- */
function createOrder(PDO $pdo, array $user, array $o): void
{
    if (!preg_match('/^RNA-\d{4,}$/', (string)($o['id'] ?? ''))) throw new UserError('Kode pesanan tidak valid.');
    $kurir = (string)($o['kurir'] ?? '');
    if (!isset(COURIER[$kurir])) throw new UserError('Kurir tidak valid.');
    $a = $o['addr'] ?? [];
    foreach (['nama', 'hp', 'alamat', 'kota', 'prov', 'pos'] as $f) {
        if (trim((string)($a[$f] ?? '')) === '') throw new UserError('Alamat pengiriman belum lengkap.');
    }
    if (empty($o['items'])) throw new UserError('Pesanan kosong.');

    $subtotal = 0;
    $lines = [];
    $getProduct = $pdo->prepare('SELECT id, name, price FROM products WHERE id = ? AND active = TRUE');
    $lockStock  = $pdo->prepare('SELECT qty FROM product_stock WHERE product_id = ? AND color = ? AND size = ? FOR UPDATE');
    $cutStock   = $pdo->prepare('UPDATE product_stock SET qty = qty - ? WHERE product_id = ? AND color = ? AND size = ?');
    $addSold    = $pdo->prepare('UPDATE products SET sold = sold + ? WHERE id = ?');
    foreach ($o['items'] as $it) {
        $qty = (int)($it['qty'] ?? 0);
        if ($qty < 1) throw new UserError('Jumlah produk tidak valid.');
        $getProduct->execute([(int)($it['pid'] ?? 0)]);
        $p = $getProduct->fetch();
        if (!$p) throw new UserError('Produk tidak ditemukan.');
        $lockStock->execute([$p['id'], (string)$it['color'], (string)$it['size']]);
        $have = $lockStock->fetchColumn();
        if ($have === false || (int)$have < $qty) throw new UserError("Stok {$p['name']} ({$it['color']} / {$it['size']}) tidak cukup.");
        $cutStock->execute([$qty, $p['id'], $it['color'], $it['size']]);
        $addSold->execute([$qty, $p['id']]);
        $subtotal += (int)$p['price'] * $qty;
        $lines[] = [$p['id'], $p['name'], (int)$p['price'], $it['size'], $it['color'], $qty];
    }
    $ongkir = $subtotal >= FREE_SHIPPING_MIN ? 0 : COURIER[$kurir];

    $pdo->prepare(
        'INSERT INTO orders (id, user_id, addr_nama, addr_hp, addr_alamat, addr_kota, addr_prov, addr_pos, kurir, bayar, ongkir, total, status)
         VALUES (?,?,?,?,?,?,?,?,?,?,?,?,?)'
    )->execute([$o['id'], $user['id'], $a['nama'], $a['hp'], $a['alamat'], $a['kota'], $a['prov'], $a['pos'],
                $kurir, mb_substr((string)($o['bayar'] ?? ''), 0, 40), $ongkir, $subtotal + $ongkir, 'Menunggu Pembayaran']);
    $insItem = $pdo->prepare('INSERT INTO order_items (order_id, product_id, name, price, size, color, qty) VALUES (?,?,?,?,?,?,?)');
    foreach ($lines as $l) $insItem->execute(array_merge([$o['id']], $l));
}

function saveCustomer(PDO $pdo, array $user, array $b): void
{
    if (isset($b['user'])) {
        $pdo->prepare('UPDATE users SET name = ?, phone = ? WHERE id = ?')
            ->execute([trim((string)$b['user']['name']), trim((string)$b['user']['phone']), $user['id']]);
        $pdo->prepare('DELETE FROM addresses WHERE user_id = ?')->execute([$user['id']]);
        $insAddr = $pdo->prepare('INSERT INTO addresses (user_id, nama, hp, alamat, kota, prov, pos) VALUES (?,?,?,?,?,?,?)');
        foreach ($b['user']['addresses'] ?? [] as $a) {
            $insAddr->execute([$user['id'], (string)($a['nama'] ?? ''), (string)($a['hp'] ?? ''), (string)($a['alamat'] ?? ''),
                               (string)($a['kota'] ?? ''), (string)($a['prov'] ?? ''), (string)($a['pos'] ?? '')]);
        }
    }
    $find = $pdo->prepare('SELECT user_id, status FROM orders WHERE id = ?');
    foreach ($b['orders'] ?? [] as $o) {
        $find->execute([(string)($o['id'] ?? '')]);
        $row = $find->fetch();
        if (!$row) {
            createOrder($pdo, $user, $o);
        } elseif ((int)$row['user_id'] === (int)$user['id'] && $row['status'] === 'Menunggu Pembayaran'
                  && ($o['status'] ?? '') === 'Menunggu Verifikasi' && !empty($o['proofData'])) {
            // Customer hanya boleh mengunggah bukti bayar untuk pesanannya sendiri
            $pdo->prepare("UPDATE orders SET proof_name = ?, proof_data = ?, status = 'Menunggu Verifikasi' WHERE id = ?")
                ->execute([(string)$o['proof'], (string)$o['proofData'], $o['id']]);
        }
    }
}

/* ---------------- ROUTER ---------------- */
try {
    $pdo = db();
    $action = $_GET['action'] ?? '';

    switch ($action) {
        case 'load':
            out(loadState($pdo, currentUser($pdo)));

        case 'login':
            $b = body();
            $st = $pdo->prepare('SELECT id, name, email, phone, role, password_hash FROM users WHERE email = ?');
            $st->execute([strtolower(trim((string)($b['email'] ?? '')))]);
            $u = $st->fetch();
            if (!$u || !password_verify((string)($b['pass'] ?? ''), $u['password_hash'])) {
                out(['ok' => false, 'error' => 'Email atau kata sandi salah.']);
            }
            session_regenerate_id(true);
            $_SESSION['uid'] = (int)$u['id'];
            out(['ok' => true, 'user' => ['id' => (int)$u['id'], 'role' => $u['role']]]);

        case 'register':
            $b = body();
            $name = trim((string)($b['name'] ?? ''));
            $email = strtolower(trim((string)($b['email'] ?? '')));
            $pass = (string)($b['pass'] ?? '');
            if ($name === '' || !filter_var($email, FILTER_VALIDATE_EMAIL) || $pass === '') {
                out(['ok' => false, 'error' => 'Data pendaftaran tidak valid.']);
            }
            $st = $pdo->prepare('SELECT 1 FROM users WHERE email = ?');
            $st->execute([$email]);
            if ($st->fetch()) out(['ok' => false, 'error' => 'Email sudah terdaftar.']);
            $st = $pdo->prepare("INSERT INTO users (name, email, phone, password_hash, role) VALUES (?,?,?,?, 'customer') RETURNING id");
            $st->execute([$name, $email, trim((string)($b['phone'] ?? '')), password_hash($pass, PASSWORD_DEFAULT)]);
            session_regenerate_id(true);
            $_SESSION['uid'] = (int)$st->fetchColumn();
            out(['ok' => true, 'user' => ['id' => $_SESSION['uid'], 'role' => 'customer']]);

        case 'logout':
            $_SESSION = [];
            session_destroy();
            out(['ok' => true]);

        case 'order_id':
            if (!currentUser($pdo)) out(['ok' => false, 'error' => 'Belum login.'], 401);
            $id = $pdo->query("SELECT 'RNA-' || lpad(nextval('order_seq')::text, 4, '0')")->fetchColumn();
            out(['ok' => true, 'id' => $id]);

        case 'save':
            $user = currentUser($pdo);
            if (!$user) out(['ok' => false, 'error' => 'Belum login.'], 401);
            $pdo->beginTransaction();
            try {
                if ($user['role'] === 'admin') {
                    $b = body();
                    saveAdmin($pdo, $b);
                    if (isset($b['user'])) {
                        $pdo->prepare('UPDATE users SET name = ?, phone = ? WHERE id = ?')
                            ->execute([trim((string)$b['user']['name']), trim((string)$b['user']['phone']), $user['id']]);
                    }
                } else {
                    saveCustomer($pdo, $user, body());
                }
                $pdo->commit();
            } catch (Throwable $e) {
                $pdo->rollBack();
                throw $e;
            }
            out(['ok' => true]);

        default:
            out(['ok' => false, 'error' => 'Aksi tidak dikenal.'], 400);
    }
} catch (UserError $e) {
    out(['ok' => false, 'error' => $e->getMessage()], 400);
} catch (Throwable $e) {
    error_log('REIONIA API: ' . $e->getMessage());
    out(['ok' => false, 'error' => 'Terjadi kesalahan pada server database.'], 500);
}
