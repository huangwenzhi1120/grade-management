<template>
  <div class="page-card">
    <div class="page-header">
      <h2 class="page-title">学生管理</h2>
      <el-button type="primary" :icon="Plus" @click="openDialog()">新增学生</el-button>
    </div>
    <div class="filter-bar">
      <el-input v-model="query.keyword" placeholder="搜索学号 / 姓名" clearable style="width: 200px" @keyup.enter="search" />
      <el-select v-model="query.majorId" placeholder="专业" clearable style="width: 190px" @change="onMajorChange">
        <el-option v-for="m in majors" :key="m.id" :label="m.majorName" :value="m.id" />
      </el-select>
      <el-select v-model="query.classId" placeholder="班级" clearable style="width: 150px">
        <el-option v-for="c in filteredClasses" :key="c.id" :label="c.className" :value="c.id" />
      </el-select>
      <el-button type="primary" plain @click="search">查询</el-button>
      <el-button @click="reset">重置</el-button>
    </div>
    <el-table :data="rows" stripe v-loading="loading">
      <el-table-column prop="studentNo" label="学号" width="150" />
      <el-table-column prop="name" label="姓名" width="100" />
      <el-table-column prop="gender" label="性别" width="70" align="center" />
      <el-table-column prop="majorName" label="专业" min-width="180" />
      <el-table-column prop="className" label="班级" width="110" />
      <el-table-column prop="enrollmentYear" label="入学年份" width="95" align="center" />
      <el-table-column prop="phone" label="手机号" width="130" />
      <el-table-column label="状态" width="90" align="center">
        <template #default="{ row }">
          <el-tag :type="row.status === 1 ? 'success' : 'info'">{{ row.status === 1 ? '在籍' : '停用' }}</el-tag>
        </template>
      </el-table-column>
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

    <el-dialog v-model="visible" :title="form.id ? '编辑学生' : '新增学生'" width="560px">
      <el-form :model="form" label-width="90px">
        <el-row :gutter="12">
          <el-col :span="12"><el-form-item label="学号"><el-input v-model="form.studentNo" placeholder="如 1120245700201" /></el-form-item></el-col>
          <el-col :span="12"><el-form-item label="姓名"><el-input v-model="form.name" /></el-form-item></el-col>
          <el-col :span="12">
            <el-form-item label="性别">
              <el-radio-group v-model="form.gender"><el-radio value="男">男</el-radio><el-radio value="女">女</el-radio></el-radio-group>
            </el-form-item>
          </el-col>
          <el-col :span="12">
            <el-form-item label="出生日期">
              <el-date-picker v-model="form.birthday" type="date" value-format="YYYY-MM-DD" style="width: 100%" />
            </el-form-item>
          </el-col>
          <el-col :span="12">
            <el-form-item label="专业">
              <el-select v-model="form.majorId" style="width: 100%" @change="onFormMajorChange">
                <el-option v-for="m in majors" :key="m.id" :label="m.majorName" :value="m.id" />
              </el-select>
            </el-form-item>
          </el-col>
          <el-col :span="12">
            <el-form-item label="班级">
              <el-select v-model="form.classId" style="width: 100%">
                <el-option v-for="c in formClasses" :key="c.id" :label="c.className" :value="c.id" />
              </el-select>
            </el-form-item>
          </el-col>
          <el-col :span="12"><el-form-item label="入学年份"><el-input-number v-model="form.enrollmentYear" :min="2000" :max="2100" style="width: 100%" /></el-form-item></el-col>
          <el-col :span="12">
            <el-form-item label="状态">
              <el-select v-model="form.status" style="width: 100%"><el-option label="在籍" :value="1" /><el-option label="停用" :value="0" /></el-select>
            </el-form-item>
          </el-col>
          <el-col :span="12"><el-form-item label="手机号"><el-input v-model="form.phone" /></el-form-item></el-col>
          <el-col :span="12"><el-form-item label="邮箱"><el-input v-model="form.email" /></el-form-item></el-col>
        </el-row>
        <div v-if="!form.id" class="muted" style="padding-left: 90px">新增学生后自动创建登录账号，账号为学号，初始密码 123456</div>
      </el-form>
      <template #footer>
        <el-button @click="visible = false">取消</el-button>
        <el-button type="primary" @click="save">保存</el-button>
      </template>
    </el-dialog>
  </div>
</template>

<script setup>
import { computed, onMounted, reactive, ref } from 'vue'
import { ElMessage, ElMessageBox } from 'element-plus'
import { Plus } from '@element-plus/icons-vue'
import { classApi, majorApi, studentApi } from '../../api'

const query = reactive({ page: 1, size: 10, keyword: '', majorId: null, classId: null })
const rows = ref([])
const majors = ref([])
const classes = ref([])
const total = ref(0)
const loading = ref(false)
const visible = ref(false)
const form = ref({})

const filteredClasses = computed(() => classes.value.filter(c => !query.majorId || c.majorId === query.majorId))
const formClasses = computed(() => classes.value.filter(c => !form.value.majorId || c.majorId === form.value.majorId))

function onMajorChange() {
  query.classId = null
  search()
}

function onFormMajorChange() {
  form.value.classId = null
}

function search() {
  query.page = 1
  load()
}

async function load() {
  loading.value = true
  try {
    const res = await studentApi.page(query)
    rows.value = res.records
    total.value = res.total
  } finally {
    loading.value = false
  }
}

function reset() {
  query.keyword = ''
  query.majorId = null
  query.classId = null
  search()
}

function openDialog(row) {
  form.value = row ? { ...row } : {
    studentNo: '', name: '', gender: '男', birthday: '2006-01-01', majorId: null, classId: null,
    enrollmentYear: 2024, status: 1, phone: '', email: ''
  }
  visible.value = true
}

async function save() {
  if (form.value.id) {
    await studentApi.update(form.value.id, form.value)
  } else {
    await studentApi.create(form.value)
  }
  ElMessage.success('保存成功')
  visible.value = false
  load()
}

function remove(row) {
  ElMessageBox.confirm(`确定删除学生「${row.name}（${row.studentNo}）」吗？`, '提示', { type: 'warning' }).then(async () => {
    await studentApi.remove(row.id)
    ElMessage.success('删除成功')
    load()
  }).catch(() => {})
}

onMounted(async () => {
  majors.value = await majorApi.list()
  classes.value = await classApi.all()
  load()
})
</script>