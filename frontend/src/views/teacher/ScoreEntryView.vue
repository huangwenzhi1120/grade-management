<template>
  <div class="page-card">
    <div class="page-header">
      <h2 class="page-title">成绩录入</h2>
      <div style="display: flex; gap: 10px; flex-wrap: wrap">
        <el-select v-model="tcId" placeholder="请选择教学班" style="width: 340px" @change="onTcChange">
          <el-option v-for="c in classes" :key="c.id" :label="`${c.semester} · ${c.courseName}（${c.classCode}）`" :value="c.id" />
        </el-select>
        <el-button :icon="Refresh" circle @click="loadRows" />
      </div>
    </div>

    <el-alert type="info" :closable="false" show-icon style="margin-bottom: 14px">
      <template #title>
        总评成绩 = 平时成绩 × 40% + 期末成绩 × 60%，系统自动换算绩点与等级；点击“保存暂存”后教师仍可修改，点击“发布成绩”后学生可见且锁定。
      </template>
    </el-alert>

    <div v-if="currentTc" class="info-bar">
      <div class="info-item"><span class="muted">课程</span><b>{{ currentTc.courseName }}（{{ currentTc.courseNo }}）</b></div>
      <div class="info-item"><span class="muted">学期</span><b>{{ currentTc.semester }}</b></div>
      <div class="info-item"><span class="muted">时间地点</span><b>{{ currentTc.scheduleInfo }} · {{ currentTc.location }}</b></div>
      <div class="info-item"><span class="muted">选课人数</span><b>{{ rows.length }}</b></div>
      <div class="info-item"><span class="muted">已录入</span><b>{{ scoredCount }} / {{ rows.length }}</b></div>
      <div class="info-item">
        <el-tag :type="allPublished ? 'success' : (scoredCount === 0 ? 'info' : 'warning')">{{ statusText }}</el-tag>
      </div>
    </div>

    <el-table :data="rows" stripe v-loading="loading" max-height="520">
      <el-table-column type="index" label="#" width="55" align="center" />
      <el-table-column prop="studentNo" label="学号" width="150" />
      <el-table-column prop="studentName" label="姓名" width="100" />
      <el-table-column prop="className" label="班级" width="110" />
      <el-table-column label="平时成绩 (40%)" width="160" align="center">
        <template #default="{ row }">
          <el-input-number v-model="row.editUsual" :precision="1" :step="1" :min="0" :max="100" :disabled="row.scoreStatus === 2" controls-position="right" style="width: 120px" @change="recalc(row)" />
        </template>
      </el-table-column>
      <el-table-column label="期末成绩 (60%)" width="160" align="center">
        <template #default="{ row }">
          <el-input-number v-model="row.editExam" :precision="1" :step="1" :min="0" :max="100" :disabled="row.scoreStatus === 2" controls-position="right" style="width: 120px" @change="recalc(row)" />
        </template>
      </el-table-column>
      <el-table-column label="总评成绩" width="100" align="center">
        <template #default="{ row }">
          <b :class="row.totalScore >= 60 ? 'tag-pass' : 'tag-fail'">{{ row.totalScore ?? '-' }}</b>
        </template>
      </el-table-column>
      <el-table-column label="绩点" width="80" align="center">
        <template #default="{ row }">{{ row.gradePoint ?? '-' }}</template>
      </el-table-column>
      <el-table-column label="等级" width="95" align="center">
        <template #default="{ row }">
          <el-tag v-if="row.totalScore !== null && row.totalScore !== undefined" :type="scoreTagType(row.totalScore)" effect="light">{{ scoreLevel(row.totalScore) }}</el-tag>
          <span v-else class="muted">-</span>
        </template>
      </el-table-column>
      <el-table-column label="状态" width="120" align="center">
        <template #default="{ row }">
          <el-tag :type="scoreStatusType(row.scoreStatus)">{{ scoreStatusLabel(row.scoreStatus) }}</el-tag>
        </template>
      </el-table-column>
    </el-table>

    <div class="action-bar">
      <span class="muted">已填写 {{ filledCount }} 条（需同时填写平时与期末成绩）</span>
      <div>
        <el-button type="primary" plain :disabled="allPublished || rows.length === 0" @click="save(false)">保存暂存</el-button>
        <el-button type="success" :disabled="allPublished || rows.length === 0" @click="save(true)">发布成绩</el-button>
      </div>
    </div>
  </div>
</template>

<script setup>
import { computed, onMounted, ref } from 'vue'
import { useRoute } from 'vue-router'
import { ElMessage, ElMessageBox } from 'element-plus'
import { Refresh } from '@element-plus/icons-vue'
import { scoreApi, teachingClassApi } from '../../api'
import { useUserStore } from '../../stores/user'
import { scoreLevel, scoreStatusLabel, scoreStatusType, scoreTagType } from '../../utils/format'

const route = useRoute()
const userStore = useUserStore()
const classes = ref([])
const tcId = ref(null)
const rows = ref([])
const loading = ref(false)

const currentTc = computed(() => classes.value.find(c => c.id === tcId.value) || null)
const scoredCount = computed(() => rows.value.filter(r => r.scoreStatus !== null && r.scoreStatus !== undefined).length)
const allPublished = computed(() => rows.value.length > 0 && rows.value.every(r => r.scoreStatus === 2))
const statusText = computed(() => {
  if (allPublished.value) return '已全部发布（只读）'
  if (scoredCount.value === 0) return '未录入'
  return '暂存未发布'
})
const filledCount = computed(() => rows.value.filter(r => r.editUsual !== null && r.editUsual !== undefined && r.editExam !== null && r.editExam !== undefined).length)

function gp(total) {
  if (total >= 90) return 4.0
  if (total >= 85) return 3.7
  if (total >= 82) return 3.3
  if (total >= 78) return 3.0
  if (total >= 75) return 2.7
  if (total >= 72) return 2.3
  if (total >= 68) return 2.0
  if (total >= 64) return 1.5
  if (total >= 60) return 1.0
  return 0.0
}

function recalc(row) {
  const u = row.editUsual
  const e = row.editExam
  if (u === null || u === undefined || e === null || e === undefined) {
    row.totalScore = row.usualScore ?? null
    row.gradePoint = row.gradePoint ?? null
    return
  }
  const total = Math.round((Number(u) * 0.4 + Number(e) * 0.6) * 10) / 10
  row.totalScore = total
  row.gradePoint = gp(total).toFixed(1)
}

async function loadClasses() {
  const res = await teachingClassApi.page({ page: 1, size: 100, teacherId: userStore.user.refId })
  classes.value = res.records
}

async function loadRows() {
  if (!tcId.value) {
    rows.value = []
    return
  }
  loading.value = true
  try {
    const list = await scoreApi.entryList(tcId.value)
    rows.value = list.map(r => ({
      ...r,
      editUsual: r.usualScore !== null && r.usualScore !== undefined ? Number(r.usualScore) : null,
      editExam: r.examScore !== null && r.examScore !== undefined ? Number(r.examScore) : null
    }))
  } finally {
    loading.value = false
  }
}

function onTcChange() {
  loadRows()
}

function buildItems() {
  const items = []
  for (const r of rows.value) {
    const hasU = r.editUsual !== null && r.editUsual !== undefined
    const hasE = r.editExam !== null && r.editExam !== undefined
    if (hasU !== hasE) {
      ElMessage.warning(`学生 ${r.studentName} 的平时成绩与期末成绩需同时填写`)
      return null
    }
    if (hasU && hasE) {
      items.push({ studentId: r.studentId, usualScore: Number(r.editUsual), examScore: Number(r.editExam) })
    }
  }
  return items
}

async function save(publish) {
  const items = buildItems()
  if (items === null) return
  if (items.length === 0) {
    ElMessage.warning('请至少填写一名学生的成绩')
    return
  }
  if (publish) {
    try {
      await ElMessageBox.confirm(`确认发布 ${currentTc.value.courseName} 的成绩吗？发布后学生即可查询，且教师不能再修改。`, '发布确认', { type: 'warning' })
    } catch (e) {
      return
    }
  }
  const res = await scoreApi.saveBatch({ teachingClassId: tcId.value, items })
  if (publish) {
    const pub = await scoreApi.publish(tcId.value)
    ElMessage.success(`已保存并发布 ${pub.published} 条成绩`)
  } else {
    ElMessage.success(`已暂存 ${res.saved} 条成绩`)
  }
  await loadClasses()
  await loadRows()
}

onMounted(async () => {
  await loadClasses()
  tcId.value = route.query.tc ? Number(route.query.tc) : (classes.value[0]?.id || null)
  await loadRows()
})
</script>

<style scoped>
.info-bar {
  display: flex;
  flex-wrap: wrap;
  gap: 18px 28px;
  padding: 12px 16px;
  background: #f6f9ff;
  border: 1px solid #e3ecfb;
  border-radius: 10px;
  margin-bottom: 14px;
  align-items: center;
}
.info-item {
  display: flex;
  flex-direction: column;
  gap: 2px;
  font-size: 13.5px;
}
.action-bar {
  display: flex;
  justify-content: space-between;
  align-items: center;
  margin-top: 16px;
  flex-wrap: wrap;
  gap: 10px;
}
</style>