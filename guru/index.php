<?php
declare(strict_types=1);

require __DIR__ . '/../config/database.php';
require __DIR__ . '/../includes/layout.php';
require_once __DIR__ . '/../includes/teacher_profiles.php';
require __DIR__ . '/actions.php';

$user = require_role('guru', 'wali');
$pdo = db();
$assessmentSystem = app_setting('assessment_system', 'Kurikulum Merdeka');
$tab = (string) ($_GET['tab'] ?? 'dashboard');
if (!in_array($tab, ['dashboard', 'grades', 'homeroom'], true)) {
    $tab = 'dashboard';
}

$periods = academic_periods();
$activePeriod = $periods[0] ?? '';

$homeroomsStatement = $pdo->prepare(
    'SELECT id, class_name, grade_level
     FROM classes WHERE homeroom_id = :teacher
     ORDER BY grade_level, class_name'
);
$homeroomsStatement->execute(['teacher' => $user['id']]);
$homerooms = $homeroomsStatement->fetchAll();

$assignmentStatement = $pdo->prepare(
    'SELECT a.id, s.subject_name, s.curriculum_group, c.id AS class_id, c.class_name
     FROM teaching_assignments a
     JOIN subjects s ON s.id = a.subject_id
     JOIN classes c ON c.id = a.class_id
     WHERE a.teacher_id = :teacher
     ORDER BY c.grade_level, c.class_name, s.subject_name'
);
$assignmentStatement->execute(['teacher' => $user['id']]);
$assignments = $assignmentStatement->fetchAll();

$teacherStatement = $pdo->prepare(
    'SELECT u.employee_number, p.gender, p.photo_path
     FROM users u LEFT JOIN teacher_profiles p ON p.teacher_id = u.id
     WHERE u.id = :teacher'
);
$teacherStatement->execute(['teacher' => $user['id']]);
$teacherProfile = $teacherStatement->fetch() ?: [];
$employeeNumber = $teacherProfile['employee_number'] ?? null;
$teacherPhotoUrl = teacher_profile_photo_url(
    is_string($teacherProfile['photo_path'] ?? null) ? $teacherProfile['photo_path'] : null,
    is_string($teacherProfile['gender'] ?? null) ? $teacherProfile['gender'] : 'L'
);

handle_guru_post($pdo, $user, $periods, $homerooms);

$teacherMenus = [
    ['dashboard', 'Ringkasan', 'index.php'],
];
if ($homerooms !== []) {
    $teacherMenus[] = ['homeroom', 'Wali kelas', 'index.php?tab=homeroom'];
}
$__whileItems_0 = $assignments;
$__whileKeys_0 = array_keys($__whileItems_0);
$__whileIndex_0 = -1;
while (++$__whileIndex_0 < count($__whileKeys_0)) {
    $assignment = $__whileItems_0[$__whileKeys_0[$__whileIndex_0]];
    $teacherMenus[] = [
        'assignment_' . $assignment['id'],
        $assignment['subject_name'] . ' · ' . $assignment['class_name'],
        'index.php?tab=grades&assignment_id=' . (int) $assignment['id'],
    ];
}

$activeMenu = $tab;
if ($tab === 'grades') {
    $selectedAssignmentId = (int) ($_GET['assignment_id'] ?? ($assignments[0]['id'] ?? 0));
    $__whileItems_1 = $assignments;
    $__whileKeys_1 = array_keys($__whileItems_1);
    $__whileIndex_1 = -1;
    while (++$__whileIndex_1 < count($__whileKeys_1)) {
        $assignment = $__whileItems_1[$__whileKeys_1[$__whileIndex_1]];
        if ((int) $assignment['id'] === $selectedAssignmentId) {
            $activeMenu = 'assignment_' . $assignment['id'];
            break;
        }
    }
}

$titleMap = [
    'dashboard' => 'Dashboard',
    'grades' => 'Input nilai',
    'homeroom' => 'Wali kelas',
];
render_header($titleMap[$tab], $activeMenu, $user, $teacherMenus);

$view = match ($tab) {
    'grades' => 'grades',
    'homeroom' => 'homeroom',
    default => 'dashboard',
};
require __DIR__ . '/views/' . $view . '.php';

render_footer();
