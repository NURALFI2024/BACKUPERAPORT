CREATE DATABASE IF NOT EXISTS rdm_lite
    CHARACTER SET utf8mb4
    COLLATE utf8mb4_unicode_ci;
USE rdm_lite;

CREATE TABLE IF NOT EXISTS users (
    id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    username VARCHAR(40) NOT NULL UNIQUE,
    password_hash VARCHAR(255) NOT NULL,
    role ENUM('operator', 'wali', 'guru', 'siswa') NOT NULL,
    full_name VARCHAR(120) NOT NULL,
    employee_number VARCHAR(30) NULL,
    is_active TINYINT(1) NOT NULL DEFAULT 1,
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    UNIQUE KEY uq_users_employee_number (employee_number)
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS teacher_profiles (
    teacher_id INT UNSIGNED PRIMARY KEY,
    identity_number VARCHAR(30) NOT NULL DEFAULT '',
    gender ENUM('L', 'P') NOT NULL DEFAULT 'L',
    birth_place VARCHAR(100) NOT NULL DEFAULT '',
    birth_date DATE NULL,
    education VARCHAR(60) NOT NULL DEFAULT '',
    photo_path VARCHAR(255) NULL,
    CONSTRAINT fk_teacher_profiles_user
        FOREIGN KEY (teacher_id) REFERENCES users(id) ON DELETE CASCADE
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS classes (
    id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    class_name VARCHAR(30) NOT NULL UNIQUE,
    grade_level TINYINT UNSIGNED NOT NULL,
    homeroom_id INT UNSIGNED NULL,
    major VARCHAR(100) NOT NULL DEFAULT 'UMUM',
    class_type VARCHAR(30) NOT NULL DEFAULT 'Paket',
    curriculum VARCHAR(60) NOT NULL DEFAULT 'Kurikulum Merdeka',
    CONSTRAINT fk_classes_homeroom FOREIGN KEY (homeroom_id) REFERENCES users(id) ON DELETE SET NULL
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS students (
    id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    nis VARCHAR(30) NOT NULL UNIQUE,
    nisn VARCHAR(30) NULL UNIQUE,
    full_name VARCHAR(120) NOT NULL,
    gender ENUM('L', 'P') NOT NULL DEFAULT 'L',
    birth_place VARCHAR(100) NOT NULL DEFAULT '',
    birth_date DATE NULL,
    photo_path VARCHAR(255) NULL,
    status ENUM('active', 'alumni') NOT NULL DEFAULT 'active',
    graduation_year VARCHAR(9) NULL,
    class_id INT UNSIGNED NOT NULL,
    user_id INT UNSIGNED NULL UNIQUE,
    CONSTRAINT fk_students_class FOREIGN KEY (class_id) REFERENCES classes(id) ON DELETE RESTRICT,
    CONSTRAINT fk_students_user FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE SET NULL
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS subjects (
    id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    subject_code VARCHAR(15) NOT NULL UNIQUE,
    subject_name VARCHAR(100) NOT NULL UNIQUE,
    curriculum_group VARCHAR(60) NOT NULL DEFAULT 'Intrakurikuler',
    parent_subject_code VARCHAR(15) NOT NULL DEFAULT '',
    parent_group VARCHAR(60) NOT NULL DEFAULT '',
    major VARCHAR(100) NOT NULL DEFAULT 'UMUM',
    weekly_hours TINYINT UNSIGNED NOT NULL DEFAULT 0,
    sort_order SMALLINT UNSIGNED NOT NULL DEFAULT 0
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS subject_curricula (
    subject_id INT UNSIGNED NOT NULL,
    curriculum VARCHAR(60) NOT NULL,
    PRIMARY KEY (subject_id, curriculum),
    CONSTRAINT fk_subject_curricula_subject
        FOREIGN KEY (subject_id) REFERENCES subjects(id) ON DELETE CASCADE
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS class_subjects (
    class_id INT UNSIGNED NOT NULL,
    subject_id INT UNSIGNED NOT NULL,
    PRIMARY KEY (class_id, subject_id),
    CONSTRAINT fk_class_subjects_class
        FOREIGN KEY (class_id) REFERENCES classes(id) ON DELETE CASCADE,
    CONSTRAINT fk_class_subjects_subject
        FOREIGN KEY (subject_id) REFERENCES subjects(id) ON DELETE CASCADE
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS extracurriculars (
    id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    activity_code VARCHAR(15) NOT NULL UNIQUE,
    activity_name VARCHAR(100) NOT NULL UNIQUE
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS extracurricular_coordinators (
    id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    activity_id INT UNSIGNED NOT NULL,
    teacher_id INT UNSIGNED NOT NULL,
    academic_period VARCHAR(40) NOT NULL,
    UNIQUE KEY uq_extracurricular_coordinator_period (activity_id, academic_period),
    CONSTRAINT fk_extracurricular_coordinators_activity
        FOREIGN KEY (activity_id) REFERENCES extracurriculars(id) ON DELETE CASCADE,
    CONSTRAINT fk_extracurricular_coordinators_teacher
        FOREIGN KEY (teacher_id) REFERENCES users(id) ON DELETE CASCADE
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS academic_periods (
    id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    period_name VARCHAR(40) NOT NULL UNIQUE,
    school_year VARCHAR(15) NOT NULL,
    semester ENUM('Ganjil', 'Genap') NOT NULL,
    is_active TINYINT(1) NOT NULL DEFAULT 0
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS teaching_assignments (
    id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    teacher_id INT UNSIGNED NOT NULL,
    subject_id INT UNSIGNED NOT NULL,
    class_id INT UNSIGNED NOT NULL,
    UNIQUE KEY uq_teaching_assignment (teacher_id, subject_id, class_id),
    CONSTRAINT fk_assignments_teacher FOREIGN KEY (teacher_id) REFERENCES users(id) ON DELETE CASCADE,
    CONSTRAINT fk_assignments_subject FOREIGN KEY (subject_id) REFERENCES subjects(id) ON DELETE CASCADE,
    CONSTRAINT fk_assignments_class FOREIGN KEY (class_id) REFERENCES classes(id) ON DELETE CASCADE
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS activity_assignments (
    id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    activity_id INT UNSIGNED NOT NULL,
    teacher_id INT UNSIGNED NOT NULL,
    class_id INT UNSIGNED NOT NULL,
    academic_period VARCHAR(40) NOT NULL,
    UNIQUE KEY uq_activity_assignment (activity_id, teacher_id, class_id, academic_period),
    CONSTRAINT fk_activity_assignments_activity
        FOREIGN KEY (activity_id) REFERENCES extracurriculars(id) ON DELETE CASCADE,
    CONSTRAINT fk_activity_assignments_teacher
        FOREIGN KEY (teacher_id) REFERENCES users(id) ON DELETE CASCADE,
    CONSTRAINT fk_activity_assignments_class
        FOREIGN KEY (class_id) REFERENCES classes(id) ON DELETE CASCADE
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS class_coordinators (
    id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    class_id INT UNSIGNED NOT NULL,
    teacher_id INT UNSIGNED NOT NULL,
    academic_period VARCHAR(40) NOT NULL,
    UNIQUE KEY uq_class_coordinator_period (class_id, academic_period),
    CONSTRAINT fk_class_coordinators_class
        FOREIGN KEY (class_id) REFERENCES classes(id) ON DELETE CASCADE,
    CONSTRAINT fk_class_coordinators_teacher
        FOREIGN KEY (teacher_id) REFERENCES users(id) ON DELETE CASCADE
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS class_subject_kkm (
    class_id INT UNSIGNED NOT NULL,
    subject_id INT UNSIGNED NOT NULL,
    academic_period VARCHAR(40) NOT NULL,
    kkm DECIMAL(5,2) NOT NULL,
    updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    PRIMARY KEY (class_id, subject_id, academic_period),
    CONSTRAINT fk_class_subject_kkm_class
        FOREIGN KEY (class_id) REFERENCES classes(id) ON DELETE CASCADE,
    CONSTRAINT fk_class_subject_kkm_subject
        FOREIGN KEY (subject_id) REFERENCES subjects(id) ON DELETE CASCADE
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS report_level_kkm (
    id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    grade_level TINYINT UNSIGNED NOT NULL,
    academic_period VARCHAR(40) NOT NULL,
    kkm DECIMAL(5,2) NOT NULL,
    predicate VARCHAR(30) NOT NULL DEFAULT '',
    UNIQUE KEY uq_report_level_kkm_period (grade_level, academic_period)
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS student_movements (
    id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    student_id INT UNSIGNED NOT NULL,
    movement_type ENUM('promotion', 'transfer', 'graduation') NOT NULL,
    from_class_id INT UNSIGNED NULL,
    to_class_id INT UNSIGNED NULL,
    academic_period VARCHAR(40) NOT NULL,
    note VARCHAR(255) NOT NULL DEFAULT '',
    changed_by INT UNSIGNED NULL,
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    KEY idx_student_movements_student_period (student_id, academic_period),
    CONSTRAINT fk_student_movements_student
        FOREIGN KEY (student_id) REFERENCES students(id) ON DELETE CASCADE,
    CONSTRAINT fk_student_movements_from_class
        FOREIGN KEY (from_class_id) REFERENCES classes(id) ON DELETE SET NULL,
    CONSTRAINT fk_student_movements_to_class
        FOREIGN KEY (to_class_id) REFERENCES classes(id) ON DELETE SET NULL,
    CONSTRAINT fk_student_movements_operator
        FOREIGN KEY (changed_by) REFERENCES users(id) ON DELETE SET NULL
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS grades (
    id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    student_id INT UNSIGNED NOT NULL,
    assignment_id INT UNSIGNED NOT NULL,
    academic_period VARCHAR(40) NOT NULL,
    task_score DECIMAL(5,2) NULL,
    midterm_score DECIMAL(5,2) NULL,
    final_exam_score DECIMAL(5,2) NULL,
    achievement_note VARCHAR(255) NOT NULL DEFAULT '',
    status ENUM('draft', 'submitted', 'validated', 'locked') NOT NULL DEFAULT 'draft',
    updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    UNIQUE KEY uq_student_assignment_period (student_id, assignment_id, academic_period),
    CONSTRAINT fk_grades_student FOREIGN KEY (student_id) REFERENCES students(id) ON DELETE CASCADE,
    CONSTRAINT fk_grades_assignment FOREIGN KEY (assignment_id) REFERENCES teaching_assignments(id) ON DELETE CASCADE
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS p5_projects (
    id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    class_id INT UNSIGNED NOT NULL,
    academic_period VARCHAR(40) NOT NULL,
    theme VARCHAR(100) NOT NULL,
    project_name VARCHAR(120) NOT NULL,
    description TEXT NOT NULL,
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    UNIQUE KEY uq_p5_project (class_id, academic_period, theme, project_name),
    CONSTRAINT fk_p5_projects_class FOREIGN KEY (class_id) REFERENCES classes(id) ON DELETE CASCADE
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS p5_assessments (
    id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    project_id INT UNSIGNED NOT NULL,
    student_id INT UNSIGNED NOT NULL,
    achievement_note TEXT NOT NULL,
    is_validated TINYINT(1) NOT NULL DEFAULT 0,
    validated_by INT UNSIGNED NULL,
    updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    UNIQUE KEY uq_p5_assessment (project_id, student_id),
    CONSTRAINT fk_p5_assessments_project FOREIGN KEY (project_id) REFERENCES p5_projects(id) ON DELETE CASCADE,
    CONSTRAINT fk_p5_assessments_student FOREIGN KEY (student_id) REFERENCES students(id) ON DELETE CASCADE,
    CONSTRAINT fk_p5_assessments_validator FOREIGN KEY (validated_by) REFERENCES users(id) ON DELETE SET NULL
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS report_details (
    id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    student_id INT UNSIGNED NOT NULL,
    academic_period VARCHAR(40) NOT NULL,
    attendance_sick TINYINT UNSIGNED NOT NULL DEFAULT 0,
    attendance_permit TINYINT UNSIGNED NOT NULL DEFAULT 0,
    attendance_absent TINYINT UNSIGNED NOT NULL DEFAULT 0,
    extracurricular VARCHAR(180) NOT NULL DEFAULT '',
    character_note TEXT NOT NULL,
    homeroom_note TEXT NOT NULL,
    is_validated TINYINT(1) NOT NULL DEFAULT 0,
    validated_by INT UNSIGNED NULL,
    updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    UNIQUE KEY uq_report_detail_period (student_id, academic_period),
    CONSTRAINT fk_details_student FOREIGN KEY (student_id) REFERENCES students(id) ON DELETE CASCADE,
    CONSTRAINT fk_details_validator FOREIGN KEY (validated_by) REFERENCES users(id) ON DELETE SET NULL
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS report_cards (
    id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    student_id INT UNSIGNED NOT NULL,
    class_id INT UNSIGNED NULL,
    academic_period VARCHAR(40) NOT NULL,
    status ENUM('locked') NOT NULL DEFAULT 'locked',
    generated_by INT UNSIGNED NULL,
    generated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    UNIQUE KEY uq_report_card_period (student_id, academic_period),
    KEY idx_report_cards_class_period (class_id, academic_period),
    CONSTRAINT fk_reports_student FOREIGN KEY (student_id) REFERENCES students(id) ON DELETE CASCADE,
    CONSTRAINT fk_reports_operator FOREIGN KEY (generated_by) REFERENCES users(id) ON DELETE SET NULL
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS school_profile (
    id TINYINT UNSIGNED PRIMARY KEY,
    school_name VARCHAR(150) NOT NULL,
    nsm VARCHAR(30) NOT NULL DEFAULT '',
    npsn VARCHAR(30) NOT NULL DEFAULT '',
    address VARCHAR(255) NOT NULL DEFAULT '',
    district VARCHAR(100) NOT NULL DEFAULT '',
    regency VARCHAR(100) NOT NULL DEFAULT '',
    province VARCHAR(100) NOT NULL DEFAULT '',
    headmaster_name VARCHAR(120) NOT NULL DEFAULT '',
    headmaster_employee_number VARCHAR(30) NOT NULL DEFAULT '',
    updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS app_settings (
    setting_key VARCHAR(60) PRIMARY KEY,
    setting_value VARCHAR(255) NOT NULL DEFAULT '',
    updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
) ENGINE=InnoDB;

ALTER TABLE users MODIFY role ENUM('operator', 'wali', 'guru', 'siswa') NOT NULL;
ALTER TABLE users ADD COLUMN IF NOT EXISTS employee_number VARCHAR(30) NULL;
ALTER TABLE users ADD UNIQUE INDEX IF NOT EXISTS uq_users_employee_number (employee_number);
ALTER TABLE students ADD COLUMN IF NOT EXISTS gender ENUM('L', 'P') NOT NULL DEFAULT 'L';
ALTER TABLE subjects ADD COLUMN IF NOT EXISTS curriculum_group VARCHAR(60) NOT NULL DEFAULT 'Intrakurikuler';
ALTER TABLE subjects ADD COLUMN IF NOT EXISTS parent_subject_code VARCHAR(15) NOT NULL DEFAULT '';
ALTER TABLE subjects ADD COLUMN IF NOT EXISTS parent_group VARCHAR(60) NOT NULL DEFAULT '';
ALTER TABLE subjects ADD COLUMN IF NOT EXISTS major VARCHAR(100) NOT NULL DEFAULT 'UMUM';
ALTER TABLE subjects ADD COLUMN IF NOT EXISTS weekly_hours TINYINT UNSIGNED NOT NULL DEFAULT 0;
ALTER TABLE subjects ADD COLUMN IF NOT EXISTS sort_order SMALLINT UNSIGNED NOT NULL DEFAULT 0;
ALTER TABLE classes ADD COLUMN IF NOT EXISTS major VARCHAR(100) NOT NULL DEFAULT 'UMUM';
ALTER TABLE classes ADD COLUMN IF NOT EXISTS class_type VARCHAR(30) NOT NULL DEFAULT 'Paket';
ALTER TABLE classes ADD COLUMN IF NOT EXISTS curriculum VARCHAR(60) NOT NULL DEFAULT 'Kurikulum Merdeka';
ALTER TABLE students ADD COLUMN IF NOT EXISTS status ENUM('active', 'alumni') NOT NULL DEFAULT 'active';
ALTER TABLE students ADD COLUMN IF NOT EXISTS graduation_year VARCHAR(9) NULL;
ALTER TABLE report_cards ADD COLUMN IF NOT EXISTS class_id INT UNSIGNED NULL;
ALTER TABLE report_cards ADD INDEX IF NOT EXISTS idx_report_cards_class_period (class_id, academic_period);
UPDATE report_cards AS report
JOIN students AS student ON student.id = report.student_id
SET report.class_id = student.class_id
WHERE report.class_id IS NULL;
ALTER TABLE grades ADD COLUMN IF NOT EXISTS achievement_note VARCHAR(255) NOT NULL DEFAULT '';

INSERT IGNORE INTO school_profile (id, school_name) VALUES (1, 'MTsN Mojosari');
INSERT IGNORE INTO app_settings (setting_key, setting_value) VALUES
('assessment_system', 'Kurikulum Merdeka'),
('active_curriculum', 'Kurikulum Merdeka'),
('mobile_enabled', '0'),
('recaptcha_enabled', '0');

UPDATE app_settings
SET setting_value = 'Kurikulum Merdeka'
WHERE setting_key = 'active_curriculum'
  AND setting_value NOT IN ('Kurikulum Merdeka', 'Kurikulum 2013');

UPDATE classes AS existing_class
JOIN app_settings AS active ON active.setting_key = 'active_curriculum'
SET existing_class.curriculum = active.setting_value
WHERE existing_class.curriculum NOT IN ('Kurikulum Merdeka', 'Kurikulum 2013');

UPDATE app_settings AS legacy
JOIN app_settings AS active ON active.setting_key = 'active_curriculum'
SET legacy.setting_value = active.setting_value
WHERE legacy.setting_key = 'assessment_system';

-- Hash akun demo dibuat dengan PHP password_hash(); sandi demo hanya untuk pengujian.
INSERT IGNORE INTO users (username, password_hash, role, full_name, employee_number) VALUES
('operator', '$2y$10$CV/g5TjNQ5fi49SVnmbhCubaFQhOKKpmWaPQj3WxmzMRfGNUvMNWy', 'operator', 'Nadia Rahma Putri', NULL),
('guru', '$2y$10$H6jTMPpndToFtRvpXqUgkui9v7PfXgCzEHjeRJlG2Y6V9USTJ3jze', 'guru', 'Ahmad Fauzi, S.Pd.', NULL),
('guru02', '$2y$10$CV/g5TjNQ5fi49SVnmbhCubaFQhOKKpmWaPQj3WxmzMRfGNUvMNWy', 'guru', 'Siti Aminah, S.Pd.I.', 'GTK-002'),
('guru03', '$2y$10$CV/g5TjNQ5fi49SVnmbhCubaFQhOKKpmWaPQj3WxmzMRfGNUvMNWy', 'guru', 'Muhammad Ridwan, S.Pd.', 'GTK-003'),
('guru04', '$2y$10$CV/g5TjNQ5fi49SVnmbhCubaFQhOKKpmWaPQj3WxmzMRfGNUvMNWy', 'guru', 'Dewi Lestari, S.Pd.', 'GTK-004'),
('guru05', '$2y$10$CV/g5TjNQ5fi49SVnmbhCubaFQhOKKpmWaPQj3WxmzMRfGNUvMNWy', 'guru', 'Nurul Hidayah, S.Pd.I.', 'GTK-005'),
('guru06', '$2y$10$CV/g5TjNQ5fi49SVnmbhCubaFQhOKKpmWaPQj3WxmzMRfGNUvMNWy', 'guru', 'Agus Setiawan, S.Pd.', 'GTK-006'),
('guru07', '$2y$10$CV/g5TjNQ5fi49SVnmbhCubaFQhOKKpmWaPQj3WxmzMRfGNUvMNWy', 'guru', 'Rina Marlina, S.Pd.', 'GTK-007'),
('guru08', '$2y$10$CV/g5TjNQ5fi49SVnmbhCubaFQhOKKpmWaPQj3WxmzMRfGNUvMNWy', 'guru', 'Abdul Karim, S.Pd.I.', 'GTK-008'),
('guru09', '$2y$10$CV/g5TjNQ5fi49SVnmbhCubaFQhOKKpmWaPQj3WxmzMRfGNUvMNWy', 'guru', 'Lukman Hakim, S.Pd.', 'GTK-009'),
('guru10', '$2y$10$CV/g5TjNQ5fi49SVnmbhCubaFQhOKKpmWaPQj3WxmzMRfGNUvMNWy', 'guru', 'Sri Wahyuni, S.Pd.', 'GTK-010'),
('guru11', '$2y$10$CV/g5TjNQ5fi49SVnmbhCubaFQhOKKpmWaPQj3WxmzMRfGNUvMNWy', 'guru', 'Fajar Pratama, S.Pd.', 'GTK-011'),
('guru12', '$2y$10$CV/g5TjNQ5fi49SVnmbhCubaFQhOKKpmWaPQj3WxmzMRfGNUvMNWy', 'guru', 'Laila Fitriyah, S.Pd.I.', 'GTK-012'),
('guru13', '$2y$10$CV/g5TjNQ5fi49SVnmbhCubaFQhOKKpmWaPQj3WxmzMRfGNUvMNWy', 'guru', 'Budi Santoso, S.Pd.', 'GTK-013'),
('guru14', '$2y$10$CV/g5TjNQ5fi49SVnmbhCubaFQhOKKpmWaPQj3WxmzMRfGNUvMNWy', 'guru', 'Maya Anggraini, S.Pd.', 'GTK-014'),
('guru15', '$2y$10$CV/g5TjNQ5fi49SVnmbhCubaFQhOKKpmWaPQj3WxmzMRfGNUvMNWy', 'guru', 'Zainal Arifin, S.Pd.I.', 'GTK-015'),
('siswa', '$2y$10$/5OXlDxYL30gT0MB/H17Uen4UUmjsHfJRCxhT91AN3GeMweCNmim6', 'siswa', 'Fahri Maulana', NULL),
('siswa002', '$2y$10$CV/g5TjNQ5fi49SVnmbhCubaFQhOKKpmWaPQj3WxmzMRfGNUvMNWy', 'siswa', 'Aisyah Putri', NULL),
('siswa003', '$2y$10$CV/g5TjNQ5fi49SVnmbhCubaFQhOKKpmWaPQj3WxmzMRfGNUvMNWy', 'siswa', 'Rafi Alfarizi', NULL),
('siswa004', '$2y$10$CV/g5TjNQ5fi49SVnmbhCubaFQhOKKpmWaPQj3WxmzMRfGNUvMNWy', 'siswa', 'Naila Zahra', NULL),
('siswa005', '$2y$10$CV/g5TjNQ5fi49SVnmbhCubaFQhOKKpmWaPQj3WxmzMRfGNUvMNWy', 'siswa', 'Ilham Ramadhan', NULL),
('siswa006', '$2y$10$CV/g5TjNQ5fi49SVnmbhCubaFQhOKKpmWaPQj3WxmzMRfGNUvMNWy', 'siswa', 'Salma Azzahra', NULL),
('siswa007', '$2y$10$CV/g5TjNQ5fi49SVnmbhCubaFQhOKKpmWaPQj3WxmzMRfGNUvMNWy', 'siswa', 'Rizky Firmansyah', NULL),
('siswa008', '$2y$10$CV/g5TjNQ5fi49SVnmbhCubaFQhOKKpmWaPQj3WxmzMRfGNUvMNWy', 'siswa', 'Dinda Maharani', NULL),
('siswa009', '$2y$10$CV/g5TjNQ5fi49SVnmbhCubaFQhOKKpmWaPQj3WxmzMRfGNUvMNWy', 'siswa', 'Hasan Basri', NULL),
('siswa010', '$2y$10$CV/g5TjNQ5fi49SVnmbhCubaFQhOKKpmWaPQj3WxmzMRfGNUvMNWy', 'siswa', 'Putri Amalia', NULL),
('siswa011', '$2y$10$CV/g5TjNQ5fi49SVnmbhCubaFQhOKKpmWaPQj3WxmzMRfGNUvMNWy', 'siswa', 'Daffa Prakoso', NULL),
('siswa012', '$2y$10$CV/g5TjNQ5fi49SVnmbhCubaFQhOKKpmWaPQj3WxmzMRfGNUvMNWy', 'siswa', 'Nadia Safitri', NULL),
('siswa013', '$2y$10$CV/g5TjNQ5fi49SVnmbhCubaFQhOKKpmWaPQj3WxmzMRfGNUvMNWy', 'siswa', 'Rangga Saputra', NULL),
('siswa014', '$2y$10$CV/g5TjNQ5fi49SVnmbhCubaFQhOKKpmWaPQj3WxmzMRfGNUvMNWy', 'siswa', 'Vina Oktaviani', NULL),
('siswa015', '$2y$10$CV/g5TjNQ5fi49SVnmbhCubaFQhOKKpmWaPQj3WxmzMRfGNUvMNWy', 'siswa', 'Aldi Kurniawan', NULL),
('siswa016', '$2y$10$CV/g5TjNQ5fi49SVnmbhCubaFQhOKKpmWaPQj3WxmzMRfGNUvMNWy', 'siswa', 'Intan Permata', NULL),
('siswa017', '$2y$10$CV/g5TjNQ5fi49SVnmbhCubaFQhOKKpmWaPQj3WxmzMRfGNUvMNWy', 'siswa', 'Fikri Maulana', NULL),
('siswa018', '$2y$10$CV/g5TjNQ5fi49SVnmbhCubaFQhOKKpmWaPQj3WxmzMRfGNUvMNWy', 'siswa', 'Zahra Nabila', NULL);

UPDATE users SET password_hash = '$2y$10$qwjychU0.il6lcsVlfI4QOsF3s1Xo5eqAjSx0VWKYk6B9LhBkJT8y'
WHERE username = 'operator' AND role = 'operator';
UPDATE users SET password_hash = '$2y$10$H6jTMPpndToFtRvpXqUgkui9v7PfXgCzEHjeRJlG2Y6V9USTJ3jze'
WHERE role = 'guru';
UPDATE users SET password_hash = '$2y$10$/5OXlDxYL30gT0MB/H17Uen4UUmjsHfJRCxhT91AN3GeMweCNmim6'
WHERE role = 'siswa';
UPDATE users SET is_active = 1
WHERE username = 'siswa' AND role = 'siswa' AND full_name = 'Fahri Maulana' AND employee_number IS NULL;

INSERT IGNORE INTO classes (class_name, grade_level, homeroom_id) VALUES
('VII-A', 7, (SELECT id FROM users WHERE username = 'guru')),
('VII-B', 7, (SELECT id FROM users WHERE username = 'guru02')),
('VII-C', 7, (SELECT id FROM users WHERE username = 'guru03')),
('VIII-A', 8, (SELECT id FROM users WHERE username = 'guru04')),
('VIII-B', 8, (SELECT id FROM users WHERE username = 'guru05')),
('VIII-C', 8, (SELECT id FROM users WHERE username = 'guru06')),
('IX-A', 9, (SELECT id FROM users WHERE username = 'guru07')),
('IX-B', 9, (SELECT id FROM users WHERE username = 'guru08')),
('IX-C', 9, (SELECT id FROM users WHERE username = 'guru09'));

UPDATE classes AS class
JOIN users AS teacher
  ON teacher.username = CASE class.class_name
      WHEN 'VII-A' THEN 'guru'
      WHEN 'VII-B' THEN 'guru02'
      WHEN 'VII-C' THEN 'guru03'
      WHEN 'VIII-A' THEN 'guru04'
      WHEN 'VIII-B' THEN 'guru05'
      WHEN 'VIII-C' THEN 'guru06'
      WHEN 'IX-A' THEN 'guru07'
      WHEN 'IX-B' THEN 'guru08'
      WHEN 'IX-C' THEN 'guru09'
  END
SET class.homeroom_id = teacher.id
WHERE class.homeroom_id IS NULL;

INSERT IGNORE INTO students (nis, full_name, gender, class_id, user_id) VALUES
('2026001', 'Fahri Maulana', 'L', (SELECT id FROM classes WHERE class_name='VII-A'), (SELECT id FROM users WHERE username='siswa')),
('2026002', 'Aisyah Putri', 'P', (SELECT id FROM classes WHERE class_name='VII-A'), (SELECT id FROM users WHERE username='siswa002')),
('2026003', 'Rafi Alfarizi', 'L', (SELECT id FROM classes WHERE class_name='VII-B'), (SELECT id FROM users WHERE username='siswa003')),
('2026004', 'Naila Zahra', 'P', (SELECT id FROM classes WHERE class_name='VII-B'), (SELECT id FROM users WHERE username='siswa004')),
('2026005', 'Ilham Ramadhan', 'L', (SELECT id FROM classes WHERE class_name='VII-C'), (SELECT id FROM users WHERE username='siswa005')),
('2026006', 'Salma Azzahra', 'P', (SELECT id FROM classes WHERE class_name='VII-C'), (SELECT id FROM users WHERE username='siswa006')),
('2026007', 'Rizky Firmansyah', 'L', (SELECT id FROM classes WHERE class_name='VIII-A'), (SELECT id FROM users WHERE username='siswa007')),
('2026008', 'Dinda Maharani', 'P', (SELECT id FROM classes WHERE class_name='VIII-A'), (SELECT id FROM users WHERE username='siswa008')),
('2026009', 'Hasan Basri', 'L', (SELECT id FROM classes WHERE class_name='VIII-B'), (SELECT id FROM users WHERE username='siswa009')),
('2026010', 'Putri Amalia', 'P', (SELECT id FROM classes WHERE class_name='VIII-B'), (SELECT id FROM users WHERE username='siswa010')),
('2026011', 'Daffa Prakoso', 'L', (SELECT id FROM classes WHERE class_name='VIII-C'), (SELECT id FROM users WHERE username='siswa011')),
('2026012', 'Nadia Safitri', 'P', (SELECT id FROM classes WHERE class_name='VIII-C'), (SELECT id FROM users WHERE username='siswa012')),
('2026013', 'Rangga Saputra', 'L', (SELECT id FROM classes WHERE class_name='IX-A'), (SELECT id FROM users WHERE username='siswa013')),
('2026014', 'Vina Oktaviani', 'P', (SELECT id FROM classes WHERE class_name='IX-A'), (SELECT id FROM users WHERE username='siswa014')),
('2026015', 'Aldi Kurniawan', 'L', (SELECT id FROM classes WHERE class_name='IX-B'), (SELECT id FROM users WHERE username='siswa015')),
('2026016', 'Intan Permata', 'P', (SELECT id FROM classes WHERE class_name='IX-B'), (SELECT id FROM users WHERE username='siswa016')),
('2026017', 'Fikri Maulana', 'L', (SELECT id FROM classes WHERE class_name='IX-C'), (SELECT id FROM users WHERE username='siswa017')),
('2026018', 'Zahra Nabila', 'P', (SELECT id FROM classes WHERE class_name='IX-C'), (SELECT id FROM users WHERE username='siswa018'));

UPDATE students AS student
JOIN users AS demo_student
  ON demo_student.username = CASE
      WHEN student.nis = '2026001' THEN 'siswa'
      ELSE CONCAT('siswa', LPAD(SUBSTRING(student.nis, 5), 3, '0'))
  END
  AND demo_student.role = 'siswa'
LEFT JOIN users AS linked_user ON linked_user.id = student.user_id
SET student.user_id = demo_student.id
WHERE student.nis REGEXP '^2026(00[1-9]|01[0-8])$'
  AND (
      student.user_id IS NULL
      OR linked_user.username = 'siswa'
      OR (student.nis = '2026001' AND linked_user.username = 'siswa001')
  );

INSERT IGNORE INTO subjects (subject_code, subject_name, curriculum_group) VALUES
('PAI', 'Pendidikan Agama Islam dan Budi Pekerti', 'Intrakurikuler'),
('QH', 'Al-Qur''an Hadis', 'Madrasah'),
('AA', 'Akidah Akhlak', 'Madrasah'),
('FIK', 'Fikih', 'Madrasah'),
('SKI', 'Sejarah Kebudayaan Islam', 'Madrasah'),
('ARB', 'Bahasa Arab', 'Madrasah'),
('PP', 'Pendidikan Pancasila', 'Intrakurikuler'),
('BIND', 'Bahasa Indonesia', 'Intrakurikuler'),
('MTK', 'Matematika', 'Intrakurikuler'),
('IPA', 'Ilmu Pengetahuan Alam', 'Intrakurikuler'),
('IPS', 'Ilmu Pengetahuan Sosial', 'Intrakurikuler'),
('BING', 'Bahasa Inggris', 'Intrakurikuler'),
('PJOK', 'Pendidikan Jasmani, Olahraga, dan Kesehatan', 'Intrakurikuler'),
('SBD', 'Seni Budaya', 'Intrakurikuler'),
('INF', 'Informatika', 'Intrakurikuler'),
('PRA', 'Prakarya', 'Intrakurikuler'),
('MULOK', 'Muatan Lokal', 'Muatan Lokal');

UPDATE subjects SET sort_order = id WHERE sort_order = 0;
UPDATE subjects SET parent_group = 'Agama'
WHERE LOWER(subject_name) LIKE '%sejarah kebudayaan islam%'
   OR LOWER(subject_name) LIKE '%akidah%'
   OR LOWER(subject_name) LIKE '%aqidah%'
   OR LOWER(subject_name) LIKE '%qur%an%hadis%'
   OR LOWER(subject_name) LIKE '%qur%an%hadist%'
   OR LOWER(subject_name) LIKE '%qur%an%hadith%'
   OR LOWER(subject_name) LIKE '%fiqih%'
   OR LOWER(subject_name) LIKE '%fikih%';

UPDATE subjects
SET curriculum_group = 'Muatan Lokal'
WHERE subject_code = 'MULOK';

INSERT IGNORE INTO subject_curricula (subject_id, curriculum)
SELECT id, 'Kurikulum Merdeka' FROM subjects;

INSERT IGNORE INTO subject_curricula (subject_id, curriculum)
SELECT id, 'Kurikulum 2013' FROM subjects;

INSERT IGNORE INTO class_subjects (class_id, subject_id)
SELECT class.id, subject.id
FROM classes AS class
CROSS JOIN subjects AS subject
WHERE EXISTS (
    SELECT 1 FROM subject_curricula AS mapping
    WHERE mapping.subject_id = subject.id AND mapping.curriculum = class.curriculum
) OR subject.curriculum_group IN ('Madrasah', 'Muatan Lokal');

INSERT IGNORE INTO extracurriculars (activity_code, activity_name) VALUES
('PRAMUKA', 'Pramuka'),
('PMR', 'Palang Merah Remaja'),
('HADRAH', 'Seni Hadrah'),
('TAHFIZ', 'Tahfiz Al-Qur''an'),
('FUTSAL', 'Futsal'),
('PASKIB', 'Paskibra'),
('KIR', 'Karya Ilmiah Remaja');

INSERT IGNORE INTO academic_periods (period_name, school_year, semester, is_active) VALUES
('2026/2027 - Ganjil', '2026/2027', 'Ganjil', 1),
('2026/2027 - Genap', '2026/2027', 'Genap', 0);

INSERT IGNORE INTO teaching_assignments (teacher_id, subject_id, class_id)
SELECT teacher.id, subject.id, class.id
FROM users AS teacher
CROSS JOIN subjects AS subject
CROSS JOIN classes AS class
WHERE teacher.role = 'guru'
  AND (
      teacher.username = CONCAT('guru', LPAD(MOD(subject.id - 1, 15) + 1, 2, '0'))
      OR (teacher.username = 'guru' AND MOD(subject.id - 1, 15) = 0)
  )
  AND NOT EXISTS (
      SELECT 1 FROM teaching_assignments AS existing
      WHERE existing.class_id = class.id AND existing.subject_id = subject.id
  );

INSERT IGNORE INTO grades (
    student_id, assignment_id, academic_period, task_score, midterm_score,
    final_exam_score, achievement_note, status
)
SELECT student.id, assignment.id, '2026/2027 - Ganjil',
       75 + MOD(student.id + subject.id, 21),
       74 + MOD(student.id + subject.id + 4, 22),
       76 + MOD(student.id + subject.id + 7, 20),
       'Menunjukkan perkembangan capaian pembelajaran yang baik.',
       'validated'
FROM students AS student
JOIN teaching_assignments AS assignment ON assignment.class_id = student.class_id
JOIN subjects AS subject ON subject.id = assignment.subject_id;

INSERT IGNORE INTO report_details (
    student_id, academic_period, attendance_sick, attendance_permit,
    attendance_absent, extracurricular, character_note, homeroom_note,
    is_validated, validated_by
)
SELECT student.id, '2026/2027 - Ganjil', MOD(student.id, 3), MOD(student.id, 2), 0,
       'Pramuka; Tahfiz Al-Qur''an',
       'Menunjukkan sikap santun, tanggung jawab, dan gotong royong.',
       'Pertahankan semangat belajar dan tingkatkan kemandirian.',
       1, class.homeroom_id
FROM students AS student
JOIN classes AS class ON class.id = student.class_id;

INSERT IGNORE INTO report_cards (student_id, academic_period, generated_by)
SELECT student.id, '2026/2027 - Ganjil', (SELECT id FROM users WHERE username='operator')
FROM students AS student;

INSERT IGNORE INTO p5_projects (class_id, academic_period, theme, project_name, description)
SELECT id, '2026/2027 - Ganjil', 'Gaya Hidup Berkelanjutan',
       'Madrasah Hijau', 'Membiasakan pengelolaan sampah dan perawatan lingkungan madrasah.'
FROM classes;

INSERT IGNORE INTO p5_assessments (project_id, student_id, achievement_note, is_validated, validated_by)
SELECT project.id, student.id,
       'Berkolaborasi aktif dan menunjukkan kepedulian terhadap lingkungan.',
       1, class.homeroom_id
FROM p5_projects AS project
JOIN students AS student ON student.class_id = project.class_id
JOIN classes AS class ON class.id = student.class_id;