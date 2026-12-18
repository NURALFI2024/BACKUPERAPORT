    <?php
    $requestedStatusGrade = $_GET['grade_level'] ?? '';
    $statusGrade = is_string($requestedStatusGrade) && in_array($requestedStatusGrade, ['7', '8', '9'], true)
        ? (int) $requestedStatusGrade
        : 0;
    $statusClasses = array_values(array_filter(
        $classes,
        static function (array $class) use ($statusGrade): bool {
            return $statusGrade > 0 && (int) $class['grade_level'] === $statusGrade;
        }
    ));
    $classId = (int) ($_GET['class_id'] ?? 0);
    if ($statusGrade === 0 || !in_array($classId, array_column($statusClasses, 'id'), false)) {
        $classId = 0;
    }
    $period = (string) ($_GET['period'] ?? $activePeriod);
    $statusRows = [];
    if ($classId > 0 && $period !== '') {
        $statement = $pdo->prepare(
            'SELECT sub.subject_name, t.full_name AS teacher_name, a.id AS assignment_id,
                    (SELECT COUNT(*) FROM students active_student
                     WHERE active_student.class_id = cs.class_id AND active_student.status = \'active\') AS student_count,
                    COUNT(DISTINCT CASE WHEN g.status = \'draft\' THEN g.student_id END) AS draft_count,
                    COUNT(DISTINCT CASE WHEN g.status = \'submitted\' THEN g.student_id END) AS submitted_count,
                    COUNT(DISTINCT CASE WHEN g.status = \'validated\' THEN g.student_id END) AS validated_count,
                    COUNT(DISTINCT CASE WHEN g.status = \'locked\' THEN g.student_id END) AS locked_count
             FROM class_subjects cs
             JOIN subjects sub ON sub.id = cs.subject_id
             LEFT JOIN teaching_assignments a ON a.class_id = cs.class_id AND a.subject_id = cs.subject_id
             LEFT JOIN users t ON t.id = a.teacher_id
             LEFT JOIN grades g ON g.assignment_id = a.id AND g.academic_period = :period
             WHERE cs.class_id = :class_id
             GROUP BY cs.class_id, cs.subject_id, sub.subject_name, sub.curriculum_group,
                      sub.sort_order, a.id, t.full_name
             ORDER BY sub.curriculum_group, sub.sort_order, sub.subject_name, t.full_name'
        );
        $statement->execute(['period' => $period, 'class_id' => $classId]);
        $statusRows = $statement->fetchAll();
    }
    ?>
    <div class="page-heading"><div><h2>Status Nilai</h2></div></div>
    <section class="panel"><form method="get" class="toolbar"><input type="hidden" name="tab" value="report-status"><label>Tingkat<select name="grade_level"><option value="">--Pilih--</option><?php foreach ($gradeLabels as $grade => $label): ?><option value="<?= $grade ?>" <?= $grade === $statusGrade ? 'selected' : '' ?>><?= e($label) ?></option><?php endforeach; ?></select></label><label>Kelas<select name="class_id" <?= $statusGrade === 0 ? 'disabled' : '' ?>><option value="">Semua kelas</option><?php foreach ($statusClasses as $class): ?><option value="<?= (int) $class['id'] ?>" <?= (int) $class['id'] === $classId ? 'selected' : '' ?>><?= e($class['class_name']) ?></option><?php endforeach; ?></select></label><label>Periode<select name="period"><?php foreach ($periods as $periodOption): ?><option value="<?= e($periodOption) ?>" <?= $periodOption === $period ? 'selected' : '' ?>><?= e($periodOption) ?></option><?php endforeach; ?></select></label><button class="button outline">Tampilkan</button></form>
        <?php if ($statusGrade === 0): ?><div class="notice warning">Silakan pilih tingkat</div><?php elseif ($classId === 0): ?><div class="notice warning">Silakan pilih kelas</div><?php else: ?>
        <div class="table-wrap"><table><thead><tr><th>MATA PELAJARAN</th><th>GURU</th><th>SISWA</th><th>DRAFT</th><th>DIKIRIM</th><th>VALID</th><th>TERKUNCI</th><th>STATUS</th></tr></thead><tbody>
        <?php foreach ($statusRows as $row): $received = (int) $row['submitted_count'] + (int) $row['validated_count'] + (int) $row['locked_count']; ?><tr><td class="name-cell"><?= e($row['subject_name']) ?></td><td><?= e($row['teacher_name'] ?? 'Belum ditugaskan') ?></td><td><?= $row['assignment_id'] ? $received . ' / ' . (int) $row['student_count'] : '—' ?></td><td><?= (int) $row['draft_count'] ?></td><td><?= (int) $row['submitted_count'] ?></td><td><?= (int) $row['validated_count'] ?></td><td><?= (int) $row['locked_count'] ?></td><td><span class="badge <?= !$row['assignment_id'] ? 'red' : ($received >= (int) $row['student_count'] && (int) $row['student_count'] > 0 ? 'green' : 'amber') ?>"><?= !$row['assignment_id'] ? 'Belum ditugaskan' : ($received >= (int) $row['student_count'] && (int) $row['student_count'] > 0 ? 'Lengkap' : 'Menunggu') ?></span></td></tr><?php endforeach; ?>
        <?php if ($statusRows === []): ?><tr><td colspan="8" class="empty-state">Belum ada mata pelajaran pada kelas ini.</td></tr><?php endif; ?>
        </tbody></table></div>
        <?php endif; ?>
    </section>
