SET NAMES utf8mb4;
-- ============================================================
-- 大学成绩管理系统 数据库建表脚本（MySQL 8.x / H2 MySQL 模式兼容）
-- ============================================================
DROP TABLE IF EXISTS score;
DROP TABLE IF EXISTS course_selection;
DROP TABLE IF EXISTS teaching_class;
DROP TABLE IF EXISTS course;
DROP TABLE IF EXISTS student;
DROP TABLE IF EXISTS teacher;
DROP TABLE IF EXISTS clazz;
DROP TABLE IF EXISTS major;
DROP TABLE IF EXISTS sys_user;

-- 1. 专业表
CREATE TABLE major (
  id BIGINT AUTO_INCREMENT PRIMARY KEY,
  major_code VARCHAR(20) NOT NULL,
  major_name VARCHAR(50) NOT NULL,
  department VARCHAR(50) NOT NULL,
  duration INT NOT NULL DEFAULT 4,
  CONSTRAINT uk_major_code UNIQUE (major_code)
);

-- 2. 班级表
CREATE TABLE clazz (
  id BIGINT AUTO_INCREMENT PRIMARY KEY,
  class_name VARCHAR(50) NOT NULL,
  major_id BIGINT NOT NULL,
  grade INT NOT NULL,
  counselor VARCHAR(30),
  CONSTRAINT uk_class_name UNIQUE (class_name)
);
CREATE INDEX idx_clazz_major ON clazz(major_id);

-- 3. 教师表
CREATE TABLE teacher (
  id BIGINT AUTO_INCREMENT PRIMARY KEY,
  teacher_no VARCHAR(20) NOT NULL,
  name VARCHAR(30) NOT NULL,
  gender VARCHAR(4) NOT NULL,
  title VARCHAR(20) NOT NULL,
  department VARCHAR(50) NOT NULL,
  phone VARCHAR(20),
  email VARCHAR(60),
  CONSTRAINT uk_teacher_no UNIQUE (teacher_no)
);

-- 4. 学生表
CREATE TABLE student (
  id BIGINT AUTO_INCREMENT PRIMARY KEY,
  student_no VARCHAR(20) NOT NULL,
  name VARCHAR(30) NOT NULL,
  gender VARCHAR(4) NOT NULL,
  birthday DATE,
  major_id BIGINT NOT NULL,
  class_id BIGINT NOT NULL,
  phone VARCHAR(20),
  email VARCHAR(60),
  enrollment_year INT NOT NULL,
  status INT NOT NULL DEFAULT 1,
  CONSTRAINT uk_student_no UNIQUE (student_no)
);
CREATE INDEX idx_student_class ON student(class_id);
CREATE INDEX idx_student_major ON student(major_id);

-- 5. 课程表
CREATE TABLE course (
  id BIGINT AUTO_INCREMENT PRIMARY KEY,
  course_no VARCHAR(20) NOT NULL,
  name VARCHAR(60) NOT NULL,
  credit DECIMAL(3,1) NOT NULL,
  hours INT NOT NULL,
  course_type VARCHAR(10) NOT NULL,
  department VARCHAR(50) NOT NULL,
  description VARCHAR(255),
  CONSTRAINT uk_course_no UNIQUE (course_no)
);

-- 6. 教学班（开课）表
CREATE TABLE teaching_class (
  id BIGINT AUTO_INCREMENT PRIMARY KEY,
  class_code VARCHAR(30) NOT NULL,
  course_id BIGINT NOT NULL,
  teacher_id BIGINT NOT NULL,
  semester VARCHAR(20) NOT NULL,
  capacity INT NOT NULL DEFAULT 40,
  schedule_info VARCHAR(50),
  location VARCHAR(50),
  CONSTRAINT uk_tc_code UNIQUE (class_code)
);
CREATE INDEX idx_tc_course ON teaching_class(course_id);
CREATE INDEX idx_tc_teacher ON teaching_class(teacher_id);

-- 7. 选课表
CREATE TABLE course_selection (
  id BIGINT AUTO_INCREMENT PRIMARY KEY,
  student_id BIGINT NOT NULL,
  teaching_class_id BIGINT NOT NULL,
  select_time DATETIME NOT NULL,
  status INT NOT NULL DEFAULT 1,
  CONSTRAINT uk_sel_student_tc UNIQUE (student_id, teaching_class_id)
);
CREATE INDEX idx_sel_tc ON course_selection(teaching_class_id);

-- 8. 成绩表
CREATE TABLE score (
  id BIGINT AUTO_INCREMENT PRIMARY KEY,
  student_id BIGINT NOT NULL,
  teaching_class_id BIGINT NOT NULL,
  usual_score DECIMAL(5,1) NOT NULL,
  exam_score DECIMAL(5,1) NOT NULL,
  total_score DECIMAL(5,1) NOT NULL,
  grade_point DECIMAL(3,1) NOT NULL,
  status INT NOT NULL DEFAULT 1,
  created_at DATETIME NOT NULL,
  updated_at DATETIME NOT NULL,
  CONSTRAINT uk_score_student_tc UNIQUE (student_id, teaching_class_id)
);
CREATE INDEX idx_score_tc ON score(teaching_class_id);

-- 9. 系统用户表
CREATE TABLE sys_user (
  id BIGINT AUTO_INCREMENT PRIMARY KEY,
  username VARCHAR(30) NOT NULL,
  password VARCHAR(100) NOT NULL,
  real_name VARCHAR(30) NOT NULL,
  role VARCHAR(10) NOT NULL,
  ref_id BIGINT,
  phone VARCHAR(20),
  email VARCHAR(60),
  status INT NOT NULL DEFAULT 1,
  created_at DATETIME NOT NULL,
  CONSTRAINT uk_user_name UNIQUE (username)
);
