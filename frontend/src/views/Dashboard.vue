<template>
  <div>
    <!-- 教务管理员首页 -->
    <template v-if="role === 'ADMIN'">
      <div class="stat-grid">
        <div class="stat-card" v-for="c in adminCards" :key="c.label">
          <div class="stat-icon" :style="{ background: c.color }"><el-icon><component :is="c.icon" /></el-icon></div>
          <div>
            <div class="stat-value">{{ c.value }}</div>
            <div class="stat-label">{{ c.label }}</div>
          </div>
        </div>
      </div>
      <div class="chart-grid">
        <div class="chart-card">
          <h3>各专业学生人数分布</h3>
          <p class="muted">数据来源：学生档案表，按专业统计</p>
          <ChartBox :option="majorOption" :height="300" />
        </div>
        <div class="chart-card">
          <h3>各课程已发布成绩平均分与及格率</h3>
          <p class="muted">仅统计状态为“已发布”的成绩记录</p>
          <ChartBox :option="courseOption" :height="300" />
        </div>
      </div>
    </template>

    <!-- 教师首页 -->
    <template v-else-if="role === 'TEACHER'">
      <div class="stat-grid">
        <div class="stat-card" v-for="c in teacherCards" :key="c.label">
          <div class="stat-icon" :style="{ background: c.color }"><el-icon><component :is="c.icon" /></el-icon></div>
          <div>
            <div class="stat-value">{{ c.value }}</div>
            <div class="stat-label">{{ c.label }}</div>
          </div>
        </div>
      </div>
      <div class="page-card">
        <div class="page-header">
          <h2 class="page-title">我的教学班任务</h2>
          <el-button type="primary" plain @click="$router.push('/score-entry')">进入成绩录入</el-button>
        </div>
        <el-table :data="data.classes || []" stripe>
          <el-table-column prop="classCode" label="教学班编号" min-width="170" />
          <el-table-column prop="courseName" label="课程" min-width="150" />
          <el-table-column prop="semester" label="学期" width="120" />
          <el-table-column prop="scheduleInfo" label="上课时间" width="130" />
          <el-table-column prop="location" label="上课地点" width="130" />
          <el-table-column label="选课/已录入" width="120" align="center">
            <template #default="{ row }">{{ row.selectedCount }} / {{ row.scoredCount }}</template>
          </el-table-column>
          <el-table-column label="状态" width="120" align="center">
            <template #default="{ row }">
              <el-tag :type="row.scoreStatus === '已发布' ? 'success' : (row.scoreStatus === '未录入' ? 'info' : 'warning')">
                {{ row.scoreStatus }}
              </el-tag>
            </template>
          </el-table-column>
          <el-table-column label="操作" width="160" fixed="right">
            <template #default="{ row }">
              <el-button link type="primary" @click="$router.push({ path: '/score-entry', query: { tc: row.id } })">录入成绩</el-button>
              <el-button link type="success" @click="$router.push({ path: '/score-stats', query: { tc: row.id } })">统计</el-button>
            </template>
          </el-table-column>
        </el-table>
      </div>
    </template>

    <!-- 学生首页 -->
    <template v-else>
      <div class="stat-grid">
        <div class="stat-card" v-for="c in studentCards" :key="c.label">
          <div class="stat-icon" :style="{ background: c.color }"><el-icon><component :is="c.icon" /></el-icon></div>
          <div>
            <div class="stat-value">{{ c.value }}</div>
            <div class="stat-label">{{ c.label }}</div>
          </div>
        </div>
      </div>
      <div class="chart-grid">
        <div class="chart-card">
          <h3>各学期平均分走势</h3>
          <p class="muted">按学期统计已发布成绩的平均总评</p>
          <ChartBox :option="trendOption" :height="300" />
        </div>
        <div class="chart-card">
          <h3>成绩等级分布</h3>
          <p class="muted">优秀(≥90) / 良好(80-89) / 中等(70-79) / 及格(60-69) / 不及格(&lt;60)</p>
          <ChartBox :option="levelOption" :height="300" />
        </div>
      </div>
    </template>
  </div>
</template>

<script setup>
import { computed, onMounted, ref } from 'vue'
import ChartBox from '../components/ChartBox.vue'
import { statsApi } from '../api'
import { useUserStore } from '../stores/user'

const userStore = useUserStore()
const role = computed(() => userStore.role)
const data = ref({})

onMounted(async () => {
  data.value = await statsApi.overview()
})

const adminCards = computed(() => [
  { label: '在册学生', value: data.value.studentCount ?? '-', icon: 'User', color: 'linear-gradient(135deg,#4f8cff,#2f6fed)' },
  { label: '授课教师', value: data.value.teacherCount ?? '-', icon: 'Avatar', color: 'linear-gradient(135deg,#36cfc9,#13a8a8)' },
  { label: '课程总数', value: data.value.courseCount ?? '-', icon: 'Reading', color: 'linear-gradient(135deg,#ffb547,#f59e0b)' },
  { label: '专业 / 班级', value: (data.value.majorCount ?? '-') + ' / ' + (data.value.classCount ?? '-'), icon: 'School', color: 'linear-gradient(135deg,#a78bfa,#7c3aed)' },
  { label: '本学期教学班', value: data.value.teachingClassCount ?? '-', icon: 'Calendar', color: 'linear-gradient(135deg,#f472b6,#db2777)' },
  { label: '本学期平均分', value: data.value.currentAvgScore ?? '-', icon: 'DataLine', color: 'linear-gradient(135deg,#34d399,#059669)' },
  { label: '本学期及格率', value: (data.value.currentPassRate ?? '-') + '%', icon: 'TrendCharts', color: 'linear-gradient(135deg,#60a5fa,#2563eb)' }
])

const teacherCards = computed(() => [
  { label: '我的教学班', value: data.value.classCount ?? '-', icon: 'Calendar', color: 'linear-gradient(135deg,#4f8cff,#2f6fed)' },
  { label: '授课学生人次', value: data.value.studentCount ?? '-', icon: 'User', color: 'linear-gradient(135deg,#36cfc9,#13a8a8)' },
  { label: '已发布成绩的教学班', value: data.value.publishedClasses ?? '-', icon: 'CircleCheck', color: 'linear-gradient(135deg,#34d399,#059669)' },
  { label: '待处理教学班', value: data.value.pendingClasses ?? '-', icon: 'Clock', color: 'linear-gradient(135deg,#ffb547,#f59e0b)' }
])

const studentCards = computed(() => [
  { label: '已获学分', value: data.value.earnedCredits ?? '-', icon: 'Medal', color: 'linear-gradient(135deg,#4f8cff,#2f6fed)' },
  { label: '平均成绩', value: data.value.avgScore ?? '-', icon: 'DataLine', color: 'linear-gradient(135deg,#36cfc9,#13a8a8)' },
  { label: '平均绩点 (GPA)', value: data.value.gpa ?? '-', icon: 'TrendCharts', color: 'linear-gradient(135deg,#ffb547,#f59e0b)' },
  { label: '已发布课程数', value: data.value.courseCount ?? '-', icon: 'Tickets', color: 'linear-gradient(135deg,#a78bfa,#7c3aed)' }
])

const majorOption = computed(() => ({
  tooltip: { trigger: 'item', formatter: '{b}: {c} 人 ({d}%)' },
  legend: { bottom: 0 },
  color: ['#2f6fed', '#13a8a8', '#f59e0b', '#7c3aed', '#db2777'],
  series: [{
    type: 'pie',
    radius: ['42%', '68%'],
    center: ['50%', '45%'],
    itemStyle: { borderRadius: 6, borderColor: '#fff', borderWidth: 2 },
    label: { formatter: '{b}\n{c}人' },
    data: data.value.majorDistribution || []
  }]
}))

const courseOption = computed(() => {
  const list = (data.value.courseStats || []).slice(0, 8).reverse()
  return {
    tooltip: { trigger: 'axis', axisPointer: { type: 'shadow' } },
    legend: { top: 0 },
    grid: { left: 16, right: 36, top: 36, bottom: 10, containLabel: true },
    xAxis: [{ type: 'value', max: 100 }],
    yAxis: [{ type: 'category', data: list.map(i => i.name), axisLabel: { width: 96, fontSize: 11, overflow: 'truncate' } }],
    series: [
      { name: '平均分', type: 'bar', barWidth: 12, itemStyle: { borderRadius: [0, 6, 6, 0], color: '#2f6fed' }, data: list.map(i => i.avgScore) },
      { name: '及格率(%)', type: 'bar', barWidth: 12, itemStyle: { borderRadius: [0, 6, 6, 0], color: '#34d399' }, data: list.map(i => i.passRate) }
    ]
  }
})

const trendOption = computed(() => {
  const list = data.value.trend || []
  return {
    tooltip: { trigger: 'axis' },
    grid: { left: 10, right: 20, top: 30, bottom: 10, containLabel: true },
    xAxis: { type: 'category', data: list.map(i => i.semester) },
    yAxis: { type: 'value', name: '平均分', max: 100 },
    series: [{
      name: '学期平均分',
      type: 'line',
      smooth: true,
      symbolSize: 8,
      lineStyle: { width: 3, color: '#2f6fed' },
      itemStyle: { color: '#2f6fed' },
      areaStyle: { color: 'rgba(47,111,237,0.12)' },
      label: { show: true, position: 'top' },
      data: list.map(i => i.avgScore)
    }]
  }
})

const levelOption = computed(() => ({
  tooltip: { trigger: 'item', formatter: '{b}: {c} 门 ({d}%)' },
  legend: { bottom: 0 },
  color: ['#34d399', '#2f6fed', '#ffb547', '#f97316', '#ef4444'],
  series: [{
    type: 'pie',
    radius: ['40%', '66%'],
    center: ['50%', '45%'],
    itemStyle: { borderRadius: 6, borderColor: '#fff', borderWidth: 2 },
    label: { formatter: '{b} {c}门' },
    data: data.value.levelDistribution || []
  }]
}))
</script>