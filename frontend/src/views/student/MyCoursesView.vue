<template>
  <div class="page-card">
    <div class="page-header">
      <h2 class="page-title">我的课程</h2>
      <div style="display: flex; gap: 10px; align-items: center">
        <span class="muted">学期</span>
        <el-select v-model="semester" placeholder="全部学期" clearable style="width: 160px">
          <el-option v-for="s in semesters" :key="s" :label="s" :value="s" />
        </el-select>
        <el-button :icon="Refresh" circle @click="load" />
      </div>
    </div>
    <el-alert type="info" :closable="false" show-icon style="margin-bottom: 14px">
      <template #title>每学期选课 {{ filtered.length }} 门，合计 {{ totalCredits }} 学分。成绩已发布的课程不能退选。</template>
    </el-alert>
    <el-table :data="filtered" stripe v-loading="loading">
      <el-table-column prop="semester" label="学期" width="120" />
      <el-table-column label="课程" min-width="190">
        <template #default="{ row }">
          <div style="font-weight: 600">{{ row.courseName }}</div>
          <div class="muted">{{ row.courseNo }} · {{ row.courseType }}</div>
        </template>
      </el-table-column>
      <el-table-column prop="credit" label="学分" width="75" align="center" />
      <el-table-column prop="teacherName" label="授课教师" width="100" />
      <el-table-column prop="scheduleInfo" label="上课时间" width="125" />
      <el-table-column prop="location" label="上课地点" width="120" />
      <el-table-column label="选课时间" width="160">
        <template #default="{ row }">{{ (row.selectTime || '').replace('T', ' ').slice(0, 16) }}</template>
      </el-table-column>
      <el-table-column label="成绩" width="150" align="center">
        <template #default="{ row }">
          <template v-if="row.scoreStatus === 2">
            <b :class="row.totalScore >= 60 ? 'tag-pass' : 'tag-fail'">{{ row.totalScore }}</b>
            <span class="muted">（{{ scoreLevel(row.totalScore) }}）</span>
          </template>
          <el-tag v-else :type="row.scoreStatus === 1 ? 'warning' : 'info'" effect="light">
            {{ row.scoreStatus === 1 ? '成绩待发布' : '未录入' }}
          </el-tag>
        </template>
      </el-table-column>
      <el-table-column label="操作" width="110" align="center" fixed="right">
        <template #default="{ row }">
          <el-button v-if="row.semester === latestSemester && row.scoreStatus !== 2" link type="danger" @click="drop(row)">退课</el-button>
          <span v-else class="muted">-</span>
        </template>
      </el-table-column>
    </el-table>
  </div>
</template>

<script setup>
import { computed, onMounted, ref } from 'vue'
import { ElMessage, ElMessageBox } from 'element-plus'
import { Refresh } from '@element-plus/icons-vue'
import { selectionApi, teachingClassApi } from '../../api'
import { scoreLevel } from '../../utils/format'

const list = ref([])
const semesters = ref([])
const semester = ref('')
const loading = ref(false)
const latestSemester = ref('')

const filtered = computed(() => semester.value ? list.value.filter(i => i.semester === semester.value) : list.value)
const totalCredits = computed(() => filtered.value.reduce((a, b) => a + Number(b.credit || 0), 0).toFixed(1))

async function load() {
  loading.value = true
  try {
    list.value = await selectionApi.mine()
    semesters.value = await teachingClassApi.semesters()
    latestSemester.value = semesters.value[0] || ''
  } finally {
    loading.value = false
  }
}

function drop(row) {
  ElMessageBox.confirm(`确认退选《${row.courseName}》吗？`, '退课确认', { type: 'warning' }).then(async () => {
    await selectionApi.drop(row.id)
    ElMessage.success('退课成功')
    load()
  }).catch(() => {})
}

onMounted(load)
</script>