<template>
  <div>
    <div class="stat-grid">
      <div class="stat-card">
        <div class="stat-icon" style="background: linear-gradient(135deg,#4f8cff,#2f6fed)"><el-icon><Calendar /></el-icon></div>
        <div><div class="stat-value">{{ classes.length }}</div><div class="stat-label">教学班总数</div></div>
      </div>
      <div class="stat-card">
        <div class="stat-icon" style="background: linear-gradient(135deg,#36cfc9,#13a8a8)"><el-icon><User /></el-icon></div>
        <div><div class="stat-value">{{ classes.reduce((a, b) => a + (b.selectedCount || 0), 0) }}</div><div class="stat-label">选课学生人次</div></div>
      </div>
      <div class="stat-card">
        <div class="stat-icon" style="background: linear-gradient(135deg,#34d399,#059669)"><el-icon><CircleCheck /></el-icon></div>
        <div><div class="stat-value">{{ publishedCount }}</div><div class="stat-label">成绩已全部发布的教学班</div></div>
      </div>
      <div class="stat-card">
        <div class="stat-icon" style="background: linear-gradient(135deg,#ffb547,#f59e0b)"><el-icon><Clock /></el-icon></div>
        <div><div class="stat-value">{{ classes.length - publishedCount }}</div><div class="stat-label">待处理教学班</div></div>
      </div>
    </div>

    <div class="page-card">
      <div class="page-header">
        <h2 class="page-title">我的教学班</h2>
        <el-button :icon="Refresh" circle @click="load" />
      </div>
      <el-table :data="classes" stripe v-loading="loading">
        <el-table-column prop="classCode" label="教学班编号" min-width="180" />
        <el-table-column label="课程" min-width="170">
          <template #default="{ row }">
            <div style="font-weight: 600">{{ row.courseName }}</div>
            <div class="muted">{{ row.courseNo }} · {{ row.credit }} 学分 · {{ row.courseType }}</div>
          </template>
        </el-table-column>
        <el-table-column prop="semester" label="学期" width="120" />
        <el-table-column prop="scheduleInfo" label="上课时间" width="125" />
        <el-table-column prop="location" label="上课地点" width="125" />
        <el-table-column label="选课 / 已录入 / 容量" width="165" align="center">
          <template #default="{ row }">{{ row.selectedCount }} / {{ row.scoredCount }} / {{ row.capacity }}</template>
        </el-table-column>
        <el-table-column label="成绩状态" width="120" align="center">
          <template #default="{ row }">
            <el-tag :type="row.scoredCount === 0 ? 'info' : (row.scoredCount === row.selectedCount && isAllPublished(row) ? 'success' : 'warning')">
              {{ statusText(row) }}
            </el-tag>
          </template>
        </el-table-column>
        <el-table-column label="操作" width="200" fixed="right">
          <template #default="{ row }">
            <el-button link type="primary" @click="$router.push({ path: '/score-entry', query: { tc: row.id } })">录入成绩</el-button>
            <el-button link type="success" @click="$router.push({ path: '/score-stats', query: { tc: row.id } })">成绩统计</el-button>
          </template>
        </el-table-column>
      </el-table>
    </div>
  </div>
</template>

<script setup>
import { computed, onMounted, ref } from 'vue'
import { Refresh } from '@element-plus/icons-vue'
import { teachingClassApi } from '../../api'
import { useUserStore } from '../../stores/user'
import { scoreApi } from '../../api'

const userStore = useUserStore()
const classes = ref([])
const loading = ref(false)
const publishedMap = ref({})

async function load() {
  loading.value = true
  try {
    const res = await teachingClassApi.page({ page: 1, size: 100, teacherId: userStore.user.refId })
    classes.value = res.records
    const map = {}
    for (const c of classes.value) {
      const stats = await scoreApi.stats(c.id)
      map[c.id] = stats.publishedCount
    }
    publishedMap.value = map
  } finally {
    loading.value = false
  }
}

function isAllPublished(row) {
  return publishedMap.value[row.id] === row.scoredCount && row.scoredCount > 0
}

function statusText(row) {
  if (row.scoredCount === 0) return '未录入'
  const pub = publishedMap.value[row.id] || 0
  if (row.scoredCount === row.selectedCount && pub === row.scoredCount) return '已全部发布'
  if (pub > 0) return '部分发布'
  return '暂存未发布'
}

const publishedCount = computed(() => classes.value.filter(c => c.scoredCount > 0 && publishedMap.value[c.id] === c.scoredCount && c.scoredCount === c.selectedCount).length)

onMounted(load)
</script>