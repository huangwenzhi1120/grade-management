<template>
  <div class="page-card">
    <div class="page-header">
      <h2 class="page-title">成绩查询</h2>
      <el-tag type="info" effect="plain">共 {{ total }} 条成绩记录</el-tag>
    </div>
    <div class="filter-bar">
      <el-input v-model="query.keyword" placeholder="搜索学生 / 学号 / 课程" clearable style="width: 230px" @keyup.enter="search" />
      <el-select v-model="query.semester" placeholder="学期" clearable style="width: 155px" @change="search">
        <el-option v-for="s in semesters" :key="s" :label="s" :value="s" />
      </el-select>
      <el-select v-model="query.status" placeholder="成绩状态" clearable style="width: 140px" @change="search">
        <el-option label="暂存未发布" :value="1" />
        <el-option label="已发布" :value="2" />
      </el-select>
      <el-button type="primary" plain @click="search">查询</el-button>
      <el-button @click="reset">重置</el-button>
    </div>
    <el-table :data="rows" stripe v-loading="loading">
      <el-table-column prop="semester" label="学期" width="115" />
      <el-table-column label="学生" width="160">
        <template #default="{ row }">
          <div style="font-weight: 600">{{ row.studentName }}</div>
          <div class="muted">{{ row.studentNo }}</div>
        </template>
      </el-table-column>
      <el-table-column prop="className" label="班级" width="100" />
      <el-table-column prop="courseName" label="课程" min-width="150" />
      <el-table-column prop="teacherName" label="教师" width="90" />
      <el-table-column prop="usualScore" label="平时(40%)" width="95" align="center" />
      <el-table-column prop="examScore" label="期末(60%)" width="95" align="center" />
      <el-table-column label="总评" width="85" align="center">
        <template #default="{ row }"><span :class="row.totalScore >= 60 ? 'tag-pass' : 'tag-fail'">{{ row.totalScore }}</span></template>
      </el-table-column>
      <el-table-column prop="gradePoint" label="绩点" width="70" align="center" />
      <el-table-column label="等级" width="85" align="center">
        <template #default="{ row }">
          <el-tag :type="scoreTagType(row.totalScore)" effect="light">{{ scoreLevel(row.totalScore) }}</el-tag>
        </template>
      </el-table-column>
      <el-table-column label="状态" width="115" align="center">
        <template #default="{ row }">
          <el-tag :type="scoreStatusType(row.status)">{{ scoreStatusLabel(row.status) }}</el-tag>
        </template>
      </el-table-column>
      <el-table-column label="操作" width="130" fixed="right">
        <template #default="{ row }">
          <el-button v-if="isAdmin && row.status === 2" link type="warning" @click="revoke(row)">撤回发布</el-button>
          <el-button v-else-if="!isAdmin" link type="primary" @click="$router.push({ path: '/score-entry', query: { tc: row.teachingClassId } })">查看/录入</el-button>
          <span v-else class="muted">-</span>
        </template>
      </el-table-column>
    </el-table>
    <div class="pagination-bar">
      <el-pagination layout="total, prev, pager, next" :total="total" :page-size="query.size" v-model:current-page="query.page" @current-change="load" />
    </div>
  </div>
</template>

<script setup>
import { computed, onMounted, reactive, ref } from 'vue'
import { ElMessage, ElMessageBox } from 'element-plus'
import { scoreApi, teachingClassApi } from '../api'
import { useUserStore } from '../stores/user'
import { scoreLevel, scoreStatusLabel, scoreStatusType, scoreTagType } from '../utils/format'

const userStore = useUserStore()
const isAdmin = computed(() => userStore.role === 'ADMIN')
const query = reactive({ page: 1, size: 10, keyword: '', semester: '', status: null })
const rows = ref([])
const total = ref(0)
const loading = ref(false)
const semesters = ref([])

function search() {
  query.page = 1
  load()
}

async function load() {
  loading.value = true
  try {
    const res = await scoreApi.page(query)
    rows.value = res.records
    total.value = res.total
  } finally {
    loading.value = false
  }
}

function reset() {
  query.keyword = ''
  query.semester = ''
  query.status = null
  search()
}

function revoke(row) {
  ElMessageBox.confirm(`撤回后，该教学班全部成绩将回到“暂存未发布”状态，授课教师可重新修改，确定撤回吗？`, '撤回发布', { type: 'warning' }).then(async () => {
    const res = await scoreApi.revoke(row.teachingClassId)
    ElMessage.success(`已撤回 ${res.revoked} 条成绩`)
    load()
  }).catch(() => {})
}

onMounted(async () => {
  semesters.value = await teachingClassApi.semesters()
  load()
})
</script>