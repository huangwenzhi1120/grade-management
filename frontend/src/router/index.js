import { createRouter, createWebHistory } from 'vue-router'

const routes = [
  {
    path: '/login',
    name: 'Login',
    component: () => import('../views/Login.vue'),
    meta: { public: true, title: '登录' }
  },
  {
    path: '/',
    component: () => import('../layout/MainLayout.vue'),
    redirect: '/dashboard',
    children: [
      {
        path: 'dashboard',
        name: 'Dashboard',
        component: () => import('../views/Dashboard.vue'),
        meta: { title: '首页' }
      },
      {
        path: 'majors',
        name: 'Majors',
        component: () => import('../views/admin/MajorView.vue'),
        meta: { title: '专业管理', roles: ['ADMIN'] }
      },
      {
        path: 'classes',
        name: 'Classes',
        component: () => import('../views/admin/ClassView.vue'),
        meta: { title: '班级管理', roles: ['ADMIN'] }
      },
      {
        path: 'students',
        name: 'Students',
        component: () => import('../views/admin/StudentView.vue'),
        meta: { title: '学生管理', roles: ['ADMIN'] }
      },
      {
        path: 'teachers',
        name: 'Teachers',
        component: () => import('../views/admin/TeacherView.vue'),
        meta: { title: '教师管理', roles: ['ADMIN'] }
      },
      {
        path: 'courses',
        name: 'Courses',
        component: () => import('../views/admin/CourseView.vue'),
        meta: { title: '课程管理', roles: ['ADMIN'] }
      },
      {
        path: 'teaching-classes',
        name: 'TeachingClasses',
        component: () => import('../views/admin/TeachingClassView.vue'),
        meta: { title: '教学班管理', roles: ['ADMIN'] }
      },
      {
        path: 'selections',
        name: 'Selections',
        component: () => import('../views/admin/SelectionView.vue'),
        meta: { title: '选课记录', roles: ['ADMIN'] }
      },
      {
        path: 'scores',
        name: 'Scores',
        component: () => import('../views/ScoresView.vue'),
        meta: { title: '成绩查询', roles: ['ADMIN', 'TEACHER'] }
      },
      {
        path: 'my-classes',
        name: 'MyClasses',
        component: () => import('../views/teacher/MyClassesView.vue'),
        meta: { title: '我的教学班', roles: ['TEACHER'] }
      },
      {
        path: 'score-entry',
        name: 'ScoreEntry',
        component: () => import('../views/teacher/ScoreEntryView.vue'),
        meta: { title: '成绩录入', roles: ['TEACHER'] }
      },
      {
        path: 'score-stats',
        name: 'ScoreStats',
        component: () => import('../views/teacher/ScoreStatsView.vue'),
        meta: { title: '成绩统计', roles: ['ADMIN', 'TEACHER'] }
      },
      {
        path: 'course-select',
        name: 'CourseSelect',
        component: () => import('../views/student/CourseSelectView.vue'),
        meta: { title: '选课中心', roles: ['STUDENT'] }
      },
      {
        path: 'my-courses',
        name: 'MyCourses',
        component: () => import('../views/student/MyCoursesView.vue'),
        meta: { title: '我的课程', roles: ['STUDENT'] }
      },
      {
        path: 'my-scores',
        name: 'MyScores',
        component: () => import('../views/student/MyScoresView.vue'),
        meta: { title: '我的成绩', roles: ['STUDENT'] }
      }
    ]
  },
  { path: '/:pathMatch(.*)*', redirect: '/dashboard' }
]

const router = createRouter({
  history: createWebHistory(),
  routes
})

router.beforeEach((to, from, next) => {
  const token = localStorage.getItem('token')
  const user = JSON.parse(localStorage.getItem('user') || 'null')
  document.title = (to.meta.title ? to.meta.title + ' - ' : '') + '大学成绩管理系统'
  if (to.meta.public) {
    return next()
  }
  if (!token || !user) {
    return next('/login')
  }
  if (to.meta.roles && !to.meta.roles.includes(user.role)) {
    return next('/dashboard')
  }
  next()
})

export default router