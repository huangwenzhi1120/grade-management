<template>
  <div class="page-card">
    <div class="page-header">
      <h2 class="page-title">班级管理</h2>
      <el-button type="primary" :icon="Plus" @click="openDialog()">新增班级</el-button>
    </div>
    <div class="filter-bar">
      <el-input v-model="query.keyword" placeholder="搜索班级 / 专业名称" clearable style="width: 220px" @keyup.enter="load" />
      <el-select v-model="query.majorId" placeholder="所属专业" clearable style="width: 200px">
        <el-option v-for="m in majors" :key="m.id" :label="m.majorName" :value="m.id" />
      </el-select>
      <el-button type="primary" plain @click="load">查询</el-button>
      <el-button @click="reset">重置</el-button>
    </div>
    <el-table :data="rows" stripe v-loading="loading">
      <el-table-column prop="className" label="班级名称" min-width="140" />
      <el-table-column prop="majorName" label="所属专业" min-width="200" />
      <el-table-column prop="grade" label="年级" width="100" align="center" />
      <el-table-column prop="counselor" label="辅导员" width="120" />
      <el-table-column prop="studentCount" label="学生人数" width="110" align="center" />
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

    <el-dialog v-model="visible" :title="form.id ? '编辑班级' : '新增班级'" width="460px">
      <el-form :model="form" label-width="90px">
        <el-form-item label="班级名称"><el-input v-model="form.className" placeholder="如 软工241" /></el-form-item>
        <el-form-item label="所属专业">
          <el-select v-model="form.majorId" placeholder="请选择专业" style="width: 100%">
            <el-option v-for="m in majors" :key="m.id" :label="m.majorName" :value="m.id" />
          </el-select>
        </el-form-item>
        <el-form-item label="年级"><el-input-number v-model="form.grade" :min="2000" :max="2100" /></el-form-item>
        <el-form-item label="辅导员"><el-input v-model="form.counselor" placeholder="辅导员姓名" /></el-form-item>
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
import { classApi, majorApi } from '../../api'

const query = reactive({ page: 1, size: 10, keyword: '', majorId: null })
const rows = ref([])
const majors = ref([])
const total = ref(0)
const loading = ref(false)
const visible = ref(false)
const form = ref({})

async function load() {
  loading.value = true
  try {
    const res = await classApi.page(query)
    rows.value = res.records
    total.value = res.total
  } finally {
    loading.value = false
  }
}

function reset() {
  query.keyword = ''
  query.majorId = null
  query.page = 1
  load()
}

function openDialog(row) {
  form.value = row ? { ...row } : { className: '', majorId: null, grade: 2024, counselor: '' }
  visible.value = true
}

async function save() {
  if (form.value.id) {
    await classApi.update(form.value.id, form.value)
  } else {
    await classApi.create(form.value)
  }
  ElMessage.success('保存成功')
  visible.value = false
  load()
}

function remove(row) {
  ElMessageBox.confirm(`确定删除班级「${row.className}」吗？`, '提示', { type: 'warning' }).then(async () => {
    await classApi.remove(row.id)
    ElMessage.success('删除成功')
    load()
  }).catch(() => {})
}

onMounted(async () => {
  majors.value = await majorApi.list()
  load()
})
</script>