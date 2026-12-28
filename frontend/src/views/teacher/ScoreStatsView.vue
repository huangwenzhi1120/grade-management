<template>
  <div>
    <div class="page-card" style="margin-bottom: 16px">
      <div class="page-header" style="margin-bottom: 0">
        <h2 class="page-title">成绩统计分析</h2>
        <el-select v-model="tcId" placeholder="请选择教学班" style="width: 380px" @change="loadStats">
          <el-option v-for="c in classes" :key="c.id" :label="`${c.semester} · ${c.courseName}（${c.teacherName}）`" :value="c.id" />
        </el-select>
      </div>
    </div>

    <template v-if="stats">
      <div class="stat-grid">
        <div class="stat-card">
          <div class="stat-icon" style="background: linear-gradient(135deg,#4f8cff,#2f6fed)"><el-icon><DataLine /></el-icon></div>
          <div><div class="stat-value">{{ stats.avgScore }}</div><div class="stat-label">平均分</div></div>
        </div>
        <div class="stat-card">
          <div class="stat-icon" style="background: linear-gradient(135deg,#34d399,#059669)"><el-icon><Top /></el-icon></div>
          <div><div class="stat-value">{{ stats.maxScore }}</div><div class="stat-label">最高分</div></div>
        </div>
        <div class="stat-card">
          <div class="stat-icon" style="background: linear-gradient(135deg,#f87171,#dc2626)"><el-icon><Bottom /></el-icon></div>
          <div><div class="stat-value">{{ stats.minScore }}</div><div class="stat-label">最低分</div></div>
        </div>
        <div class="stat-card">
          <div class="stat-icon" style="background: linear-gradient(135deg,#36cfc9,#13a8a8)"><el-icon><CircleCheck /></el-icon></div>
          <div><div class="stat-value">{{ stats.passRate }}%</div><div class="stat-label">及格率</div></div>
        </div>
        <div class="stat-card">
          <div class="stat-icon" style="background: linear-gradient(135deg,#ffb547,#f59e0b)"><el-icon><Medal /></el-icon></div>
          <div><div class="stat-value">{{ stats.excellentRate }}%</div><div class="stat-label">优秀率（≥90）</div></div>
        </div>
        <div class="stat-card">
          <div class="stat-icon" style="background: linear-gradient(135deg,#a78bfa,#7c3aed)"><el-icon><User /></el-icon></div>
          <div><div class="stat-value">{{ stats.count }} / {{ stats.selectedCount }}</div><div class="stat-label">已录入 / 选课人数</div></div>
        </div>
      </div>

      <div class="chart-grid">
        <div class="chart-card">
          <h3>成绩分数段分布</h3>
          <p class="muted">{{ stats.teachingClass.courseName }} · {{ stats.teachingClass.semester }} · {{ stats.teachingClass.teacherName }}</p>
          <ChartBox :option="distOption" :height="320" />
        </div>
        <div class="chart-card">
          <h3>各等级人数占比</h3>
          <p class="muted">优秀 / 良好 / 中等 / 及格 / 不及格</p>
          <ChartBox :option="pieOption" :height="320" />
        </div>
      </div>
    </template>
    <el-empty v-else description="暂无可统计的教学班" />
  </div>
</template>

<script setup>
import { computed, onMounted, ref } from 'vue'
import { useRoute } from 'vue-router'
import ChartBox from '../../components/ChartBox.vue'
import { scoreApi, teachingClassApi } from '../../api'
import { useUserStore } from '../../stores/user'

const route = useRoute()
const userStore = useUserStore()
const classes = ref([])
const tcId = ref(null)
const stats = ref(null)

const colors = ['#ef4444', '#f97316', '#ffb547', '#2f6fed', '#34d399']

const distOption = computed(() => {
  const list = stats.value?.distribution || []
  return {
    tooltip: { trigger: 'axis', axisPointer: { type: 'shadow' } },
    grid: { left: 10, right: 20, top: 30, bottom: 20, containLabel: true },
    xAxis: { type: 'category', data: list.map(i => i.name), axisLabel: { interval: 0, fontSize: 12 } },
    yAxis: { type: 'value', name: '人数', minInterval: 1 },
    series: [{
      type: 'bar',
      barWidth: 34,
      label: { show: true, position: 'top', formatter: '{c} 人' },
      data: list.map((i, idx) => ({ value: i.value, itemStyle: { color: colors[idx], borderRadius: [8, 8, 0, 0] } }))
    }]
  }
})

const pieOption = computed(() => {
  const list = stats.value?.distribution || []
  return {
    tooltip: { trigger: 'item', formatter: '{b}: {c} 人 ({d}%)' },
    legend: { bottom: 0 },
    color: colors,
    series: [{
      type: 'pie',
      radius: ['38%', '65%'],
      center: ['50%', '44%'],
      itemStyle: { borderRadius: 6, borderColor: '#fff', borderWidth: 2 },
      label: { formatter: '{b}\n{c}人' },
      data: list.filter(i => i.value > 0)
    }]
  }
})

async function loadStats() {
  if (!tcId.value) return
  stats.value = await scoreApi.stats(tcId.value)
}

onMounted(async () => {
  const params = { page: 1, size: 200 }
  if (userStore.role === 'TEACHER') {
    params.teacherId = userStore.user.refId
  }
  const res = await teachingClassApi.page(params)
  classes.value = res.records.filter(c => c.scoredCount > 0)
  tcId.value = route.query.tc ? Number(route.query.tc) : (classes.value[0]?.id || null)
  await loadStats()
})
</script>