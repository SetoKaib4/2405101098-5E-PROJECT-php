<?php

// Isi password lewat config/koneksi.local.php (salin dari koneksi.local.example.php).
// File itu masuk .gitignore sehingga password tidak ikut ter-upload.
if (is_file(__DIR__ . '/koneksi.local.php')) {
    require __DIR__ . '/koneksi.local.php';
}

const DB_HOST = '127.0.0.1';
const DB_PORT = '5432';
const DB_NAME = 'reionia_db';
const DB_USER = 'postgres';
defined('DB_PASS') || define('DB_PASS', '');

function db(): PDO
{
    static $pdo = null;
    if ($pdo === null) {
        $dsn = 'pgsql:host=' . DB_HOST . ';port=' . DB_PORT . ';dbname=' . DB_NAME;
        $pdo = new PDO($dsn, DB_USER, DB_PASS, [
            PDO::ATTR_ERRMODE            => PDO::ERRMODE_EXCEPTION,
            PDO::ATTR_DEFAULT_FETCH_MODE => PDO::FETCH_ASSOC,
        ]);
    }
    return $pdo;
}
