<template>
  <div class="page-card">
    <div class="page-header">
      <h2 class="page-title">课程管理</h2>
      <el-button type="primary" :icon="Plus" @click="openDialog()">新增课程</el-button>
    </div>
    <div class="filter-bar">
      <el-input v-model="query.keyword" placeholder="搜索课程号 / 课程名称" clearable style="width: 220px" @keyup.enter="search" />
      <el-select v-model="query.courseType" placeholder="课程类型" clearable style="width: 130px" @change="search">
        <el-option label="必修" value="必修" />
        <el-option label="选修" value="选修" />
      </el-select>
      <el-button type="primary" plain @click="search">查询</el-button>
      <el-button @click="reset">重置</el-button>
    </div>
    <el-table :data="rows" stripe v-loading="loading">
      <el-table-column prop="courseNo" label="课程号" width="100" />
      <el-table-column prop="name" label="课程名称" min-width="160" />
      <el-table-column prop="credit" label="学分" width="80" align="center" />
      <el-table-column prop="hours" label="学时" width="80" align="center" />
      <el-table-column label="类型" width="90" align="center">
        <template #default="{ row }">
          <el-tag :type="row.courseType === '必修' ? 'danger' : 'success'" effect="light">{{ row.courseType }}</el-tag>
        </template>
      </el-table-column>
      <el-table-column prop="department" label="开课院系" min-width="150" />
      <el-table-column prop="description" label="课程简介" min-width="240" show-overflow-tooltip />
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

    <el-dialog v-model="visible" :title="form.id ? '编辑课程' : '新增课程'" width="560px">
      <el-form :model="form" label-width="90px">
        <el-row :gutter="12">
          <el-col :span="12"><el-form-item label="课程号"><el-input v-model="form.courseNo" placeholder="如 CS210" /></el-form-item></el-col>
          <el-col :span="12"><el-form-item label="课程名称"><el-input v-model="form.name" /></el-form-item></el-col>
          <el-col :span="12"><el-form-item label="学分"><el-input-number v-model="form.credit" :min="0.5" :max="20" :step="0.5" style="width: 100%" /></el-form-item></el-col>
          <el-col :span="12"><el-form-item label="学时"><el-input-number v-model="form.hours" :min="8" :max="200" :step="8" style="width: 100%" /></el-form-item></el-col>
          <el-col :span="12">
            <el-form-item label="课程类型">
              <el-radio-group v-model="form.courseType"><el-radio value="必修">必修</el-radio><el-radio value="选修">选修</el-radio></el-radio-group>
            </el-form-item>
          </el-col>
          <el-col :span="12"><el-form-item label="开课院系"><el-input v-model="form.department" /></el-form-item></el-col>
          <el-col :span="24">
            <el-form-item label="课程简介"><el-input v-model="form.description" type="textarea" :rows="2" /></el-form-item>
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
import { courseApi } from '../../api'

const query = reactive({ page: 1, size: 10, keyword: '', courseType: '' })
const rows = ref([])
const total = ref(0)
const loading = ref(false)
const visible = ref(false)
const form = ref({})

function search() {
  query.page = 1
  load()
}

async function load() {
  loading.value = true
  try {
    const res = await courseApi.page(query)
    rows.value = res.records
    total.value = res.total
  } finally {
    loading.value = false
  }
}

function reset() {
  query.keyword = ''
  query.courseType = ''
  search()
}

function openDialog(row) {
  form.value = row ? { ...row } : { courseNo: '', name: '', credit: 3, hours: 48, courseType: '必修', department: '工业软件学院', description: '' }
  visible.value = true
}

async function save() {
  if (form.value.id) {
    await courseApi.update(form.value.id, form.value)
  } else {
    await courseApi.create(form.value)
  }
  ElMessage.success('保存成功')
  visible.value = false
  load()
}

function remove(row) {
  ElMessageBox.confirm(`确定删除课程「${row.name}」吗？`, '提示', { type: 'warning' }).then(async () => {
    await courseApi.remove(row.id)
    ElMessage.success('删除成功')
    load()
  }).catch(() => {})
}

onMounted(load)
</script>