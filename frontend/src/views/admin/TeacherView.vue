<template>
  <div class="page-card">
    <div class="page-header">
      <h2 class="page-title">教师管理</h2>
      <el-button type="primary" :icon="Plus" @click="openDialog()">新增教师</el-button>
    </div>
    <div class="filter-bar">
      <el-input v-model="query.keyword" placeholder="搜索工号 / 姓名 / 院系" clearable style="width: 240px" @keyup.enter="search" />
      <el-button type="primary" plain @click="search">查询</el-button>
      <el-button @click="reset">重置</el-button>
    </div>
    <el-table :data="rows" stripe v-loading="loading">
      <el-table-column prop="teacherNo" label="工号" width="100" />
      <el-table-column prop="name" label="姓名" width="100" />
      <el-table-column prop="gender" label="性别" width="70" align="center" />
      <el-table-column prop="title" label="职称" width="100" />
      <el-table-column prop="department" label="所属院系" min-width="170" />
      <el-table-column prop="phone" label="手机号" width="130" />
      <el-table-column prop="email" label="邮箱" min-width="200" />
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

    <el-dialog v-model="visible" :title="form.id ? '编辑教师' : '新增教师'" width="520px">
      <el-form :model="form" label-width="90px">
        <el-row :gutter="12">
          <el-col :span="12"><el-form-item label="工号"><el-input v-model="form.teacherNo" placeholder="如 T013" /></el-form-item></el-col>
          <el-col :span="12"><el-form-item label="姓名"><el-input v-model="form.name" /></el-form-item></el-col>
          <el-col :span="12">
            <el-form-item label="性别">
              <el-radio-group v-model="form.gender"><el-radio value="男">男</el-radio><el-radio value="女">女</el-radio></el-radio-group>
            </el-form-item>
          </el-col>
          <el-col :span="12">
            <el-form-item label="职称">
              <el-select v-model="form.title" style="width: 100%">
                <el-option v-for="t in ['教授', '副教授', '讲师', '助教']" :key="t" :label="t" :value="t" />
              </el-select>
            </el-form-item>
          </el-col>
          <el-col :span="24"><el-form-item label="所属院系"><el-input v-model="form.department" /></el-form-item></el-col>
          <el-col :span="12"><el-form-item label="手机号"><el-input v-model="form.phone" /></el-form-item></el-col>
          <el-col :span="12"><el-form-item label="邮箱"><el-input v-model="form.email" /></el-form-item></el-col>
        </el-row>
        <div v-if="!form.id" class="muted" style="padding-left: 90px">新增教师后自动创建登录账号，账号为工号，初始密码 123456</div>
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
import { teacherApi } from '../../api'

const query = reactive({ page: 1, size: 10, keyword: '' })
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
    const res = await teacherApi.page(query)
    rows.value = res.records
    total.value = res.total
  } finally {
    loading.value = false
  }
}

function reset() {
  query.keyword = ''
  search()
}

function openDialog(row) {
  form.value = row ? { ...row } : { teacherNo: '', name: '', gender: '男', title: '讲师', department: '工业软件学院', phone: '', email: '' }
  visible.value = true
}

async function save() {
  if (form.value.id) {
    await teacherApi.update(form.value.id, form.value)
  } else {
    await teacherApi.create(form.value)
  }
  ElMessage.success('保存成功')
  visible.value = false
  load()
}

function remove(row) {
  ElMessageBox.confirm(`确定删除教师「${row.name}（${row.teacherNo}）」吗？`, '提示', { type: 'warning' }).then(async () => {
    await teacherApi.remove(row.id)
    ElMessage.success('删除成功')
    load()
  }).catch(() => {})
}

onMounted(load)
</script>