<template>
  <div class="page-card">
    <div class="page-header">
      <h2 class="page-title">教学班管理</h2>
      <el-button type="primary" :icon="Plus" @click="openDialog()">新增教学班</el-button>
    </div>
    <div class="filter-bar">
      <el-input v-model="query.keyword" placeholder="搜索课程 / 教学班编号 / 教师" clearable style="width: 240px" @keyup.enter="search" />
      <el-select v-model="query.semester" placeholder="学期" clearable style="width: 160px" @change="search">
        <el-option v-for="s in semesters" :key="s" :label="s" :value="s" />
      </el-select>
      <el-button type="primary" plain @click="search">查询</el-button>
      <el-button @click="reset">重置</el-button>
    </div>
    <el-table :data="rows" stripe v-loading="loading">
      <el-table-column prop="classCode" label="教学班编号" width="185" />
      <el-table-column label="课程" min-width="170">
        <template #default="{ row }">
          <div style="font-weight: 600">{{ row.courseName }}</div>
          <div class="muted">{{ row.courseNo }} · {{ row.credit }} 学分 · {{ row.courseType }}</div>
        </template>
      </el-table-column>
      <el-table-column prop="teacherName" label="授课教师" width="100" />
      <el-table-column prop="semester" label="学期" width="120" />
      <el-table-column prop="scheduleInfo" label="上课时间" width="130" />
      <el-table-column prop="location" label="上课地点" width="120" />
      <el-table-column label="容量 / 已选" width="110" align="center">
        <template #default="{ row }">
          <span :class="row.selectedCount >= row.capacity ? 'tag-fail' : ''">{{ row.selectedCount }} / {{ row.capacity }}</span>
        </template>
      </el-table-column>
      <el-table-column prop="scoredCount" label="已录入" width="80" align="center" />
      <el-table-column label="操作" width="150" fixed="right">
        <template #default="{ row }">
          <el-button link type="primary" @click="openDialog(row)">编辑</el-button>
          <el-button link type="danger" @click="remove(row)">删除</el-button>
        </template>
      </el-table-column>
    </el-table>
    <div class="pagination-bar">
      <el-pagination layout="total, prev, pager, next" :total="total" :page-size="query.size" v-model:current-page="query.page" @current-change="load" />
    </div>

    <el-dialog v-model="visible" :title="form.id ? '编辑教学班' : '新增教学班'" width="600px">
      <el-form :model="form" label-width="100px">
        <el-row :gutter="12">
          <el-col :span="12">
            <el-form-item label="课程">
              <el-select v-model="form.courseId" filterable style="width: 100%">
                <el-option v-for="c in courses" :key="c.id" :label="`${c.courseNo} ${c.name}`" :value="c.id" />
              </el-select>
            </el-form-item>
          </el-col>
          <el-col :span="12">
            <el-form-item label="授课教师">
              <el-select v-model="form.teacherId" filterable style="width: 100%">
                <el-option v-for="t in teachers" :key="t.id" :label="`${t.teacherNo} ${t.name}`" :value="t.id" />
              </el-select>
            </el-form-item>
          </el-col>
          <el-col :span="12">
            <el-form-item label="学期">
              <el-select v-model="form.semester" filterable allow-create style="width: 100%">
                <el-option v-for="s in semesters" :key="s" :label="s" :value="s" />
                <el-option label="2026-2027-2" value="2026-2027-2" />
              </el-select>
            </el-form-item>
          </el-col>
          <el-col :span="12">
            <el-form-item label="容量"><el-input-number v-model="form.capacity" :min="1" :max="200" style="width: 100%" /></el-form-item>
          </el-col>
          <el-col :span="12"><el-form-item label="上课时间"><el-input v-model="form.scheduleInfo" placeholder="如 周一 1-2节" /></el-form-item></el-col>
          <el-col :span="12"><el-form-item label="上课地点"><el-input v-model="form.location" placeholder="如 实验楼B401" /></el-form-item></el-col>
          <el-col :span="24">
            <el-form-item label="教学班编号"><el-input v-model="form.classCode" placeholder="留空则由系统按 TC-学期-课程号-序号 自动生成" /></el-form-item>
          </el-col>
        </el-row>
      </el-form>
      <template #footer>
        <el-button @click="visible = false">取消</el-button>
        <el-button type="primary" @click="save">保存</el-button>
      </template>
    </el-dialog>
  </div>
</template>

<script setup>
import { onMounted, reactive, ref } from 'vue'
import { ElMessage, ElMessageBox } from 'element-plus'
import { Plus } from '@element-plus/icons-vue'
import { courseApi, teacherApi, teachingClassApi } from '../../api'

const query = reactive({ page: 1, size: 10, keyword: '', semester: '' })
const rows = ref([])
const total = ref(0)
const loading = ref(false)
const visible = ref(false)
const form = ref({})
const semesters = ref([])
const courses = ref([])
const teachers = ref([])

function search() {
  query.page = 1
  load()
}

async function load() {
  loading.value = true
  try {
    const res = await teachingClassApi.page(query)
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

function openDialog(row) {
  form.value = row ? { ...row } : { courseId: null, teacherId: null, semester: semesters.value[0] || '2026-2027-1', capacity: 40, scheduleInfo: '', location: '', classCode: '' }
  visible.value = true
}

async function save() {
  if (form.value.id) {
    await teachingClassApi.update(form.value.id, form.value)
  } else {
    await teachingClassApi.create(form.value)
  }
  ElMessage.success('保存成功')
  visible.value = false
  load()
}

function remove(row) {
  ElMessageBox.confirm(`确定删除教学班「${row.classCode}」吗？`, '提示', { type: 'warning' }).then(async () => {
    await teachingClassApi.remove(row.id)
    ElMessage.success('删除成功')
    load()
  }).catch(() => {})
}

onMounted(async () => {
  semesters.value = await teachingClassApi.semesters()
  courses.value = await courseApi.all()
  teachers.value = await teacherApi.all()
  load()
})
</script>