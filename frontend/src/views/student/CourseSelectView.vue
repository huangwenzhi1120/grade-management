<template>
  <div class="page-card">
    <div class="page-header">
      <h2 class="page-title">选课中心</h2>
      <div style="display: flex; gap: 10px; align-items: center">
        <span class="muted">学期</span>
        <el-select v-model="semester" style="width: 150px" @change="load">
          <el-option v-for="s in semesters" :key="s" :label="s" :value="s" />
        </el-select>
        <el-button :icon="Refresh" circle @click="load" />
      </div>
    </div>

    <el-alert type="info" :closable="false" show-icon style="margin-bottom: 14px">
      <template #title>
        选课规则：仅可选择当前学期开设的教学班；同一学期不能重复选修同一课程；上课时间冲突的课程不能同时选择；教学班人数达到容量上限后无法继续选课。
      </template>
    </el-alert>

    <el-table :data="rows" stripe v-loading="loading">
      <el-table-column label="课程" min-width="190">
        <template #default="{ row }">
          <div style="font-weight: 600">{{ row.courseName }}</div>
          <div class="muted">{{ row.courseNo }} · {{ row.courseType }}</div>
        </template>
      </el-table-column>
      <el-table-column prop="credit" label="学分" width="75" align="center" />
      <el-table-column prop="teacherName" label="授课教师" width="100" />
      <el-table-column prop="scheduleInfo" label="上课时间" width="130" />
      <el-table-column prop="location" label="上课地点" width="125" />
      <el-table-column label="容量 / 已选" width="115" align="center">
        <template #default="{ row }">
          <span :class="row.selectedCount >= row.capacity ? 'tag-fail' : 'tag-pass'">{{ row.selectedCount }} / {{ row.capacity }}</span>
        </template>
      </el-table-column>
      <el-table-column label="操作" width="130" align="center" fixed="right">
        <template #default="{ row }">
          <el-tag v-if="selectedIds.includes(row.id)" type="success" effect="light">已选</el-tag>
          <el-button v-else type="primary" size="small" :disabled="row.selectedCount >= row.capacity || semester !== semesters[0]" @click="doSelect(row)">
            {{ semester !== semesters[0] ? '非当前学期' : (row.selectedCount >= row.capacity ? '已满' : '选课') }}
          </el-button>
        </template>
      </el-table-column>
    </el-table>
  </div>
</template>

<script setup>
import { onMounted, ref } from 'vue'
import { ElMessage, ElMessageBox } from 'element-plus'
import { Refresh } from '@element-plus/icons-vue'
import { selectionApi, teachingClassApi } from '../../api'

const semesters = ref([])
const semester = ref('')
const rows = ref([])
const selectedIds = ref([])
const loading = ref(false)

async function load() {
  loading.value = true
  try {
    const res = await teachingClassApi.page({ page: 1, size: 200, semester: semester.value })
    rows.value = res.records
    const mine = await selectionApi.mine()
    selectedIds.value = mine.filter(m => m.semester === semester.value).map(m => m.teachingClassId)
  } finally {
    loading.value = false
  }
}

function doSelect(row) {
  ElMessageBox.confirm(`确认选修《${row.courseName}》（${row.teacherName}，${row.scheduleInfo}）吗？`, '选课确认', { type: 'info' }).then(async () => {
    await selectionApi.select(row.id)
    ElMessage.success(`选课成功：《${row.courseName}》`)
    load()
  }).catch(() => {})
}

onMounted(async () => {
  semesters.value = await teachingClassApi.semesters()
  semester.value = semesters.value[0] || ''
  load()
})
</script>