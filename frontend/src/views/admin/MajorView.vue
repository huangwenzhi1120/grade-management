<template>
  <div class="page-card">
    <div class="page-header">
      <h2 class="page-title">专业管理</h2>
      <el-button type="primary" :icon="Plus" @click="openDialog()">新增专业</el-button>
    </div>
    <div class="filter-bar">
      <el-input v-model="query.keyword" placeholder="搜索专业代码 / 名称 / 院系" clearable style="width: 260px" @keyup.enter="load" />
      <el-button type="primary" plain @click="load">查询</el-button>
      <el-button @click="reset">重置</el-button>
    </div>
    <el-table :data="rows" stripe v-loading="loading">
      <el-table-column prop="majorCode" label="专业代码" width="140" />
      <el-table-column prop="majorName" label="专业名称" min-width="200" />
      <el-table-column prop="department" label="所属院系" min-width="180" />
      <el-table-column prop="duration" label="学制(年)" width="100" align="center" />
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

    <el-dialog v-model="visible" :title="form.id ? '编辑专业' : '新增专业'" width="460px">
      <el-form :model="form" label-width="90px">
        <el-form-item label="专业代码"><el-input v-model="form.majorCode" placeholder="如 080902" /></el-form-item>
        <el-form-item label="专业名称"><el-input v-model="form.majorName" placeholder="如 软件工程" /></el-form-item>
        <el-form-item label="所属院系"><el-input v-model="form.department" placeholder="如 工业软件学院" /></el-form-item>
        <el-form-item label="学制(年)"><el-input-number v-model="form.duration" :min="2" :max="8" /></el-form-item>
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
import { majorApi } from '../../api'

const query = reactive({ page: 1, size: 10, keyword: '' })
const rows = ref([])
const total = ref(0)
const loading = ref(false)
const visible = ref(false)
const form = ref({})

async function load() {
  loading.value = true
  try {
    const res = await majorApi.page(query)
    rows.value = res.records
    total.value = res.total
  } finally {
    loading.value = false
  }
}

function reset() {
  query.keyword = ''
  query.page = 1
  load()
}

function openDialog(row) {
  form.value = row ? { ...row } : { majorCode: '', majorName: '', department: '工业软件学院', duration: 4 }
  visible.value = true
}

async function save() {
  if (form.value.id) {
    await majorApi.update(form.value.id, form.value)
  } else {
    await majorApi.create(form.value)
  }
  ElMessage.success('保存成功')
  visible.value = false
  load()
}

function remove(row) {
  ElMessageBox.confirm(`确定删除专业「${row.majorName}」吗？`, '提示', { type: 'warning' }).then(async () => {
    await majorApi.remove(row.id)
    ElMessage.success('删除成功')
    load()
  }).catch(() => {})
}

onMounted(load)
</script>