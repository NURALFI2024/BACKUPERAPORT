    <?php
    $classId = (int) ($_GET['class_id'] ?? ($classes[0]['id'] ?? 0));
    $period = (string) ($_GET['period'] ?? $activePeriod);
    $extracurricularRows = [];
    if ($classId > 0 && $period !== '') {
        $statement = $pdo->prepare(
            'SELECT s.id, s.nis, s.full_name, d.id AS detail_id, d.extracurricular, d.is_validated,
                    r.id AS report_id
             FROM students s
             LEFT JOIN report_details d ON d.student_id = s.id AND d.academic_period = :detail_period
             LEFT JOIN report_cards r ON r.student_id = s.id AND r.academic_period = :report_period
             WHERE s.class_id = :class_id AND s.status = \'active\'
             ORDER BY s.full_name'
        );
        $statement->execute([
            'detail_period' => $period,
            'report_period' => $period,
            'class_id' => $classId,
        ]);
        $extracurricularRows = $statement->fetchAll();
    }
    $coordinatorStatement = $pdo->prepare(
        'SELECT e.id, e.activity_code, e.activity_name, ec.teacher_id
         FROM extracurriculars e
         LEFT JOIN extracurricular_coordinators ec
           ON ec.activity_id = e.id AND ec.academic_period = :period
         ORDER BY e.activity_name'
    );
    $coordinatorStatement->execute(['period' => $period]);
    $coordinatorRows = $coordinatorStatement->fetchAll();
    ?>
    <div class="page-heading"><div><h2>Data Ekstrakurikuler</h2><p>Kelola kegiatan ekstrakurikuler dan pembina untuk periode terpilih.</p></div></div>
    <section class="panel">
        <form method="get" class="toolbar"><input type="hidden" name="tab" value="report-extracurricular"><label>Periode<select name="period"><?php foreach ($periods as $periodOption): ?><option value="<?= e($periodOption) ?>" <?= $periodOption === $period ? 'selected' : '' ?>><?= e($periodOption) ?></option><?php endforeach; ?></select></label><button class="button outline">Tampilkan</button></form>
        <form method="post" class="toolbar"><input type="hidden" name="csrf_token" value="<?= e(csrf_token()) ?>"><input type="hidden" name="action" value="save_extracurricular_activity"><input type="hidden" name="return_tab" value="report-extracurricular"><input type="hidden" name="academic_period" value="<?= e($period) ?>"><label>Kode kegiatan<input name="activity_code" maxlength="15" required></label><label>Nama ekstra<input name="activity_name" maxlength="100" required></label><label>Pembina<select name="teacher_id"><option value="0">Belum ditentukan</option><?php foreach ($teachers as $teacher): ?><option value="<?= (int) $teacher['id'] ?>"><?= e($teacher['full_name']) ?></option><?php endforeach; ?></select></label><button class="button primary">Tambah</button></form>
        <div class="table-wrap"><table><thead><tr><th>NAMA EKSTRA</th><th>PEMBINA</th><th>AKSI</th></tr></thead><tbody>
        <?php foreach ($coordinatorRows as $row): $editFormId = 'edit-extra-' . (int) $row['id']; $deleteFormId = 'delete-extra-' . (int) $row['id']; ?><tr>
            <td><form id="<?= e($editFormId) ?>" method="post"><input type="hidden" name="csrf_token" value="<?= e(csrf_token()) ?>"><input type="hidden" name="action" value="save_extracurricular_activity"><input type="hidden" name="return_tab" value="report-extracurricular"><input type="hidden" name="activity_id" value="<?= (int) $row['id'] ?>"><input type="hidden" name="academic_period" value="<?= e($period) ?>"></form><input form="<?= e($editFormId) ?>" name="activity_code" maxlength="15" value="<?= e($row['activity_code']) ?>" aria-label="Kode kegiatan" required style="width:100px"><input form="<?= e($editFormId) ?>" name="activity_name" maxlength="100" value="<?= e($row['activity_name']) ?>" aria-label="Nama kegiatan" required style="width:min(280px,100%)"></td>
            <td><select form="<?= e($editFormId) ?>" name="teacher_id"><option value="0">Belum ditentukan</option><?php foreach ($teachers as $teacher): ?><option value="<?= (int) $teacher['id'] ?>" <?= (int) ($row['teacher_id'] ?? 0) === (int) $teacher['id'] ? 'selected' : '' ?>><?= e($teacher['full_name']) ?></option><?php endforeach; ?></select></td>
            <td><button class="button secondary" form="<?= e($editFormId) ?>">Simpan</button><form id="<?= e($deleteFormId) ?>" method="post" style="display:inline"><input type="hidden" name="csrf_token" value="<?= e(csrf_token()) ?>"><input type="hidden" name="action" value="delete_activity"><input type="hidden" name="return_tab" value="report-extracurricular"><input type="hidden" name="activity_id" value="<?= (int) $row['id'] ?>"></form><button class="button danger" form="<?= e($deleteFormId) ?>" onclick="return confirm('Hapus kegiatan ini?')">Hapus</button></td>
        </tr><?php endforeach; ?>
        <?php if ($coordinatorRows === []): ?><tr><td colspan="3" class="empty-state">Belum ada data ekstrakurikuler.</td></tr><?php endif; ?>
        </tbody></table></div>
    </section>
    <details class="report-print-advanced"><summary>Pengaturan ekstrakurikuler pada rapor per siswa</summary>
    <div class="page-heading"><div><h2>Ekstrakurikuler pada rapor siswa</h2><p>Kelola kegiatan yang ditampilkan pada rapor tiap siswa.</p></div></div>
    <section class="panel">
        <form method="get" class="toolbar"><input type="hidden" name="tab" value="report-extracurricular"><label>Kelas<select name="class_id"><?php foreach ($classes as $class): ?><option value="<?= (int) $class['id'] ?>" <?= (int) $class['id'] === $classId ? 'selected' : '' ?>><?= e($class['class_name']) ?></option><?php endforeach; ?></select></label><label>Periode<select name="period"><?php foreach ($periods as $periodOption): ?><option value="<?= e($periodOption) ?>" <?= $periodOption === $period ? 'selected' : '' ?>><?= e($periodOption) ?></option><?php endforeach; ?></select></label><button class="button outline">Tampilkan</button></form>
        <div class="table-wrap"><table><thead><tr><th>NIS</th><th>NAMA</th><th>EKSTRAKURIKULER</th><th>VALIDASI</th><th>AKSI</th></tr></thead><tbody>
        <?php foreach ($extracurricularRows as $row): $extraFormId = 'extra-report-' . (int) $row['id']; ?><tr>
            <td><?= e($row['nis']) ?></td><td class="name-cell"><?= e($row['full_name']) ?></td>
            <td><form id="<?= e($extraFormId) ?>" method="post"><input type="hidden" name="csrf_token" value="<?= e(csrf_token()) ?>"><input type="hidden" name="action" value="update_report_extracurricular"><input type="hidden" name="return_tab" value="report-extracurricular"><input type="hidden" name="student_id" value="<?= (int) $row['id'] ?>"><input type="hidden" name="academic_period" value="<?= e($period) ?>"><input name="extracurricular" maxlength="180" value="<?= e($row['extracurricular'] ?? '') ?>" aria-label="Ekstrakurikuler <?= e($row['full_name']) ?>" <?= $row['report_id'] ? 'disabled' : '' ?> style="width:220px"></form></td>
            <td><span class="badge <?= (int) ($row['is_validated'] ?? 0) === 1 ? 'green' : 'amber' ?>"><?= $row['detail_id'] ? ((int) $row['is_validated'] === 1 ? 'Valid' : 'Perlu validasi') : 'Belum dibuat' ?></span></td>
            <td><button class="button secondary" form="<?= e($extraFormId) ?>" <?= $row['report_id'] || !$row['detail_id'] ? 'disabled' : '' ?>>Simpan</button><?= $row['report_id'] ? ' <span class="muted">Terkunci</span>' : '' ?></td>
        </tr><?php endforeach; ?>
        <?php if ($extracurricularRows === []): ?><tr><td colspan="5" class="empty-state">Tidak ada siswa aktif untuk kelas dan periode ini.</td></tr><?php endif; ?>
        </tbody></table></div>
        <p class="muted">Perubahan ekstrakurikuler membatalkan validasi rapor siswa; wali kelas perlu memvalidasi ulang sebelum rapor diterbitkan.</p>
    </section>
    </details>
