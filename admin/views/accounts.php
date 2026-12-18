    <?php $accountRows = $pdo->query('SELECT username,full_name,role,employee_number,is_active,created_at FROM users ORDER BY FIELD(role,\'operator\',\'guru\',\'wali\',\'siswa\'),full_name')->fetchAll(); ?>
    <div class="page-heading"><div><h2>Admin Aplikasi</h2><p>Daftar akun yang terdaftar dan status aksesnya.</p></div></div>
    <section class="panel"><div class="panel-head"><div><h3>Daftar akun</h3><p><?= count($accountRows) ?> akun terdaftar</p></div></div>
        <div class="table-wrap"><table><thead><tr><th>NAMA</th><th>USERNAME</th><th>PERAN</th><th>NIP / NIS</th><th>STATUS</th></tr></thead><tbody>
        <?php foreach ($accountRows as $account): ?><tr>
            <td class="name-cell"><?= e($account['full_name']) ?></td><td><?= e($account['username']) ?></td>
            <td><?= e($account['role'] === 'wali' ? 'Wali kelas' : ucfirst($account['role'])) ?></td>
            <td><?= e($account['employee_number'] ?? '-') ?></td>
            <td><span class="badge <?= (int) $account['is_active'] === 1 ? 'green' : 'red' ?>"><?= (int) $account['is_active'] === 1 ? 'Aktif' : 'Nonaktif' ?></span></td>
        </tr><?php endforeach; ?>
        </tbody></table></div>
    </section>
