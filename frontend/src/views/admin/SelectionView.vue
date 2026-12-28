<template>
  <div class="page-card">
    <div class="page-header">
      <h2 class="page-title">选课记录</h2>
      <el-tag type="info" effect="plain">共 {{ total }} 条选课记录</el-tag>
    </div>
    <div class="filter-bar">
      <el-input v-model="query.keyword" placeholder="搜索学生 / 学号 / 课程" clearable style="width: 240px" @keyup.enter="search" />
      <el-select v-model="query.semester" placeholder="学期" clearable style="width: 160px" @change="search">
        <el-option v-for="s in semesters" :key="s" :label="s" :value="s" />
      </el-select>
      <el-button type="primary" plain @click="search">查询</el-button>
      <el-button @click="reset">重置</el-button>
    </div>
    <el-table :data="rows" stripe v-loading="loading">
      <el-table-column label="学生" width="170">
        <template #default="{ row }">
          <div style="font-weight: 600">{{ row.studentName }}</div>
          <div class="muted">{{ row.studentNo }}</div>
        </template>
      </el-table-column>
      <el-table-column prop="className" label="班级" width="105" />
      <el-table-column prop="courseName" label="课程" min-width="150" />
      <el-table-column prop="teacherName" label="教师" width="95" />
      <el-table-column prop="semester" label="学期" width="115" />
      <el-table-column prop="scheduleInfo" label="上课时间" width="125" />
      <el-table-column label="选课时间" width="160">
        <template #default="{ row }">{{ (row.selectTime || '').replace('T', ' ').slice(0, 16) }}</template>
      </el-table-column>
      <el-table-column label="成绩状态" width="110" align="center">
        <template #default="{ row }">
          <el-tag :type="scoreStatusType(row.scoreStatus)">{{ scoreStatusLabel(row.scoreStatus) }}</el-tag>
        </template>
      </el-table-column>
      <el-table-column label="操作" width="100" fixed="right">
        <template #default="{ row }">
          <el-button link type="danger" :disabled="row.scoreStatus === 2" @click="remove(row)">删除</el-button>
        </template>
      </el-table-column>
    </el-table>
    <div class="pagination-bar">
      <el-pagination layout="total, prev, pager, next" :total="total" :page-size="query.size" v-model:current-page="query.page" @current-change="load" />
    </div>
  </div>
</template>

<script setup>
import { onMounted, reactive, ref } from 'vue'
import { ElMessage, ElMessageBox } from 'element-plus'
import { selectionApi, teachingClassApi } from '../../api'
import { scoreStatusLabel, scoreStatusType } from '../../utils/format'

const query = reactive({ page: 1, size: 10, keyword: '', semester: '' })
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
    const res = await selectionApi.page(query)
    rows.value = res.records
    total.value = res.total
  } finally {
    loading.value = false
  }
}

function reset() {
  query.keyword = ''
  query.semester = ''
  search()
}

function remove(row) {
  ElMessageBox.confirm(`确定删除 ${row.studentName} 的《${row.courseName}》选课记录吗？`, '提示', { type: 'warning' }).then(async () => {
    await selectionApi.adminRemove(row.id)
    ElMessage.success('删除成功')
    load()
  }).catch(() => {})
}

onMounted(async () => {
  semesters.value = await teachingClassApi.semesters()
  load()
})
</script>