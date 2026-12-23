CREATE DATABASE IF NOT EXISTS belajarku CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
USE belajarku;

CREATE TABLE IF NOT EXISTS users (
  uid VARCHAR(64) PRIMARY KEY,
  name VARCHAR(120) NOT NULL,
  email VARCHAR(160) NOT NULL UNIQUE,
  password_hash VARCHAR(255) NULL,
  jenjang ENUM('SD', 'SMP', 'SMA') NOT NULL DEFAULT 'SMP',
  kelas INT NOT NULL DEFAULT 7,
  photo_path TEXT NULL,
  photo_base64 MEDIUMTEXT NULL,
  bio VARCHAR(500) NULL,
  school_name VARCHAR(160) NULL,
  city VARCHAR(120) NULL,
  phone VARCHAR(30) NULL,
  learning_goal VARCHAR(255) NULL,
  email_verified TINYINT(1) NOT NULL DEFAULT 1,
  streak_days INT NOT NULL DEFAULT 1,
  last_study_date VARCHAR(20) NULL,
  total_study_minutes INT NOT NULL DEFAULT 0,
  xp_points INT NOT NULL DEFAULT 0,
  created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE IF NOT EXISTS subjects (
  id VARCHAR(80) PRIMARY KEY,
  name VARCHAR(120) NOT NULL,
  jenjang ENUM('SD', 'SMP', 'SMA') NOT NULL,
  kelas INT NOT NULL,
  description VARCHAR(255) NOT NULL,
  icon_key VARCHAR(40) NOT NULL,
  color_hex BIGINT NOT NULL
);

CREATE TABLE IF NOT EXISTS lessons (
  id VARCHAR(80) PRIMARY KEY,
  subject_id VARCHAR(80) NOT NULL,
  title VARCHAR(180) NOT NULL,
  jenjang ENUM('SD', 'SMP', 'SMA') NOT NULL,
  kelas INT NOT NULL,
  order_index INT NOT NULL DEFAULT 1,
  duration_minutes INT NOT NULL DEFAULT 10,
  summary VARCHAR(255) NOT NULL,
  content_markdown MEDIUMTEXT NOT NULL,
  is_ai_saved TINYINT(1) NOT NULL DEFAULT 0,
  created_by_uid VARCHAR(64) NULL,
  FOREIGN KEY (subject_id) REFERENCES subjects(id) ON DELETE CASCADE
);

CREATE TABLE IF NOT EXISTS user_lesson_progress (
  user_id VARCHAR(64) NOT NULL,
  lesson_id VARCHAR(80) NOT NULL,
  is_completed TINYINT(1) NOT NULL DEFAULT 0,
  is_bookmarked TINYINT(1) NOT NULL DEFAULT 0,
  updated_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (user_id, lesson_id),
  FOREIGN KEY (user_id) REFERENCES users(uid) ON DELETE CASCADE
);

CREATE TABLE IF NOT EXISTS quiz_questions (
  id VARCHAR(80) PRIMARY KEY,
  lesson_id VARCHAR(80) NOT NULL,
  type ENUM('multipleChoice', 'trueFalse') NOT NULL DEFAULT 'multipleChoice',
  question TEXT NOT NULL,
  options_json JSON NOT NULL,
  correct_index INT NOT NULL,
  explanation TEXT NOT NULL,
  FOREIGN KEY (lesson_id) REFERENCES lessons(id) ON DELETE CASCADE
);

CREATE TABLE IF NOT EXISTS quiz_attempts (
  id VARCHAR(64) PRIMARY KEY,
  user_id VARCHAR(64) NOT NULL,
  lesson_id VARCHAR(80) NOT NULL,
  lesson_title VARCHAR(180) NOT NULL,
  subject_id VARCHAR(80) NOT NULL,
  score INT NOT NULL,
  correct_count INT NOT NULL,
  total_questions INT NOT NULL,
  created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  FOREIGN KEY (user_id) REFERENCES users(uid) ON DELETE CASCADE
);

CREATE TABLE IF NOT EXISTS chat_messages (
  id VARCHAR(64) PRIMARY KEY,
  user_id VARCHAR(64) NOT NULL,
  is_user TINYINT(1) NOT NULL,
  content MEDIUMTEXT NOT NULL,
  subject_id VARCHAR(80) NULL,
  subject_tag VARCHAR(120) NULL,
  image_path TEXT NULL,
  created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  FOREIGN KEY (user_id) REFERENCES users(uid) ON DELETE CASCADE
);

CREATE TABLE IF NOT EXISTS study_logs (
  date_key VARCHAR(20) NOT NULL,
  user_id VARCHAR(64) NOT NULL,
  minutes INT NOT NULL DEFAULT 0,
  PRIMARY KEY (date_key, user_id),
  FOREIGN KEY (user_id) REFERENCES users(uid) ON DELETE CASCADE
);
