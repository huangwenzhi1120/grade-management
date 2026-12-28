<template>
  <el-container class="layout">
    <el-aside :width="collapsed ? '64px' : '224px'" class="aside">
      <div class="logo">
        <div class="logo-icon">绩</div>
        <transition name="fade">
          <div v-if="!collapsed" class="logo-text">
            <div class="logo-title">成绩管理系统</div>
            <div class="logo-sub">Grade Management</div>
          </div>
        </transition>
      </div>
      <el-menu
        :default-active="route.path"
        :collapse="collapsed"
        :collapse-transition="false"
        router
        background-color="#1d3557"
        text-color="#c7d3ea"
        active-text-color="#ffffff"
        class="menu"
      >
        <template v-for="item in menus" :key="item.path || item.group">
          <el-sub-menu v-if="item.children" :index="item.group">
            <template #title>
              <el-icon><component :is="item.icon" /></el-icon>
              <span>{{ item.group }}</span>
            </template>
            <el-menu-item v-for="child in item.children" :key="child.path" :index="child.path">
              <el-icon><component :is="child.icon" /></el-icon>
              <template #title>{{ child.title }}</template>
            </el-menu-item>
          </el-sub-menu>
          <el-menu-item v-else :index="item.path">
            <el-icon><component :is="item.icon" /></el-icon>
            <template #title>{{ item.title }}</template>
          </el-menu-item>
        </template>
      </el-menu>
    </el-aside>

    <el-container class="right">
      <el-header class="header">
        <div class="header-left">
          <el-icon class="collapse-btn" @click="collapsed = !collapsed">
            <Expand v-if="collapsed" />
            <Fold v-else />
          </el-icon>
          <span class="page-name">{{ route.meta.title }}</span>
        </div>
        <div class="header-right">
          <el-tag v-if="semester" type="primary" effect="plain" round class="semester-tag">
            <el-icon style="vertical-align: -2px; margin-right: 4px"><Calendar /></el-icon>
            {{ semester }} 学期
          </el-tag>
          <el-dropdown trigger="click" @command="handleCommand">
            <div class="user-box">
              <div class="avatar">{{ (user?.realName || '用').slice(0, 1) }}</div>
              <div class="user-meta">
                <div class="user-name">{{ user?.realName }}</div>
                <div class="user-role">{{ roleLabel }}</div>
              </div>
              <el-icon><ArrowDown /></el-icon>
            </div>
            <template #dropdown>
              <el-dropdown-menu>
                <el-dropdown-item command="profile">个人信息</el-dropdown-item>
                <el-dropdown-item command="password">修改密码</el-dropdown-item>
                <el-dropdown-item divided command="logout">退出登录</el-dropdown-item>
              </el-dropdown-menu>
            </template>
          </el-dropdown>
        </div>
      </el-header>

      <el-main class="main">
        <router-view v-slot="{ Component }">
          <transition name="fade" mode="out-in">
            <component :is="Component" />
          </transition>
        </router-view>
      </el-main>
    </el-container>

    <el-dialog v-model="pwdVisible" title="修改密码" width="420px">
      <el-form :model="pwdForm" label-width="80px">
        <el-form-item label="原密码">
          <el-input v-model="pwdForm.oldPassword" type="password" show-password placeholder="请输入原密码" />
        </el-form-item>
        <el-form-item label="新密码">
          <el-input v-model="pwdForm.newPassword" type="password" show-password placeholder="6-20 位新密码" />
        </el-form-item>
      </el-form>
      <template #footer>
        <el-button @click="pwdVisible = false">取消</el-button>
        <el-button type="primary" @click="submitPwd">确认修改</el-button>
      </template>
    </el-dialog>

    <el-dialog v-model="profileVisible" title="个人信息" width="440px">
      <el-descriptions :column="1" border>
        <el-descriptions-item label="姓名">{{ user?.realName }}</el-descriptions-item>
        <el-descriptions-item label="账号">{{ user?.username }}</el-descriptions-item>
        <el-descriptions-item label="角色">{{ roleLabel }}</el-descriptions-item>
        <el-descriptions-item v-if="user?.role === 'STUDENT'" label="学号">{{ user?.studentNo }}</el-descriptions-item>
        <el-descriptions-item v-if="user?.role === 'STUDENT'" label="专业班级">{{ user?.majorName }} · {{ user?.className }}</el-descriptions-item>
        <el-descriptions-item v-if="user?.role === 'TEACHER'" label="工号">{{ user?.teacherNo }}</el-descriptions-item>
        <el-descriptions-item v-if="user?.role === 'TEACHER'" label="职称/院系">{{ user?.title }} · {{ user?.department }}</el-descriptions-item>
        <el-descriptions-item label="手机号">{{ user?.phone || '-' }}</el-descriptions-item>
        <el-descriptions-item label="邮箱">{{ user?.email || '-' }}</el-descriptions-item>
      </el-descriptions>
    </el-dialog>
  </el-container>
</template>

<script setup>
import { computed, onBeforeUnmount, onMounted, ref } from 'vue'
import { useRoute, useRouter } from 'vue-router'
import { ElMessage, ElMessageBox } from 'element-plus'
import { useUserStore } from '../stores/user'
import { authApi, teachingClassApi } from '../api'

const route = useRoute()
const router = useRouter()
const userStore = useUserStore()
const collapsed = ref(false)
const semester = ref('')
const pwdVisible = ref(false)
const profileVisible = ref(false)
const pwdForm = ref({ oldPassword: '', newPassword: '' })

const user = computed(() => userStore.user)
const roleLabel = computed(() => userStore.roleLabel)

const menuMap = {
  ADMIN: [
    { path: '/dashboard', title: '首页', icon: 'HomeFilled' },
    {
      group: '基础数据',
      icon: 'Collection',
      children: [
        { path: '/majors', title: '专业管理', icon: 'School' },
        { path: '/classes', title: '班级管理', icon: 'OfficeBuilding' },
        { path: '/students', title: '学生管理', icon: 'User' },
        { path: '/teachers', title: '教师管理', icon: 'Avatar' },
        { path: '/courses', title: '课程管理', icon: 'Reading' }
      ]
    },
    {
      group: '教学管理',
      icon: 'Calendar',
      children: [
        { path: '/teaching-classes', title: '教学班管理', icon: 'Tickets' },
        { path: '/selections', title: '选课记录', icon: 'List' }
      ]
    },
    {
      group: '成绩管理',
      icon: 'DataAnalysis',
      children: [
        { path: '/scores', title: '成绩查询', icon: 'Document' },
        { path: '/score-stats', title: '成绩统计', icon: 'PieChart' }
      ]
    }
  ],
  TEACHER: [
    { path: '/dashboard', title: '首页', icon: 'HomeFilled' },
    { path: '/my-classes', title: '我的教学班', icon: 'Calendar' },
    { path: '/score-entry', title: '成绩录入', icon: 'EditPen' },
    { path: '/scores', title: '成绩查询', icon: 'Tickets' },
    { path: '/score-stats', title: '成绩统计', icon: 'PieChart' }
  ],
  STUDENT: [
    { path: '/dashboard', title: '首页', icon: 'HomeFilled' },
    { path: '/course-select', title: '选课中心', icon: 'CirclePlus' },
    { path: '/my-courses', title: '我的课程', icon: 'Collection' },
    { path: '/my-scores', title: '我的成绩', icon: 'Tickets' }
  ]
}

const menus = computed(() => menuMap[userStore.role] || [])

function handleResize() {
  collapsed.value = window.innerWidth < 900
}

onMounted(async () => {
  handleResize()
  window.addEventListener('resize', handleResize)
  try {
    await userStore.refresh()
    const semesters = await teachingClassApi.semesters()
    semester.value = semesters[0] || ''
  } catch (e) {
    // 拦截器已统一提示
  }
})

onBeforeUnmount(() => window.removeEventListener('resize', handleResize))

function handleCommand(cmd) {
  if (cmd === 'password') {
    pwdForm.value = { oldPassword: '', newPassword: '' }
    pwdVisible.value = true
  } else if (cmd === 'profile') {
    profileVisible.value = true
  } else if (cmd === 'logout') {
    ElMessageBox.confirm('确定要退出登录吗？', '提示', { type: 'warning' }).then(() => {
      userStore.logout()
      router.push('/login')
    }).catch(() => {})
  }
}

async function submitPwd() {
  if (!pwdForm.value.oldPassword || !pwdForm.value.newPassword) {
    ElMessage.warning('请填写完整')
    return
  }
  await authApi.changePassword(pwdForm.value)
  ElMessage.success('密码修改成功，请重新登录')
  pwdVisible.value = false
  userStore.logout()
  router.push('/login')
}
</script>

<style scoped>
.layout {
  height: 100vh;
}
.aside {
  background: linear-gradient(180deg, #1d3557 0%, #16294a 100%);
  transition: width 0.2s;
  overflow-x: hidden;
}
.logo {
  height: 64px;
  display: flex;
  align-items: center;
  gap: 10px;
  padding: 0 14px;
  border-bottom: 1px solid rgba(255, 255, 255, 0.08);
  white-space: nowrap;
}
.logo-icon {
  width: 36px;
  height: 36px;
  border-radius: 10px;
  background: linear-gradient(135deg, #4f8cff, #2f6fed);
  color: #fff;
  font-weight: 700;
  font-size: 18px;
  display: flex;
  align-items: center;
  justify-content: center;
  flex-shrink: 0;
}
.logo-title {
  color: #fff;
  font-weight: 600;
  font-size: 16px;
  letter-spacing: 1px;
}
.logo-sub {
  color: #8fa6c9;
  font-size: 11px;
  letter-spacing: 0.5px;
}
.menu {
  border-right: none;
}
.menu :deep(.el-menu-item.is-active) {
  background: linear-gradient(90deg, #2f6fed, #3f7df0);
  border-radius: 8px;
  margin: 2px 8px;
}
.menu :deep(.el-menu-item),
.menu :deep(.el-sub-menu__title) {
  height: 46px;
  line-height: 46px;
}
.menu :deep(.el-menu-item:hover),
.menu :deep(.el-sub-menu__title:hover) {
  background-color: rgba(255, 255, 255, 0.08);
}
.right {
  min-width: 0;
}
.header {
  height: 64px;
  background: #fff;
  display: flex;
  align-items: center;
  justify-content: space-between;
  padding: 0 20px;
  box-shadow: 0 1px 6px rgba(31, 58, 95, 0.08);
  z-index: 5;
}
.header-left {
  display: flex;
  align-items: center;
  gap: 14px;
}
.collapse-btn {
  font-size: 20px;
  cursor: pointer;
  color: #33415c;
}
.page-name {
  font-size: 17px;
  font-weight: 600;
  color: #1f3a5f;
}
.header-right {
  display: flex;
  align-items: center;
  gap: 16px;
}
.semester-tag {
  font-weight: 500;
}
.user-box {
  display: flex;
  align-items: center;
  gap: 10px;
  cursor: pointer;
}
.avatar {
  width: 36px;
  height: 36px;
  border-radius: 50%;
  background: linear-gradient(135deg, #4f8cff, #2f6fed);
  color: #fff;
  display: flex;
  align-items: center;
  justify-content: center;
  font-weight: 600;
}
.user-name {
  font-size: 14px;
  font-weight: 600;
  color: #1f2d3d;
  line-height: 1.2;
}
.user-role {
  font-size: 12px;
  color: #8a94a6;
}
.main {
  padding: 18px;
  overflow-y: auto;
}
.fade-enter-active,
.fade-leave-active {
  transition: opacity 0.15s;
}
.fade-enter-from,
.fade-leave-to {
  opacity: 0;
}
@media (max-width: 768px) {
  .semester-tag,
  .user-meta {
    display: none;
  }
  .main {
    padding: 12px;
  }
}
</style>