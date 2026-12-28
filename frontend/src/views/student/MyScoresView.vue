<template>
  <div>
    <div class="stat-grid">
      <div class="stat-card">
        <div class="stat-icon" style="background: linear-gradient(135deg,#4f8cff,#2f6fed)"><el-icon><Medal /></el-icon></div>
        <div><div class="stat-value">{{ summary.earnedCredits }}</div><div class="stat-label">已获学分</div></div>
      </div>
      <div class="stat-card">
        <div class="stat-icon" style="background: linear-gradient(135deg,#36cfc9,#13a8a8)"><el-icon><DataLine /></el-icon></div>
        <div><div class="stat-value">{{ summary.avgScore }}</div><div class="stat-label">平均成绩</div></div>
      </div>
      <div class="stat-card">
        <div class="stat-icon" style="background: linear-gradient(135deg,#ffb547,#f59e0b)"><el-icon><TrendCharts /></el-icon></div>
        <div><div class="stat-value">{{ summary.gpa }}</div><div class="stat-label">加权平均绩点 (GPA)</div></div>
      </div>
      <div class="stat-card">
        <div class="stat-icon" style="background: linear-gradient(135deg,#a78bfa,#7c3aed)"><el-icon><Tickets /></el-icon></div>
        <div><div class="stat-value">{{ scores.length }}</div><div class="stat-label">已发布成绩课程数</div></div>
      </div>
    </div>

    <div class="page-card">
      <div class="page-header">
        <h2 class="page-title">我的成绩单</h2>
        <div style="display: flex; gap: 10px; align-items: center">
          <span class="muted">学期</span>
          <el-select v-model="semester" placeholder="全部学期" clearable style="width: 160px">
            <el-option v-for="s in semesters" :key="s" :label="s" :value="s" />
          </el-select>
        </div>
      </div>
      <el-table :data="filtered" stripe v-loading="loading" :row-class-name="rowClass">
        <el-table-column prop="semester" label="学期" width="120" />
        <el-table-column prop="courseNo" label="课程号" width="95" />
        <el-table-column prop="courseName" label="课程名称" min-width="170" />
        <el-table-column prop="courseType" label="类型" width="75" align="center" />
        <el-table-column prop="credit" label="学分" width="70" align="center" />
        <el-table-column prop="teacherName" label="任课教师" width="95" />
        <el-table-column prop="usualScore" label="平时" width="75" align="center" />
        <el-table-column prop="examScore" label="期末" width="75" align="center" />
        <el-table-column label="总评" width="85" align="center">
          <template #default="{ row }"><b :class="row.totalScore >= 60 ? 'tag-pass' : 'tag-fail'">{{ row.totalScore }}</b></template>
        </el-table-column>
        <el-table-column prop="gradePoint" label="绩点" width="70" align="center" />
        <el-table-column label="等级" width="90" align="center">
          <template #default="{ row }">
            <el-tag :type="scoreTagType(row.totalScore)" effect="light">{{ scoreLevel(row.totalScore) }}</el-tag>
          </template>
        </el-table-column>
      </el-table>
      <el-empty v-if="!loading && filtered.length === 0" description="暂无已发布的成绩" />
    </div>
  </div>
</template>

<script setup>
import { computed, onMounted, ref } from 'vue'
import { scoreApi } from '../../api'
import { scoreLevel, scoreTagType } from '../../utils/format'

const scores = ref([])
const semester = ref('')
const loading = ref(false)

const semesters = computed(() => [...new Set(scores.value.map(s => s.semester))])
const filtered = computed(() => semester.value ? scores.value.filter(s => s.semester === semester.value) : scores.value)

const summary = computed(() => {
  const list = scores.value
  if (list.length === 0) return { earnedCredits: '0.0', avgScore: 0, gpa: 0 }
  let creditSum = 0, weightedGp = 0, totalSum = 0, earned = 0
  for (const s of list) {
    const c = Number(s.credit || 0)
    const t = Number(s.totalScore || 0)
    const g = Number(s.gradePoint || 0)
    creditSum += c
    weightedGp += g * c
    totalSum += t
    if (t >= 60) earned += c
  }
  return {
    earnedCredits: earned.toFixed(1),
    avgScore: (totalSum / list.length).toFixed(1),
    gpa: creditSum ? (weightedGp / creditSum).toFixed(2) : 0
  }
})

function rowClass({ row }) {
  return row.totalScore < 60 ? 'fail-row' : ''
}

onMounted(async () => {
  loading.value = true
  try {
    scores.value = await scoreApi.my()
  } finally {
    loading.value = false
  }
})
</script>

<style scoped>
:deep(.fail-row) {
  --el-table-tr-bg-color: #fff5f5;
}
</style>