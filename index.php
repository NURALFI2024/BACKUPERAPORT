<?php
declare(strict_types=1);
require __DIR__ . '/config/database.php';
require __DIR__ . '/includes/recaptcha.php';

if (current_user() !== null) {
    $home = [
        'operator' => 'admin/index.php',
        'guru' => 'guru/index.php',
        'wali' => 'guru/index.php',
        'siswa' => 'siswa/index.php',
    ];
    redirect($home[current_user()['role']] ?? 'index.php');
}

$error = '';
$recaptchaPreference = app_setting('recaptcha_enabled', '0') === '1';
$recaptchaSiteKey = getenv('RDM_RECAPTCHA_SITE_KEY') ?: '';
$recaptchaSecretKey = getenv('RDM_RECAPTCHA_SECRET_KEY') ?: '';
$recaptchaConfigured = $recaptchaSiteKey !== '' && $recaptchaSecretKey !== '';
$recaptchaEnabled = $recaptchaPreference && $recaptchaConfigured;
if ($recaptchaPreference && !$recaptchaConfigured) {
    error_log('RDM Lite login blocked: reCAPTCHA is enabled but server keys are missing.');
    $error = 'Verifikasi keamanan belum tersedia. Hubungi administrator untuk memeriksa konfigurasi server.';
}
if ($loginFlash = take_flash()) {
    $error = $loginFlash['message'];
}
$schoolName = db()->query('SELECT school_name FROM school_profile WHERE id = 1')->fetchColumn() ?: 'MTsN Mojosari';
?>
<!doctype html>
<html lang="id">
<head>
    <meta charset="utf-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <title>Masuk · RDM <?= e($schoolName) ?></title>
    <link rel="stylesheet" href="assets/style.css">
    <?php if ($recaptchaEnabled): ?><script src="https://www.google.com/recaptcha/api.js" async defer></script><?php endif; ?>
</head>
<body class="login-page">
<main class="login-shell">
    <section class="login-intro">
        <a class="login-brand" href="index.php" aria-label="RDM <?= e($schoolName) ?>">
            <img class="login-brand-mark" src="assets/logo-kemenag.png" alt="Logo Kementerian Agama">
            <span><b>RDM</b><small>RAPOR DIGITAL MADRASAH</small></span>
        </a>
        <div class="login-message">
            <p class="eyebrow"><?= e(mb_strtoupper($schoolName)) ?></p>
            <h1>Sistem Rapor Digital<br>Madrasah yang <span>Modern</span></h1>
            <p class="muted light">Kelola hasil belajar, pantau perkembangan, dan akses rapor dengan mudah.</p>
        </div>
        <div class="login-points">
            <span><i aria-hidden="true">✓</i><b>Terintegrasi</b><small>Data tersimpan dalam satu sistem</small></span>
            <span><i aria-hidden="true">◷</i><b>Efisien</b><small>Proses cepat dan hemat waktu</small></span>
            <span><i aria-hidden="true">⌂</i><b>Akses mudah</b><small>Untuk guru, siswa, dan operator</small></span>
        </div>
    </section>
    <section class="login-panel">
        <div class="login-card">
            <p class="login-card-title">Rapor Digital Madrasah (RDM)</p>
            <h2><?= e($schoolName) ?></h2>
            <p class="muted">Silakan masuk menggunakan akun Anda.</p>
            <?php if ($error !== ''): ?>
                <div class="alert error"><?= e($error) ?></div>
            <?php endif; ?>
            <form action="proses-login.php" method="post" class="form-stack">
                <input type="hidden" name="csrf_token" value="<?= e(csrf_token()) ?>">
                <label>Nama pengguna
                    <input name="username" autocomplete="username" required autofocus>
                </label>
                <label>Kata sandi
                    <input type="password" name="password" autocomplete="current-password" required>
                </label>
                <?php if ($recaptchaEnabled): ?><div class="g-recaptcha" data-sitekey="<?= e($recaptchaSiteKey) ?>"></div><?php endif; ?>
                <button class="button primary wide" type="submit">Login</button>
            </form>
            <p class="login-foot">Akses operator · guru dan wali kelas · siswa</p>
        </div>
    </section>
</main>
</body>
</html>