-- ============================================================
-- 大学成绩管理系统 完整数据库脚本（MySQL 8.x）
-- 使用方法：mysql -uroot -p < grade_management.sql
-- ============================================================
SET NAMES utf8mb4;
CREATE DATABASE IF NOT EXISTS grade_management DEFAULT CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci;
USE grade_management;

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

-- ============================================================
-- 大学成绩管理系统 测试数据脚本
-- 包含：1 个管理员、12 名教师、60 名学生（3 个年级、4 个专业、10 个班级）、
--       14 门课程、19 个教学班、3 个学期、选课与成绩全流程记录
-- 默认密码：管理员 admin123，教师/学生 123456
-- ============================================================

-- 专业
INSERT INTO major (id, major_code, major_name, department, duration) VALUES (1, '080902', '软件工程', '工业软件学院', 4);
INSERT INTO major (id, major_code, major_name, department, duration) VALUES (2, '080901', '计算机科学与技术', '信息工程学院', 4);
INSERT INTO major (id, major_code, major_name, department, duration) VALUES (3, '080717T', '人工智能', '信息工程学院', 4);
INSERT INTO major (id, major_code, major_name, department, duration) VALUES (4, '080910T', '数据科学与大数据技术', '信息工程学院', 4);

-- 班级
INSERT INTO clazz (id, class_name, major_id, grade, counselor) VALUES (1, '软工231', 1, 2023, '王芳');
INSERT INTO clazz (id, class_name, major_id, grade, counselor) VALUES (2, '软工241', 1, 2024, '王芳');
INSERT INTO clazz (id, class_name, major_id, grade, counselor) VALUES (3, '软工242', 1, 2024, '李强');
INSERT INTO clazz (id, class_name, major_id, grade, counselor) VALUES (4, '软工251', 1, 2025, '周敏');
INSERT INTO clazz (id, class_name, major_id, grade, counselor) VALUES (5, '计科231', 2, 2023, '陈刚');
INSERT INTO clazz (id, class_name, major_id, grade, counselor) VALUES (6, '计科241', 2, 2024, '陈刚');
INSERT INTO clazz (id, class_name, major_id, grade, counselor) VALUES (7, '计科251', 2, 2025, '刘洋');
INSERT INTO clazz (id, class_name, major_id, grade, counselor) VALUES (8, '智能241', 3, 2024, '赵雪');
INSERT INTO clazz (id, class_name, major_id, grade, counselor) VALUES (9, '大数据241', 4, 2024, '孙磊');
INSERT INTO clazz (id, class_name, major_id, grade, counselor) VALUES (10, '大数据251', 4, 2025, '孙磊');

-- 教师
INSERT INTO teacher (id, teacher_no, name, gender, title, department, phone, email) VALUES (1, 'T001', '刘建国', '男', '教授', '工业软件学院', '13879010001', 'liujg@jxust.edu.cn');
INSERT INTO teacher (id, teacher_no, name, gender, title, department, phone, email) VALUES (2, 'T002', '陈晓明', '男', '副教授', '工业软件学院', '13879010002', 'chenxm@jxust.edu.cn');
INSERT INTO teacher (id, teacher_no, name, gender, title, department, phone, email) VALUES (3, 'T003', '张伟', '男', '教授', '工业软件学院', '13879010003', 'zhangw@jxust.edu.cn');
INSERT INTO teacher (id, teacher_no, name, gender, title, department, phone, email) VALUES (4, 'T004', '李娜', '女', '副教授', '信息工程学院', '13879010004', 'lina@jxust.edu.cn');
INSERT INTO teacher (id, teacher_no, name, gender, title, department, phone, email) VALUES (5, 'T005', '王强', '男', '讲师', '信息工程学院', '13879010005', 'wangq@jxust.edu.cn');
INSERT INTO teacher (id, teacher_no, name, gender, title, department, phone, email) VALUES (6, 'T006', '刘敏', '女', '教授', '信息工程学院', '13879010006', 'liumin@jxust.edu.cn');
INSERT INTO teacher (id, teacher_no, name, gender, title, department, phone, email) VALUES (7, 'T007', '赵鹏', '男', '讲师', '工业软件学院', '13879010007', 'zhaop@jxust.edu.cn');
INSERT INTO teacher (id, teacher_no, name, gender, title, department, phone, email) VALUES (8, 'T008', '黄丽华', '女', '副教授', '工业软件学院', '13879010008', 'huanglh@jxust.edu.cn');
INSERT INTO teacher (id, teacher_no, name, gender, title, department, phone, email) VALUES (9, 'T009', '周涛', '男', '副教授', '信息工程学院', '13879010009', 'zhout@jxust.edu.cn');
INSERT INTO teacher (id, teacher_no, name, gender, title, department, phone, email) VALUES (10, 'T010', '吴静', '女', '教授', '理学院', '13879010010', 'wujing@jxust.edu.cn');
INSERT INTO teacher (id, teacher_no, name, gender, title, department, phone, email) VALUES (11, 'T011', '徐芳芳', '女', '讲师', '外国语学院', '13879010011', 'xuff@jxust.edu.cn');
INSERT INTO teacher (id, teacher_no, name, gender, title, department, phone, email) VALUES (12, 'T012', '郑浩', '男', '讲师', '理学院', '13879010012', 'zhengh@jxust.edu.cn');

-- 学生
INSERT INTO student (id, student_no, name, gender, birthday, major_id, class_id, phone, email, enrollment_year, status) VALUES (1, '1120235700101', '吴浩宇', '男', '2005-01-22', 1, 1, '18379174212', '1120235700101@stu.jxust.edu.cn', 2023, 1);
INSERT INTO student (id, student_no, name, gender, birthday, major_id, class_id, phone, email, enrollment_year, status) VALUES (2, '1120235700102', '宋雨欣', '女', '2005-11-15', 1, 1, '18379688225', '1120235700102@stu.jxust.edu.cn', 2023, 1);
INSERT INTO student (id, student_no, name, gender, birthday, major_id, class_id, phone, email, enrollment_year, status) VALUES (3, '1120235700103', '袁思琪', '女', '2005-02-08', 1, 1, '18379347726', '1120235700103@stu.jxust.edu.cn', 2023, 1);
INSERT INTO student (id, student_no, name, gender, birthday, major_id, class_id, phone, email, enrollment_year, status) VALUES (4, '1120235700104', '赵梦瑶', '女', '2005-03-24', 1, 1, '18379157044', '1120235700104@stu.jxust.edu.cn', 2023, 1);
INSERT INTO student (id, student_no, name, gender, birthday, major_id, class_id, phone, email, enrollment_year, status) VALUES (5, '1120235700105', '于子轩', '男', '2005-04-09', 1, 1, '18379774606', '1120235700105@stu.jxust.edu.cn', 2023, 1);
INSERT INTO student (id, student_no, name, gender, birthday, major_id, class_id, phone, email, enrollment_year, status) VALUES (6, '1120235700106', '彭若曦', '女', '2005-11-17', 1, 1, '18379647013', '1120235700106@stu.jxust.edu.cn', 2023, 1);
INSERT INTO student (id, student_no, name, gender, birthday, major_id, class_id, phone, email, enrollment_year, status) VALUES (7, '1120245700201', '马宇航', '男', '2006-04-20', 1, 2, '18379212431', '1120245700201@stu.jxust.edu.cn', 2024, 1);
INSERT INTO student (id, student_no, name, gender, birthday, major_id, class_id, phone, email, enrollment_year, status) VALUES (8, '1120245700202', '朱静怡', '女', '2006-03-27', 1, 2, '18379635883', '1120245700202@stu.jxust.edu.cn', 2024, 1);
INSERT INTO student (id, student_no, name, gender, birthday, major_id, class_id, phone, email, enrollment_year, status) VALUES (9, '1120245700203', '许欣然', '女', '2006-07-01', 1, 2, '18379756040', '1120245700203@stu.jxust.edu.cn', 2024, 1);
INSERT INTO student (id, student_no, name, gender, birthday, major_id, class_id, phone, email, enrollment_year, status) VALUES (10, '1120245700204', '于雅琪', '女', '2006-07-17', 1, 2, '18379387019', '1120245700204@stu.jxust.edu.cn', 2024, 1);
INSERT INTO student (id, student_no, name, gender, birthday, major_id, class_id, phone, email, enrollment_year, status) VALUES (11, '1120245700205', '李俊杰', '男', '2006-03-22', 1, 2, '18379988209', '1120245700205@stu.jxust.edu.cn', 2024, 1);
INSERT INTO student (id, student_no, name, gender, birthday, major_id, class_id, phone, email, enrollment_year, status) VALUES (12, '1120245700206', '郑佳颖', '女', '2006-02-06', 1, 2, '18379550732', '1120245700206@stu.jxust.edu.cn', 2024, 1);
INSERT INTO student (id, student_no, name, gender, birthday, major_id, class_id, phone, email, enrollment_year, status) VALUES (13, '1120245700301', '何志强', '男', '2006-03-22', 1, 3, '18379708750', '1120245700301@stu.jxust.edu.cn', 2024, 1);
INSERT INTO student (id, student_no, name, gender, birthday, major_id, class_id, phone, email, enrollment_year, status) VALUES (14, '1120245700302', '唐文博', '男', '2006-07-17', 1, 3, '18379802344', '1120245700302@stu.jxust.edu.cn', 2024, 1);
INSERT INTO student (id, student_no, name, gender, birthday, major_id, class_id, phone, email, enrollment_year, status) VALUES (15, '1120245700303', '胡诗涵', '女', '2006-03-17', 1, 3, '18379827124', '1120245700303@stu.jxust.edu.cn', 2024, 1);
INSERT INTO student (id, student_no, name, gender, birthday, major_id, class_id, phone, email, enrollment_year, status) VALUES (16, '1120245700304', '蔡天宇', '男', '2006-04-19', 1, 3, '18379969233', '1120245700304@stu.jxust.edu.cn', 2024, 1);
INSERT INTO student (id, student_no, name, gender, birthday, major_id, class_id, phone, email, enrollment_year, status) VALUES (17, '1120245700305', '赵嘉豪', '男', '2006-12-08', 1, 3, '18379100395', '1120245700305@stu.jxust.edu.cn', 2024, 1);
INSERT INTO student (id, student_no, name, gender, birthday, major_id, class_id, phone, email, enrollment_year, status) VALUES (18, '1120245700306', '吴晓彤', '女', '2006-10-02', 1, 3, '18379424728', '1120245700306@stu.jxust.edu.cn', 2024, 1);
INSERT INTO student (id, student_no, name, gender, birthday, major_id, class_id, phone, email, enrollment_year, status) VALUES (19, '1120255700401', '谢明远', '男', '2007-11-23', 1, 4, '18379273927', '1120255700401@stu.jxust.edu.cn', 2025, 1);
INSERT INTO student (id, student_no, name, gender, birthday, major_id, class_id, phone, email, enrollment_year, status) VALUES (20, '1120255700402', '曾婷婷', '女', '2007-02-21', 1, 4, '18379332554', '1120255700402@stu.jxust.edu.cn', 2025, 1);
INSERT INTO student (id, student_no, name, gender, birthday, major_id, class_id, phone, email, enrollment_year, status) VALUES (21, '1120255700403', '刘雪梅', '女', '2007-06-26', 1, 4, '18379857972', '1120255700403@stu.jxust.edu.cn', 2025, 1);
INSERT INTO student (id, student_no, name, gender, birthday, major_id, class_id, phone, email, enrollment_year, status) VALUES (22, '1120255700404', '郭丽娟', '女', '2007-11-05', 1, 4, '18379727904', '1120255700404@stu.jxust.edu.cn', 2025, 1);
INSERT INTO student (id, student_no, name, gender, birthday, major_id, class_id, phone, email, enrollment_year, status) VALUES (23, '1120255700405', '孙思源', '男', '2007-11-26', 1, 4, '18379410791', '1120255700405@stu.jxust.edu.cn', 2025, 1);
INSERT INTO student (id, student_no, name, gender, birthday, major_id, class_id, phone, email, enrollment_year, status) VALUES (24, '1120255700406', '蒋欣怡', '女', '2007-03-04', 1, 4, '18379185169', '1120255700406@stu.jxust.edu.cn', 2025, 1);
INSERT INTO student (id, student_no, name, gender, birthday, major_id, class_id, phone, email, enrollment_year, status) VALUES (25, '1120235710501', '韩宏伟', '男', '2005-08-15', 2, 5, '18379980973', '1120235710501@stu.jxust.edu.cn', 2023, 1);
INSERT INTO student (id, student_no, name, gender, birthday, major_id, class_id, phone, email, enrollment_year, status) VALUES (26, '1120235710502', '梁语嫣', '女', '2005-12-09', 2, 5, '18379947945', '1120235710502@stu.jxust.edu.cn', 2023, 1);
INSERT INTO student (id, student_no, name, gender, birthday, major_id, class_id, phone, email, enrollment_year, status) VALUES (27, '1120235710503', '田可馨', '女', '2005-06-09', 2, 5, '18379765087', '1120235710503@stu.jxust.edu.cn', 2023, 1);
INSERT INTO student (id, student_no, name, gender, birthday, major_id, class_id, phone, email, enrollment_year, status) VALUES (28, '1120235710504', '杨佳琪', '女', '2005-05-06', 2, 5, '18379845579', '1120235710504@stu.jxust.edu.cn', 2023, 1);
INSERT INTO student (id, student_no, name, gender, birthday, major_id, class_id, phone, email, enrollment_year, status) VALUES (29, '1120235710505', '郭鹏飞', '男', '2005-10-24', 2, 5, '18379425119', '1120235710505@stu.jxust.edu.cn', 2023, 1);
INSERT INTO student (id, student_no, name, gender, birthday, major_id, class_id, phone, email, enrollment_year, status) VALUES (30, '1120235710506', '邓梦洁', '女', '2005-12-13', 2, 5, '18379538321', '1120235710506@stu.jxust.edu.cn', 2023, 1);
INSERT INTO student (id, student_no, name, gender, birthday, major_id, class_id, phone, email, enrollment_year, status) VALUES (31, '1120245710601', '彭家乐', '男', '2006-09-19', 2, 6, '18379604947', '1120245710601@stu.jxust.edu.cn', 2024, 1);
INSERT INTO student (id, student_no, name, gender, birthday, major_id, class_id, phone, email, enrollment_year, status) VALUES (32, '1120245710602', '孙思雨', '女', '2006-10-26', 2, 6, '18379282135', '1120245710602@stu.jxust.edu.cn', 2024, 1);
INSERT INTO student (id, student_no, name, gender, birthday, major_id, class_id, phone, email, enrollment_year, status) VALUES (33, '1120245710603', '宋婉清', '女', '2006-11-28', 2, 6, '18379282002', '1120245710603@stu.jxust.edu.cn', 2024, 1);
INSERT INTO student (id, student_no, name, gender, birthday, major_id, class_id, phone, email, enrollment_year, status) VALUES (34, '1120245710604', '袁梓涵', '女', '2006-07-13', 2, 6, '18379680040', '1120245710604@stu.jxust.edu.cn', 2024, 1);
INSERT INTO student (id, student_no, name, gender, birthday, major_id, class_id, phone, email, enrollment_year, status) VALUES (35, '1120245710605', '罗子健', '男', '2006-11-18', 2, 6, '18379198703', '1120245710605@stu.jxust.edu.cn', 2024, 1);
INSERT INTO student (id, student_no, name, gender, birthday, major_id, class_id, phone, email, enrollment_year, status) VALUES (36, '1120245710606', '林书瑶', '女', '2006-01-03', 2, 6, '18379798309', '1120245710606@stu.jxust.edu.cn', 2024, 1);
INSERT INTO student (id, student_no, name, gender, birthday, major_id, class_id, phone, email, enrollment_year, status) VALUES (37, '1120255710701', '董泽宇', '男', '2007-11-14', 2, 7, '18379387886', '1120255710701@stu.jxust.edu.cn', 2025, 1);
INSERT INTO student (id, student_no, name, gender, birthday, major_id, class_id, phone, email, enrollment_year, status) VALUES (38, '1120255710702', '李嘉怡', '女', '2007-02-26', 2, 7, '18379724843', '1120255710702@stu.jxust.edu.cn', 2025, 1);
INSERT INTO student (id, student_no, name, gender, birthday, major_id, class_id, phone, email, enrollment_year, status) VALUES (39, '1120255710703', '朱秋月', '女', '2007-09-21', 2, 7, '18379165737', '1120255710703@stu.jxust.edu.cn', 2025, 1);
INSERT INTO student (id, student_no, name, gender, birthday, major_id, class_id, phone, email, enrollment_year, status) VALUES (40, '1120255710704', '许美玲', '女', '2007-09-19', 2, 7, '18379569432', '1120255710704@stu.jxust.edu.cn', 2025, 1);
INSERT INTO student (id, student_no, name, gender, birthday, major_id, class_id, phone, email, enrollment_year, status) VALUES (41, '1120255710705', '宋立新', '男', '2007-12-07', 2, 7, '18379853715', '1120255710705@stu.jxust.edu.cn', 2025, 1);
INSERT INTO student (id, student_no, name, gender, birthday, major_id, class_id, phone, email, enrollment_year, status) VALUES (42, '1120255710706', '吴晓燕', '女', '2007-07-05', 2, 7, '18379263498', '1120255710706@stu.jxust.edu.cn', 2025, 1);
INSERT INTO student (id, student_no, name, gender, birthday, major_id, class_id, phone, email, enrollment_year, status) VALUES (43, '1120245720801', '蒋振华', '男', '2006-12-02', 3, 8, '18379369450', '1120245720801@stu.jxust.edu.cn', 2024, 1);
INSERT INTO student (id, student_no, name, gender, birthday, major_id, class_id, phone, email, enrollment_year, status) VALUES (44, '1120245720802', '黄海洋', '男', '2006-02-23', 3, 8, '18379836207', '1120245720802@stu.jxust.edu.cn', 2024, 1);
INSERT INTO student (id, student_no, name, gender, birthday, major_id, class_id, phone, email, enrollment_year, status) VALUES (45, '1120245720803', '张文静', '女', '2006-04-28', 3, 8, '18379157054', '1120245720803@stu.jxust.edu.cn', 2024, 1);
INSERT INTO student (id, student_no, name, gender, birthday, major_id, class_id, phone, email, enrollment_year, status) VALUES (46, '1120245720804', '梁晓东', '男', '2006-12-16', 3, 8, '18379351294', '1120245720804@stu.jxust.edu.cn', 2024, 1);
INSERT INTO student (id, student_no, name, gender, birthday, major_id, class_id, phone, email, enrollment_year, status) VALUES (47, '1120245720805', '曹永康', '男', '2006-05-22', 3, 8, '18379486174', '1120245720805@stu.jxust.edu.cn', 2024, 1);
INSERT INTO student (id, student_no, name, gender, birthday, major_id, class_id, phone, email, enrollment_year, status) VALUES (48, '1120245720806', '潘慧敏', '女', '2006-05-04', 3, 8, '18379629771', '1120245720806@stu.jxust.edu.cn', 2024, 1);
INSERT INTO student (id, student_no, name, gender, birthday, major_id, class_id, phone, email, enrollment_year, status) VALUES (49, '1120245730901', '陈博文', '男', '2006-11-26', 4, 9, '18379291951', '1120245730901@stu.jxust.edu.cn', 2024, 1);
INSERT INTO student (id, student_no, name, gender, birthday, major_id, class_id, phone, email, enrollment_year, status) VALUES (50, '1120245730902', '罗玉兰', '女', '2006-01-28', 4, 9, '18379922592', '1120245730902@stu.jxust.edu.cn', 2024, 1);
INSERT INTO student (id, student_no, name, gender, birthday, major_id, class_id, phone, email, enrollment_year, status) VALUES (51, '1120245730903', '曾丹丹', '女', '2006-10-28', 4, 9, '18379648879', '1120245730903@stu.jxust.edu.cn', 2024, 1);
INSERT INTO student (id, student_no, name, gender, birthday, major_id, class_id, phone, email, enrollment_year, status) VALUES (52, '1120245730904', '刘雨欣', '女', '2006-12-21', 4, 9, '18379290038', '1120245730904@stu.jxust.edu.cn', 2024, 1);
INSERT INTO student (id, student_no, name, gender, birthday, major_id, class_id, phone, email, enrollment_year, status) VALUES (53, '1120245730905', '田一鸣', '男', '2006-02-09', 4, 9, '18379726507', '1120245730905@stu.jxust.edu.cn', 2024, 1);
INSERT INTO student (id, student_no, name, gender, birthday, major_id, class_id, phone, email, enrollment_year, status) VALUES (54, '1120245730906', '韩思琪', '女', '2006-10-19', 4, 9, '18379977205', '1120245730906@stu.jxust.edu.cn', 2024, 1);
INSERT INTO student (id, student_no, name, gender, birthday, major_id, class_id, phone, email, enrollment_year, status) VALUES (55, '1120255731001', '吴成龙', '男', '2007-11-04', 4, 10, '18379886270', '1120255731001@stu.jxust.edu.cn', 2025, 1);
INSERT INTO student (id, student_no, name, gender, birthday, major_id, class_id, phone, email, enrollment_year, status) VALUES (56, '1120255731002', '周梦瑶', '女', '2007-03-07', 4, 10, '18379159987', '1120255731002@stu.jxust.edu.cn', 2025, 1);
INSERT INTO student (id, student_no, name, gender, birthday, major_id, class_id, phone, email, enrollment_year, status) VALUES (57, '1120255731003', '梁若曦', '女', '2007-02-14', 4, 10, '18379497079', '1120255731003@stu.jxust.edu.cn', 2025, 1);
INSERT INTO student (id, student_no, name, gender, birthday, major_id, class_id, phone, email, enrollment_year, status) VALUES (58, '1120255731004', '田静怡', '女', '2007-02-03', 4, 10, '18379697270', '1120255731004@stu.jxust.edu.cn', 2025, 1);
INSERT INTO student (id, student_no, name, gender, birthday, major_id, class_id, phone, email, enrollment_year, status) VALUES (59, '1120255731005', '于德明', '男', '2007-02-12', 4, 10, '18379322395', '1120255731005@stu.jxust.edu.cn', 2025, 1);
INSERT INTO student (id, student_no, name, gender, birthday, major_id, class_id, phone, email, enrollment_year, status) VALUES (60, '1120255731006', '何欣然', '女', '2007-01-05', 4, 10, '18379698110', '1120255731006@stu.jxust.edu.cn', 2025, 1);

-- 课程
INSERT INTO course (id, course_no, name, credit, hours, course_type, department, description) VALUES (1, 'CS101', '程序设计基础', 4.0, 64, '必修', '工业软件学院', 'C 语言程序设计基础，包含语法、数组、函数、指针与结构化程序设计方法');
INSERT INTO course (id, course_no, name, credit, hours, course_type, department, description) VALUES (2, 'CS102', '面向对象程序设计', 3.5, 56, '必修', '工业软件学院', '类与对象、封装继承多态、异常处理与 Java 集合框架');
INSERT INTO course (id, course_no, name, credit, hours, course_type, department, description) VALUES (3, 'CS201', '数据结构', 4.0, 64, '必修', '工业软件学院', '线性表、栈与队列、树与二叉树、图、查找与排序算法');
INSERT INTO course (id, course_no, name, credit, hours, course_type, department, description) VALUES (4, 'CS202', '计算机组成原理', 4.0, 64, '必修', '信息工程学院', '数据表示、运算器、存储系统、指令系统、CPU 与总线');
INSERT INTO course (id, course_no, name, credit, hours, course_type, department, description) VALUES (5, 'CS203', '数据库原理', 3.5, 56, '必修', '信息工程学院', '关系模型、SQL 语言、范式理论、事务与并发控制');
INSERT INTO course (id, course_no, name, credit, hours, course_type, department, description) VALUES (6, 'CS204', '计算机网络', 3.5, 56, '必修', '信息工程学院', 'OSI 与 TCP/IP 体系结构、IP 路由、传输层与应用层协议');
INSERT INTO course (id, course_no, name, credit, hours, course_type, department, description) VALUES (7, 'CS205', '操作系统', 4.0, 64, '必修', '信息工程学院', '进程与线程、处理机调度、内存管理、文件系统与 I/O');
INSERT INTO course (id, course_no, name, credit, hours, course_type, department, description) VALUES (8, 'CS206', 'Java Web应用开发', 3.0, 48, '必修', '工业软件学院', 'Spring Boot 后端开发与 Vue 3 前端开发综合实践');
INSERT INTO course (id, course_no, name, credit, hours, course_type, department, description) VALUES (9, 'CS207', '软件工程导论', 2.5, 40, '必修', '工业软件学院', '软件生命周期、需求工程、结构化与面向对象设计方法、软件测试');
INSERT INTO course (id, course_no, name, credit, hours, course_type, department, description) VALUES (10, 'CS208', '人工智能导论', 2.0, 32, '选修', '信息工程学院', '知识表示、搜索、机器学习与深度学习基础');
INSERT INTO course (id, course_no, name, credit, hours, course_type, department, description) VALUES (11, 'CS209', '大数据技术基础', 2.5, 40, '选修', '信息工程学院', '分布式存储与计算、Hadoop 生态与 Spark 基础');
INSERT INTO course (id, course_no, name, credit, hours, course_type, department, description) VALUES (12, 'MA101', '高等数学A', 5.0, 80, '必修', '理学院', '函数与极限、导数与微分、积分学、微分方程');
INSERT INTO course (id, course_no, name, credit, hours, course_type, department, description) VALUES (13, 'MA102', '线性代数', 3.0, 48, '必修', '理学院', '行列式、矩阵运算、向量组、线性方程组与特征值');
INSERT INTO course (id, course_no, name, credit, hours, course_type, department, description) VALUES (14, 'EN101', '大学英语', 3.0, 48, '必修', '外国语学院', '大学英语听说读写综合训练');

-- 教学班
INSERT INTO teaching_class (id, class_code, course_id, teacher_id, semester, capacity, schedule_info, location) VALUES (1, 'TC-2025-1-CS201-01', 3, 3, '2025-2026-1', 45, '周一 1-2节', '主教楼A302');
INSERT INTO teaching_class (id, class_code, course_id, teacher_id, semester, capacity, schedule_info, location) VALUES (2, 'TC-2025-1-CS102-01', 2, 2, '2025-2026-1', 45, '周二 3-4节', '实验楼B205');
INSERT INTO teaching_class (id, class_code, course_id, teacher_id, semester, capacity, schedule_info, location) VALUES (3, 'TC-2025-1-MA101-01', 12, 10, '2025-2026-1', 50, '周三 1-2节', '主教楼A101');
INSERT INTO teaching_class (id, class_code, course_id, teacher_id, semester, capacity, schedule_info, location) VALUES (4, 'TC-2025-1-MA102-01', 13, 12, '2025-2026-1', 50, '周四 3-4节', '主教楼A103');
INSERT INTO teaching_class (id, class_code, course_id, teacher_id, semester, capacity, schedule_info, location) VALUES (5, 'TC-2025-1-EN101-01', 14, 11, '2025-2026-1', 45, '周五 1-2节', '外语楼C201');
INSERT INTO teaching_class (id, class_code, course_id, teacher_id, semester, capacity, schedule_info, location) VALUES (6, 'TC-2025-2-CS203-01', 5, 4, '2025-2026-2', 40, '周一 3-4节', '实验楼B302');
INSERT INTO teaching_class (id, class_code, course_id, teacher_id, semester, capacity, schedule_info, location) VALUES (7, 'TC-2025-2-CS204-01', 6, 5, '2025-2026-2', 45, '周二 1-2节', '主教楼A205');
INSERT INTO teaching_class (id, class_code, course_id, teacher_id, semester, capacity, schedule_info, location) VALUES (8, 'TC-2025-2-CS205-01', 7, 6, '2025-2026-2', 40, '周三 3-4节', '主教楼A207');
INSERT INTO teaching_class (id, class_code, course_id, teacher_id, semester, capacity, schedule_info, location) VALUES (9, 'TC-2025-2-CS206-01', 8, 7, '2025-2026-2', 40, '周四 1-2节', '实验楼B401');
INSERT INTO teaching_class (id, class_code, course_id, teacher_id, semester, capacity, schedule_info, location) VALUES (10, 'TC-2025-2-CS207-01', 9, 8, '2025-2026-2', 45, '周五 3-4节', '主教楼A301');
INSERT INTO teaching_class (id, class_code, course_id, teacher_id, semester, capacity, schedule_info, location) VALUES (11, 'TC-2026-1-CS206-01', 8, 7, '2026-2027-1', 40, '周一 1-2节', '实验楼B401');
INSERT INTO teaching_class (id, class_code, course_id, teacher_id, semester, capacity, schedule_info, location) VALUES (12, 'TC-2026-1-CS203-01', 5, 4, '2026-2027-1', 40, '周二 3-4节', '实验楼B302');
INSERT INTO teaching_class (id, class_code, course_id, teacher_id, semester, capacity, schedule_info, location) VALUES (13, 'TC-2026-1-CS202-01', 4, 2, '2026-2027-1', 40, '周三 1-2节', '主教楼A208');
INSERT INTO teaching_class (id, class_code, course_id, teacher_id, semester, capacity, schedule_info, location) VALUES (14, 'TC-2026-1-CS208-01', 10, 9, '2026-2027-1', 50, '周四 5-6节', '主教楼A401');
INSERT INTO teaching_class (id, class_code, course_id, teacher_id, semester, capacity, schedule_info, location) VALUES (15, 'TC-2026-1-CS209-01', 11, 8, '2026-2027-1', 45, '周二 5-6节', '实验楼B503');
INSERT INTO teaching_class (id, class_code, course_id, teacher_id, semester, capacity, schedule_info, location) VALUES (16, 'TC-2026-1-CS207-01', 9, 8, '2026-2027-1', 45, '周五 1-2节', '主教楼A305');
INSERT INTO teaching_class (id, class_code, course_id, teacher_id, semester, capacity, schedule_info, location) VALUES (17, 'TC-2026-1-EN101-01', 14, 11, '2026-2027-1', 45, '周四 1-2节', '外语楼C105');
INSERT INTO teaching_class (id, class_code, course_id, teacher_id, semester, capacity, schedule_info, location) VALUES (18, 'TC-2026-1-MA101-01', 12, 10, '2026-2027-1', 50, '周一 5-6节', '主教楼A102');
INSERT INTO teaching_class (id, class_code, course_id, teacher_id, semester, capacity, schedule_info, location) VALUES (19, 'TC-2026-1-CS101-01', 1, 1, '2026-2027-1', 45, '周三 5-6节', '实验楼B101');

-- 选课记录
INSERT INTO course_selection (id, student_id, teaching_class_id, select_time, status) VALUES (1, 1, 1, '2025-09-07 13:52:00', 1);
INSERT INTO course_selection (id, student_id, teaching_class_id, select_time, status) VALUES (2, 2, 1, '2025-09-07 12:59:00', 1);
INSERT INTO course_selection (id, student_id, teaching_class_id, select_time, status) VALUES (3, 3, 1, '2025-09-07 14:56:00', 1);
INSERT INTO course_selection (id, student_id, teaching_class_id, select_time, status) VALUES (4, 4, 1, '2025-09-07 08:18:00', 1);
INSERT INTO course_selection (id, student_id, teaching_class_id, select_time, status) VALUES (5, 5, 1, '2025-09-07 11:08:00', 1);
INSERT INTO course_selection (id, student_id, teaching_class_id, select_time, status) VALUES (6, 6, 1, '2025-09-01 08:58:00', 1);
INSERT INTO course_selection (id, student_id, teaching_class_id, select_time, status) VALUES (7, 25, 1, '2025-09-07 08:07:00', 1);
INSERT INTO course_selection (id, student_id, teaching_class_id, select_time, status) VALUES (8, 26, 1, '2025-09-01 08:46:00', 1);
INSERT INTO course_selection (id, student_id, teaching_class_id, select_time, status) VALUES (9, 27, 1, '2025-09-04 14:25:00', 1);
INSERT INTO course_selection (id, student_id, teaching_class_id, select_time, status) VALUES (10, 28, 1, '2025-09-03 14:55:00', 1);
INSERT INTO course_selection (id, student_id, teaching_class_id, select_time, status) VALUES (11, 29, 1, '2025-09-06 14:55:00', 1);
INSERT INTO course_selection (id, student_id, teaching_class_id, select_time, status) VALUES (12, 30, 1, '2025-09-06 09:31:00', 1);
INSERT INTO course_selection (id, student_id, teaching_class_id, select_time, status) VALUES (13, 1, 2, '2025-09-07 14:38:00', 1);
INSERT INTO course_selection (id, student_id, teaching_class_id, select_time, status) VALUES (14, 2, 2, '2025-09-04 17:09:00', 1);
INSERT INTO course_selection (id, student_id, teaching_class_id, select_time, status) VALUES (15, 3, 2, '2025-09-04 12:21:00', 1);
INSERT INTO course_selection (id, student_id, teaching_class_id, select_time, status) VALUES (16, 4, 2, '2025-09-07 16:48:00', 1);
INSERT INTO course_selection (id, student_id, teaching_class_id, select_time, status) VALUES (17, 5, 2, '2025-09-05 08:42:00', 1);
INSERT INTO course_selection (id, student_id, teaching_class_id, select_time, status) VALUES (18, 6, 2, '2025-09-06 16:12:00', 1);
INSERT INTO course_selection (id, student_id, teaching_class_id, select_time, status) VALUES (19, 7, 2, '2025-09-04 09:10:00', 1);
INSERT INTO course_selection (id, student_id, teaching_class_id, select_time, status) VALUES (20, 8, 2, '2025-09-07 13:20:00', 1);
INSERT INTO course_selection (id, student_id, teaching_class_id, select_time, status) VALUES (21, 9, 2, '2025-09-01 10:26:00', 1);
INSERT INTO course_selection (id, student_id, teaching_class_id, select_time, status) VALUES (22, 10, 2, '2025-09-04 14:52:00', 1);
INSERT INTO course_selection (id, student_id, teaching_class_id, select_time, status) VALUES (23, 11, 2, '2025-09-03 17:30:00', 1);
INSERT INTO course_selection (id, student_id, teaching_class_id, select_time, status) VALUES (24, 12, 2, '2025-09-07 10:22:00', 1);
INSERT INTO course_selection (id, student_id, teaching_class_id, select_time, status) VALUES (25, 14, 2, '2025-09-03 12:33:00', 1);
INSERT INTO course_selection (id, student_id, teaching_class_id, select_time, status) VALUES (26, 15, 2, '2025-09-03 17:19:00', 1);
INSERT INTO course_selection (id, student_id, teaching_class_id, select_time, status) VALUES (27, 16, 2, '2025-09-03 10:36:00', 1);
INSERT INTO course_selection (id, student_id, teaching_class_id, select_time, status) VALUES (28, 17, 2, '2025-09-05 17:36:00', 1);
INSERT INTO course_selection (id, student_id, teaching_class_id, select_time, status) VALUES (29, 18, 2, '2025-09-06 09:39:00', 1);
INSERT INTO course_selection (id, student_id, teaching_class_id, select_time, status) VALUES (30, 7, 3, '2025-09-05 17:41:00', 1);
INSERT INTO course_selection (id, student_id, teaching_class_id, select_time, status) VALUES (31, 8, 3, '2025-09-02 16:54:00', 1);
INSERT INTO course_selection (id, student_id, teaching_class_id, select_time, status) VALUES (32, 9, 3, '2025-09-04 17:44:00', 1);
INSERT INTO course_selection (id, student_id, teaching_class_id, select_time, status) VALUES (33, 10, 3, '2025-09-01 10:10:00', 1);
INSERT INTO course_selection (id, student_id, teaching_class_id, select_time, status) VALUES (34, 11, 3, '2025-09-07 12:36:00', 1);
INSERT INTO course_selection (id, student_id, teaching_class_id, select_time, status) VALUES (35, 12, 3, '2025-09-01 13:24:00', 1);
INSERT INTO course_selection (id, student_id, teaching_class_id, select_time, status) VALUES (36, 13, 3, '2025-09-03 13:21:00', 1);
INSERT INTO course_selection (id, student_id, teaching_class_id, select_time, status) VALUES (37, 14, 3, '2025-09-01 14:54:00', 1);
INSERT INTO course_selection (id, student_id, teaching_class_id, select_time, status) VALUES (38, 15, 3, '2025-09-02 12:00:00', 1);
INSERT INTO course_selection (id, student_id, teaching_class_id, select_time, status) VALUES (39, 16, 3, '2025-09-06 17:26:00', 1);
INSERT INTO course_selection (id, student_id, teaching_class_id, select_time, status) VALUES (40, 17, 3, '2025-09-07 16:17:00', 1);
INSERT INTO course_selection (id, student_id, teaching_class_id, select_time, status) VALUES (41, 18, 3, '2025-09-04 14:23:00', 1);
INSERT INTO course_selection (id, student_id, teaching_class_id, select_time, status) VALUES (42, 31, 3, '2025-09-02 11:15:00', 1);
INSERT INTO course_selection (id, student_id, teaching_class_id, select_time, status) VALUES (43, 32, 3, '2025-09-06 09:20:00', 1);
INSERT INTO course_selection (id, student_id, teaching_class_id, select_time, status) VALUES (44, 33, 3, '2025-09-02 13:52:00', 1);
INSERT INTO course_selection (id, student_id, teaching_class_id, select_time, status) VALUES (45, 34, 3, '2025-09-02 08:37:00', 1);
INSERT INTO course_selection (id, student_id, teaching_class_id, select_time, status) VALUES (46, 35, 3, '2025-09-06 15:33:00', 1);
INSERT INTO course_selection (id, student_id, teaching_class_id, select_time, status) VALUES (47, 36, 3, '2025-09-06 17:03:00', 1);
INSERT INTO course_selection (id, student_id, teaching_class_id, select_time, status) VALUES (48, 43, 3, '2025-09-05 11:12:00', 1);
INSERT INTO course_selection (id, student_id, teaching_class_id, select_time, status) VALUES (49, 44, 3, '2025-09-04 16:36:00', 1);
INSERT INTO course_selection (id, student_id, teaching_class_id, select_time, status) VALUES (50, 46, 3, '2025-09-06 16:51:00', 1);
INSERT INTO course_selection (id, student_id, teaching_class_id, select_time, status) VALUES (51, 47, 3, '2025-09-04 17:43:00', 1);
INSERT INTO course_selection (id, student_id, teaching_class_id, select_time, status) VALUES (52, 48, 3, '2025-09-03 16:18:00', 1);
INSERT INTO course_selection (id, student_id, teaching_class_id, select_time, status) VALUES (53, 49, 3, '2025-09-01 13:56:00', 1);
INSERT INTO course_selection (id, student_id, teaching_class_id, select_time, status) VALUES (54, 50, 3, '2025-09-02 13:51:00', 1);
INSERT INTO course_selection (id, student_id, teaching_class_id, select_time, status) VALUES (55, 51, 3, '2025-09-06 09:37:00', 1);
INSERT INTO course_selection (id, student_id, teaching_class_id, select_time, status) VALUES (56, 52, 3, '2025-09-02 08:46:00', 1);
INSERT INTO course_selection (id, student_id, teaching_class_id, select_time, status) VALUES (57, 53, 3, '2025-09-06 09:20:00', 1);
INSERT INTO course_selection (id, student_id, teaching_class_id, select_time, status) VALUES (58, 54, 3, '2025-09-05 16:05:00', 1);
INSERT INTO course_selection (id, student_id, teaching_class_id, select_time, status) VALUES (59, 7, 4, '2025-09-07 15:08:00', 1);
INSERT INTO course_selection (id, student_id, teaching_class_id, select_time, status) VALUES (60, 8, 4, '2025-09-06 13:37:00', 1);
INSERT INTO course_selection (id, student_id, teaching_class_id, select_time, status) VALUES (61, 9, 4, '2025-09-07 10:14:00', 1);
INSERT INTO course_selection (id, student_id, teaching_class_id, select_time, status) VALUES (62, 10, 4, '2025-09-03 13:12:00', 1);
INSERT INTO course_selection (id, student_id, teaching_class_id, select_time, status) VALUES (63, 11, 4, '2025-09-07 16:50:00', 1);
INSERT INTO course_selection (id, student_id, teaching_class_id, select_time, status) VALUES (64, 12, 4, '2025-09-01 09:11:00', 1);
INSERT INTO course_selection (id, student_id, teaching_class_id, select_time, status) VALUES (65, 31, 4, '2025-09-02 08:00:00', 1);
INSERT INTO course_selection (id, student_id, teaching_class_id, select_time, status) VALUES (66, 32, 4, '2025-09-02 09:35:00', 1);
INSERT INTO course_selection (id, student_id, teaching_class_id, select_time, status) VALUES (67, 33, 4, '2025-09-03 16:41:00', 1);
INSERT INTO course_selection (id, student_id, teaching_class_id, select_time, status) VALUES (68, 34, 4, '2025-09-07 12:45:00', 1);
INSERT INTO course_selection (id, student_id, teaching_class_id, select_time, status) VALUES (69, 35, 4, '2025-09-01 15:15:00', 1);
INSERT INTO course_selection (id, student_id, teaching_class_id, select_time, status) VALUES (70, 36, 4, '2025-09-04 14:17:00', 1);
INSERT INTO course_selection (id, student_id, teaching_class_id, select_time, status) VALUES (71, 49, 4, '2025-09-04 10:17:00', 1);
INSERT INTO course_selection (id, student_id, teaching_class_id, select_time, status) VALUES (72, 50, 4, '2025-09-06 11:29:00', 1);
INSERT INTO course_selection (id, student_id, teaching_class_id, select_time, status) VALUES (73, 51, 4, '2025-09-07 08:53:00', 1);
INSERT INTO course_selection (id, student_id, teaching_class_id, select_time, status) VALUES (74, 52, 4, '2025-09-07 13:35:00', 1);
INSERT INTO course_selection (id, student_id, teaching_class_id, select_time, status) VALUES (75, 53, 4, '2025-09-05 15:41:00', 1);
INSERT INTO course_selection (id, student_id, teaching_class_id, select_time, status) VALUES (76, 54, 4, '2025-09-07 09:57:00', 1);
INSERT INTO course_selection (id, student_id, teaching_class_id, select_time, status) VALUES (77, 7, 5, '2025-09-01 12:13:00', 1);
INSERT INTO course_selection (id, student_id, teaching_class_id, select_time, status) VALUES (78, 8, 5, '2025-09-04 16:41:00', 1);
INSERT INTO course_selection (id, student_id, teaching_class_id, select_time, status) VALUES (79, 9, 5, '2025-09-01 11:48:00', 1);
INSERT INTO course_selection (id, student_id, teaching_class_id, select_time, status) VALUES (80, 10, 5, '2025-09-06 13:18:00', 1);
INSERT INTO course_selection (id, student_id, teaching_class_id, select_time, status) VALUES (81, 11, 5, '2025-09-05 17:55:00', 1);
INSERT INTO course_selection (id, student_id, teaching_class_id, select_time, status) VALUES (82, 12, 5, '2025-09-03 16:14:00', 1);
INSERT INTO course_selection (id, student_id, teaching_class_id, select_time, status) VALUES (83, 13, 5, '2025-09-01 08:58:00', 1);
INSERT INTO course_selection (id, student_id, teaching_class_id, select_time, status) VALUES (84, 14, 5, '2025-09-04 09:42:00', 1);
INSERT INTO course_selection (id, student_id, teaching_class_id, select_time, status) VALUES (85, 15, 5, '2025-09-05 11:39:00', 1);
INSERT INTO course_selection (id, student_id, teaching_class_id, select_time, status) VALUES (86, 16, 5, '2025-09-02 17:58:00', 1);
INSERT INTO course_selection (id, student_id, teaching_class_id, select_time, status) VALUES (87, 17, 5, '2025-09-03 10:04:00', 1);
INSERT INTO course_selection (id, student_id, teaching_class_id, select_time, status) VALUES (88, 18, 5, '2025-09-02 10:59:00', 1);
INSERT INTO course_selection (id, student_id, teaching_class_id, select_time, status) VALUES (89, 31, 5, '2025-09-02 14:19:00', 1);
INSERT INTO course_selection (id, student_id, teaching_class_id, select_time, status) VALUES (90, 33, 5, '2025-09-05 13:54:00', 1);
INSERT INTO course_selection (id, student_id, teaching_class_id, select_time, status) VALUES (91, 34, 5, '2025-09-04 08:32:00', 1);
INSERT INTO course_selection (id, student_id, teaching_class_id, select_time, status) VALUES (92, 35, 5, '2025-09-07 13:04:00', 1);
INSERT INTO course_selection (id, student_id, teaching_class_id, select_time, status) VALUES (93, 36, 5, '2025-09-06 10:32:00', 1);
INSERT INTO course_selection (id, student_id, teaching_class_id, select_time, status) VALUES (94, 44, 5, '2025-09-07 08:37:00', 1);
INSERT INTO course_selection (id, student_id, teaching_class_id, select_time, status) VALUES (95, 45, 5, '2025-09-04 10:32:00', 1);
INSERT INTO course_selection (id, student_id, teaching_class_id, select_time, status) VALUES (96, 46, 5, '2025-09-05 14:48:00', 1);
INSERT INTO course_selection (id, student_id, teaching_class_id, select_time, status) VALUES (97, 47, 5, '2025-09-06 10:47:00', 1);
INSERT INTO course_selection (id, student_id, teaching_class_id, select_time, status) VALUES (98, 48, 5, '2025-09-02 10:30:00', 1);
INSERT INTO course_selection (id, student_id, teaching_class_id, select_time, status) VALUES (99, 49, 5, '2025-09-02 09:17:00', 1);
INSERT INTO course_selection (id, student_id, teaching_class_id, select_time, status) VALUES (100, 50, 5, '2025-09-02 16:22:00', 1);
INSERT INTO course_selection (id, student_id, teaching_class_id, select_time, status) VALUES (101, 51, 5, '2025-09-03 10:05:00', 1);
INSERT INTO course_selection (id, student_id, teaching_class_id, select_time, status) VALUES (102, 52, 5, '2025-09-01 11:25:00', 1);
INSERT INTO course_selection (id, student_id, teaching_class_id, select_time, status) VALUES (103, 53, 5, '2025-09-07 09:50:00', 1);
INSERT INTO course_selection (id, student_id, teaching_class_id, select_time, status) VALUES (104, 54, 5, '2025-09-01 10:08:00', 1);
INSERT INTO course_selection (id, student_id, teaching_class_id, select_time, status) VALUES (105, 1, 6, '2026-02-21 11:12:00', 1);
INSERT INTO course_selection (id, student_id, teaching_class_id, select_time, status) VALUES (106, 2, 6, '2026-02-26 08:05:00', 1);
INSERT INTO course_selection (id, student_id, teaching_class_id, select_time, status) VALUES (107, 3, 6, '2026-02-24 11:04:00', 1);
INSERT INTO course_selection (id, student_id, teaching_class_id, select_time, status) VALUES (108, 4, 6, '2026-02-25 15:00:00', 1);
INSERT INTO course_selection (id, student_id, teaching_class_id, select_time, status) VALUES (109, 5, 6, '2026-02-21 15:07:00', 1);
INSERT INTO course_selection (id, student_id, teaching_class_id, select_time, status) VALUES (110, 6, 6, '2026-02-25 14:03:00', 1);
INSERT INTO course_selection (id, student_id, teaching_class_id, select_time, status) VALUES (111, 7, 6, '2026-02-22 09:54:00', 1);
INSERT INTO course_selection (id, student_id, teaching_class_id, select_time, status) VALUES (112, 8, 6, '2026-02-22 08:09:00', 1);
INSERT INTO course_selection (id, student_id, teaching_class_id, select_time, status) VALUES (113, 9, 6, '2026-02-21 08:42:00', 1);
INSERT INTO course_selection (id, student_id, teaching_class_id, select_time, status) VALUES (114, 10, 6, '2026-02-25 10:50:00', 1);
INSERT INTO course_selection (id, student_id, teaching_class_id, select_time, status) VALUES (115, 11, 6, '2026-02-21 09:24:00', 1);
INSERT INTO course_selection (id, student_id, teaching_class_id, select_time, status) VALUES (116, 12, 6, '2026-02-22 12:12:00', 1);
INSERT INTO course_selection (id, student_id, teaching_class_id, select_time, status) VALUES (117, 25, 6, '2026-02-25 12:34:00', 1);
INSERT INTO course_selection (id, student_id, teaching_class_id, select_time, status) VALUES (118, 26, 6, '2026-02-25 11:57:00', 1);
INSERT INTO course_selection (id, student_id, teaching_class_id, select_time, status) VALUES (119, 27, 6, '2026-02-21 15:46:00', 1);
INSERT INTO course_selection (id, student_id, teaching_class_id, select_time, status) VALUES (120, 29, 6, '2026-02-20 13:08:00', 1);
INSERT INTO course_selection (id, student_id, teaching_class_id, select_time, status) VALUES (121, 30, 6, '2026-02-20 11:57:00', 1);
INSERT INTO course_selection (id, student_id, teaching_class_id, select_time, status) VALUES (122, 31, 6, '2026-02-26 14:01:00', 1);
INSERT INTO course_selection (id, student_id, teaching_class_id, select_time, status) VALUES (123, 33, 6, '2026-02-24 11:08:00', 1);
INSERT INTO course_selection (id, student_id, teaching_class_id, select_time, status) VALUES (124, 34, 6, '2026-02-25 08:34:00', 1);
INSERT INTO course_selection (id, student_id, teaching_class_id, select_time, status) VALUES (125, 35, 6, '2026-02-26 17:22:00', 1);
INSERT INTO course_selection (id, student_id, teaching_class_id, select_time, status) VALUES (126, 36, 6, '2026-02-25 16:09:00', 1);
INSERT INTO course_selection (id, student_id, teaching_class_id, select_time, status) VALUES (127, 1, 7, '2026-02-20 08:21:00', 1);
INSERT INTO course_selection (id, student_id, teaching_class_id, select_time, status) VALUES (128, 2, 7, '2026-02-20 11:47:00', 1);
INSERT INTO course_selection (id, student_id, teaching_class_id, select_time, status) VALUES (129, 4, 7, '2026-02-22 17:43:00', 1);
INSERT INTO course_selection (id, student_id, teaching_class_id, select_time, status) VALUES (130, 5, 7, '2026-02-21 08:55:00', 1);
INSERT INTO course_selection (id, student_id, teaching_class_id, select_time, status) VALUES (131, 6, 7, '2026-02-26 12:16:00', 1);
INSERT INTO course_selection (id, student_id, teaching_class_id, select_time, status) VALUES (132, 7, 7, '2026-02-25 17:20:00', 1);
INSERT INTO course_selection (id, student_id, teaching_class_id, select_time, status) VALUES (133, 8, 7, '2026-02-21 16:17:00', 1);
INSERT INTO course_selection (id, student_id, teaching_class_id, select_time, status) VALUES (134, 9, 7, '2026-02-21 10:29:00', 1);
INSERT INTO course_selection (id, student_id, teaching_class_id, select_time, status) VALUES (135, 10, 7, '2026-02-20 12:08:00', 1);
INSERT INTO course_selection (id, student_id, teaching_class_id, select_time, status) VALUES (136, 12, 7, '2026-02-22 14:03:00', 1);
INSERT INTO course_selection (id, student_id, teaching_class_id, select_time, status) VALUES (137, 25, 7, '2026-02-22 15:33:00', 1);
INSERT INTO course_selection (id, student_id, teaching_class_id, select_time, status) VALUES (138, 26, 7, '2026-02-20 11:48:00', 1);
INSERT INTO course_selection (id, student_id, teaching_class_id, select_time, status) VALUES (139, 27, 7, '2026-02-26 17:02:00', 1);
INSERT INTO course_selection (id, student_id, teaching_class_id, select_time, status) VALUES (140, 28, 7, '2026-02-26 12:52:00', 1);
INSERT INTO course_selection (id, student_id, teaching_class_id, select_time, status) VALUES (141, 29, 7, '2026-02-25 13:55:00', 1);
INSERT INTO course_selection (id, student_id, teaching_class_id, select_time, status) VALUES (142, 30, 7, '2026-02-24 09:51:00', 1);
INSERT INTO course_selection (id, student_id, teaching_class_id, select_time, status) VALUES (143, 31, 7, '2026-02-26 14:30:00', 1);
INSERT INTO course_selection (id, student_id, teaching_class_id, select_time, status) VALUES (144, 32, 7, '2026-02-21 10:11:00', 1);
INSERT INTO course_selection (id, student_id, teaching_class_id, select_time, status) VALUES (145, 33, 7, '2026-02-22 08:39:00', 1);
INSERT INTO course_selection (id, student_id, teaching_class_id, select_time, status) VALUES (146, 34, 7, '2026-02-25 16:16:00', 1);
INSERT INTO course_selection (id, student_id, teaching_class_id, select_time, status) VALUES (147, 35, 7, '2026-02-20 17:04:00', 1);
INSERT INTO course_selection (id, student_id, teaching_class_id, select_time, status) VALUES (148, 36, 7, '2026-02-21 12:44:00', 1);
INSERT INTO course_selection (id, student_id, teaching_class_id, select_time, status) VALUES (149, 1, 8, '2026-02-26 15:31:00', 1);
INSERT INTO course_selection (id, student_id, teaching_class_id, select_time, status) VALUES (150, 2, 8, '2026-02-22 13:58:00', 1);
INSERT INTO course_selection (id, student_id, teaching_class_id, select_time, status) VALUES (151, 3, 8, '2026-02-20 10:58:00', 1);
INSERT INTO course_selection (id, student_id, teaching_class_id, select_time, status) VALUES (152, 4, 8, '2026-02-25 13:39:00', 1);
INSERT INTO course_selection (id, student_id, teaching_class_id, select_time, status) VALUES (153, 5, 8, '2026-02-23 12:09:00', 1);
INSERT INTO course_selection (id, student_id, teaching_class_id, select_time, status) VALUES (154, 6, 8, '2026-02-20 08:51:00', 1);
INSERT INTO course_selection (id, student_id, teaching_class_id, select_time, status) VALUES (155, 25, 8, '2026-02-24 11:13:00', 1);
INSERT INTO course_selection (id, student_id, teaching_class_id, select_time, status) VALUES (156, 26, 8, '2026-02-22 12:31:00', 1);
INSERT INTO course_selection (id, student_id, teaching_class_id, select_time, status) VALUES (157, 27, 8, '2026-02-26 13:04:00', 1);
INSERT INTO course_selection (id, student_id, teaching_class_id, select_time, status) VALUES (158, 28, 8, '2026-02-23 17:36:00', 1);
INSERT INTO course_selection (id, student_id, teaching_class_id, select_time, status) VALUES (159, 29, 8, '2026-02-23 08:41:00', 1);
INSERT INTO course_selection (id, student_id, teaching_class_id, select_time, status) VALUES (160, 30, 8, '2026-02-26 08:22:00', 1);
INSERT INTO course_selection (id, student_id, teaching_class_id, select_time, status) VALUES (161, 2, 9, '2026-02-25 13:43:00', 1);
INSERT INTO course_selection (id, student_id, teaching_class_id, select_time, status) VALUES (162, 3, 9, '2026-02-24 10:16:00', 1);
INSERT INTO course_selection (id, student_id, teaching_class_id, select_time, status) VALUES (163, 4, 9, '2026-02-23 11:12:00', 1);
INSERT INTO course_selection (id, student_id, teaching_class_id, select_time, status) VALUES (164, 5, 9, '2026-02-25 16:32:00', 1);
INSERT INTO course_selection (id, student_id, teaching_class_id, select_time, status) VALUES (165, 6, 9, '2026-02-24 12:30:00', 1);
INSERT INTO course_selection (id, student_id, teaching_class_id, select_time, status) VALUES (166, 8, 9, '2026-02-20 08:43:00', 1);
INSERT INTO course_selection (id, student_id, teaching_class_id, select_time, status) VALUES (167, 9, 9, '2026-02-25 10:20:00', 1);
INSERT INTO course_selection (id, student_id, teaching_class_id, select_time, status) VALUES (168, 10, 9, '2026-02-25 12:50:00', 1);
INSERT INTO course_selection (id, student_id, teaching_class_id, select_time, status) VALUES (169, 11, 9, '2026-02-26 11:13:00', 1);
INSERT INTO course_selection (id, student_id, teaching_class_id, select_time, status) VALUES (170, 13, 9, '2026-02-26 17:48:00', 1);
INSERT INTO course_selection (id, student_id, teaching_class_id, select_time, status) VALUES (171, 14, 9, '2026-02-23 13:37:00', 1);
INSERT INTO course_selection (id, student_id, teaching_class_id, select_time, status) VALUES (172, 15, 9, '2026-02-25 13:57:00', 1);
INSERT INTO course_selection (id, student_id, teaching_class_id, select_time, status) VALUES (173, 16, 9, '2026-02-22 11:58:00', 1);
INSERT INTO course_selection (id, student_id, teaching_class_id, select_time, status) VALUES (174, 17, 9, '2026-02-24 08:11:00', 1);
INSERT INTO course_selection (id, student_id, teaching_class_id, select_time, status) VALUES (175, 18, 9, '2026-02-25 17:50:00', 1);
INSERT INTO course_selection (id, student_id, teaching_class_id, select_time, status) VALUES (176, 25, 9, '2026-02-24 13:26:00', 1);
INSERT INTO course_selection (id, student_id, teaching_class_id, select_time, status) VALUES (177, 26, 9, '2026-02-20 13:03:00', 1);
INSERT INTO course_selection (id, student_id, teaching_class_id, select_time, status) VALUES (178, 27, 9, '2026-02-22 15:21:00', 1);
INSERT INTO course_selection (id, student_id, teaching_class_id, select_time, status) VALUES (179, 28, 9, '2026-02-24 12:42:00', 1);
INSERT INTO course_selection (id, student_id, teaching_class_id, select_time, status) VALUES (180, 29, 9, '2026-02-22 10:35:00', 1);
INSERT INTO course_selection (id, student_id, teaching_class_id, select_time, status) VALUES (181, 30, 9, '2026-02-23 12:06:00', 1);
INSERT INTO course_selection (id, student_id, teaching_class_id, select_time, status) VALUES (182, 1, 10, '2026-02-25 16:02:00', 1);
INSERT INTO course_selection (id, student_id, teaching_class_id, select_time, status) VALUES (183, 2, 10, '2026-02-26 11:17:00', 1);
INSERT INTO course_selection (id, student_id, teaching_class_id, select_time, status) VALUES (184, 3, 10, '2026-02-24 10:14:00', 1);
INSERT INTO course_selection (id, student_id, teaching_class_id, select_time, status) VALUES (185, 4, 10, '2026-02-22 09:47:00', 1);
INSERT INTO course_selection (id, student_id, teaching_class_id, select_time, status) VALUES (186, 5, 10, '2026-02-20 08:45:00', 1);
INSERT INTO course_selection (id, student_id, teaching_class_id, select_time, status) VALUES (187, 6, 10, '2026-02-24 12:18:00', 1);
INSERT INTO course_selection (id, student_id, teaching_class_id, select_time, status) VALUES (188, 7, 10, '2026-02-26 12:41:00', 1);
INSERT INTO course_selection (id, student_id, teaching_class_id, select_time, status) VALUES (189, 8, 10, '2026-02-26 17:30:00', 1);
INSERT INTO course_selection (id, student_id, teaching_class_id, select_time, status) VALUES (190, 9, 10, '2026-02-21 17:25:00', 1);
INSERT INTO course_selection (id, student_id, teaching_class_id, select_time, status) VALUES (191, 10, 10, '2026-02-25 08:24:00', 1);
INSERT INTO course_selection (id, student_id, teaching_class_id, select_time, status) VALUES (192, 12, 10, '2026-02-25 13:05:00', 1);
INSERT INTO course_selection (id, student_id, teaching_class_id, select_time, status) VALUES (193, 13, 10, '2026-02-25 12:11:00', 1);
INSERT INTO course_selection (id, student_id, teaching_class_id, select_time, status) VALUES (194, 14, 10, '2026-02-24 13:21:00', 1);
INSERT INTO course_selection (id, student_id, teaching_class_id, select_time, status) VALUES (195, 15, 10, '2026-02-20 12:36:00', 1);
INSERT INTO course_selection (id, student_id, teaching_class_id, select_time, status) VALUES (196, 16, 10, '2026-02-22 12:30:00', 1);
INSERT INTO course_selection (id, student_id, teaching_class_id, select_time, status) VALUES (197, 17, 10, '2026-02-21 13:52:00', 1);
INSERT INTO course_selection (id, student_id, teaching_class_id, select_time, status) VALUES (198, 18, 10, '2026-02-20 10:34:00', 1);
INSERT INTO course_selection (id, student_id, teaching_class_id, select_time, status) VALUES (199, 25, 10, '2026-02-22 16:41:00', 1);
INSERT INTO course_selection (id, student_id, teaching_class_id, select_time, status) VALUES (200, 26, 10, '2026-02-25 09:30:00', 1);
INSERT INTO course_selection (id, student_id, teaching_class_id, select_time, status) VALUES (201, 27, 10, '2026-02-21 13:43:00', 1);
INSERT INTO course_selection (id, student_id, teaching_class_id, select_time, status) VALUES (202, 28, 10, '2026-02-22 12:12:00', 1);
INSERT INTO course_selection (id, student_id, teaching_class_id, select_time, status) VALUES (203, 29, 10, '2026-02-24 16:40:00', 1);
INSERT INTO course_selection (id, student_id, teaching_class_id, select_time, status) VALUES (204, 30, 10, '2026-02-23 17:42:00', 1);
INSERT INTO course_selection (id, student_id, teaching_class_id, select_time, status) VALUES (205, 31, 10, '2026-02-25 10:48:00', 1);
INSERT INTO course_selection (id, student_id, teaching_class_id, select_time, status) VALUES (206, 32, 10, '2026-02-23 12:23:00', 1);
INSERT INTO course_selection (id, student_id, teaching_class_id, select_time, status) VALUES (207, 33, 10, '2026-02-24 13:48:00', 1);
INSERT INTO course_selection (id, student_id, teaching_class_id, select_time, status) VALUES (208, 34, 10, '2026-02-23 08:35:00', 1);
INSERT INTO course_selection (id, student_id, teaching_class_id, select_time, status) VALUES (209, 35, 10, '2026-02-25 16:13:00', 1);
INSERT INTO course_selection (id, student_id, teaching_class_id, select_time, status) VALUES (210, 36, 10, '2026-02-24 15:18:00', 1);
INSERT INTO course_selection (id, student_id, teaching_class_id, select_time, status) VALUES (211, 7, 11, '2026-09-02 14:15:00', 1);
INSERT INTO course_selection (id, student_id, teaching_class_id, select_time, status) VALUES (212, 8, 11, '2026-09-07 14:38:00', 1);
INSERT INTO course_selection (id, student_id, teaching_class_id, select_time, status) VALUES (213, 9, 11, '2026-09-05 16:57:00', 1);
INSERT INTO course_selection (id, student_id, teaching_class_id, select_time, status) VALUES (214, 10, 11, '2026-09-01 09:31:00', 1);
INSERT INTO course_selection (id, student_id, teaching_class_id, select_time, status) VALUES (215, 11, 11, '2026-09-06 11:11:00', 1);
INSERT INTO course_selection (id, student_id, teaching_class_id, select_time, status) VALUES (216, 12, 11, '2026-09-04 11:08:00', 1);
INSERT INTO course_selection (id, student_id, teaching_class_id, select_time, status) VALUES (217, 13, 11, '2026-09-01 10:32:00', 1);
INSERT INTO course_selection (id, student_id, teaching_class_id, select_time, status) VALUES (218, 14, 11, '2026-09-05 13:50:00', 1);
INSERT INTO course_selection (id, student_id, teaching_class_id, select_time, status) VALUES (219, 15, 11, '2026-09-06 14:55:00', 1);
INSERT INTO course_selection (id, student_id, teaching_class_id, select_time, status) VALUES (220, 16, 11, '2026-09-02 14:47:00', 1);
INSERT INTO course_selection (id, student_id, teaching_class_id, select_time, status) VALUES (221, 17, 11, '2026-09-07 09:39:00', 1);
INSERT INTO course_selection (id, student_id, teaching_class_id, select_time, status) VALUES (222, 18, 11, '2026-09-05 14:17:00', 1);
INSERT INTO course_selection (id, student_id, teaching_class_id, select_time, status) VALUES (223, 7, 12, '2026-09-07 12:24:00', 1);
INSERT INTO course_selection (id, student_id, teaching_class_id, select_time, status) VALUES (224, 8, 12, '2026-09-01 12:52:00', 1);
INSERT INTO course_selection (id, student_id, teaching_class_id, select_time, status) VALUES (225, 9, 12, '2026-09-02 14:18:00', 1);
INSERT INTO course_selection (id, student_id, teaching_class_id, select_time, status) VALUES (226, 10, 12, '2026-09-07 11:39:00', 1);
INSERT INTO course_selection (id, student_id, teaching_class_id, select_time, status) VALUES (227, 11, 12, '2026-09-07 17:05:00', 1);
INSERT INTO course_selection (id, student_id, teaching_class_id, select_time, status) VALUES (228, 12, 12, '2026-09-01 13:52:00', 1);
INSERT INTO course_selection (id, student_id, teaching_class_id, select_time, status) VALUES (229, 13, 12, '2026-09-06 08:24:00', 1);
INSERT INTO course_selection (id, student_id, teaching_class_id, select_time, status) VALUES (230, 14, 12, '2026-09-03 14:06:00', 1);
INSERT INTO course_selection (id, student_id, teaching_class_id, select_time, status) VALUES (231, 15, 12, '2026-09-05 14:19:00', 1);
INSERT INTO course_selection (id, student_id, teaching_class_id, select_time, status) VALUES (232, 16, 12, '2026-09-02 08:02:00', 1);
INSERT INTO course_selection (id, student_id, teaching_class_id, select_time, status) VALUES (233, 17, 12, '2026-09-07 16:07:00', 1);
INSERT INTO course_selection (id, student_id, teaching_class_id, select_time, status) VALUES (234, 18, 12, '2026-09-07 13:04:00', 1);
INSERT INTO course_selection (id, student_id, teaching_class_id, select_time, status) VALUES (235, 31, 12, '2026-09-05 13:42:00', 1);
INSERT INTO course_selection (id, student_id, teaching_class_id, select_time, status) VALUES (236, 32, 12, '2026-09-02 12:13:00', 1);
INSERT INTO course_selection (id, student_id, teaching_class_id, select_time, status) VALUES (237, 33, 12, '2026-09-01 14:53:00', 1);
INSERT INTO course_selection (id, student_id, teaching_class_id, select_time, status) VALUES (238, 34, 12, '2026-09-07 17:07:00', 1);
INSERT INTO course_selection (id, student_id, teaching_class_id, select_time, status) VALUES (239, 35, 12, '2026-09-06 15:26:00', 1);
INSERT INTO course_selection (id, student_id, teaching_class_id, select_time, status) VALUES (240, 36, 12, '2026-09-03 16:28:00', 1);
INSERT INTO course_selection (id, student_id, teaching_class_id, select_time, status) VALUES (241, 31, 13, '2026-09-04 15:19:00', 1);
INSERT INTO course_selection (id, student_id, teaching_class_id, select_time, status) VALUES (242, 32, 13, '2026-09-01 15:10:00', 1);
INSERT INTO course_selection (id, student_id, teaching_class_id, select_time, status) VALUES (243, 33, 13, '2026-09-02 17:51:00', 1);
INSERT INTO course_selection (id, student_id, teaching_class_id, select_time, status) VALUES (244, 34, 13, '2026-09-02 08:40:00', 1);
INSERT INTO course_selection (id, student_id, teaching_class_id, select_time, status) VALUES (245, 35, 13, '2026-09-02 15:21:00', 1);
INSERT INTO course_selection (id, student_id, teaching_class_id, select_time, status) VALUES (246, 36, 13, '2026-09-06 14:49:00', 1);
INSERT INTO course_selection (id, student_id, teaching_class_id, select_time, status) VALUES (247, 43, 13, '2026-09-04 08:04:00', 1);
INSERT INTO course_selection (id, student_id, teaching_class_id, select_time, status) VALUES (248, 44, 13, '2026-09-04 13:30:00', 1);
INSERT INTO course_selection (id, student_id, teaching_class_id, select_time, status) VALUES (249, 45, 13, '2026-09-05 17:35:00', 1);
INSERT INTO course_selection (id, student_id, teaching_class_id, select_time, status) VALUES (250, 46, 13, '2026-09-03 16:39:00', 1);
INSERT INTO course_selection (id, student_id, teaching_class_id, select_time, status) VALUES (251, 47, 13, '2026-09-07 11:34:00', 1);
INSERT INTO course_selection (id, student_id, teaching_class_id, select_time, status) VALUES (252, 48, 13, '2026-09-02 16:44:00', 1);
INSERT INTO course_selection (id, student_id, teaching_class_id, select_time, status) VALUES (253, 7, 14, '2026-09-04 08:17:00', 1);
INSERT INTO course_selection (id, student_id, teaching_class_id, select_time, status) VALUES (254, 8, 14, '2026-09-07 16:30:00', 1);
INSERT INTO course_selection (id, student_id, teaching_class_id, select_time, status) VALUES (255, 9, 14, '2026-09-01 16:57:00', 1);
INSERT INTO course_selection (id, student_id, teaching_class_id, select_time, status) VALUES (256, 10, 14, '2026-09-03 08:24:00', 1);
INSERT INTO course_selection (id, student_id, teaching_class_id, select_time, status) VALUES (257, 11, 14, '2026-09-02 08:02:00', 1);
INSERT INTO course_selection (id, student_id, teaching_class_id, select_time, status) VALUES (258, 12, 14, '2026-09-06 09:38:00', 1);
INSERT INTO course_selection (id, student_id, teaching_class_id, select_time, status) VALUES (259, 13, 14, '2026-09-06 09:37:00', 1);
INSERT INTO course_selection (id, student_id, teaching_class_id, select_time, status) VALUES (260, 14, 14, '2026-09-03 14:28:00', 1);
INSERT INTO course_selection (id, student_id, teaching_class_id, select_time, status) VALUES (261, 15, 14, '2026-09-05 12:33:00', 1);
INSERT INTO course_selection (id, student_id, teaching_class_id, select_time, status) VALUES (262, 16, 14, '2026-09-07 14:36:00', 1);
INSERT INTO course_selection (id, student_id, teaching_class_id, select_time, status) VALUES (263, 17, 14, '2026-09-03 16:43:00', 1);
INSERT INTO course_selection (id, student_id, teaching_class_id, select_time, status) VALUES (264, 18, 14, '2026-09-03 08:46:00', 1);
INSERT INTO course_selection (id, student_id, teaching_class_id, select_time, status) VALUES (265, 31, 14, '2026-09-05 08:59:00', 1);
INSERT INTO course_selection (id, student_id, teaching_class_id, select_time, status) VALUES (266, 32, 14, '2026-09-07 09:01:00', 1);
INSERT INTO course_selection (id, student_id, teaching_class_id, select_time, status) VALUES (267, 33, 14, '2026-09-05 12:00:00', 1);
INSERT INTO course_selection (id, student_id, teaching_class_id, select_time, status) VALUES (268, 34, 14, '2026-09-06 09:08:00', 1);
INSERT INTO course_selection (id, student_id, teaching_class_id, select_time, status) VALUES (269, 35, 14, '2026-09-03 14:44:00', 1);
INSERT INTO course_selection (id, student_id, teaching_class_id, select_time, status) VALUES (270, 36, 14, '2026-09-02 12:33:00', 1);
INSERT INTO course_selection (id, student_id, teaching_class_id, select_time, status) VALUES (271, 37, 14, '2026-09-06 14:32:00', 1);
INSERT INTO course_selection (id, student_id, teaching_class_id, select_time, status) VALUES (272, 38, 14, '2026-09-06 14:29:00', 1);
INSERT INTO course_selection (id, student_id, teaching_class_id, select_time, status) VALUES (273, 39, 14, '2026-09-07 14:45:00', 1);
INSERT INTO course_selection (id, student_id, teaching_class_id, select_time, status) VALUES (274, 41, 14, '2026-09-02 10:04:00', 1);
INSERT INTO course_selection (id, student_id, teaching_class_id, select_time, status) VALUES (275, 42, 14, '2026-09-01 14:39:00', 1);
INSERT INTO course_selection (id, student_id, teaching_class_id, select_time, status) VALUES (276, 43, 14, '2026-09-06 17:54:00', 1);
INSERT INTO course_selection (id, student_id, teaching_class_id, select_time, status) VALUES (277, 44, 14, '2026-09-06 09:02:00', 1);
INSERT INTO course_selection (id, student_id, teaching_class_id, select_time, status) VALUES (278, 45, 14, '2026-09-04 09:15:00', 1);
INSERT INTO course_selection (id, student_id, teaching_class_id, select_time, status) VALUES (279, 46, 14, '2026-09-04 09:17:00', 1);
INSERT INTO course_selection (id, student_id, teaching_class_id, select_time, status) VALUES (280, 47, 14, '2026-09-03 15:16:00', 1);
INSERT INTO course_selection (id, student_id, teaching_class_id, select_time, status) VALUES (281, 48, 14, '2026-09-03 16:23:00', 1);
INSERT INTO course_selection (id, student_id, teaching_class_id, select_time, status) VALUES (282, 49, 14, '2026-09-01 12:04:00', 1);
INSERT INTO course_selection (id, student_id, teaching_class_id, select_time, status) VALUES (283, 50, 14, '2026-09-04 12:21:00', 1);
INSERT INTO course_selection (id, student_id, teaching_class_id, select_time, status) VALUES (284, 51, 14, '2026-09-03 08:35:00', 1);
INSERT INTO course_selection (id, student_id, teaching_class_id, select_time, status) VALUES (285, 52, 14, '2026-09-04 16:53:00', 1);
INSERT INTO course_selection (id, student_id, teaching_class_id, select_time, status) VALUES (286, 53, 14, '2026-09-01 16:21:00', 1);
INSERT INTO course_selection (id, student_id, teaching_class_id, select_time, status) VALUES (287, 54, 14, '2026-09-02 16:56:00', 1);
INSERT INTO course_selection (id, student_id, teaching_class_id, select_time, status) VALUES (288, 55, 14, '2026-09-03 16:25:00', 1);
INSERT INTO course_selection (id, student_id, teaching_class_id, select_time, status) VALUES (289, 57, 14, '2026-09-01 16:37:00', 1);
INSERT INTO course_selection (id, student_id, teaching_class_id, select_time, status) VALUES (290, 58, 14, '2026-09-02 12:44:00', 1);
INSERT INTO course_selection (id, student_id, teaching_class_id, select_time, status) VALUES (291, 59, 14, '2026-09-02 13:19:00', 1);
INSERT INTO course_selection (id, student_id, teaching_class_id, select_time, status) VALUES (292, 7, 15, '2026-09-07 10:13:00', 1);
INSERT INTO course_selection (id, student_id, teaching_class_id, select_time, status) VALUES (293, 8, 15, '2026-09-01 16:16:00', 1);
INSERT INTO course_selection (id, student_id, teaching_class_id, select_time, status) VALUES (294, 9, 15, '2026-09-02 08:08:00', 1);
INSERT INTO course_selection (id, student_id, teaching_class_id, select_time, status) VALUES (295, 11, 15, '2026-09-05 10:03:00', 1);
INSERT INTO course_selection (id, student_id, teaching_class_id, select_time, status) VALUES (296, 12, 15, '2026-09-06 12:07:00', 1);
INSERT INTO course_selection (id, student_id, teaching_class_id, select_time, status) VALUES (297, 49, 15, '2026-09-02 13:30:00', 1);
INSERT INTO course_selection (id, student_id, teaching_class_id, select_time, status) VALUES (298, 50, 15, '2026-09-05 17:58:00', 1);
INSERT INTO course_selection (id, student_id, teaching_class_id, select_time, status) VALUES (299, 51, 15, '2026-09-07 16:24:00', 1);
INSERT INTO course_selection (id, student_id, teaching_class_id, select_time, status) VALUES (300, 52, 15, '2026-09-01 09:06:00', 1);
INSERT INTO course_selection (id, student_id, teaching_class_id, select_time, status) VALUES (301, 53, 15, '2026-09-06 17:40:00', 1);
INSERT INTO course_selection (id, student_id, teaching_class_id, select_time, status) VALUES (302, 54, 15, '2026-09-01 12:42:00', 1);
INSERT INTO course_selection (id, student_id, teaching_class_id, select_time, status) VALUES (303, 55, 15, '2026-09-07 10:46:00', 1);
INSERT INTO course_selection (id, student_id, teaching_class_id, select_time, status) VALUES (304, 56, 15, '2026-09-06 16:24:00', 1);
INSERT INTO course_selection (id, student_id, teaching_class_id, select_time, status) VALUES (305, 57, 15, '2026-09-02 13:22:00', 1);
INSERT INTO course_selection (id, student_id, teaching_class_id, select_time, status) VALUES (306, 58, 15, '2026-09-02 16:09:00', 1);
INSERT INTO course_selection (id, student_id, teaching_class_id, select_time, status) VALUES (307, 59, 15, '2026-09-07 11:25:00', 1);
INSERT INTO course_selection (id, student_id, teaching_class_id, select_time, status) VALUES (308, 60, 15, '2026-09-07 10:31:00', 1);
INSERT INTO course_selection (id, student_id, teaching_class_id, select_time, status) VALUES (309, 7, 16, '2026-09-04 10:08:00', 1);
INSERT INTO course_selection (id, student_id, teaching_class_id, select_time, status) VALUES (310, 8, 16, '2026-09-04 08:35:00', 1);
INSERT INTO course_selection (id, student_id, teaching_class_id, select_time, status) VALUES (311, 9, 16, '2026-09-07 16:02:00', 1);
INSERT INTO course_selection (id, student_id, teaching_class_id, select_time, status) VALUES (312, 10, 16, '2026-09-01 13:44:00', 1);
INSERT INTO course_selection (id, student_id, teaching_class_id, select_time, status) VALUES (313, 11, 16, '2026-09-02 14:56:00', 1);
INSERT INTO course_selection (id, student_id, teaching_class_id, select_time, status) VALUES (314, 12, 16, '2026-09-04 10:48:00', 1);
INSERT INTO course_selection (id, student_id, teaching_class_id, select_time, status) VALUES (315, 31, 16, '2026-09-03 11:11:00', 1);
INSERT INTO course_selection (id, student_id, teaching_class_id, select_time, status) VALUES (316, 32, 16, '2026-09-07 15:13:00', 1);
INSERT INTO course_selection (id, student_id, teaching_class_id, select_time, status) VALUES (317, 33, 16, '2026-09-02 13:45:00', 1);
INSERT INTO course_selection (id, student_id, teaching_class_id, select_time, status) VALUES (318, 34, 16, '2026-09-04 08:28:00', 1);
INSERT INTO course_selection (id, student_id, teaching_class_id, select_time, status) VALUES (319, 35, 16, '2026-09-03 11:44:00', 1);
INSERT INTO course_selection (id, student_id, teaching_class_id, select_time, status) VALUES (320, 36, 16, '2026-09-04 11:17:00', 1);
INSERT INTO course_selection (id, student_id, teaching_class_id, select_time, status) VALUES (321, 43, 16, '2026-09-03 08:51:00', 1);
INSERT INTO course_selection (id, student_id, teaching_class_id, select_time, status) VALUES (322, 44, 16, '2026-09-06 10:51:00', 1);
INSERT INTO course_selection (id, student_id, teaching_class_id, select_time, status) VALUES (323, 45, 16, '2026-09-06 09:34:00', 1);
INSERT INTO course_selection (id, student_id, teaching_class_id, select_time, status) VALUES (324, 46, 16, '2026-09-07 14:22:00', 1);
INSERT INTO course_selection (id, student_id, teaching_class_id, select_time, status) VALUES (325, 47, 16, '2026-09-02 13:26:00', 1);
INSERT INTO course_selection (id, student_id, teaching_class_id, select_time, status) VALUES (326, 49, 16, '2026-09-07 11:59:00', 1);
INSERT INTO course_selection (id, student_id, teaching_class_id, select_time, status) VALUES (327, 50, 16, '2026-09-01 11:07:00', 1);
INSERT INTO course_selection (id, student_id, teaching_class_id, select_time, status) VALUES (328, 51, 16, '2026-09-03 12:57:00', 1);
INSERT INTO course_selection (id, student_id, teaching_class_id, select_time, status) VALUES (329, 52, 16, '2026-09-06 08:54:00', 1);
INSERT INTO course_selection (id, student_id, teaching_class_id, select_time, status) VALUES (330, 53, 16, '2026-09-04 11:52:00', 1);
INSERT INTO course_selection (id, student_id, teaching_class_id, select_time, status) VALUES (331, 54, 16, '2026-09-03 16:48:00', 1);
INSERT INTO course_selection (id, student_id, teaching_class_id, select_time, status) VALUES (332, 7, 17, '2026-09-07 11:07:00', 1);
INSERT INTO course_selection (id, student_id, teaching_class_id, select_time, status) VALUES (333, 8, 17, '2026-09-02 09:57:00', 1);
INSERT INTO course_selection (id, student_id, teaching_class_id, select_time, status) VALUES (334, 9, 17, '2026-09-04 15:05:00', 1);
INSERT INTO course_selection (id, student_id, teaching_class_id, select_time, status) VALUES (335, 10, 17, '2026-09-07 12:11:00', 1);
INSERT INTO course_selection (id, student_id, teaching_class_id, select_time, status) VALUES (336, 11, 17, '2026-09-02 09:53:00', 1);
INSERT INTO course_selection (id, student_id, teaching_class_id, select_time, status) VALUES (337, 12, 17, '2026-09-01 17:29:00', 1);
INSERT INTO course_selection (id, student_id, teaching_class_id, select_time, status) VALUES (338, 13, 17, '2026-09-04 12:27:00', 1);
INSERT INTO course_selection (id, student_id, teaching_class_id, select_time, status) VALUES (339, 14, 17, '2026-09-03 09:24:00', 1);
INSERT INTO course_selection (id, student_id, teaching_class_id, select_time, status) VALUES (340, 15, 17, '2026-09-02 14:37:00', 1);
INSERT INTO course_selection (id, student_id, teaching_class_id, select_time, status) VALUES (341, 16, 17, '2026-09-05 08:19:00', 1);
INSERT INTO course_selection (id, student_id, teaching_class_id, select_time, status) VALUES (342, 17, 17, '2026-09-02 13:04:00', 1);
INSERT INTO course_selection (id, student_id, teaching_class_id, select_time, status) VALUES (343, 18, 17, '2026-09-02 12:05:00', 1);
INSERT INTO course_selection (id, student_id, teaching_class_id, select_time, status) VALUES (344, 31, 17, '2026-09-06 15:20:00', 1);
INSERT INTO course_selection (id, student_id, teaching_class_id, select_time, status) VALUES (345, 32, 17, '2026-09-07 13:57:00', 1);
INSERT INTO course_selection (id, student_id, teaching_class_id, select_time, status) VALUES (346, 33, 17, '2026-09-01 08:35:00', 1);
INSERT INTO course_selection (id, student_id, teaching_class_id, select_time, status) VALUES (347, 34, 17, '2026-09-05 11:01:00', 1);
INSERT INTO course_selection (id, student_id, teaching_class_id, select_time, status) VALUES (348, 35, 17, '2026-09-03 08:07:00', 1);
INSERT INTO course_selection (id, student_id, teaching_class_id, select_time, status) VALUES (349, 36, 17, '2026-09-01 17:38:00', 1);
INSERT INTO course_selection (id, student_id, teaching_class_id, select_time, status) VALUES (350, 43, 17, '2026-09-01 14:58:00', 1);
INSERT INTO course_selection (id, student_id, teaching_class_id, select_time, status) VALUES (351, 44, 17, '2026-09-07 11:25:00', 1);
INSERT INTO course_selection (id, student_id, teaching_class_id, select_time, status) VALUES (352, 45, 17, '2026-09-01 14:26:00', 1);
INSERT INTO course_selection (id, student_id, teaching_class_id, select_time, status) VALUES (353, 46, 17, '2026-09-03 10:52:00', 1);
INSERT INTO course_selection (id, student_id, teaching_class_id, select_time, status) VALUES (354, 47, 17, '2026-09-02 10:26:00', 1);
INSERT INTO course_selection (id, student_id, teaching_class_id, select_time, status) VALUES (355, 48, 17, '2026-09-07 15:35:00', 1);
INSERT INTO course_selection (id, student_id, teaching_class_id, select_time, status) VALUES (356, 49, 17, '2026-09-07 11:33:00', 1);
INSERT INTO course_selection (id, student_id, teaching_class_id, select_time, status) VALUES (357, 50, 17, '2026-09-04 09:32:00', 1);
INSERT INTO course_selection (id, student_id, teaching_class_id, select_time, status) VALUES (358, 51, 17, '2026-09-01 11:41:00', 1);
INSERT INTO course_selection (id, student_id, teaching_class_id, select_time, status) VALUES (359, 52, 17, '2026-09-07 12:58:00', 1);
INSERT INTO course_selection (id, student_id, teaching_class_id, select_time, status) VALUES (360, 53, 17, '2026-09-05 09:39:00', 1);
INSERT INTO course_selection (id, student_id, teaching_class_id, select_time, status) VALUES (361, 54, 17, '2026-09-01 11:05:00', 1);
INSERT INTO course_selection (id, student_id, teaching_class_id, select_time, status) VALUES (362, 19, 18, '2026-09-06 09:42:00', 1);
INSERT INTO course_selection (id, student_id, teaching_class_id, select_time, status) VALUES (363, 20, 18, '2026-09-07 16:00:00', 1);
INSERT INTO course_selection (id, student_id, teaching_class_id, select_time, status) VALUES (364, 21, 18, '2026-09-03 12:57:00', 1);
INSERT INTO course_selection (id, student_id, teaching_class_id, select_time, status) VALUES (365, 22, 18, '2026-09-07 12:16:00', 1);
INSERT INTO course_selection (id, student_id, teaching_class_id, select_time, status) VALUES (366, 23, 18, '2026-09-05 09:20:00', 1);
INSERT INTO course_selection (id, student_id, teaching_class_id, select_time, status) VALUES (367, 24, 18, '2026-09-04 08:53:00', 1);
INSERT INTO course_selection (id, student_id, teaching_class_id, select_time, status) VALUES (368, 38, 18, '2026-09-01 12:13:00', 1);
INSERT INTO course_selection (id, student_id, teaching_class_id, select_time, status) VALUES (369, 39, 18, '2026-09-05 12:49:00', 1);
INSERT INTO course_selection (id, student_id, teaching_class_id, select_time, status) VALUES (370, 40, 18, '2026-09-04 13:12:00', 1);
INSERT INTO course_selection (id, student_id, teaching_class_id, select_time, status) VALUES (371, 41, 18, '2026-09-06 16:39:00', 1);
INSERT INTO course_selection (id, student_id, teaching_class_id, select_time, status) VALUES (372, 42, 18, '2026-09-03 15:56:00', 1);
INSERT INTO course_selection (id, student_id, teaching_class_id, select_time, status) VALUES (373, 56, 18, '2026-09-03 14:29:00', 1);
INSERT INTO course_selection (id, student_id, teaching_class_id, select_time, status) VALUES (374, 57, 18, '2026-09-05 10:11:00', 1);
INSERT INTO course_selection (id, student_id, teaching_class_id, select_time, status) VALUES (375, 58, 18, '2026-09-04 08:03:00', 1);
INSERT INTO course_selection (id, student_id, teaching_class_id, select_time, status) VALUES (376, 59, 18, '2026-09-07 12:43:00', 1);
INSERT INTO course_selection (id, student_id, teaching_class_id, select_time, status) VALUES (377, 19, 19, '2026-09-01 09:00:00', 1);
INSERT INTO course_selection (id, student_id, teaching_class_id, select_time, status) VALUES (378, 20, 19, '2026-09-04 13:31:00', 1);
INSERT INTO course_selection (id, student_id, teaching_class_id, select_time, status) VALUES (379, 21, 19, '2026-09-03 10:21:00', 1);
INSERT INTO course_selection (id, student_id, teaching_class_id, select_time, status) VALUES (380, 22, 19, '2026-09-02 17:10:00', 1);
INSERT INTO course_selection (id, student_id, teaching_class_id, select_time, status) VALUES (381, 24, 19, '2026-09-05 13:14:00', 1);
INSERT INTO course_selection (id, student_id, teaching_class_id, select_time, status) VALUES (382, 37, 19, '2026-09-03 11:11:00', 1);
INSERT INTO course_selection (id, student_id, teaching_class_id, select_time, status) VALUES (383, 38, 19, '2026-09-07 14:29:00', 1);
INSERT INTO course_selection (id, student_id, teaching_class_id, select_time, status) VALUES (384, 39, 19, '2026-09-01 09:35:00', 1);
INSERT INTO course_selection (id, student_id, teaching_class_id, select_time, status) VALUES (385, 40, 19, '2026-09-02 12:27:00', 1);
INSERT INTO course_selection (id, student_id, teaching_class_id, select_time, status) VALUES (386, 41, 19, '2026-09-01 10:56:00', 1);
INSERT INTO course_selection (id, student_id, teaching_class_id, select_time, status) VALUES (387, 42, 19, '2026-09-05 17:39:00', 1);
INSERT INTO course_selection (id, student_id, teaching_class_id, select_time, status) VALUES (388, 55, 19, '2026-09-06 08:26:00', 1);
INSERT INTO course_selection (id, student_id, teaching_class_id, select_time, status) VALUES (389, 56, 19, '2026-09-02 09:47:00', 1);
INSERT INTO course_selection (id, student_id, teaching_class_id, select_time, status) VALUES (390, 57, 19, '2026-09-02 16:25:00', 1);
INSERT INTO course_selection (id, student_id, teaching_class_id, select_time, status) VALUES (391, 58, 19, '2026-09-01 09:13:00', 1);
INSERT INTO course_selection (id, student_id, teaching_class_id, select_time, status) VALUES (392, 59, 19, '2026-09-02 10:23:00', 1);

-- 成绩
INSERT INTO score (id, student_id, teaching_class_id, usual_score, exam_score, total_score, grade_point, status, created_at, updated_at) VALUES (1, 1, 1, 59.0, 68.0, 64.4, 1.5, 2, '2026-01-12 16:17:00', '2026-01-12 16:17:00');
INSERT INTO score (id, student_id, teaching_class_id, usual_score, exam_score, total_score, grade_point, status, created_at, updated_at) VALUES (2, 2, 1, 78.0, 82.0, 80.4, 3.0, 2, '2026-01-12 16:23:00', '2026-01-12 16:23:00');
INSERT INTO score (id, student_id, teaching_class_id, usual_score, exam_score, total_score, grade_point, status, created_at, updated_at) VALUES (3, 3, 1, 68.0, 59.0, 62.6, 1.0, 2, '2026-01-12 16:24:00', '2026-01-12 16:24:00');
INSERT INTO score (id, student_id, teaching_class_id, usual_score, exam_score, total_score, grade_point, status, created_at, updated_at) VALUES (4, 4, 1, 78.0, 87.0, 83.4, 3.3, 2, '2026-01-12 16:21:00', '2026-01-12 16:21:00');
INSERT INTO score (id, student_id, teaching_class_id, usual_score, exam_score, total_score, grade_point, status, created_at, updated_at) VALUES (5, 5, 1, 43.0, 51.0, 47.8, 0.0, 2, '2026-01-12 16:20:00', '2026-01-12 16:20:00');
INSERT INTO score (id, student_id, teaching_class_id, usual_score, exam_score, total_score, grade_point, status, created_at, updated_at) VALUES (6, 6, 1, 79.0, 71.0, 74.2, 2.3, 2, '2026-01-12 16:04:00', '2026-01-12 16:04:00');
INSERT INTO score (id, student_id, teaching_class_id, usual_score, exam_score, total_score, grade_point, status, created_at, updated_at) VALUES (7, 25, 1, 88.0, 84.0, 85.6, 3.7, 2, '2026-01-12 16:25:00', '2026-01-12 16:25:00');
INSERT INTO score (id, student_id, teaching_class_id, usual_score, exam_score, total_score, grade_point, status, created_at, updated_at) VALUES (8, 26, 1, 90.0, 80.0, 84.0, 3.3, 2, '2026-01-12 16:24:00', '2026-01-12 16:24:00');
INSERT INTO score (id, student_id, teaching_class_id, usual_score, exam_score, total_score, grade_point, status, created_at, updated_at) VALUES (9, 27, 1, 84.0, 75.0, 78.6, 3.0, 2, '2026-01-12 16:00:00', '2026-01-12 16:00:00');
INSERT INTO score (id, student_id, teaching_class_id, usual_score, exam_score, total_score, grade_point, status, created_at, updated_at) VALUES (10, 28, 1, 55.0, 51.0, 52.6, 0.0, 2, '2026-01-12 16:09:00', '2026-01-12 16:09:00');
INSERT INTO score (id, student_id, teaching_class_id, usual_score, exam_score, total_score, grade_point, status, created_at, updated_at) VALUES (11, 29, 1, 67.0, 64.0, 65.2, 1.5, 2, '2026-01-12 16:29:00', '2026-01-12 16:29:00');
INSERT INTO score (id, student_id, teaching_class_id, usual_score, exam_score, total_score, grade_point, status, created_at, updated_at) VALUES (12, 30, 1, 96.0, 86.0, 90.0, 4.0, 2, '2026-01-12 16:07:00', '2026-01-12 16:07:00');
INSERT INTO score (id, student_id, teaching_class_id, usual_score, exam_score, total_score, grade_point, status, created_at, updated_at) VALUES (13, 1, 2, 62.0, 60.0, 60.8, 1.0, 2, '2026-01-12 16:07:00', '2026-01-12 16:07:00');
INSERT INTO score (id, student_id, teaching_class_id, usual_score, exam_score, total_score, grade_point, status, created_at, updated_at) VALUES (14, 2, 2, 83.0, 81.0, 81.8, 3.0, 2, '2026-01-12 16:19:00', '2026-01-12 16:19:00');
INSERT INTO score (id, student_id, teaching_class_id, usual_score, exam_score, total_score, grade_point, status, created_at, updated_at) VALUES (15, 3, 2, 75.0, 57.0, 64.2, 1.5, 2, '2026-01-12 16:19:00', '2026-01-12 16:19:00');
INSERT INTO score (id, student_id, teaching_class_id, usual_score, exam_score, total_score, grade_point, status, created_at, updated_at) VALUES (16, 4, 2, 93.0, 93.0, 93.0, 4.0, 2, '2026-01-12 16:08:00', '2026-01-12 16:08:00');
INSERT INTO score (id, student_id, teaching_class_id, usual_score, exam_score, total_score, grade_point, status, created_at, updated_at) VALUES (17, 5, 2, 45.0, 39.0, 41.4, 0.0, 2, '2026-01-12 16:07:00', '2026-01-12 16:07:00');
INSERT INTO score (id, student_id, teaching_class_id, usual_score, exam_score, total_score, grade_point, status, created_at, updated_at) VALUES (18, 6, 2, 72.0, 68.0, 69.6, 2.0, 2, '2026-01-12 16:27:00', '2026-01-12 16:27:00');
INSERT INTO score (id, student_id, teaching_class_id, usual_score, exam_score, total_score, grade_point, status, created_at, updated_at) VALUES (19, 7, 2, 94.0, 83.0, 87.4, 3.7, 2, '2026-01-12 16:04:00', '2026-01-12 16:04:00');
INSERT INTO score (id, student_id, teaching_class_id, usual_score, exam_score, total_score, grade_point, status, created_at, updated_at) VALUES (20, 8, 2, 52.0, 58.0, 55.6, 0.0, 2, '2026-01-12 16:15:00', '2026-01-12 16:15:00');
INSERT INTO score (id, student_id, teaching_class_id, usual_score, exam_score, total_score, grade_point, status, created_at, updated_at) VALUES (21, 9, 2, 75.0, 87.0, 82.2, 3.3, 2, '2026-01-12 16:11:00', '2026-01-12 16:11:00');
INSERT INTO score (id, student_id, teaching_class_id, usual_score, exam_score, total_score, grade_point, status, created_at, updated_at) VALUES (22, 10, 2, 76.0, 83.0, 80.2, 3.0, 2, '2026-01-12 16:12:00', '2026-01-12 16:12:00');
INSERT INTO score (id, student_id, teaching_class_id, usual_score, exam_score, total_score, grade_point, status, created_at, updated_at) VALUES (23, 11, 2, 86.0, 86.0, 86.0, 3.7, 2, '2026-01-12 16:20:00', '2026-01-12 16:20:00');
INSERT INTO score (id, student_id, teaching_class_id, usual_score, exam_score, total_score, grade_point, status, created_at, updated_at) VALUES (24, 12, 2, 57.0, 57.0, 57.0, 0.0, 2, '2026-01-12 16:18:00', '2026-01-12 16:18:00');
INSERT INTO score (id, student_id, teaching_class_id, usual_score, exam_score, total_score, grade_point, status, created_at, updated_at) VALUES (25, 14, 2, 76.0, 69.0, 71.8, 2.0, 2, '2026-01-12 16:15:00', '2026-01-12 16:15:00');
INSERT INTO score (id, student_id, teaching_class_id, usual_score, exam_score, total_score, grade_point, status, created_at, updated_at) VALUES (26, 15, 2, 98.0, 90.0, 93.2, 4.0, 2, '2026-01-12 16:02:00', '2026-01-12 16:02:00');
INSERT INTO score (id, student_id, teaching_class_id, usual_score, exam_score, total_score, grade_point, status, created_at, updated_at) VALUES (27, 16, 2, 64.0, 61.0, 62.2, 1.0, 2, '2026-01-12 16:22:00', '2026-01-12 16:22:00');
INSERT INTO score (id, student_id, teaching_class_id, usual_score, exam_score, total_score, grade_point, status, created_at, updated_at) VALUES (28, 17, 2, 86.0, 83.0, 84.2, 3.3, 2, '2026-01-12 16:19:00', '2026-01-12 16:19:00');
INSERT INTO score (id, student_id, teaching_class_id, usual_score, exam_score, total_score, grade_point, status, created_at, updated_at) VALUES (29, 18, 2, 86.0, 82.0, 83.6, 3.3, 2, '2026-01-12 16:20:00', '2026-01-12 16:20:00');
INSERT INTO score (id, student_id, teaching_class_id, usual_score, exam_score, total_score, grade_point, status, created_at, updated_at) VALUES (30, 7, 3, 100.0, 99.0, 99.4, 4.0, 2, '2026-01-12 16:30:00', '2026-01-12 16:30:00');
INSERT INTO score (id, student_id, teaching_class_id, usual_score, exam_score, total_score, grade_point, status, created_at, updated_at) VALUES (31, 8, 3, 56.0, 54.0, 54.8, 0.0, 2, '2026-01-12 16:22:00', '2026-01-12 16:22:00');
INSERT INTO score (id, student_id, teaching_class_id, usual_score, exam_score, total_score, grade_point, status, created_at, updated_at) VALUES (32, 9, 3, 89.0, 77.0, 81.8, 3.0, 2, '2026-01-12 16:09:00', '2026-01-12 16:09:00');
INSERT INTO score (id, student_id, teaching_class_id, usual_score, exam_score, total_score, grade_point, status, created_at, updated_at) VALUES (33, 10, 3, 83.0, 75.0, 78.2, 3.0, 2, '2026-01-12 16:20:00', '2026-01-12 16:20:00');
INSERT INTO score (id, student_id, teaching_class_id, usual_score, exam_score, total_score, grade_point, status, created_at, updated_at) VALUES (34, 11, 3, 86.0, 78.0, 81.2, 3.0, 2, '2026-01-12 16:07:00', '2026-01-12 16:07:00');
INSERT INTO score (id, student_id, teaching_class_id, usual_score, exam_score, total_score, grade_point, status, created_at, updated_at) VALUES (35, 12, 3, 62.0, 94.0, 81.2, 3.0, 2, '2026-01-12 16:29:00', '2026-01-12 16:29:00');
INSERT INTO score (id, student_id, teaching_class_id, usual_score, exam_score, total_score, grade_point, status, created_at, updated_at) VALUES (36, 13, 3, 67.0, 69.0, 68.2, 2.0, 2, '2026-01-12 16:01:00', '2026-01-12 16:01:00');
INSERT INTO score (id, student_id, teaching_class_id, usual_score, exam_score, total_score, grade_point, status, created_at, updated_at) VALUES (37, 14, 3, 80.0, 76.0, 77.6, 2.7, 2, '2026-01-12 16:26:00', '2026-01-12 16:26:00');
INSERT INTO score (id, student_id, teaching_class_id, usual_score, exam_score, total_score, grade_point, status, created_at, updated_at) VALUES (38, 15, 3, 88.0, 85.0, 86.2, 3.7, 2, '2026-01-12 16:16:00', '2026-01-12 16:16:00');
INSERT INTO score (id, student_id, teaching_class_id, usual_score, exam_score, total_score, grade_point, status, created_at, updated_at) VALUES (39, 16, 3, 75.0, 74.0, 74.4, 2.3, 2, '2026-01-12 16:28:00', '2026-01-12 16:28:00');
INSERT INTO score (id, student_id, teaching_class_id, usual_score, exam_score, total_score, grade_point, status, created_at, updated_at) VALUES (40, 17, 3, 91.0, 100.0, 96.4, 4.0, 2, '2026-01-12 16:28:00', '2026-01-12 16:28:00');
INSERT INTO score (id, student_id, teaching_class_id, usual_score, exam_score, total_score, grade_point, status, created_at, updated_at) VALUES (41, 18, 3, 99.0, 95.0, 96.6, 4.0, 2, '2026-01-12 16:22:00', '2026-01-12 16:22:00');
INSERT INTO score (id, student_id, teaching_class_id, usual_score, exam_score, total_score, grade_point, status, created_at, updated_at) VALUES (42, 31, 3, 67.0, 63.0, 64.6, 1.5, 2, '2026-01-12 16:03:00', '2026-01-12 16:03:00');
INSERT INTO score (id, student_id, teaching_class_id, usual_score, exam_score, total_score, grade_point, status, created_at, updated_at) VALUES (43, 32, 3, 92.0, 79.0, 84.2, 3.3, 2, '2026-01-12 16:30:00', '2026-01-12 16:30:00');
INSERT INTO score (id, student_id, teaching_class_id, usual_score, exam_score, total_score, grade_point, status, created_at, updated_at) VALUES (44, 33, 3, 62.0, 51.0, 55.4, 0.0, 2, '2026-01-12 16:28:00', '2026-01-12 16:28:00');
INSERT INTO score (id, student_id, teaching_class_id, usual_score, exam_score, total_score, grade_point, status, created_at, updated_at) VALUES (45, 34, 3, 86.0, 69.0, 75.8, 2.7, 2, '2026-01-12 16:07:00', '2026-01-12 16:07:00');
INSERT INTO score (id, student_id, teaching_class_id, usual_score, exam_score, total_score, grade_point, status, created_at, updated_at) VALUES (46, 35, 3, 92.0, 92.0, 92.0, 4.0, 2, '2026-01-12 16:09:00', '2026-01-12 16:09:00');
INSERT INTO score (id, student_id, teaching_class_id, usual_score, exam_score, total_score, grade_point, status, created_at, updated_at) VALUES (47, 36, 3, 67.0, 64.0, 65.2, 1.5, 2, '2026-01-12 16:23:00', '2026-01-12 16:23:00');
INSERT INTO score (id, student_id, teaching_class_id, usual_score, exam_score, total_score, grade_point, status, created_at, updated_at) VALUES (48, 43, 3, 79.0, 64.0, 70.0, 2.0, 2, '2026-01-12 16:05:00', '2026-01-12 16:05:00');
INSERT INTO score (id, student_id, teaching_class_id, usual_score, exam_score, total_score, grade_point, status, created_at, updated_at) VALUES (49, 44, 3, 84.0, 78.0, 80.4, 3.0, 2, '2026-01-12 16:22:00', '2026-01-12 16:22:00');
INSERT INTO score (id, student_id, teaching_class_id, usual_score, exam_score, total_score, grade_point, status, created_at, updated_at) VALUES (50, 46, 3, 87.0, 86.0, 86.4, 3.7, 2, '2026-01-12 16:24:00', '2026-01-12 16:24:00');
INSERT INTO score (id, student_id, teaching_class_id, usual_score, exam_score, total_score, grade_point, status, created_at, updated_at) VALUES (51, 47, 3, 67.0, 66.0, 66.4, 1.5, 2, '2026-01-12 16:15:00', '2026-01-12 16:15:00');
INSERT INTO score (id, student_id, teaching_class_id, usual_score, exam_score, total_score, grade_point, status, created_at, updated_at) VALUES (52, 48, 3, 84.0, 72.0, 76.8, 2.7, 2, '2026-01-12 16:12:00', '2026-01-12 16:12:00');
INSERT INTO score (id, student_id, teaching_class_id, usual_score, exam_score, total_score, grade_point, status, created_at, updated_at) VALUES (53, 49, 3, 90.0, 76.0, 81.6, 3.0, 2, '2026-01-12 16:20:00', '2026-01-12 16:20:00');
INSERT INTO score (id, student_id, teaching_class_id, usual_score, exam_score, total_score, grade_point, status, created_at, updated_at) VALUES (54, 50, 3, 84.0, 73.0, 77.4, 2.7, 2, '2026-01-12 16:12:00', '2026-01-12 16:12:00');
INSERT INTO score (id, student_id, teaching_class_id, usual_score, exam_score, total_score, grade_point, status, created_at, updated_at) VALUES (55, 51, 3, 73.0, 68.0, 70.0, 2.0, 2, '2026-01-12 16:14:00', '2026-01-12 16:14:00');
INSERT INTO score (id, student_id, teaching_class_id, usual_score, exam_score, total_score, grade_point, status, created_at, updated_at) VALUES (56, 52, 3, 85.0, 74.0, 78.4, 3.0, 2, '2026-01-12 16:18:00', '2026-01-12 16:18:00');
INSERT INTO score (id, student_id, teaching_class_id, usual_score, exam_score, total_score, grade_point, status, created_at, updated_at) VALUES (57, 53, 3, 72.0, 72.0, 72.0, 2.3, 2, '2026-01-12 16:20:00', '2026-01-12 16:20:00');
INSERT INTO score (id, student_id, teaching_class_id, usual_score, exam_score, total_score, grade_point, status, created_at, updated_at) VALUES (58, 54, 3, 91.0, 94.0, 92.8, 4.0, 2, '2026-01-12 16:12:00', '2026-01-12 16:12:00');
INSERT INTO score (id, student_id, teaching_class_id, usual_score, exam_score, total_score, grade_point, status, created_at, updated_at) VALUES (59, 7, 4, 88.0, 72.0, 78.4, 3.0, 2, '2026-01-12 16:19:00', '2026-01-12 16:19:00');
INSERT INTO score (id, student_id, teaching_class_id, usual_score, exam_score, total_score, grade_point, status, created_at, updated_at) VALUES (60, 8, 4, 57.0, 41.0, 47.4, 0.0, 2, '2026-01-12 16:28:00', '2026-01-12 16:28:00');
INSERT INTO score (id, student_id, teaching_class_id, usual_score, exam_score, total_score, grade_point, status, created_at, updated_at) VALUES (61, 9, 4, 67.0, 57.0, 61.0, 1.0, 2, '2026-01-12 16:17:00', '2026-01-12 16:17:00');
INSERT INTO score (id, student_id, teaching_class_id, usual_score, exam_score, total_score, grade_point, status, created_at, updated_at) VALUES (62, 10, 4, 72.0, 55.0, 61.8, 1.0, 2, '2026-01-12 16:26:00', '2026-01-12 16:26:00');
INSERT INTO score (id, student_id, teaching_class_id, usual_score, exam_score, total_score, grade_point, status, created_at, updated_at) VALUES (63, 11, 4, 86.0, 84.0, 84.8, 3.3, 2, '2026-01-12 16:20:00', '2026-01-12 16:20:00');
INSERT INTO score (id, student_id, teaching_class_id, usual_score, exam_score, total_score, grade_point, status, created_at, updated_at) VALUES (64, 12, 4, 67.0, 57.0, 61.0, 1.0, 2, '2026-01-12 16:06:00', '2026-01-12 16:06:00');
INSERT INTO score (id, student_id, teaching_class_id, usual_score, exam_score, total_score, grade_point, status, created_at, updated_at) VALUES (65, 31, 4, 84.0, 77.0, 79.8, 3.0, 2, '2026-01-12 16:02:00', '2026-01-12 16:02:00');
INSERT INTO score (id, student_id, teaching_class_id, usual_score, exam_score, total_score, grade_point, status, created_at, updated_at) VALUES (66, 32, 4, 85.0, 93.0, 89.8, 3.7, 2, '2026-01-12 16:10:00', '2026-01-12 16:10:00');
INSERT INTO score (id, student_id, teaching_class_id, usual_score, exam_score, total_score, grade_point, status, created_at, updated_at) VALUES (67, 33, 4, 62.0, 54.0, 57.2, 0.0, 2, '2026-01-12 16:19:00', '2026-01-12 16:19:00');
INSERT INTO score (id, student_id, teaching_class_id, usual_score, exam_score, total_score, grade_point, status, created_at, updated_at) VALUES (68, 34, 4, 68.0, 65.0, 66.2, 1.5, 2, '2026-01-12 16:05:00', '2026-01-12 16:05:00');
INSERT INTO score (id, student_id, teaching_class_id, usual_score, exam_score, total_score, grade_point, status, created_at, updated_at) VALUES (69, 35, 4, 92.0, 93.0, 92.6, 4.0, 2, '2026-01-12 16:17:00', '2026-01-12 16:17:00');
INSERT INTO score (id, student_id, teaching_class_id, usual_score, exam_score, total_score, grade_point, status, created_at, updated_at) VALUES (70, 36, 4, 77.0, 68.0, 71.6, 2.0, 2, '2026-01-12 16:05:00', '2026-01-12 16:05:00');
INSERT INTO score (id, student_id, teaching_class_id, usual_score, exam_score, total_score, grade_point, status, created_at, updated_at) VALUES (71, 49, 4, 87.0, 75.0, 79.8, 3.0, 2, '2026-01-12 16:20:00', '2026-01-12 16:20:00');
INSERT INTO score (id, student_id, teaching_class_id, usual_score, exam_score, total_score, grade_point, status, created_at, updated_at) VALUES (72, 50, 4, 76.0, 71.0, 73.0, 2.3, 2, '2026-01-12 16:11:00', '2026-01-12 16:11:00');
INSERT INTO score (id, student_id, teaching_class_id, usual_score, exam_score, total_score, grade_point, status, created_at, updated_at) VALUES (73, 51, 4, 76.0, 68.0, 71.2, 2.0, 2, '2026-01-12 16:26:00', '2026-01-12 16:26:00');
INSERT INTO score (id, student_id, teaching_class_id, usual_score, exam_score, total_score, grade_point, status, created_at, updated_at) VALUES (74, 52, 4, 76.0, 70.0, 72.4, 2.3, 2, '2026-01-12 16:07:00', '2026-01-12 16:07:00');
INSERT INTO score (id, student_id, teaching_class_id, usual_score, exam_score, total_score, grade_point, status, created_at, updated_at) VALUES (75, 53, 4, 79.0, 78.0, 78.4, 3.0, 2, '2026-01-12 16:28:00', '2026-01-12 16:28:00');
INSERT INTO score (id, student_id, teaching_class_id, usual_score, exam_score, total_score, grade_point, status, created_at, updated_at) VALUES (76, 54, 4, 86.0, 84.0, 84.8, 3.3, 2, '2026-01-12 16:30:00', '2026-01-12 16:30:00');
INSERT INTO score (id, student_id, teaching_class_id, usual_score, exam_score, total_score, grade_point, status, created_at, updated_at) VALUES (77, 7, 5, 85.0, 71.0, 76.6, 2.7, 2, '2026-01-12 16:02:00', '2026-01-12 16:02:00');
INSERT INTO score (id, student_id, teaching_class_id, usual_score, exam_score, total_score, grade_point, status, created_at, updated_at) VALUES (78, 8, 5, 51.0, 47.0, 48.6, 0.0, 2, '2026-01-12 16:01:00', '2026-01-12 16:01:00');
INSERT INTO score (id, student_id, teaching_class_id, usual_score, exam_score, total_score, grade_point, status, created_at, updated_at) VALUES (79, 9, 5, 77.0, 75.0, 75.8, 2.7, 2, '2026-01-12 16:28:00', '2026-01-12 16:28:00');
INSERT INTO score (id, student_id, teaching_class_id, usual_score, exam_score, total_score, grade_point, status, created_at, updated_at) VALUES (80, 10, 5, 78.0, 83.0, 81.0, 3.0, 2, '2026-01-12 16:15:00', '2026-01-12 16:15:00');
INSERT INTO score (id, student_id, teaching_class_id, usual_score, exam_score, total_score, grade_point, status, created_at, updated_at) VALUES (81, 11, 5, 87.0, 71.0, 77.4, 2.7, 2, '2026-01-12 16:18:00', '2026-01-12 16:18:00');
INSERT INTO score (id, student_id, teaching_class_id, usual_score, exam_score, total_score, grade_point, status, created_at, updated_at) VALUES (82, 12, 5, 68.0, 62.0, 64.4, 1.5, 2, '2026-01-12 16:20:00', '2026-01-12 16:20:00');
INSERT INTO score (id, student_id, teaching_class_id, usual_score, exam_score, total_score, grade_point, status, created_at, updated_at) VALUES (83, 13, 5, 91.0, 78.0, 83.2, 3.3, 2, '2026-01-12 16:10:00', '2026-01-12 16:10:00');
INSERT INTO score (id, student_id, teaching_class_id, usual_score, exam_score, total_score, grade_point, status, created_at, updated_at) VALUES (84, 14, 5, 81.0, 71.0, 75.0, 2.7, 2, '2026-01-12 16:05:00', '2026-01-12 16:05:00');
INSERT INTO score (id, student_id, teaching_class_id, usual_score, exam_score, total_score, grade_point, status, created_at, updated_at) VALUES (85, 15, 5, 93.0, 80.0, 85.2, 3.7, 2, '2026-01-12 16:00:00', '2026-01-12 16:00:00');
INSERT INTO score (id, student_id, teaching_class_id, usual_score, exam_score, total_score, grade_point, status, created_at, updated_at) VALUES (86, 16, 5, 65.0, 62.0, 63.2, 1.0, 2, '2026-01-12 16:09:00', '2026-01-12 16:09:00');
INSERT INTO score (id, student_id, teaching_class_id, usual_score, exam_score, total_score, grade_point, status, created_at, updated_at) VALUES (87, 17, 5, 87.0, 67.0, 75.0, 2.7, 2, '2026-01-12 16:19:00', '2026-01-12 16:19:00');
INSERT INTO score (id, student_id, teaching_class_id, usual_score, exam_score, total_score, grade_point, status, created_at, updated_at) VALUES (88, 18, 5, 92.0, 78.0, 83.6, 3.3, 2, '2026-01-12 16:01:00', '2026-01-12 16:01:00');
INSERT INTO score (id, student_id, teaching_class_id, usual_score, exam_score, total_score, grade_point, status, created_at, updated_at) VALUES (89, 31, 5, 65.0, 50.0, 56.0, 0.0, 2, '2026-01-12 16:05:00', '2026-01-12 16:05:00');
INSERT INTO score (id, student_id, teaching_class_id, usual_score, exam_score, total_score, grade_point, status, created_at, updated_at) VALUES (90, 33, 5, 54.0, 64.0, 60.0, 1.0, 2, '2026-01-12 16:19:00', '2026-01-12 16:19:00');
INSERT INTO score (id, student_id, teaching_class_id, usual_score, exam_score, total_score, grade_point, status, created_at, updated_at) VALUES (91, 34, 5, 75.0, 56.0, 63.6, 1.0, 2, '2026-01-12 16:22:00', '2026-01-12 16:22:00');
INSERT INTO score (id, student_id, teaching_class_id, usual_score, exam_score, total_score, grade_point, status, created_at, updated_at) VALUES (92, 35, 5, 100.0, 100.0, 100.0, 4.0, 2, '2026-01-12 16:02:00', '2026-01-12 16:02:00');
INSERT INTO score (id, student_id, teaching_class_id, usual_score, exam_score, total_score, grade_point, status, created_at, updated_at) VALUES (93, 36, 5, 61.0, 63.0, 62.2, 1.0, 2, '2026-01-12 16:02:00', '2026-01-12 16:02:00');
INSERT INTO score (id, student_id, teaching_class_id, usual_score, exam_score, total_score, grade_point, status, created_at, updated_at) VALUES (94, 44, 5, 72.0, 70.0, 70.8, 2.0, 2, '2026-01-12 16:02:00', '2026-01-12 16:02:00');
INSERT INTO score (id, student_id, teaching_class_id, usual_score, exam_score, total_score, grade_point, status, created_at, updated_at) VALUES (95, 45, 5, 64.0, 55.0, 58.6, 0.0, 2, '2026-01-12 16:19:00', '2026-01-12 16:19:00');
INSERT INTO score (id, student_id, teaching_class_id, usual_score, exam_score, total_score, grade_point, status, created_at, updated_at) VALUES (96, 46, 5, 96.0, 90.0, 92.4, 4.0, 2, '2026-01-12 16:23:00', '2026-01-12 16:23:00');
INSERT INTO score (id, student_id, teaching_class_id, usual_score, exam_score, total_score, grade_point, status, created_at, updated_at) VALUES (97, 47, 5, 91.0, 81.0, 85.0, 3.7, 2, '2026-01-12 16:25:00', '2026-01-12 16:25:00');
INSERT INTO score (id, student_id, teaching_class_id, usual_score, exam_score, total_score, grade_point, status, created_at, updated_at) VALUES (98, 48, 5, 71.0, 70.0, 70.4, 2.0, 2, '2026-01-12 16:27:00', '2026-01-12 16:27:00');
INSERT INTO score (id, student_id, teaching_class_id, usual_score, exam_score, total_score, grade_point, status, created_at, updated_at) VALUES (99, 49, 5, 87.0, 77.0, 81.0, 3.0, 2, '2026-01-12 16:17:00', '2026-01-12 16:17:00');
INSERT INTO score (id, student_id, teaching_class_id, usual_score, exam_score, total_score, grade_point, status, created_at, updated_at) VALUES (100, 50, 5, 86.0, 85.0, 85.4, 3.7, 2, '2026-01-12 16:28:00', '2026-01-12 16:28:00');
INSERT INTO score (id, student_id, teaching_class_id, usual_score, exam_score, total_score, grade_point, status, created_at, updated_at) VALUES (101, 51, 5, 82.0, 68.0, 73.6, 2.3, 2, '2026-01-12 16:29:00', '2026-01-12 16:29:00');
INSERT INTO score (id, student_id, teaching_class_id, usual_score, exam_score, total_score, grade_point, status, created_at, updated_at) VALUES (102, 52, 5, 83.0, 71.0, 75.8, 2.7, 2, '2026-01-12 16:18:00', '2026-01-12 16:18:00');
INSERT INTO score (id, student_id, teaching_class_id, usual_score, exam_score, total_score, grade_point, status, created_at, updated_at) VALUES (103, 53, 5, 86.0, 87.0, 86.6, 3.7, 2, '2026-01-12 16:15:00', '2026-01-12 16:15:00');
INSERT INTO score (id, student_id, teaching_class_id, usual_score, exam_score, total_score, grade_point, status, created_at, updated_at) VALUES (104, 54, 5, 77.0, 64.0, 69.2, 2.0, 2, '2026-01-12 16:30:00', '2026-01-12 16:30:00');
INSERT INTO score (id, student_id, teaching_class_id, usual_score, exam_score, total_score, grade_point, status, created_at, updated_at) VALUES (105, 1, 6, 73.0, 49.0, 58.6, 0.0, 2, '2026-07-08 16:13:00', '2026-07-08 16:13:00');
INSERT INTO score (id, student_id, teaching_class_id, usual_score, exam_score, total_score, grade_point, status, created_at, updated_at) VALUES (106, 2, 6, 76.0, 76.0, 76.0, 2.7, 2, '2026-07-08 16:23:00', '2026-07-08 16:23:00');
INSERT INTO score (id, student_id, teaching_class_id, usual_score, exam_score, total_score, grade_point, status, created_at, updated_at) VALUES (107, 3, 6, 70.0, 86.0, 79.6, 3.0, 2, '2026-07-08 16:17:00', '2026-07-08 16:17:00');
INSERT INTO score (id, student_id, teaching_class_id, usual_score, exam_score, total_score, grade_point, status, created_at, updated_at) VALUES (108, 4, 6, 84.0, 68.0, 74.4, 2.3, 2, '2026-07-08 16:09:00', '2026-07-08 16:09:00');
INSERT INTO score (id, student_id, teaching_class_id, usual_score, exam_score, total_score, grade_point, status, created_at, updated_at) VALUES (109, 5, 6, 63.0, 62.0, 62.4, 1.0, 2, '2026-07-08 16:15:00', '2026-07-08 16:15:00');
INSERT INTO score (id, student_id, teaching_class_id, usual_score, exam_score, total_score, grade_point, status, created_at, updated_at) VALUES (110, 6, 6, 77.0, 65.0, 69.8, 2.0, 2, '2026-07-08 16:15:00', '2026-07-08 16:15:00');
INSERT INTO score (id, student_id, teaching_class_id, usual_score, exam_score, total_score, grade_point, status, created_at, updated_at) VALUES (111, 7, 6, 87.0, 97.0, 93.0, 4.0, 2, '2026-07-08 16:03:00', '2026-07-08 16:03:00');
INSERT INTO score (id, student_id, teaching_class_id, usual_score, exam_score, total_score, grade_point, status, created_at, updated_at) VALUES (112, 8, 6, 67.0, 59.0, 62.2, 1.0, 2, '2026-07-08 16:07:00', '2026-07-08 16:07:00');
INSERT INTO score (id, student_id, teaching_class_id, usual_score, exam_score, total_score, grade_point, status, created_at, updated_at) VALUES (113, 9, 6, 69.0, 66.0, 67.2, 1.5, 2, '2026-07-08 16:02:00', '2026-07-08 16:02:00');
INSERT INTO score (id, student_id, teaching_class_id, usual_score, exam_score, total_score, grade_point, status, created_at, updated_at) VALUES (114, 10, 6, 82.0, 64.0, 71.2, 2.0, 2, '2026-07-08 16:24:00', '2026-07-08 16:24:00');
INSERT INTO score (id, student_id, teaching_class_id, usual_score, exam_score, total_score, grade_point, status, created_at, updated_at) VALUES (115, 11, 6, 86.0, 69.0, 75.8, 2.7, 2, '2026-07-08 16:23:00', '2026-07-08 16:23:00');
INSERT INTO score (id, student_id, teaching_class_id, usual_score, exam_score, total_score, grade_point, status, created_at, updated_at) VALUES (116, 12, 6, 53.0, 46.0, 48.8, 0.0, 2, '2026-07-08 16:14:00', '2026-07-08 16:14:00');
INSERT INTO score (id, student_id, teaching_class_id, usual_score, exam_score, total_score, grade_point, status, created_at, updated_at) VALUES (117, 25, 6, 89.0, 89.0, 89.0, 3.7, 2, '2026-07-08 16:05:00', '2026-07-08 16:05:00');
INSERT INTO score (id, student_id, teaching_class_id, usual_score, exam_score, total_score, grade_point, status, created_at, updated_at) VALUES (118, 26, 6, 86.0, 95.0, 91.4, 4.0, 2, '2026-07-08 16:22:00', '2026-07-08 16:22:00');
INSERT INTO score (id, student_id, teaching_class_id, usual_score, exam_score, total_score, grade_point, status, created_at, updated_at) VALUES (119, 27, 6, 100.0, 92.0, 95.2, 4.0, 2, '2026-07-08 16:16:00', '2026-07-08 16:16:00');
INSERT INTO score (id, student_id, teaching_class_id, usual_score, exam_score, total_score, grade_point, status, created_at, updated_at) VALUES (120, 29, 6, 69.0, 60.0, 63.6, 1.0, 2, '2026-07-08 16:15:00', '2026-07-08 16:15:00');
INSERT INTO score (id, student_id, teaching_class_id, usual_score, exam_score, total_score, grade_point, status, created_at, updated_at) VALUES (121, 30, 6, 87.0, 92.0, 90.0, 4.0, 2, '2026-07-08 16:14:00', '2026-07-08 16:14:00');
INSERT INTO score (id, student_id, teaching_class_id, usual_score, exam_score, total_score, grade_point, status, created_at, updated_at) VALUES (122, 31, 6, 78.0, 58.0, 66.0, 1.5, 2, '2026-07-08 16:03:00', '2026-07-08 16:03:00');
INSERT INTO score (id, student_id, teaching_class_id, usual_score, exam_score, total_score, grade_point, status, created_at, updated_at) VALUES (123, 33, 6, 72.0, 65.0, 67.8, 1.5, 2, '2026-07-08 16:10:00', '2026-07-08 16:10:00');
INSERT INTO score (id, student_id, teaching_class_id, usual_score, exam_score, total_score, grade_point, status, created_at, updated_at) VALUES (124, 34, 6, 75.0, 68.0, 70.8, 2.0, 2, '2026-07-08 16:21:00', '2026-07-08 16:21:00');
INSERT INTO score (id, student_id, teaching_class_id, usual_score, exam_score, total_score, grade_point, status, created_at, updated_at) VALUES (125, 35, 6, 82.0, 91.0, 87.4, 3.7, 2, '2026-07-08 16:18:00', '2026-07-08 16:18:00');
INSERT INTO score (id, student_id, teaching_class_id, usual_score, exam_score, total_score, grade_point, status, created_at, updated_at) VALUES (126, 36, 6, 74.0, 60.0, 65.6, 1.5, 2, '2026-07-08 16:24:00', '2026-07-08 16:24:00');
INSERT INTO score (id, student_id, teaching_class_id, usual_score, exam_score, total_score, grade_point, status, created_at, updated_at) VALUES (127, 1, 7, 75.0, 77.0, 76.2, 2.7, 2, '2026-07-08 16:09:00', '2026-07-08 16:09:00');
INSERT INTO score (id, student_id, teaching_class_id, usual_score, exam_score, total_score, grade_point, status, created_at, updated_at) VALUES (128, 2, 7, 75.0, 79.0, 77.4, 2.7, 2, '2026-07-08 16:08:00', '2026-07-08 16:08:00');
INSERT INTO score (id, student_id, teaching_class_id, usual_score, exam_score, total_score, grade_point, status, created_at, updated_at) VALUES (129, 4, 7, 89.0, 67.0, 75.8, 2.7, 2, '2026-07-08 16:23:00', '2026-07-08 16:23:00');
INSERT INTO score (id, student_id, teaching_class_id, usual_score, exam_score, total_score, grade_point, status, created_at, updated_at) VALUES (130, 5, 7, 51.0, 46.0, 48.0, 0.0, 2, '2026-07-08 16:03:00', '2026-07-08 16:03:00');
INSERT INTO score (id, student_id, teaching_class_id, usual_score, exam_score, total_score, grade_point, status, created_at, updated_at) VALUES (131, 6, 7, 78.0, 74.0, 75.6, 2.7, 2, '2026-07-08 16:10:00', '2026-07-08 16:10:00');
INSERT INTO score (id, student_id, teaching_class_id, usual_score, exam_score, total_score, grade_point, status, created_at, updated_at) VALUES (132, 7, 7, 96.0, 93.0, 94.2, 4.0, 2, '2026-07-08 16:25:00', '2026-07-08 16:25:00');
INSERT INTO score (id, student_id, teaching_class_id, usual_score, exam_score, total_score, grade_point, status, created_at, updated_at) VALUES (133, 8, 7, 65.0, 59.0, 61.4, 1.0, 2, '2026-07-08 16:21:00', '2026-07-08 16:21:00');
INSERT INTO score (id, student_id, teaching_class_id, usual_score, exam_score, total_score, grade_point, status, created_at, updated_at) VALUES (134, 9, 7, 83.0, 62.0, 70.4, 2.0, 2, '2026-07-08 16:06:00', '2026-07-08 16:06:00');
INSERT INTO score (id, student_id, teaching_class_id, usual_score, exam_score, total_score, grade_point, status, created_at, updated_at) VALUES (135, 10, 7, 64.0, 68.0, 66.4, 1.5, 2, '2026-07-08 16:00:00', '2026-07-08 16:00:00');
INSERT INTO score (id, student_id, teaching_class_id, usual_score, exam_score, total_score, grade_point, status, created_at, updated_at) VALUES (136, 12, 7, 73.0, 66.0, 68.8, 2.0, 2, '2026-07-08 16:11:00', '2026-07-08 16:11:00');
INSERT INTO score (id, student_id, teaching_class_id, usual_score, exam_score, total_score, grade_point, status, created_at, updated_at) VALUES (137, 25, 7, 75.0, 66.0, 69.6, 2.0, 2, '2026-07-08 16:20:00', '2026-07-08 16:20:00');
INSERT INTO score (id, student_id, teaching_class_id, usual_score, exam_score, total_score, grade_point, status, created_at, updated_at) VALUES (138, 26, 7, 80.0, 87.0, 84.2, 3.3, 2, '2026-07-08 16:05:00', '2026-07-08 16:05:00');
INSERT INTO score (id, student_id, teaching_class_id, usual_score, exam_score, total_score, grade_point, status, created_at, updated_at) VALUES (139, 27, 7, 90.0, 83.0, 85.8, 3.7, 2, '2026-07-08 16:09:00', '2026-07-08 16:09:00');
INSERT INTO score (id, student_id, teaching_class_id, usual_score, exam_score, total_score, grade_point, status, created_at, updated_at) VALUES (140, 28, 7, 56.0, 46.0, 50.0, 0.0, 2, '2026-07-08 16:08:00', '2026-07-08 16:08:00');
INSERT INTO score (id, student_id, teaching_class_id, usual_score, exam_score, total_score, grade_point, status, created_at, updated_at) VALUES (141, 29, 7, 78.0, 75.0, 76.2, 2.7, 2, '2026-07-08 16:13:00', '2026-07-08 16:13:00');
INSERT INTO score (id, student_id, teaching_class_id, usual_score, exam_score, total_score, grade_point, status, created_at, updated_at) VALUES (142, 30, 7, 79.0, 80.0, 79.6, 3.0, 2, '2026-07-08 16:14:00', '2026-07-08 16:14:00');
INSERT INTO score (id, student_id, teaching_class_id, usual_score, exam_score, total_score, grade_point, status, created_at, updated_at) VALUES (143, 31, 7, 57.0, 55.0, 55.8, 0.0, 2, '2026-07-08 16:06:00', '2026-07-08 16:06:00');
INSERT INTO score (id, student_id, teaching_class_id, usual_score, exam_score, total_score, grade_point, status, created_at, updated_at) VALUES (144, 32, 7, 82.0, 80.0, 80.8, 3.0, 2, '2026-07-08 16:28:00', '2026-07-08 16:28:00');
INSERT INTO score (id, student_id, teaching_class_id, usual_score, exam_score, total_score, grade_point, status, created_at, updated_at) VALUES (145, 33, 7, 57.0, 60.0, 58.8, 0.0, 2, '2026-07-08 16:29:00', '2026-07-08 16:29:00');
INSERT INTO score (id, student_id, teaching_class_id, usual_score, exam_score, total_score, grade_point, status, created_at, updated_at) VALUES (146, 34, 7, 75.0, 65.0, 69.0, 2.0, 2, '2026-07-08 16:22:00', '2026-07-08 16:22:00');
INSERT INTO score (id, student_id, teaching_class_id, usual_score, exam_score, total_score, grade_point, status, created_at, updated_at) VALUES (147, 35, 7, 97.0, 85.0, 89.8, 3.7, 2, '2026-07-08 16:21:00', '2026-07-08 16:21:00');
INSERT INTO score (id, student_id, teaching_class_id, usual_score, exam_score, total_score, grade_point, status, created_at, updated_at) VALUES (148, 36, 7, 69.0, 67.0, 67.8, 1.5, 2, '2026-07-08 16:17:00', '2026-07-08 16:17:00');
INSERT INTO score (id, student_id, teaching_class_id, usual_score, exam_score, total_score, grade_point, status, created_at, updated_at) VALUES (149, 1, 8, 80.0, 70.0, 74.0, 2.3, 2, '2026-07-08 16:21:00', '2026-07-08 16:21:00');
INSERT INTO score (id, student_id, teaching_class_id, usual_score, exam_score, total_score, grade_point, status, created_at, updated_at) VALUES (150, 2, 8, 79.0, 73.0, 75.4, 2.7, 2, '2026-07-08 16:23:00', '2026-07-08 16:23:00');
INSERT INTO score (id, student_id, teaching_class_id, usual_score, exam_score, total_score, grade_point, status, created_at, updated_at) VALUES (151, 3, 8, 80.0, 77.0, 78.2, 3.0, 2, '2026-07-08 16:00:00', '2026-07-08 16:00:00');
INSERT INTO score (id, student_id, teaching_class_id, usual_score, exam_score, total_score, grade_point, status, created_at, updated_at) VALUES (152, 4, 8, 90.0, 83.0, 85.8, 3.7, 2, '2026-07-08 16:28:00', '2026-07-08 16:28:00');
INSERT INTO score (id, student_id, teaching_class_id, usual_score, exam_score, total_score, grade_point, status, created_at, updated_at) VALUES (153, 5, 8, 51.0, 30.0, 38.4, 0.0, 2, '2026-07-08 16:24:00', '2026-07-08 16:24:00');
INSERT INTO score (id, student_id, teaching_class_id, usual_score, exam_score, total_score, grade_point, status, created_at, updated_at) VALUES (154, 6, 8, 75.0, 77.0, 76.2, 2.7, 2, '2026-07-08 16:28:00', '2026-07-08 16:28:00');
INSERT INTO score (id, student_id, teaching_class_id, usual_score, exam_score, total_score, grade_point, status, created_at, updated_at) VALUES (155, 25, 8, 80.0, 73.0, 75.8, 2.7, 2, '2026-07-08 16:20:00', '2026-07-08 16:20:00');
INSERT INTO score (id, student_id, teaching_class_id, usual_score, exam_score, total_score, grade_point, status, created_at, updated_at) VALUES (156, 26, 8, 92.0, 81.0, 85.4, 3.7, 2, '2026-07-08 16:13:00', '2026-07-08 16:13:00');
INSERT INTO score (id, student_id, teaching_class_id, usual_score, exam_score, total_score, grade_point, status, created_at, updated_at) VALUES (157, 27, 8, 88.0, 79.0, 82.6, 3.3, 2, '2026-07-08 16:01:00', '2026-07-08 16:01:00');
INSERT INTO score (id, student_id, teaching_class_id, usual_score, exam_score, total_score, grade_point, status, created_at, updated_at) VALUES (158, 28, 8, 47.0, 39.0, 42.2, 0.0, 2, '2026-07-08 16:20:00', '2026-07-08 16:20:00');
INSERT INTO score (id, student_id, teaching_class_id, usual_score, exam_score, total_score, grade_point, status, created_at, updated_at) VALUES (159, 29, 8, 72.0, 75.0, 73.8, 2.3, 2, '2026-07-08 16:11:00', '2026-07-08 16:11:00');
INSERT INTO score (id, student_id, teaching_class_id, usual_score, exam_score, total_score, grade_point, status, created_at, updated_at) VALUES (160, 30, 8, 81.0, 70.0, 74.4, 2.3, 2, '2026-07-08 16:08:00', '2026-07-08 16:08:00');
INSERT INTO score (id, student_id, teaching_class_id, usual_score, exam_score, total_score, grade_point, status, created_at, updated_at) VALUES (161, 2, 9, 81.0, 73.0, 76.2, 2.7, 2, '2026-07-08 16:21:00', '2026-07-08 16:21:00');
INSERT INTO score (id, student_id, teaching_class_id, usual_score, exam_score, total_score, grade_point, status, created_at, updated_at) VALUES (162, 3, 9, 57.0, 64.0, 61.2, 1.0, 2, '2026-07-08 16:25:00', '2026-07-08 16:25:00');
INSERT INTO score (id, student_id, teaching_class_id, usual_score, exam_score, total_score, grade_point, status, created_at, updated_at) VALUES (163, 4, 9, 100.0, 100.0, 100.0, 4.0, 2, '2026-07-08 16:23:00', '2026-07-08 16:23:00');
INSERT INTO score (id, student_id, teaching_class_id, usual_score, exam_score, total_score, grade_point, status, created_at, updated_at) VALUES (164, 5, 9, 54.0, 52.0, 52.8, 0.0, 2, '2026-07-08 16:20:00', '2026-07-08 16:20:00');
INSERT INTO score (id, student_id, teaching_class_id, usual_score, exam_score, total_score, grade_point, status, created_at, updated_at) VALUES (165, 6, 9, 71.0, 68.0, 69.2, 2.0, 2, '2026-07-08 16:29:00', '2026-07-08 16:29:00');
INSERT INTO score (id, student_id, teaching_class_id, usual_score, exam_score, total_score, grade_point, status, created_at, updated_at) VALUES (166, 8, 9, 54.0, 63.0, 59.4, 0.0, 2, '2026-07-08 16:23:00', '2026-07-08 16:23:00');
INSERT INTO score (id, student_id, teaching_class_id, usual_score, exam_score, total_score, grade_point, status, created_at, updated_at) VALUES (167, 9, 9, 76.0, 76.0, 76.0, 2.7, 2, '2026-07-08 16:07:00', '2026-07-08 16:07:00');
INSERT INTO score (id, student_id, teaching_class_id, usual_score, exam_score, total_score, grade_point, status, created_at, updated_at) VALUES (168, 10, 9, 83.0, 65.0, 72.2, 2.3, 2, '2026-07-08 16:28:00', '2026-07-08 16:28:00');
INSERT INTO score (id, student_id, teaching_class_id, usual_score, exam_score, total_score, grade_point, status, created_at, updated_at) VALUES (169, 11, 9, 85.0, 75.0, 79.0, 3.0, 2, '2026-07-08 16:26:00', '2026-07-08 16:26:00');
INSERT INTO score (id, student_id, teaching_class_id, usual_score, exam_score, total_score, grade_point, status, created_at, updated_at) VALUES (170, 13, 9, 72.0, 74.0, 73.2, 2.3, 2, '2026-07-08 16:27:00', '2026-07-08 16:27:00');
INSERT INTO score (id, student_id, teaching_class_id, usual_score, exam_score, total_score, grade_point, status, created_at, updated_at) VALUES (171, 14, 9, 82.0, 84.0, 83.2, 3.3, 2, '2026-07-08 16:14:00', '2026-07-08 16:14:00');
INSERT INTO score (id, student_id, teaching_class_id, usual_score, exam_score, total_score, grade_point, status, created_at, updated_at) VALUES (172, 15, 9, 94.0, 87.0, 89.8, 3.7, 2, '2026-07-08 16:25:00', '2026-07-08 16:25:00');
INSERT INTO score (id, student_id, teaching_class_id, usual_score, exam_score, total_score, grade_point, status, created_at, updated_at) VALUES (173, 16, 9, 78.0, 75.0, 76.2, 2.7, 2, '2026-07-08 16:16:00', '2026-07-08 16:16:00');
INSERT INTO score (id, student_id, teaching_class_id, usual_score, exam_score, total_score, grade_point, status, created_at, updated_at) VALUES (174, 17, 9, 86.0, 75.0, 79.4, 3.0, 2, '2026-07-08 16:25:00', '2026-07-08 16:25:00');
INSERT INTO score (id, student_id, teaching_class_id, usual_score, exam_score, total_score, grade_point, status, created_at, updated_at) VALUES (175, 18, 9, 92.0, 85.0, 87.8, 3.7, 2, '2026-07-08 16:27:00', '2026-07-08 16:27:00');
INSERT INTO score (id, student_id, teaching_class_id, usual_score, exam_score, total_score, grade_point, status, created_at, updated_at) VALUES (176, 25, 9, 83.0, 65.0, 72.2, 2.3, 2, '2026-07-08 16:30:00', '2026-07-08 16:30:00');
INSERT INTO score (id, student_id, teaching_class_id, usual_score, exam_score, total_score, grade_point, status, created_at, updated_at) VALUES (177, 26, 9, 86.0, 79.0, 81.8, 3.0, 2, '2026-07-08 16:24:00', '2026-07-08 16:24:00');
INSERT INTO score (id, student_id, teaching_class_id, usual_score, exam_score, total_score, grade_point, status, created_at, updated_at) VALUES (178, 27, 9, 96.0, 84.0, 88.8, 3.7, 2, '2026-07-08 16:08:00', '2026-07-08 16:08:00');
INSERT INTO score (id, student_id, teaching_class_id, usual_score, exam_score, total_score, grade_point, status, created_at, updated_at) VALUES (179, 28, 9, 68.0, 62.0, 64.4, 1.5, 2, '2026-07-08 16:04:00', '2026-07-08 16:04:00');
INSERT INTO score (id, student_id, teaching_class_id, usual_score, exam_score, total_score, grade_point, status, created_at, updated_at) VALUES (180, 29, 9, 79.0, 71.0, 74.2, 2.3, 2, '2026-07-08 16:30:00', '2026-07-08 16:30:00');
INSERT INTO score (id, student_id, teaching_class_id, usual_score, exam_score, total_score, grade_point, status, created_at, updated_at) VALUES (181, 30, 9, 92.0, 78.0, 83.6, 3.3, 2, '2026-07-08 16:25:00', '2026-07-08 16:25:00');
INSERT INTO score (id, student_id, teaching_class_id, usual_score, exam_score, total_score, grade_point, status, created_at, updated_at) VALUES (182, 1, 10, 75.0, 66.0, 69.6, 2.0, 2, '2026-07-08 16:24:00', '2026-07-08 16:24:00');
INSERT INTO score (id, student_id, teaching_class_id, usual_score, exam_score, total_score, grade_point, status, created_at, updated_at) VALUES (183, 2, 10, 78.0, 80.0, 79.2, 3.0, 2, '2026-07-08 16:09:00', '2026-07-08 16:09:00');
INSERT INTO score (id, student_id, teaching_class_id, usual_score, exam_score, total_score, grade_point, status, created_at, updated_at) VALUES (184, 3, 10, 73.0, 76.0, 74.8, 2.3, 2, '2026-07-08 16:30:00', '2026-07-08 16:30:00');
INSERT INTO score (id, student_id, teaching_class_id, usual_score, exam_score, total_score, grade_point, status, created_at, updated_at) VALUES (185, 4, 10, 100.0, 87.0, 92.2, 4.0, 2, '2026-07-08 16:27:00', '2026-07-08 16:27:00');
INSERT INTO score (id, student_id, teaching_class_id, usual_score, exam_score, total_score, grade_point, status, created_at, updated_at) VALUES (186, 5, 10, 53.0, 51.0, 51.8, 0.0, 2, '2026-07-08 16:06:00', '2026-07-08 16:06:00');
INSERT INTO score (id, student_id, teaching_class_id, usual_score, exam_score, total_score, grade_point, status, created_at, updated_at) VALUES (187, 6, 10, 82.0, 77.0, 79.0, 3.0, 2, '2026-07-08 16:00:00', '2026-07-08 16:00:00');
INSERT INTO score (id, student_id, teaching_class_id, usual_score, exam_score, total_score, grade_point, status, created_at, updated_at) VALUES (188, 7, 10, 75.0, 53.0, 61.8, 1.0, 2, '2026-07-08 16:12:00', '2026-07-08 16:12:00');
INSERT INTO score (id, student_id, teaching_class_id, usual_score, exam_score, total_score, grade_point, status, created_at, updated_at) VALUES (189, 8, 10, 62.0, 57.0, 59.0, 0.0, 2, '2026-07-08 16:05:00', '2026-07-08 16:05:00');
INSERT INTO score (id, student_id, teaching_class_id, usual_score, exam_score, total_score, grade_point, status, created_at, updated_at) VALUES (190, 9, 10, 83.0, 81.0, 81.8, 3.0, 2, '2026-07-08 16:23:00', '2026-07-08 16:23:00');
INSERT INTO score (id, student_id, teaching_class_id, usual_score, exam_score, total_score, grade_point, status, created_at, updated_at) VALUES (191, 10, 10, 76.0, 85.0, 81.4, 3.0, 2, '2026-07-08 16:16:00', '2026-07-08 16:16:00');
INSERT INTO score (id, student_id, teaching_class_id, usual_score, exam_score, total_score, grade_point, status, created_at, updated_at) VALUES (192, 12, 10, 58.0, 63.0, 61.0, 1.0, 2, '2026-07-08 16:20:00', '2026-07-08 16:20:00');
INSERT INTO score (id, student_id, teaching_class_id, usual_score, exam_score, total_score, grade_point, status, created_at, updated_at) VALUES (193, 13, 10, 86.0, 85.0, 85.4, 3.7, 2, '2026-07-08 16:28:00', '2026-07-08 16:28:00');
INSERT INTO score (id, student_id, teaching_class_id, usual_score, exam_score, total_score, grade_point, status, created_at, updated_at) VALUES (194, 14, 10, 96.0, 85.0, 89.4, 3.7, 2, '2026-07-08 16:23:00', '2026-07-08 16:23:00');
INSERT INTO score (id, student_id, teaching_class_id, usual_score, exam_score, total_score, grade_point, status, created_at, updated_at) VALUES (195, 15, 10, 82.0, 74.0, 77.2, 2.7, 2, '2026-07-08 16:18:00', '2026-07-08 16:18:00');
INSERT INTO score (id, student_id, teaching_class_id, usual_score, exam_score, total_score, grade_point, status, created_at, updated_at) VALUES (196, 16, 10, 72.0, 65.0, 67.8, 1.5, 2, '2026-07-08 16:00:00', '2026-07-08 16:00:00');
INSERT INTO score (id, student_id, teaching_class_id, usual_score, exam_score, total_score, grade_point, status, created_at, updated_at) VALUES (197, 17, 10, 90.0, 81.0, 84.6, 3.3, 2, '2026-07-08 16:15:00', '2026-07-08 16:15:00');
INSERT INTO score (id, student_id, teaching_class_id, usual_score, exam_score, total_score, grade_point, status, created_at, updated_at) VALUES (198, 18, 10, 81.0, 79.0, 79.8, 3.0, 2, '2026-07-08 16:17:00', '2026-07-08 16:17:00');
INSERT INTO score (id, student_id, teaching_class_id, usual_score, exam_score, total_score, grade_point, status, created_at, updated_at) VALUES (199, 25, 10, 82.0, 69.0, 74.2, 2.3, 2, '2026-07-08 16:07:00', '2026-07-08 16:07:00');
INSERT INTO score (id, student_id, teaching_class_id, usual_score, exam_score, total_score, grade_point, status, created_at, updated_at) VALUES (200, 26, 10, 87.0, 92.0, 90.0, 4.0, 2, '2026-07-08 16:13:00', '2026-07-08 16:13:00');
INSERT INTO score (id, student_id, teaching_class_id, usual_score, exam_score, total_score, grade_point, status, created_at, updated_at) VALUES (201, 27, 10, 91.0, 90.0, 90.4, 4.0, 2, '2026-07-08 16:04:00', '2026-07-08 16:04:00');
INSERT INTO score (id, student_id, teaching_class_id, usual_score, exam_score, total_score, grade_point, status, created_at, updated_at) VALUES (202, 28, 10, 58.0, 56.0, 56.8, 0.0, 2, '2026-07-08 16:24:00', '2026-07-08 16:24:00');
INSERT INTO score (id, student_id, teaching_class_id, usual_score, exam_score, total_score, grade_point, status, created_at, updated_at) VALUES (203, 29, 10, 76.0, 76.0, 76.0, 2.7, 2, '2026-07-08 16:09:00', '2026-07-08 16:09:00');
INSERT INTO score (id, student_id, teaching_class_id, usual_score, exam_score, total_score, grade_point, status, created_at, updated_at) VALUES (204, 30, 10, 89.0, 89.0, 89.0, 3.7, 2, '2026-07-08 16:00:00', '2026-07-08 16:00:00');
INSERT INTO score (id, student_id, teaching_class_id, usual_score, exam_score, total_score, grade_point, status, created_at, updated_at) VALUES (205, 31, 10, 72.0, 62.0, 66.0, 1.5, 2, '2026-07-08 16:22:00', '2026-07-08 16:22:00');
INSERT INTO score (id, student_id, teaching_class_id, usual_score, exam_score, total_score, grade_point, status, created_at, updated_at) VALUES (206, 32, 10, 86.0, 59.0, 69.8, 2.0, 2, '2026-07-08 16:16:00', '2026-07-08 16:16:00');
INSERT INTO score (id, student_id, teaching_class_id, usual_score, exam_score, total_score, grade_point, status, created_at, updated_at) VALUES (207, 33, 10, 78.0, 68.0, 72.0, 2.3, 2, '2026-07-08 16:05:00', '2026-07-08 16:05:00');
INSERT INTO score (id, student_id, teaching_class_id, usual_score, exam_score, total_score, grade_point, status, created_at, updated_at) VALUES (208, 34, 10, 89.0, 77.0, 81.8, 3.0, 2, '2026-07-08 16:28:00', '2026-07-08 16:28:00');
INSERT INTO score (id, student_id, teaching_class_id, usual_score, exam_score, total_score, grade_point, status, created_at, updated_at) VALUES (209, 35, 10, 91.0, 100.0, 96.4, 4.0, 2, '2026-07-08 16:30:00', '2026-07-08 16:30:00');
INSERT INTO score (id, student_id, teaching_class_id, usual_score, exam_score, total_score, grade_point, status, created_at, updated_at) VALUES (210, 36, 10, 55.0, 60.0, 58.0, 0.0, 2, '2026-07-08 16:07:00', '2026-07-08 16:07:00');
INSERT INTO score (id, student_id, teaching_class_id, usual_score, exam_score, total_score, grade_point, status, created_at, updated_at) VALUES (211, 7, 11, 100.0, 97.0, 98.2, 4.0, 2, '2026-12-10 15:54:00', '2026-12-10 15:54:00');
INSERT INTO score (id, student_id, teaching_class_id, usual_score, exam_score, total_score, grade_point, status, created_at, updated_at) VALUES (212, 8, 11, 52.0, 41.0, 45.4, 0.0, 2, '2026-12-10 15:33:00', '2026-12-10 15:33:00');
INSERT INTO score (id, student_id, teaching_class_id, usual_score, exam_score, total_score, grade_point, status, created_at, updated_at) VALUES (213, 9, 11, 72.0, 61.0, 65.4, 1.5, 2, '2026-12-10 15:41:00', '2026-12-10 15:41:00');
INSERT INTO score (id, student_id, teaching_class_id, usual_score, exam_score, total_score, grade_point, status, created_at, updated_at) VALUES (214, 10, 11, 68.0, 68.0, 68.0, 2.0, 2, '2026-12-10 16:00:00', '2026-12-10 16:00:00');
INSERT INTO score (id, student_id, teaching_class_id, usual_score, exam_score, total_score, grade_point, status, created_at, updated_at) VALUES (215, 11, 11, 78.0, 77.0, 77.4, 2.7, 2, '2026-12-10 15:30:00', '2026-12-10 15:30:00');
INSERT INTO score (id, student_id, teaching_class_id, usual_score, exam_score, total_score, grade_point, status, created_at, updated_at) VALUES (216, 12, 11, 61.0, 63.0, 62.2, 1.0, 2, '2026-12-10 15:33:00', '2026-12-10 15:33:00');
INSERT INTO score (id, student_id, teaching_class_id, usual_score, exam_score, total_score, grade_point, status, created_at, updated_at) VALUES (217, 13, 11, 89.0, 85.0, 86.6, 3.7, 2, '2026-12-10 15:30:00', '2026-12-10 15:30:00');
INSERT INTO score (id, student_id, teaching_class_id, usual_score, exam_score, total_score, grade_point, status, created_at, updated_at) VALUES (218, 14, 11, 88.0, 77.0, 81.4, 3.0, 2, '2026-12-10 15:44:00', '2026-12-10 15:44:00');
INSERT INTO score (id, student_id, teaching_class_id, usual_score, exam_score, total_score, grade_point, status, created_at, updated_at) VALUES (219, 15, 11, 88.0, 78.0, 82.0, 3.3, 2, '2026-12-10 15:40:00', '2026-12-10 15:40:00');
INSERT INTO score (id, student_id, teaching_class_id, usual_score, exam_score, total_score, grade_point, status, created_at, updated_at) VALUES (220, 16, 11, 77.0, 69.0, 72.2, 2.3, 2, '2026-12-10 15:31:00', '2026-12-10 15:31:00');
INSERT INTO score (id, student_id, teaching_class_id, usual_score, exam_score, total_score, grade_point, status, created_at, updated_at) VALUES (221, 17, 11, 92.0, 74.0, 81.2, 3.0, 2, '2026-12-10 15:39:00', '2026-12-10 15:39:00');
INSERT INTO score (id, student_id, teaching_class_id, usual_score, exam_score, total_score, grade_point, status, created_at, updated_at) VALUES (222, 18, 11, 79.0, 81.0, 80.2, 3.0, 2, '2026-12-10 15:47:00', '2026-12-10 15:47:00');
INSERT INTO score (id, student_id, teaching_class_id, usual_score, exam_score, total_score, grade_point, status, created_at, updated_at) VALUES (223, 7, 12, 100.0, 81.0, 88.6, 3.7, 1, '2026-12-18 10:40:00', '2026-12-18 10:40:00');
INSERT INTO score (id, student_id, teaching_class_id, usual_score, exam_score, total_score, grade_point, status, created_at, updated_at) VALUES (224, 8, 12, 60.0, 47.0, 52.2, 0.0, 1, '2026-12-18 10:22:00', '2026-12-18 10:22:00');
INSERT INTO score (id, student_id, teaching_class_id, usual_score, exam_score, total_score, grade_point, status, created_at, updated_at) VALUES (225, 9, 12, 73.0, 74.0, 73.6, 2.3, 1, '2026-12-18 10:30:00', '2026-12-18 10:30:00');
INSERT INTO score (id, student_id, teaching_class_id, usual_score, exam_score, total_score, grade_point, status, created_at, updated_at) VALUES (226, 10, 12, 77.0, 66.0, 70.4, 2.0, 1, '2026-12-18 10:20:00', '2026-12-18 10:20:00');
INSERT INTO score (id, student_id, teaching_class_id, usual_score, exam_score, total_score, grade_point, status, created_at, updated_at) VALUES (227, 11, 12, 93.0, 80.0, 85.2, 3.7, 1, '2026-12-18 10:32:00', '2026-12-18 10:32:00');
INSERT INTO score (id, student_id, teaching_class_id, usual_score, exam_score, total_score, grade_point, status, created_at, updated_at) VALUES (228, 12, 12, 69.0, 76.0, 73.2, 2.3, 1, '2026-12-18 10:39:00', '2026-12-18 10:39:00');
INSERT INTO score (id, student_id, teaching_class_id, usual_score, exam_score, total_score, grade_point, status, created_at, updated_at) VALUES (229, 13, 12, 77.0, 76.0, 76.4, 2.7, 1, '2026-12-18 10:45:00', '2026-12-18 10:45:00');
INSERT INTO score (id, student_id, teaching_class_id, usual_score, exam_score, total_score, grade_point, status, created_at, updated_at) VALUES (230, 14, 12, 75.0, 66.0, 69.6, 2.0, 1, '2026-12-18 10:38:00', '2026-12-18 10:38:00');
INSERT INTO score (id, student_id, teaching_class_id, usual_score, exam_score, total_score, grade_point, status, created_at, updated_at) VALUES (231, 15, 12, 95.0, 81.0, 86.6, 3.7, 1, '2026-12-18 10:42:00', '2026-12-18 10:42:00');
INSERT INTO score (id, student_id, teaching_class_id, usual_score, exam_score, total_score, grade_point, status, created_at, updated_at) VALUES (232, 16, 12, 68.0, 66.0, 66.8, 1.5, 1, '2026-12-18 10:47:00', '2026-12-18 10:47:00');
INSERT INTO score (id, student_id, teaching_class_id, usual_score, exam_score, total_score, grade_point, status, created_at, updated_at) VALUES (233, 17, 12, 86.0, 88.0, 87.2, 3.7, 1, '2026-12-18 10:20:00', '2026-12-18 10:20:00');
INSERT INTO score (id, student_id, teaching_class_id, usual_score, exam_score, total_score, grade_point, status, created_at, updated_at) VALUES (234, 18, 12, 79.0, 81.0, 80.2, 3.0, 1, '2026-12-18 10:34:00', '2026-12-18 10:34:00');
INSERT INTO score (id, student_id, teaching_class_id, usual_score, exam_score, total_score, grade_point, status, created_at, updated_at) VALUES (235, 31, 12, 82.0, 74.0, 77.2, 2.7, 1, '2026-12-18 10:29:00', '2026-12-18 10:29:00');
INSERT INTO score (id, student_id, teaching_class_id, usual_score, exam_score, total_score, grade_point, status, created_at, updated_at) VALUES (236, 32, 12, 82.0, 82.0, 82.0, 3.3, 1, '2026-12-18 10:44:00', '2026-12-18 10:44:00');
INSERT INTO score (id, student_id, teaching_class_id, usual_score, exam_score, total_score, grade_point, status, created_at, updated_at) VALUES (237, 33, 12, 69.0, 64.0, 66.0, 1.5, 1, '2026-12-18 10:20:00', '2026-12-18 10:20:00');
INSERT INTO score (id, student_id, teaching_class_id, usual_score, exam_score, total_score, grade_point, status, created_at, updated_at) VALUES (238, 34, 12, 72.0, 64.0, 67.2, 1.5, 1, '2026-12-18 10:22:00', '2026-12-18 10:22:00');
INSERT INTO score (id, student_id, teaching_class_id, usual_score, exam_score, total_score, grade_point, status, created_at, updated_at) VALUES (239, 35, 12, 95.0, 86.0, 89.6, 3.7, 1, '2026-12-18 10:48:00', '2026-12-18 10:48:00');
INSERT INTO score (id, student_id, teaching_class_id, usual_score, exam_score, total_score, grade_point, status, created_at, updated_at) VALUES (240, 36, 12, 67.0, 75.0, 71.8, 2.0, 1, '2026-12-18 10:33:00', '2026-12-18 10:33:00');
INSERT INTO score (id, student_id, teaching_class_id, usual_score, exam_score, total_score, grade_point, status, created_at, updated_at) VALUES (241, 31, 13, 72.0, 68.0, 69.6, 2.0, 2, '2026-12-10 15:45:00', '2026-12-10 15:45:00');
INSERT INTO score (id, student_id, teaching_class_id, usual_score, exam_score, total_score, grade_point, status, created_at, updated_at) VALUES (242, 32, 13, 79.0, 79.0, 79.0, 3.0, 2, '2026-12-10 15:34:00', '2026-12-10 15:34:00');
INSERT INTO score (id, student_id, teaching_class_id, usual_score, exam_score, total_score, grade_point, status, created_at, updated_at) VALUES (243, 33, 13, 71.0, 62.0, 65.6, 1.5, 2, '2026-12-10 15:45:00', '2026-12-10 15:45:00');
INSERT INTO score (id, student_id, teaching_class_id, usual_score, exam_score, total_score, grade_point, status, created_at, updated_at) VALUES (244, 34, 13, 64.0, 48.0, 54.4, 0.0, 2, '2026-12-10 15:30:00', '2026-12-10 15:30:00');
INSERT INTO score (id, student_id, teaching_class_id, usual_score, exam_score, total_score, grade_point, status, created_at, updated_at) VALUES (245, 35, 13, 93.0, 82.0, 86.4, 3.7, 2, '2026-12-10 16:00:00', '2026-12-10 16:00:00');
INSERT INTO score (id, student_id, teaching_class_id, usual_score, exam_score, total_score, grade_point, status, created_at, updated_at) VALUES (246, 36, 13, 52.0, 35.0, 41.8, 0.0, 2, '2026-12-10 15:44:00', '2026-12-10 15:44:00');
INSERT INTO score (id, student_id, teaching_class_id, usual_score, exam_score, total_score, grade_point, status, created_at, updated_at) VALUES (247, 43, 13, 66.0, 66.0, 66.0, 1.5, 2, '2026-12-10 15:58:00', '2026-12-10 15:58:00');
INSERT INTO score (id, student_id, teaching_class_id, usual_score, exam_score, total_score, grade_point, status, created_at, updated_at) VALUES (248, 44, 13, 77.0, 89.0, 84.2, 3.3, 2, '2026-12-10 15:59:00', '2026-12-10 15:59:00');
INSERT INTO score (id, student_id, teaching_class_id, usual_score, exam_score, total_score, grade_point, status, created_at, updated_at) VALUES (249, 45, 13, 60.0, 48.0, 52.8, 0.0, 2, '2026-12-10 15:37:00', '2026-12-10 15:37:00');
INSERT INTO score (id, student_id, teaching_class_id, usual_score, exam_score, total_score, grade_point, status, created_at, updated_at) VALUES (250, 46, 13, 79.0, 67.0, 71.8, 2.0, 2, '2026-12-10 15:32:00', '2026-12-10 15:32:00');
INSERT INTO score (id, student_id, teaching_class_id, usual_score, exam_score, total_score, grade_point, status, created_at, updated_at) VALUES (251, 47, 13, 73.0, 70.0, 71.2, 2.0, 2, '2026-12-10 15:32:00', '2026-12-10 15:32:00');
INSERT INTO score (id, student_id, teaching_class_id, usual_score, exam_score, total_score, grade_point, status, created_at, updated_at) VALUES (252, 48, 13, 64.0, 68.0, 66.4, 1.5, 2, '2026-12-10 15:56:00', '2026-12-10 15:56:00');
INSERT INTO score (id, student_id, teaching_class_id, usual_score, exam_score, total_score, grade_point, status, created_at, updated_at) VALUES (253, 7, 16, 91.0, 85.0, 87.4, 3.7, 1, '2026-12-18 10:21:00', '2026-12-18 10:21:00');
INSERT INTO score (id, student_id, teaching_class_id, usual_score, exam_score, total_score, grade_point, status, created_at, updated_at) VALUES (254, 8, 16, 62.0, 50.0, 54.8, 0.0, 1, '2026-12-18 10:20:00', '2026-12-18 10:20:00');
INSERT INTO score (id, student_id, teaching_class_id, usual_score, exam_score, total_score, grade_point, status, created_at, updated_at) VALUES (255, 9, 16, 89.0, 78.0, 82.4, 3.3, 1, '2026-12-18 10:42:00', '2026-12-18 10:42:00');
INSERT INTO score (id, student_id, teaching_class_id, usual_score, exam_score, total_score, grade_point, status, created_at, updated_at) VALUES (256, 10, 16, 63.0, 55.0, 58.2, 0.0, 1, '2026-12-18 10:49:00', '2026-12-18 10:49:00');
INSERT INTO score (id, student_id, teaching_class_id, usual_score, exam_score, total_score, grade_point, status, created_at, updated_at) VALUES (257, 11, 16, 85.0, 83.0, 83.8, 3.3, 1, '2026-12-18 10:25:00', '2026-12-18 10:25:00');
INSERT INTO score (id, student_id, teaching_class_id, usual_score, exam_score, total_score, grade_point, status, created_at, updated_at) VALUES (258, 12, 16, 72.0, 55.0, 61.8, 1.0, 1, '2026-12-18 10:30:00', '2026-12-18 10:30:00');
INSERT INTO score (id, student_id, teaching_class_id, usual_score, exam_score, total_score, grade_point, status, created_at, updated_at) VALUES (259, 31, 16, 73.0, 66.0, 68.8, 2.0, 1, '2026-12-18 10:37:00', '2026-12-18 10:37:00');
INSERT INTO score (id, student_id, teaching_class_id, usual_score, exam_score, total_score, grade_point, status, created_at, updated_at) VALUES (260, 32, 16, 85.0, 89.0, 87.4, 3.7, 1, '2026-12-18 10:38:00', '2026-12-18 10:38:00');
INSERT INTO score (id, student_id, teaching_class_id, usual_score, exam_score, total_score, grade_point, status, created_at, updated_at) VALUES (261, 33, 16, 62.0, 62.0, 62.0, 1.0, 1, '2026-12-18 10:22:00', '2026-12-18 10:22:00');
INSERT INTO score (id, student_id, teaching_class_id, usual_score, exam_score, total_score, grade_point, status, created_at, updated_at) VALUES (262, 34, 16, 86.0, 75.0, 79.4, 3.0, 1, '2026-12-18 10:39:00', '2026-12-18 10:39:00');
INSERT INTO score (id, student_id, teaching_class_id, usual_score, exam_score, total_score, grade_point, status, created_at, updated_at) VALUES (263, 35, 16, 97.0, 94.0, 95.2, 4.0, 1, '2026-12-18 10:23:00', '2026-12-18 10:23:00');
INSERT INTO score (id, student_id, teaching_class_id, usual_score, exam_score, total_score, grade_point, status, created_at, updated_at) VALUES (264, 36, 16, 68.0, 69.0, 68.6, 2.0, 1, '2026-12-18 10:44:00', '2026-12-18 10:44:00');
INSERT INTO score (id, student_id, teaching_class_id, usual_score, exam_score, total_score, grade_point, status, created_at, updated_at) VALUES (265, 43, 16, 73.0, 87.0, 81.4, 3.0, 1, '2026-12-18 10:41:00', '2026-12-18 10:41:00');
INSERT INTO score (id, student_id, teaching_class_id, usual_score, exam_score, total_score, grade_point, status, created_at, updated_at) VALUES (266, 44, 16, 84.0, 88.0, 86.4, 3.7, 1, '2026-12-18 10:27:00', '2026-12-18 10:27:00');
INSERT INTO score (id, student_id, teaching_class_id, usual_score, exam_score, total_score, grade_point, status, created_at, updated_at) VALUES (267, 45, 16, 57.0, 55.0, 55.8, 0.0, 1, '2026-12-18 10:37:00', '2026-12-18 10:37:00');
INSERT INTO score (id, student_id, teaching_class_id, usual_score, exam_score, total_score, grade_point, status, created_at, updated_at) VALUES (268, 46, 16, 87.0, 72.0, 78.0, 3.0, 1, '2026-12-18 10:36:00', '2026-12-18 10:36:00');
INSERT INTO score (id, student_id, teaching_class_id, usual_score, exam_score, total_score, grade_point, status, created_at, updated_at) VALUES (269, 47, 16, 75.0, 65.0, 69.0, 2.0, 1, '2026-12-18 10:45:00', '2026-12-18 10:45:00');
INSERT INTO score (id, student_id, teaching_class_id, usual_score, exam_score, total_score, grade_point, status, created_at, updated_at) VALUES (270, 49, 16, 97.0, 100.0, 98.8, 4.0, 1, '2026-12-18 10:50:00', '2026-12-18 10:50:00');
INSERT INTO score (id, student_id, teaching_class_id, usual_score, exam_score, total_score, grade_point, status, created_at, updated_at) VALUES (271, 50, 16, 81.0, 67.0, 72.6, 2.3, 1, '2026-12-18 10:35:00', '2026-12-18 10:35:00');
INSERT INTO score (id, student_id, teaching_class_id, usual_score, exam_score, total_score, grade_point, status, created_at, updated_at) VALUES (272, 51, 16, 79.0, 78.0, 78.4, 3.0, 1, '2026-12-18 10:34:00', '2026-12-18 10:34:00');
INSERT INTO score (id, student_id, teaching_class_id, usual_score, exam_score, total_score, grade_point, status, created_at, updated_at) VALUES (273, 52, 16, 87.0, 82.0, 84.0, 3.3, 1, '2026-12-18 10:31:00', '2026-12-18 10:31:00');
INSERT INTO score (id, student_id, teaching_class_id, usual_score, exam_score, total_score, grade_point, status, created_at, updated_at) VALUES (274, 53, 16, 82.0, 82.0, 82.0, 3.3, 1, '2026-12-18 10:35:00', '2026-12-18 10:35:00');
INSERT INTO score (id, student_id, teaching_class_id, usual_score, exam_score, total_score, grade_point, status, created_at, updated_at) VALUES (275, 54, 16, 76.0, 72.0, 73.6, 2.3, 1, '2026-12-18 10:42:00', '2026-12-18 10:42:00');
INSERT INTO score (id, student_id, teaching_class_id, usual_score, exam_score, total_score, grade_point, status, created_at, updated_at) VALUES (276, 19, 18, 84.0, 73.0, 77.4, 2.7, 1, '2026-12-18 10:38:00', '2026-12-18 10:38:00');
INSERT INTO score (id, student_id, teaching_class_id, usual_score, exam_score, total_score, grade_point, status, created_at, updated_at) VALUES (277, 20, 18, 72.0, 63.0, 66.6, 1.5, 1, '2026-12-18 10:31:00', '2026-12-18 10:31:00');
INSERT INTO score (id, student_id, teaching_class_id, usual_score, exam_score, total_score, grade_point, status, created_at, updated_at) VALUES (278, 21, 18, 92.0, 82.0, 86.0, 3.7, 1, '2026-12-18 10:39:00', '2026-12-18 10:39:00');
INSERT INTO score (id, student_id, teaching_class_id, usual_score, exam_score, total_score, grade_point, status, created_at, updated_at) VALUES (279, 22, 18, 70.0, 76.0, 73.6, 2.3, 1, '2026-12-18 10:39:00', '2026-12-18 10:39:00');
INSERT INTO score (id, student_id, teaching_class_id, usual_score, exam_score, total_score, grade_point, status, created_at, updated_at) VALUES (280, 23, 18, 67.0, 61.0, 63.4, 1.0, 1, '2026-12-18 10:20:00', '2026-12-18 10:20:00');
INSERT INTO score (id, student_id, teaching_class_id, usual_score, exam_score, total_score, grade_point, status, created_at, updated_at) VALUES (281, 24, 18, 100.0, 98.0, 98.8, 4.0, 1, '2026-12-18 10:41:00', '2026-12-18 10:41:00');
INSERT INTO score (id, student_id, teaching_class_id, usual_score, exam_score, total_score, grade_point, status, created_at, updated_at) VALUES (282, 38, 18, 100.0, 93.0, 95.8, 4.0, 1, '2026-12-18 10:38:00', '2026-12-18 10:38:00');
INSERT INTO score (id, student_id, teaching_class_id, usual_score, exam_score, total_score, grade_point, status, created_at, updated_at) VALUES (283, 39, 18, 54.0, 50.0, 51.6, 0.0, 1, '2026-12-18 10:20:00', '2026-12-18 10:20:00');
INSERT INTO score (id, student_id, teaching_class_id, usual_score, exam_score, total_score, grade_point, status, created_at, updated_at) VALUES (284, 40, 18, 71.0, 64.0, 66.8, 1.5, 1, '2026-12-18 10:28:00', '2026-12-18 10:28:00');
INSERT INTO score (id, student_id, teaching_class_id, usual_score, exam_score, total_score, grade_point, status, created_at, updated_at) VALUES (285, 41, 18, 84.0, 88.0, 86.4, 3.7, 1, '2026-12-18 10:34:00', '2026-12-18 10:34:00');
INSERT INTO score (id, student_id, teaching_class_id, usual_score, exam_score, total_score, grade_point, status, created_at, updated_at) VALUES (286, 42, 18, 51.0, 50.0, 50.4, 0.0, 1, '2026-12-18 10:30:00', '2026-12-18 10:30:00');
INSERT INTO score (id, student_id, teaching_class_id, usual_score, exam_score, total_score, grade_point, status, created_at, updated_at) VALUES (287, 56, 18, 80.0, 73.0, 75.8, 2.7, 1, '2026-12-18 10:50:00', '2026-12-18 10:50:00');
INSERT INTO score (id, student_id, teaching_class_id, usual_score, exam_score, total_score, grade_point, status, created_at, updated_at) VALUES (288, 57, 18, 69.0, 77.0, 73.8, 2.3, 1, '2026-12-18 10:30:00', '2026-12-18 10:30:00');
INSERT INTO score (id, student_id, teaching_class_id, usual_score, exam_score, total_score, grade_point, status, created_at, updated_at) VALUES (289, 58, 18, 64.0, 63.0, 63.4, 1.0, 1, '2026-12-18 10:28:00', '2026-12-18 10:28:00');
INSERT INTO score (id, student_id, teaching_class_id, usual_score, exam_score, total_score, grade_point, status, created_at, updated_at) VALUES (290, 59, 18, 84.0, 60.0, 69.6, 2.0, 1, '2026-12-18 10:46:00', '2026-12-18 10:46:00');
INSERT INTO score (id, student_id, teaching_class_id, usual_score, exam_score, total_score, grade_point, status, created_at, updated_at) VALUES (291, 19, 19, 81.0, 76.0, 78.0, 3.0, 1, '2026-12-18 10:42:00', '2026-12-18 10:42:00');
INSERT INTO score (id, student_id, teaching_class_id, usual_score, exam_score, total_score, grade_point, status, created_at, updated_at) VALUES (292, 20, 19, 62.0, 58.0, 59.6, 0.0, 1, '2026-12-18 10:44:00', '2026-12-18 10:44:00');
INSERT INTO score (id, student_id, teaching_class_id, usual_score, exam_score, total_score, grade_point, status, created_at, updated_at) VALUES (293, 21, 19, 85.0, 80.0, 82.0, 3.3, 1, '2026-12-18 10:38:00', '2026-12-18 10:38:00');
INSERT INTO score (id, student_id, teaching_class_id, usual_score, exam_score, total_score, grade_point, status, created_at, updated_at) VALUES (294, 22, 19, 78.0, 79.0, 78.6, 3.0, 1, '2026-12-18 10:24:00', '2026-12-18 10:24:00');
INSERT INTO score (id, student_id, teaching_class_id, usual_score, exam_score, total_score, grade_point, status, created_at, updated_at) VALUES (295, 24, 19, 97.0, 85.0, 89.8, 3.7, 1, '2026-12-18 10:40:00', '2026-12-18 10:40:00');
INSERT INTO score (id, student_id, teaching_class_id, usual_score, exam_score, total_score, grade_point, status, created_at, updated_at) VALUES (296, 37, 19, 53.0, 53.0, 53.0, 0.0, 1, '2026-12-18 10:42:00', '2026-12-18 10:42:00');
INSERT INTO score (id, student_id, teaching_class_id, usual_score, exam_score, total_score, grade_point, status, created_at, updated_at) VALUES (297, 38, 19, 88.0, 88.0, 88.0, 3.7, 1, '2026-12-18 10:39:00', '2026-12-18 10:39:00');
INSERT INTO score (id, student_id, teaching_class_id, usual_score, exam_score, total_score, grade_point, status, created_at, updated_at) VALUES (298, 39, 19, 71.0, 62.0, 65.6, 1.5, 1, '2026-12-18 10:41:00', '2026-12-18 10:41:00');
INSERT INTO score (id, student_id, teaching_class_id, usual_score, exam_score, total_score, grade_point, status, created_at, updated_at) VALUES (299, 40, 19, 71.0, 72.0, 71.6, 2.0, 1, '2026-12-18 10:22:00', '2026-12-18 10:22:00');
INSERT INTO score (id, student_id, teaching_class_id, usual_score, exam_score, total_score, grade_point, status, created_at, updated_at) VALUES (300, 41, 19, 71.0, 66.0, 68.0, 2.0, 1, '2026-12-18 10:44:00', '2026-12-18 10:44:00');
INSERT INTO score (id, student_id, teaching_class_id, usual_score, exam_score, total_score, grade_point, status, created_at, updated_at) VALUES (301, 42, 19, 63.0, 53.0, 57.0, 0.0, 1, '2026-12-18 10:42:00', '2026-12-18 10:42:00');
INSERT INTO score (id, student_id, teaching_class_id, usual_score, exam_score, total_score, grade_point, status, created_at, updated_at) VALUES (302, 55, 19, 80.0, 60.0, 68.0, 2.0, 1, '2026-12-18 10:36:00', '2026-12-18 10:36:00');
INSERT INTO score (id, student_id, teaching_class_id, usual_score, exam_score, total_score, grade_point, status, created_at, updated_at) VALUES (303, 56, 19, 56.0, 54.0, 54.8, 0.0, 1, '2026-12-18 10:21:00', '2026-12-18 10:21:00');
INSERT INTO score (id, student_id, teaching_class_id, usual_score, exam_score, total_score, grade_point, status, created_at, updated_at) VALUES (304, 57, 19, 66.0, 70.0, 68.4, 2.0, 1, '2026-12-18 10:24:00', '2026-12-18 10:24:00');
INSERT INTO score (id, student_id, teaching_class_id, usual_score, exam_score, total_score, grade_point, status, created_at, updated_at) VALUES (305, 58, 19, 70.0, 69.0, 69.4, 2.0, 1, '2026-12-18 10:26:00', '2026-12-18 10:26:00');
INSERT INTO score (id, student_id, teaching_class_id, usual_score, exam_score, total_score, grade_point, status, created_at, updated_at) VALUES (306, 59, 19, 78.0, 56.0, 64.8, 1.5, 1, '2026-12-18 10:27:00', '2026-12-18 10:27:00');

-- 系统用户（管理员 admin/admin123，教师工号与学号默认密码 123456）
INSERT INTO sys_user (id, username, password, real_name, role, ref_id, phone, email, status, created_at) VALUES (1, 'admin', '$2b$10$rGO/FX5x1TffZadQz.qrgexFzhL4hWXFVXHeBrySczyWwO8xTy90y', '系统管理员', 'ADMIN', NULL, '13879010000', 'admin@jxust.edu.cn', 1, '2026-06-01 09:00:00');
INSERT INTO sys_user (id, username, password, real_name, role, ref_id, phone, email, status, created_at) VALUES (2, 'T001', '$2b$10$XF/Na988fjjh/1eEVgXBCuz3aVLTC.hsEH.PQoVW5YQNhIp.XduxK', '刘建国', 'TEACHER', 1, '13879010001', 'liujg@jxust.edu.cn', 1, '2026-06-01 09:00:00');
INSERT INTO sys_user (id, username, password, real_name, role, ref_id, phone, email, status, created_at) VALUES (3, 'T002', '$2b$10$XF/Na988fjjh/1eEVgXBCuz3aVLTC.hsEH.PQoVW5YQNhIp.XduxK', '陈晓明', 'TEACHER', 2, '13879010002', 'chenxm@jxust.edu.cn', 1, '2026-06-01 09:00:00');
INSERT INTO sys_user (id, username, password, real_name, role, ref_id, phone, email, status, created_at) VALUES (4, 'T003', '$2b$10$XF/Na988fjjh/1eEVgXBCuz3aVLTC.hsEH.PQoVW5YQNhIp.XduxK', '张伟', 'TEACHER', 3, '13879010003', 'zhangw@jxust.edu.cn', 1, '2026-06-01 09:00:00');
INSERT INTO sys_user (id, username, password, real_name, role, ref_id, phone, email, status, created_at) VALUES (5, 'T004', '$2b$10$XF/Na988fjjh/1eEVgXBCuz3aVLTC.hsEH.PQoVW5YQNhIp.XduxK', '李娜', 'TEACHER', 4, '13879010004', 'lina@jxust.edu.cn', 1, '2026-06-01 09:00:00');
INSERT INTO sys_user (id, username, password, real_name, role, ref_id, phone, email, status, created_at) VALUES (6, 'T005', '$2b$10$XF/Na988fjjh/1eEVgXBCuz3aVLTC.hsEH.PQoVW5YQNhIp.XduxK', '王强', 'TEACHER', 5, '13879010005', 'wangq@jxust.edu.cn', 1, '2026-06-01 09:00:00');
INSERT INTO sys_user (id, username, password, real_name, role, ref_id, phone, email, status, created_at) VALUES (7, 'T006', '$2b$10$XF/Na988fjjh/1eEVgXBCuz3aVLTC.hsEH.PQoVW5YQNhIp.XduxK', '刘敏', 'TEACHER', 6, '13879010006', 'liumin@jxust.edu.cn', 1, '2026-06-01 09:00:00');
INSERT INTO sys_user (id, username, password, real_name, role, ref_id, phone, email, status, created_at) VALUES (8, 'T007', '$2b$10$XF/Na988fjjh/1eEVgXBCuz3aVLTC.hsEH.PQoVW5YQNhIp.XduxK', '赵鹏', 'TEACHER', 7, '13879010007', 'zhaop@jxust.edu.cn', 1, '2026-06-01 09:00:00');
INSERT INTO sys_user (id, username, password, real_name, role, ref_id, phone, email, status, created_at) VALUES (9, 'T008', '$2b$10$XF/Na988fjjh/1eEVgXBCuz3aVLTC.hsEH.PQoVW5YQNhIp.XduxK', '黄丽华', 'TEACHER', 8, '13879010008', 'huanglh@jxust.edu.cn', 1, '2026-06-01 09:00:00');
INSERT INTO sys_user (id, username, password, real_name, role, ref_id, phone, email, status, created_at) VALUES (10, 'T009', '$2b$10$XF/Na988fjjh/1eEVgXBCuz3aVLTC.hsEH.PQoVW5YQNhIp.XduxK', '周涛', 'TEACHER', 9, '13879010009', 'zhout@jxust.edu.cn', 1, '2026-06-01 09:00:00');
INSERT INTO sys_user (id, username, password, real_name, role, ref_id, phone, email, status, created_at) VALUES (11, 'T010', '$2b$10$XF/Na988fjjh/1eEVgXBCuz3aVLTC.hsEH.PQoVW5YQNhIp.XduxK', '吴静', 'TEACHER', 10, '13879010010', 'wujing@jxust.edu.cn', 1, '2026-06-01 09:00:00');
INSERT INTO sys_user (id, username, password, real_name, role, ref_id, phone, email, status, created_at) VALUES (12, 'T011', '$2b$10$XF/Na988fjjh/1eEVgXBCuz3aVLTC.hsEH.PQoVW5YQNhIp.XduxK', '徐芳芳', 'TEACHER', 11, '13879010011', 'xuff@jxust.edu.cn', 1, '2026-06-01 09:00:00');
INSERT INTO sys_user (id, username, password, real_name, role, ref_id, phone, email, status, created_at) VALUES (13, 'T012', '$2b$10$XF/Na988fjjh/1eEVgXBCuz3aVLTC.hsEH.PQoVW5YQNhIp.XduxK', '郑浩', 'TEACHER', 12, '13879010012', 'zhengh@jxust.edu.cn', 1, '2026-06-01 09:00:00');
INSERT INTO sys_user (id, username, password, real_name, role, ref_id, phone, email, status, created_at) VALUES (14, '1120235700101', '$2b$10$4yQzPATAG6ufwceD2MOu7OacvUIgyOfIKOA5Ux4sZV5cMjXaPz3Ai', '吴浩宇', 'STUDENT', 1, '18379174212', '1120235700101@stu.jxust.edu.cn', 1, '2026-09-01 09:00:00');
INSERT INTO sys_user (id, username, password, real_name, role, ref_id, phone, email, status, created_at) VALUES (15, '1120235700102', '$2b$10$4yQzPATAG6ufwceD2MOu7OacvUIgyOfIKOA5Ux4sZV5cMjXaPz3Ai', '宋雨欣', 'STUDENT', 2, '18379688225', '1120235700102@stu.jxust.edu.cn', 1, '2026-09-01 09:00:00');
INSERT INTO sys_user (id, username, password, real_name, role, ref_id, phone, email, status, created_at) VALUES (16, '1120235700103', '$2b$10$4yQzPATAG6ufwceD2MOu7OacvUIgyOfIKOA5Ux4sZV5cMjXaPz3Ai', '袁思琪', 'STUDENT', 3, '18379347726', '1120235700103@stu.jxust.edu.cn', 1, '2026-09-01 09:00:00');
INSERT INTO sys_user (id, username, password, real_name, role, ref_id, phone, email, status, created_at) VALUES (17, '1120235700104', '$2b$10$4yQzPATAG6ufwceD2MOu7OacvUIgyOfIKOA5Ux4sZV5cMjXaPz3Ai', '赵梦瑶', 'STUDENT', 4, '18379157044', '1120235700104@stu.jxust.edu.cn', 1, '2026-09-01 09:00:00');
INSERT INTO sys_user (id, username, password, real_name, role, ref_id, phone, email, status, created_at) VALUES (18, '1120235700105', '$2b$10$4yQzPATAG6ufwceD2MOu7OacvUIgyOfIKOA5Ux4sZV5cMjXaPz3Ai', '于子轩', 'STUDENT', 5, '18379774606', '1120235700105@stu.jxust.edu.cn', 1, '2026-09-01 09:00:00');
INSERT INTO sys_user (id, username, password, real_name, role, ref_id, phone, email, status, created_at) VALUES (19, '1120235700106', '$2b$10$4yQzPATAG6ufwceD2MOu7OacvUIgyOfIKOA5Ux4sZV5cMjXaPz3Ai', '彭若曦', 'STUDENT', 6, '18379647013', '1120235700106@stu.jxust.edu.cn', 1, '2026-09-01 09:00:00');
INSERT INTO sys_user (id, username, password, real_name, role, ref_id, phone, email, status, created_at) VALUES (20, '1120245700201', '$2b$10$4yQzPATAG6ufwceD2MOu7OacvUIgyOfIKOA5Ux4sZV5cMjXaPz3Ai', '马宇航', 'STUDENT', 7, '18379212431', '1120245700201@stu.jxust.edu.cn', 1, '2026-09-01 09:00:00');
INSERT INTO sys_user (id, username, password, real_name, role, ref_id, phone, email, status, created_at) VALUES (21, '1120245700202', '$2b$10$4yQzPATAG6ufwceD2MOu7OacvUIgyOfIKOA5Ux4sZV5cMjXaPz3Ai', '朱静怡', 'STUDENT', 8, '18379635883', '1120245700202@stu.jxust.edu.cn', 1, '2026-09-01 09:00:00');
INSERT INTO sys_user (id, username, password, real_name, role, ref_id, phone, email, status, created_at) VALUES (22, '1120245700203', '$2b$10$4yQzPATAG6ufwceD2MOu7OacvUIgyOfIKOA5Ux4sZV5cMjXaPz3Ai', '许欣然', 'STUDENT', 9, '18379756040', '1120245700203@stu.jxust.edu.cn', 1, '2026-09-01 09:00:00');
INSERT INTO sys_user (id, username, password, real_name, role, ref_id, phone, email, status, created_at) VALUES (23, '1120245700204', '$2b$10$4yQzPATAG6ufwceD2MOu7OacvUIgyOfIKOA5Ux4sZV5cMjXaPz3Ai', '于雅琪', 'STUDENT', 10, '18379387019', '1120245700204@stu.jxust.edu.cn', 1, '2026-09-01 09:00:00');
INSERT INTO sys_user (id, username, password, real_name, role, ref_id, phone, email, status, created_at) VALUES (24, '1120245700205', '$2b$10$4yQzPATAG6ufwceD2MOu7OacvUIgyOfIKOA5Ux4sZV5cMjXaPz3Ai', '李俊杰', 'STUDENT', 11, '18379988209', '1120245700205@stu.jxust.edu.cn', 1, '2026-09-01 09:00:00');
INSERT INTO sys_user (id, username, password, real_name, role, ref_id, phone, email, status, created_at) VALUES (25, '1120245700206', '$2b$10$4yQzPATAG6ufwceD2MOu7OacvUIgyOfIKOA5Ux4sZV5cMjXaPz3Ai', '郑佳颖', 'STUDENT', 12, '18379550732', '1120245700206@stu.jxust.edu.cn', 1, '2026-09-01 09:00:00');
INSERT INTO sys_user (id, username, password, real_name, role, ref_id, phone, email, status, created_at) VALUES (26, '1120245700301', '$2b$10$4yQzPATAG6ufwceD2MOu7OacvUIgyOfIKOA5Ux4sZV5cMjXaPz3Ai', '何志强', 'STUDENT', 13, '18379708750', '1120245700301@stu.jxust.edu.cn', 1, '2026-09-01 09:00:00');
INSERT INTO sys_user (id, username, password, real_name, role, ref_id, phone, email, status, created_at) VALUES (27, '1120245700302', '$2b$10$4yQzPATAG6ufwceD2MOu7OacvUIgyOfIKOA5Ux4sZV5cMjXaPz3Ai', '唐文博', 'STUDENT', 14, '18379802344', '1120245700302@stu.jxust.edu.cn', 1, '2026-09-01 09:00:00');
INSERT INTO sys_user (id, username, password, real_name, role, ref_id, phone, email, status, created_at) VALUES (28, '1120245700303', '$2b$10$4yQzPATAG6ufwceD2MOu7OacvUIgyOfIKOA5Ux4sZV5cMjXaPz3Ai', '胡诗涵', 'STUDENT', 15, '18379827124', '1120245700303@stu.jxust.edu.cn', 1, '2026-09-01 09:00:00');
INSERT INTO sys_user (id, username, password, real_name, role, ref_id, phone, email, status, created_at) VALUES (29, '1120245700304', '$2b$10$4yQzPATAG6ufwceD2MOu7OacvUIgyOfIKOA5Ux4sZV5cMjXaPz3Ai', '蔡天宇', 'STUDENT', 16, '18379969233', '1120245700304@stu.jxust.edu.cn', 1, '2026-09-01 09:00:00');
INSERT INTO sys_user (id, username, password, real_name, role, ref_id, phone, email, status, created_at) VALUES (30, '1120245700305', '$2b$10$4yQzPATAG6ufwceD2MOu7OacvUIgyOfIKOA5Ux4sZV5cMjXaPz3Ai', '赵嘉豪', 'STUDENT', 17, '18379100395', '1120245700305@stu.jxust.edu.cn', 1, '2026-09-01 09:00:00');
INSERT INTO sys_user (id, username, password, real_name, role, ref_id, phone, email, status, created_at) VALUES (31, '1120245700306', '$2b$10$4yQzPATAG6ufwceD2MOu7OacvUIgyOfIKOA5Ux4sZV5cMjXaPz3Ai', '吴晓彤', 'STUDENT', 18, '18379424728', '1120245700306@stu.jxust.edu.cn', 1, '2026-09-01 09:00:00');
INSERT INTO sys_user (id, username, password, real_name, role, ref_id, phone, email, status, created_at) VALUES (32, '1120255700401', '$2b$10$4yQzPATAG6ufwceD2MOu7OacvUIgyOfIKOA5Ux4sZV5cMjXaPz3Ai', '谢明远', 'STUDENT', 19, '18379273927', '1120255700401@stu.jxust.edu.cn', 1, '2026-09-01 09:00:00');
INSERT INTO sys_user (id, username, password, real_name, role, ref_id, phone, email, status, created_at) VALUES (33, '1120255700402', '$2b$10$4yQzPATAG6ufwceD2MOu7OacvUIgyOfIKOA5Ux4sZV5cMjXaPz3Ai', '曾婷婷', 'STUDENT', 20, '18379332554', '1120255700402@stu.jxust.edu.cn', 1, '2026-09-01 09:00:00');
INSERT INTO sys_user (id, username, password, real_name, role, ref_id, phone, email, status, created_at) VALUES (34, '1120255700403', '$2b$10$4yQzPATAG6ufwceD2MOu7OacvUIgyOfIKOA5Ux4sZV5cMjXaPz3Ai', '刘雪梅', 'STUDENT', 21, '18379857972', '1120255700403@stu.jxust.edu.cn', 1, '2026-09-01 09:00:00');
INSERT INTO sys_user (id, username, password, real_name, role, ref_id, phone, email, status, created_at) VALUES (35, '1120255700404', '$2b$10$4yQzPATAG6ufwceD2MOu7OacvUIgyOfIKOA5Ux4sZV5cMjXaPz3Ai', '郭丽娟', 'STUDENT', 22, '18379727904', '1120255700404@stu.jxust.edu.cn', 1, '2026-09-01 09:00:00');
INSERT INTO sys_user (id, username, password, real_name, role, ref_id, phone, email, status, created_at) VALUES (36, '1120255700405', '$2b$10$4yQzPATAG6ufwceD2MOu7OacvUIgyOfIKOA5Ux4sZV5cMjXaPz3Ai', '孙思源', 'STUDENT', 23, '18379410791', '1120255700405@stu.jxust.edu.cn', 1, '2026-09-01 09:00:00');
INSERT INTO sys_user (id, username, password, real_name, role, ref_id, phone, email, status, created_at) VALUES (37, '1120255700406', '$2b$10$4yQzPATAG6ufwceD2MOu7OacvUIgyOfIKOA5Ux4sZV5cMjXaPz3Ai', '蒋欣怡', 'STUDENT', 24, '18379185169', '1120255700406@stu.jxust.edu.cn', 1, '2026-09-01 09:00:00');
INSERT INTO sys_user (id, username, password, real_name, role, ref_id, phone, email, status, created_at) VALUES (38, '1120235710501', '$2b$10$4yQzPATAG6ufwceD2MOu7OacvUIgyOfIKOA5Ux4sZV5cMjXaPz3Ai', '韩宏伟', 'STUDENT', 25, '18379980973', '1120235710501@stu.jxust.edu.cn', 1, '2026-09-01 09:00:00');
INSERT INTO sys_user (id, username, password, real_name, role, ref_id, phone, email, status, created_at) VALUES (39, '1120235710502', '$2b$10$4yQzPATAG6ufwceD2MOu7OacvUIgyOfIKOA5Ux4sZV5cMjXaPz3Ai', '梁语嫣', 'STUDENT', 26, '18379947945', '1120235710502@stu.jxust.edu.cn', 1, '2026-09-01 09:00:00');
INSERT INTO sys_user (id, username, password, real_name, role, ref_id, phone, email, status, created_at) VALUES (40, '1120235710503', '$2b$10$4yQzPATAG6ufwceD2MOu7OacvUIgyOfIKOA5Ux4sZV5cMjXaPz3Ai', '田可馨', 'STUDENT', 27, '18379765087', '1120235710503@stu.jxust.edu.cn', 1, '2026-09-01 09:00:00');
INSERT INTO sys_user (id, username, password, real_name, role, ref_id, phone, email, status, created_at) VALUES (41, '1120235710504', '$2b$10$4yQzPATAG6ufwceD2MOu7OacvUIgyOfIKOA5Ux4sZV5cMjXaPz3Ai', '杨佳琪', 'STUDENT', 28, '18379845579', '1120235710504@stu.jxust.edu.cn', 1, '2026-09-01 09:00:00');
INSERT INTO sys_user (id, username, password, real_name, role, ref_id, phone, email, status, created_at) VALUES (42, '1120235710505', '$2b$10$4yQzPATAG6ufwceD2MOu7OacvUIgyOfIKOA5Ux4sZV5cMjXaPz3Ai', '郭鹏飞', 'STUDENT', 29, '18379425119', '1120235710505@stu.jxust.edu.cn', 1, '2026-09-01 09:00:00');
INSERT INTO sys_user (id, username, password, real_name, role, ref_id, phone, email, status, created_at) VALUES (43, '1120235710506', '$2b$10$4yQzPATAG6ufwceD2MOu7OacvUIgyOfIKOA5Ux4sZV5cMjXaPz3Ai', '邓梦洁', 'STUDENT', 30, '18379538321', '1120235710506@stu.jxust.edu.cn', 1, '2026-09-01 09:00:00');
INSERT INTO sys_user (id, username, password, real_name, role, ref_id, phone, email, status, created_at) VALUES (44, '1120245710601', '$2b$10$4yQzPATAG6ufwceD2MOu7OacvUIgyOfIKOA5Ux4sZV5cMjXaPz3Ai', '彭家乐', 'STUDENT', 31, '18379604947', '1120245710601@stu.jxust.edu.cn', 1, '2026-09-01 09:00:00');
INSERT INTO sys_user (id, username, password, real_name, role, ref_id, phone, email, status, created_at) VALUES (45, '1120245710602', '$2b$10$4yQzPATAG6ufwceD2MOu7OacvUIgyOfIKOA5Ux4sZV5cMjXaPz3Ai', '孙思雨', 'STUDENT', 32, '18379282135', '1120245710602@stu.jxust.edu.cn', 1, '2026-09-01 09:00:00');
INSERT INTO sys_user (id, username, password, real_name, role, ref_id, phone, email, status, created_at) VALUES (46, '1120245710603', '$2b$10$4yQzPATAG6ufwceD2MOu7OacvUIgyOfIKOA5Ux4sZV5cMjXaPz3Ai', '宋婉清', 'STUDENT', 33, '18379282002', '1120245710603@stu.jxust.edu.cn', 1, '2026-09-01 09:00:00');
INSERT INTO sys_user (id, username, password, real_name, role, ref_id, phone, email, status, created_at) VALUES (47, '1120245710604', '$2b$10$4yQzPATAG6ufwceD2MOu7OacvUIgyOfIKOA5Ux4sZV5cMjXaPz3Ai', '袁梓涵', 'STUDENT', 34, '18379680040', '1120245710604@stu.jxust.edu.cn', 1, '2026-09-01 09:00:00');
INSERT INTO sys_user (id, username, password, real_name, role, ref_id, phone, email, status, created_at) VALUES (48, '1120245710605', '$2b$10$4yQzPATAG6ufwceD2MOu7OacvUIgyOfIKOA5Ux4sZV5cMjXaPz3Ai', '罗子健', 'STUDENT', 35, '18379198703', '1120245710605@stu.jxust.edu.cn', 1, '2026-09-01 09:00:00');
INSERT INTO sys_user (id, username, password, real_name, role, ref_id, phone, email, status, created_at) VALUES (49, '1120245710606', '$2b$10$4yQzPATAG6ufwceD2MOu7OacvUIgyOfIKOA5Ux4sZV5cMjXaPz3Ai', '林书瑶', 'STUDENT', 36, '18379798309', '1120245710606@stu.jxust.edu.cn', 1, '2026-09-01 09:00:00');
INSERT INTO sys_user (id, username, password, real_name, role, ref_id, phone, email, status, created_at) VALUES (50, '1120255710701', '$2b$10$4yQzPATAG6ufwceD2MOu7OacvUIgyOfIKOA5Ux4sZV5cMjXaPz3Ai', '董泽宇', 'STUDENT', 37, '18379387886', '1120255710701@stu.jxust.edu.cn', 1, '2026-09-01 09:00:00');
INSERT INTO sys_user (id, username, password, real_name, role, ref_id, phone, email, status, created_at) VALUES (51, '1120255710702', '$2b$10$4yQzPATAG6ufwceD2MOu7OacvUIgyOfIKOA5Ux4sZV5cMjXaPz3Ai', '李嘉怡', 'STUDENT', 38, '18379724843', '1120255710702@stu.jxust.edu.cn', 1, '2026-09-01 09:00:00');
INSERT INTO sys_user (id, username, password, real_name, role, ref_id, phone, email, status, created_at) VALUES (52, '1120255710703', '$2b$10$4yQzPATAG6ufwceD2MOu7OacvUIgyOfIKOA5Ux4sZV5cMjXaPz3Ai', '朱秋月', 'STUDENT', 39, '18379165737', '1120255710703@stu.jxust.edu.cn', 1, '2026-09-01 09:00:00');
INSERT INTO sys_user (id, username, password, real_name, role, ref_id, phone, email, status, created_at) VALUES (53, '1120255710704', '$2b$10$4yQzPATAG6ufwceD2MOu7OacvUIgyOfIKOA5Ux4sZV5cMjXaPz3Ai', '许美玲', 'STUDENT', 40, '18379569432', '1120255710704@stu.jxust.edu.cn', 1, '2026-09-01 09:00:00');
INSERT INTO sys_user (id, username, password, real_name, role, ref_id, phone, email, status, created_at) VALUES (54, '1120255710705', '$2b$10$4yQzPATAG6ufwceD2MOu7OacvUIgyOfIKOA5Ux4sZV5cMjXaPz3Ai', '宋立新', 'STUDENT', 41, '18379853715', '1120255710705@stu.jxust.edu.cn', 1, '2026-09-01 09:00:00');
INSERT INTO sys_user (id, username, password, real_name, role, ref_id, phone, email, status, created_at) VALUES (55, '1120255710706', '$2b$10$4yQzPATAG6ufwceD2MOu7OacvUIgyOfIKOA5Ux4sZV5cMjXaPz3Ai', '吴晓燕', 'STUDENT', 42, '18379263498', '1120255710706@stu.jxust.edu.cn', 1, '2026-09-01 09:00:00');
INSERT INTO sys_user (id, username, password, real_name, role, ref_id, phone, email, status, created_at) VALUES (56, '1120245720801', '$2b$10$4yQzPATAG6ufwceD2MOu7OacvUIgyOfIKOA5Ux4sZV5cMjXaPz3Ai', '蒋振华', 'STUDENT', 43, '18379369450', '1120245720801@stu.jxust.edu.cn', 1, '2026-09-01 09:00:00');
INSERT INTO sys_user (id, username, password, real_name, role, ref_id, phone, email, status, created_at) VALUES (57, '1120245720802', '$2b$10$4yQzPATAG6ufwceD2MOu7OacvUIgyOfIKOA5Ux4sZV5cMjXaPz3Ai', '黄海洋', 'STUDENT', 44, '18379836207', '1120245720802@stu.jxust.edu.cn', 1, '2026-09-01 09:00:00');
INSERT INTO sys_user (id, username, password, real_name, role, ref_id, phone, email, status, created_at) VALUES (58, '1120245720803', '$2b$10$4yQzPATAG6ufwceD2MOu7OacvUIgyOfIKOA5Ux4sZV5cMjXaPz3Ai', '张文静', 'STUDENT', 45, '18379157054', '1120245720803@stu.jxust.edu.cn', 1, '2026-09-01 09:00:00');
INSERT INTO sys_user (id, username, password, real_name, role, ref_id, phone, email, status, created_at) VALUES (59, '1120245720804', '$2b$10$4yQzPATAG6ufwceD2MOu7OacvUIgyOfIKOA5Ux4sZV5cMjXaPz3Ai', '梁晓东', 'STUDENT', 46, '18379351294', '1120245720804@stu.jxust.edu.cn', 1, '2026-09-01 09:00:00');
INSERT INTO sys_user (id, username, password, real_name, role, ref_id, phone, email, status, created_at) VALUES (60, '1120245720805', '$2b$10$4yQzPATAG6ufwceD2MOu7OacvUIgyOfIKOA5Ux4sZV5cMjXaPz3Ai', '曹永康', 'STUDENT', 47, '18379486174', '1120245720805@stu.jxust.edu.cn', 1, '2026-09-01 09:00:00');
INSERT INTO sys_user (id, username, password, real_name, role, ref_id, phone, email, status, created_at) VALUES (61, '1120245720806', '$2b$10$4yQzPATAG6ufwceD2MOu7OacvUIgyOfIKOA5Ux4sZV5cMjXaPz3Ai', '潘慧敏', 'STUDENT', 48, '18379629771', '1120245720806@stu.jxust.edu.cn', 1, '2026-09-01 09:00:00');
INSERT INTO sys_user (id, username, password, real_name, role, ref_id, phone, email, status, created_at) VALUES (62, '1120245730901', '$2b$10$4yQzPATAG6ufwceD2MOu7OacvUIgyOfIKOA5Ux4sZV5cMjXaPz3Ai', '陈博文', 'STUDENT', 49, '18379291951', '1120245730901@stu.jxust.edu.cn', 1, '2026-09-01 09:00:00');
INSERT INTO sys_user (id, username, password, real_name, role, ref_id, phone, email, status, created_at) VALUES (63, '1120245730902', '$2b$10$4yQzPATAG6ufwceD2MOu7OacvUIgyOfIKOA5Ux4sZV5cMjXaPz3Ai', '罗玉兰', 'STUDENT', 50, '18379922592', '1120245730902@stu.jxust.edu.cn', 1, '2026-09-01 09:00:00');
INSERT INTO sys_user (id, username, password, real_name, role, ref_id, phone, email, status, created_at) VALUES (64, '1120245730903', '$2b$10$4yQzPATAG6ufwceD2MOu7OacvUIgyOfIKOA5Ux4sZV5cMjXaPz3Ai', '曾丹丹', 'STUDENT', 51, '18379648879', '1120245730903@stu.jxust.edu.cn', 1, '2026-09-01 09:00:00');
INSERT INTO sys_user (id, username, password, real_name, role, ref_id, phone, email, status, created_at) VALUES (65, '1120245730904', '$2b$10$4yQzPATAG6ufwceD2MOu7OacvUIgyOfIKOA5Ux4sZV5cMjXaPz3Ai', '刘雨欣', 'STUDENT', 52, '18379290038', '1120245730904@stu.jxust.edu.cn', 1, '2026-09-01 09:00:00');
INSERT INTO sys_user (id, username, password, real_name, role, ref_id, phone, email, status, created_at) VALUES (66, '1120245730905', '$2b$10$4yQzPATAG6ufwceD2MOu7OacvUIgyOfIKOA5Ux4sZV5cMjXaPz3Ai', '田一鸣', 'STUDENT', 53, '18379726507', '1120245730905@stu.jxust.edu.cn', 1, '2026-09-01 09:00:00');
INSERT INTO sys_user (id, username, password, real_name, role, ref_id, phone, email, status, created_at) VALUES (67, '1120245730906', '$2b$10$4yQzPATAG6ufwceD2MOu7OacvUIgyOfIKOA5Ux4sZV5cMjXaPz3Ai', '韩思琪', 'STUDENT', 54, '18379977205', '1120245730906@stu.jxust.edu.cn', 1, '2026-09-01 09:00:00');
INSERT INTO sys_user (id, username, password, real_name, role, ref_id, phone, email, status, created_at) VALUES (68, '1120255731001', '$2b$10$4yQzPATAG6ufwceD2MOu7OacvUIgyOfIKOA5Ux4sZV5cMjXaPz3Ai', '吴成龙', 'STUDENT', 55, '18379886270', '1120255731001@stu.jxust.edu.cn', 1, '2026-09-01 09:00:00');
INSERT INTO sys_user (id, username, password, real_name, role, ref_id, phone, email, status, created_at) VALUES (69, '1120255731002', '$2b$10$4yQzPATAG6ufwceD2MOu7OacvUIgyOfIKOA5Ux4sZV5cMjXaPz3Ai', '周梦瑶', 'STUDENT', 56, '18379159987', '1120255731002@stu.jxust.edu.cn', 1, '2026-09-01 09:00:00');
INSERT INTO sys_user (id, username, password, real_name, role, ref_id, phone, email, status, created_at) VALUES (70, '1120255731003', '$2b$10$4yQzPATAG6ufwceD2MOu7OacvUIgyOfIKOA5Ux4sZV5cMjXaPz3Ai', '梁若曦', 'STUDENT', 57, '18379497079', '1120255731003@stu.jxust.edu.cn', 1, '2026-09-01 09:00:00');
INSERT INTO sys_user (id, username, password, real_name, role, ref_id, phone, email, status, created_at) VALUES (71, '1120255731004', '$2b$10$4yQzPATAG6ufwceD2MOu7OacvUIgyOfIKOA5Ux4sZV5cMjXaPz3Ai', '田静怡', 'STUDENT', 58, '18379697270', '1120255731004@stu.jxust.edu.cn', 1, '2026-09-01 09:00:00');
INSERT INTO sys_user (id, username, password, real_name, role, ref_id, phone, email, status, created_at) VALUES (72, '1120255731005', '$2b$10$4yQzPATAG6ufwceD2MOu7OacvUIgyOfIKOA5Ux4sZV5cMjXaPz3Ai', '于德明', 'STUDENT', 59, '18379322395', '1120255731005@stu.jxust.edu.cn', 1, '2026-09-01 09:00:00');
INSERT INTO sys_user (id, username, password, real_name, role, ref_id, phone, email, status, created_at) VALUES (73, '1120255731006', '$2b$10$4yQzPATAG6ufwceD2MOu7OacvUIgyOfIKOA5Ux4sZV5cMjXaPz3Ai', '何欣然', 'STUDENT', 60, '18379698110', '1120255731006@stu.jxust.edu.cn', 1, '2026-09-01 09:00:00');
