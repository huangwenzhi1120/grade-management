# 大学成绩管理系统

> Java Web 应用课程设计 —— 基于 Spring Boot 4 + Vue 3 的前后端分离成绩管理系统  
> 江西理工大学工业软件学院 · 2026-2027 学年第一学期

## 一、项目简介

系统面向 **教务管理员、教师、学生** 三类角色，围绕「专业 → 班级 → 学生 / 教师 → 课程 → 教学班 → 选课 → 成绩录入 → 成绩发布 → 统计分析」的完整业务链路设计，适配高校教学场景。

| 角色 | 核心功能 |
| --- | --- |
| 教务管理员 | 专业、班级、学生、教师、课程、教学班维护；查看全部选课记录；查询全部成绩；撤回已发布成绩；查看全校统计图表 |
| 教师 | 查看本人教学班；录入 / 修改平时与期末成绩（自动计算总评、绩点与等级）；保存暂存；发布成绩；查看教学班成绩统计 |
| 学生 | 浏览当前学期开课；按规则选课（容量、重复、时间冲突校验）；退选未发布成绩的课程；查看本人课表与成绩单、GPA 走势 |

## 二、技术栈

- **后端**：JDK 17、Spring Boot 4.2.1、MyBatis 4.1.0、JWT（jjwt 0.13.0）、Spring Security Crypto（BCrypt）、H2（内置演示库，MySQL 兼容模式）/ MySQL 8
- **前端**：Vue 3.5、Vite 6、Vue Router 4、Pinia、Element Plus、Axios、ECharts 5
- **部署**：Docker 多阶段构建、Docker Compose（MySQL + 后端 + Nginx 前端）

## 三、目录结构

```
大学成绩管理系统/
├── backend/                     # Spring Boot 后端工程
│   ├── pom.xml
│   └── src/main/
│       ├── java/com/jxust/grade/
│       │   ├── common/          # 统一返回、异常处理、JWT、拦截器、角色注解
│       │   ├── controller/      # 10 个 REST 控制器
│       │   ├── service/         # 业务逻辑（含成绩计算规则 ScoreCalculator）
│       │   ├── mapper/          # MyBatis Mapper 接口
│       │   ├── entity/          # 实体类
│       │   └── dto/             # 请求参数 DTO
│       └── resources/
│           ├── application.yml
│           └── sql/             # schema.sql、data.sql（启动自动初始化 H2）
├── frontend/                    # Vue 3 前端工程
│   ├── src/
│   │   ├── api/                 # Axios 封装与接口定义
│   │   ├── layout/              # 主布局（侧边菜单、顶栏、修改密码）
│   │   ├── router/              # 路由与角色守卫
│   │   ├── stores/              # Pinia 用户状态
│   │   ├── views/               # 登录、首页及各业务页面
│   │   └── components/          # ChartBox 图表组件
│   └── vite.config.js
├── sql/
│   ├── schema.sql               # 建表语句（9 张表）
│   ├── data.sql                 # 测试数据
│   └── grade_management.sql     # MySQL 全量脚本（含建库）
├── docker/                      # 后端 / 前端 Dockerfile 与 nginx.conf
├── docker-compose.yml
└── README.md
```

## 四、测试数据说明

数据库共 9 张表、890 条测试记录，覆盖多角色、多专业、多班级、多课程：

- 1 个教务管理员、12 名教师、60 名学生
- 4 个专业（软件工程、计算机科学与技术、人工智能、数据科学与大数据技术）、10 个班级（2023 / 2024 / 2025 三个年级）
- 14 门课程（12 门必修 + 2 门选修）、19 个教学班，分布在 3 个学期
- 392 条选课记录、306 条成绩记录（含已发布、暂存未发布、未录入三种状态）

### 演示账号（默认密码见括号）

| 角色 | 账号 | 密码 | 说明 |
| --- | --- | --- | --- |
| 教务管理员 | `admin` | `admin123` | 全部管理权限 |
| 教师 | `T007` | `123456` | 赵鹏，任教 Java Web 应用开发（成绩已发布，可演示统计） |
| 教师 | `T004` | `123456` | 李娜，任教数据库原理，存在“暂存未发布”成绩，可演示录入与发布 |
| 学生 | `1120245700201` | `123456` | 马宇航，软工241，已有 8 门已发布成绩，可演示成绩单与选课 |

> 教师账号为工号 T001–T012，学生账号为学号，默认密码均为 `123456`。

## 五、本地运行（无需 MySQL）

后端默认使用 **H2 内存数据库（MySQL 兼容模式）**，启动时自动执行 `schema.sql` 与 `data.sql`，开箱即用。

### 1. 启动后端（需 JDK 17+、Maven 3.9+）

```bash
cd backend
mvn spring-boot:run
# 或打包运行：mvn -DskipTests package && java -jar target/grade-management-backend-1.0.0.jar
```

后端默认监听 `http://localhost:8080`。

### 2. 启动前端（需 Node.js 18+）

```bash
cd frontend
npm install
npm run dev
```

浏览器访问 `http://localhost:5173`，Vite 已将 `/api` 代理到 `http://localhost:8080`。

### 3. 使用 MySQL 运行（可选）

1. 导入全量脚本：`mysql -uroot -p < sql/grade_management.sql`
2. 启动后端时覆盖数据源配置：

```bash
java -jar target/grade-management-backend-1.0.0.jar \
  --spring.datasource.url="jdbc:mysql://localhost:3306/grade_management?useUnicode=true&characterEncoding=utf8&serverTimezone=Asia/Shanghai&useSSL=false&allowPublicKeyRetrieval=true" \
  --spring.datasource.driver-class-name=com.mysql.cj.jdbc.Driver \
  --spring.datasource.username=root \
  --spring.datasource.password=你的密码 \
  --spring.sql.init.mode=never
```

## 六、Docker 部署

需安装 Docker 与 Docker Compose 插件，在项目根目录执行：

```bash
# 目录名含中文时需显式指定英文项目名，否则 Compose 可能提示 project name must not be empty
docker compose -p grade-management up -d --build
```

- 前端：`http://localhost`
- 后端 API：`http://localhost:8080/api`
- MySQL：`localhost:3306`（root / root123456，首次启动自动执行 `sql/schema.sql`、`sql/data.sql`）

停止并清理：`docker compose -p grade-management down`（加 `-v` 同时删除数据卷）。

## 七、GitHub 仓库

本项目源码已推送至 GitHub 公开仓库：

- 仓库地址：https://github.com/huangwenzhi1120/grade-management

如需从本地重新推送，可执行：

```bash
cd 大学成绩管理系统
git add .
git commit -m "feat: 大学成绩管理系统（Spring Boot 4 + Vue 3）"
git branch -M main
git remote add origin https://github.com/huangwenzhi1120/grade-management.git
git push -u origin main
```

`.gitignore` 已排除 `backend/target`、`frontend/node_modules`、`frontend/dist` 等目录，请勿将压缩包、截图、报告等非源码文件提交到仓库。