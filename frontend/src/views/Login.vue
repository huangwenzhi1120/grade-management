<template>
  <div class="login-page">
    <div class="brand-panel">
      <div class="brand-inner">
        <div class="brand-badge">JXUST · 教务数字化</div>
        <h1>大学成绩管理系统</h1>
        <p class="brand-desc">面向教务管理员、教师与学生的全流程成绩管理平台，覆盖专业班级、课程开课、选课、成绩录入与统计分析。</p>
        <ul class="feature-list">
          <li><el-icon><CircleCheckFilled /></el-icon><span>多角色分权：教务管理员 / 教师 / 学生各司其职</span></li>
          <li><el-icon><CircleCheckFilled /></el-icon><span>全流程闭环：开课 → 选课 → 成绩录入 → 发布 → 统计</span></li>
          <li><el-icon><CircleCheckFilled /></el-icon><span>自动计算总评、绩点与等级，支持分数段可视化分析</span></li>
        </ul>
        <div class="brand-foot">Spring Boot 4 · Vue 3 · MyBatis · JWT</div>
      </div>
    </div>

    <div class="form-panel">
      <div class="login-card">
        <h2>欢迎登录</h2>
        <p class="sub">请使用学号 / 工号 / 管理员账号登录</p>
        <el-form :model="form" size="large" @keyup.enter="submit">
          <el-form-item>
            <el-input v-model="form.username" placeholder="账号" :prefix-icon="User" clearable />
          </el-form-item>
          <el-form-item>
            <el-input v-model="form.password" type="password" placeholder="密码" :prefix-icon="Lock" show-password />
          </el-form-item>
          <el-button type="primary" class="login-btn" :loading="loading" @click="submit">登 录</el-button>
        </el-form>

        <div class="demo-box">
          <div class="demo-title">演示账号一键填充</div>
          <div class="demo-btns">
            <el-button size="small" plain type="primary" @click="fill('admin', 'admin123')">教务管理员</el-button>
            <el-button size="small" plain type="success" @click="fill('T007', '123456')">教师</el-button>
            <el-button size="small" plain type="warning" @click="fill('1120245700201', '123456')">学生</el-button>
          </div>
          <div class="demo-tip">管理员 admin / admin123；教师工号、学生学号默认密码均为 123456</div>
        </div>
      </div>
      <div class="copyright">江西理工大学工业软件学院 · Java Web 应用课程设计</div>
    </div>
  </div>
</template>

<script setup>
import { ref } from 'vue'
import { useRouter } from 'vue-router'
import { ElMessage } from 'element-plus'
import { User, Lock } from '@element-plus/icons-vue'
import { useUserStore } from '../stores/user'

const router = useRouter()
const userStore = useUserStore()
const loading = ref(false)
const form = ref({ username: '', password: '' })

function fill(username, password) {
  form.value = { username, password }
}

async function submit() {
  if (!form.value.username || !form.value.password) {
    ElMessage.warning('请输入账号和密码')
    return
  }
  loading.value = true
  try {
    const user = await userStore.login(form.value)
    ElMessage.success(`欢迎回来，${user.realName}`)
    router.push('/dashboard')
  } finally {
    loading.value = false
  }
}
</script>

<style scoped>
.login-page {
  min-height: 100vh;
  display: flex;
  background: #f3f6fb;
}
.brand-panel {
  width: 46%;
  min-width: 420px;
  background: linear-gradient(150deg, #16305a 0%, #1f4b8f 55%, #2f6fed 100%);
  color: #fff;
  display: flex;
  align-items: center;
  justify-content: center;
  padding: 48px;
  position: relative;
  overflow: hidden;
}
.brand-panel::before {
  content: '';
  position: absolute;
  width: 420px;
  height: 420px;
  border-radius: 50%;
  background: rgba(255, 255, 255, 0.06);
  top: -120px;
  right: -120px;
}
.brand-panel::after {
  content: '';
  position: absolute;
  width: 300px;
  height: 300px;
  border-radius: 50%;
  background: rgba(255, 255, 255, 0.05);
  bottom: -100px;
  left: -80px;
}
.brand-inner {
  position: relative;
  z-index: 1;
  max-width: 480px;
}
.brand-badge {
  display: inline-block;
  padding: 6px 14px;
  border-radius: 20px;
  background: rgba(255, 255, 255, 0.14);
  font-size: 13px;
  letter-spacing: 1px;
  margin-bottom: 22px;
}
.brand-inner h1 {
  font-size: 38px;
  margin: 0 0 16px;
  letter-spacing: 2px;
}
.brand-desc {
  font-size: 15px;
  line-height: 1.8;
  color: rgba(255, 255, 255, 0.86);
  margin-bottom: 28px;
}
.feature-list {
  list-style: none;
  padding: 0;
  margin: 0 0 36px;
}
.feature-list li {
  display: flex;
  align-items: center;
  gap: 10px;
  margin-bottom: 14px;
  font-size: 14.5px;
  color: rgba(255, 255, 255, 0.92);
}
.feature-list .el-icon {
  font-size: 18px;
  color: #7fd1ff;
}
.brand-foot {
  font-size: 13px;
  color: rgba(255, 255, 255, 0.6);
  letter-spacing: 1px;
}
.form-panel {
  flex: 1;
  display: flex;
  flex-direction: column;
  align-items: center;
  justify-content: center;
  padding: 40px 24px;
}
.login-card {
  width: 100%;
  max-width: 400px;
  background: #fff;
  border-radius: 16px;
  padding: 38px 34px 30px;
  box-shadow: 0 12px 40px rgba(31, 58, 95, 0.1);
}
.login-card h2 {
  margin: 0 0 6px;
  font-size: 24px;
  color: #1f3a5f;
}
.sub {
  margin: 0 0 26px;
  color: #8a94a6;
  font-size: 13.5px;
}
.login-btn {
  width: 100%;
  height: 44px;
  font-size: 16px;
  letter-spacing: 4px;
  margin-top: 4px;
}
.demo-box {
  margin-top: 26px;
  padding-top: 18px;
  border-top: 1px dashed #dfe6f0;
}
.demo-title {
  font-size: 13px;
  color: #5b6b82;
  margin-bottom: 10px;
}
.demo-btns {
  display: flex;
  gap: 8px;
  flex-wrap: wrap;
}
.demo-btns .el-button {
  margin: 0;
}
.demo-tip {
  margin-top: 10px;
  font-size: 12px;
  color: #9aa5b5;
  line-height: 1.6;
}
.copyright {
  margin-top: 26px;
  font-size: 12.5px;
  color: #9aa5b5;
}
@media (max-width: 900px) {
  .brand-panel {
    display: none;
  }
  .login-page {
    background: linear-gradient(160deg, #16305a 0%, #2f6fed 100%);
  }
  .login-card {
    box-shadow: 0 16px 40px rgba(0, 0, 0, 0.18);
  }
  .copyright {
    color: rgba(255, 255, 255, 0.75);
  }
}
</style>