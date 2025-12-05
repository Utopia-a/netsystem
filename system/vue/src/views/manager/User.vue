<template>
  <div>

    <div class="card" style="margin-bottom: 5px;">
      <el-input v-model="query.username" style="width: 200px; margin-right: 10px" placeholder="账号查询"></el-input>
      <el-input v-model="query.name" style="width: 200px; margin-right: 10px" placeholder="姓名查询"></el-input>
      <el-select v-model="query.status" clearable placeholder="账号状态" style="width: 160px; margin-right: 10px">
        <el-option :value="1" label="启用"></el-option>
        <el-option :value="0" label="禁用"></el-option>
      </el-select>
      <el-button type="primary" @click="load">查询</el-button>
      <el-button type="info" style="margin: 0 10px" @click="reset">重置</el-button>
    </div>

    <div class="card" style="margin-bottom: 5px">
      <div style="margin-bottom: 10px">
        <el-button type="primary" @click="handleAdd">新增</el-button>
        <el-upload
            :show-file-list="false"
            :action="uploadUrl"
            :on-success="handleImportSuccess"
            :on-error="handleImportError"
            accept=".xlsx,.xls"
        >
          <el-button type="success" style="margin-left: 10px">批量导入</el-button>
        </el-upload>
        <el-button type="info" link style="margin-left: 10px" @click="downloadTemplate">下载导入模板</el-button>
      </div>
      <el-table :data="data.tableData" stripe>
        <el-table-column label="账号" prop="username"></el-table-column>
        <el-table-column label="姓名" prop="name"></el-table-column>
        <el-table-column label="手机号" prop="phone"></el-table-column>
        <el-table-column label="邮箱" prop="email"></el-table-column>
        <el-table-column label="宿舍" prop="dorm"></el-table-column>
        <el-table-column label="状态" width="120">
          <template #default="{ row }">
            <el-switch
                v-model="row.status"
                :active-value="1"
                :inactive-value="0"
                @change="(value) => handleStatusChange(row, value)"
            />
          </template>
        </el-table-column>
        <el-table-column label="创建时间" prop="createTime"></el-table-column>
        <el-table-column label="操作" align="center" width="260">
          <template #default="{ row }">
            <el-button type="primary" @click="handleEdit(row)">编辑</el-button>
            <el-button type="danger" @click="handleDelete(row.id)">删除</el-button>
            <el-button type="warning" @click="handleResetPassword(row.id)">重置密码</el-button>
            <el-button type="info" @click="handleDetail(row.id)">详情</el-button>
          </template>
        </el-table-column>
      </el-table>
    </div>

    <div class="card">
      <el-pagination
          background
          layout="total, sizes, prev, pager, next"
          :total="data.total"
          v-model:page-size="query.pageSize"
          v-model:current-page="query.pageNum"
          @size-change="load"
          @current-change="load"
      />
    </div>

    <el-dialog title="用户信息" width="40%" v-model="data.formVisible" :close-on-click-modal="false" destroy-on-close>
      <el-form :model="data.form" label-width="100px" style="padding-right: 50px">
        <el-form-item label="账号">
          <el-input v-model="data.form.username" autocomplete="off" />
        </el-form-item>
        <el-form-item label="姓名">
          <el-input v-model="data.form.name" autocomplete="off" />
        </el-form-item>
        <el-form-item label="密码" v-if="!data.form.id">
          <el-input v-model="data.form.password" autocomplete="off" placeholder="默认123456" />
        </el-form-item>
        <el-form-item label="手机号">
          <el-input v-model="data.form.phone" autocomplete="off" />
        </el-form-item>
        <el-form-item label="邮箱">
          <el-input v-model="data.form.email" autocomplete="off" />
        </el-form-item>
        <el-form-item label="宿舍地址">
          <el-input v-model="data.form.dorm" autocomplete="off" />
        </el-form-item>
        <el-form-item label="账号状态">
          <el-radio-group v-model="data.form.status">
            <el-radio :label="1">启用</el-radio>
            <el-radio :label="0">禁用</el-radio>
          </el-radio-group>
        </el-form-item>
      </el-form>
      <template #footer>
      <span class="dialog-footer">
        <el-button @click="data.formVisible = false">取消</el-button>
        <el-button type="primary" @click="save">保存</el-button>
      </span>
      </template>
    </el-dialog>

    <el-drawer size="50%" v-model="data.detailVisible" :with-header="true" title="用户详情">
      <div v-if="data.detail">
        <div class="detail-block">
          <div class="detail-title">基础信息</div>
          <el-descriptions :column="2" border>
            <el-descriptions-item label="账号">{{ data.detail.user.username }}</el-descriptions-item>
            <el-descriptions-item label="姓名">{{ data.detail.user.name }}</el-descriptions-item>
            <el-descriptions-item label="手机号">{{ data.detail.user.phone }}</el-descriptions-item>
            <el-descriptions-item label="邮箱">{{ data.detail.user.email }}</el-descriptions-item>
            <el-descriptions-item label="宿舍">{{ data.detail.user.dorm }}</el-descriptions-item>
            <el-descriptions-item label="状态">
              <el-tag :type="data.detail.user.status === 1 ? 'success' : 'danger'">
                {{ data.detail.user.status === 1 ? '启用' : '禁用' }}
              </el-tag>
            </el-descriptions-item>
            <el-descriptions-item label="创建时间">{{ data.detail.user.createTime }}</el-descriptions-item>
          </el-descriptions>
        </div>

        <div class="detail-block">
          <div class="detail-title">设备绑定</div>
          <el-table :data="data.detail.devices" stripe size="small" empty-text="暂无设备">
            <el-table-column label="设备名称" prop="deviceName"></el-table-column>
            <el-table-column label="MAC地址" prop="macAddress"></el-table-column>
            <el-table-column label="状态" prop="status"></el-table-column>
            <el-table-column label="绑定时间" prop="bindTime"></el-table-column>
          </el-table>
        </div>

        <div class="detail-block">
          <div class="detail-title">套餐订阅</div>
          <el-table :data="data.detail.packages" stripe size="small" empty-text="暂无订阅">
            <el-table-column label="套餐名称" prop="packageName"></el-table-column>
            <el-table-column label="带宽" prop="bandwidth"></el-table-column>
            <el-table-column label="流量" prop="trafficLimit"></el-table-column>
            <el-table-column label="状态" prop="status"></el-table-column>
            <el-table-column label="开始时间" prop="startTime"></el-table-column>
            <el-table-column label="到期时间" prop="expireTime"></el-table-column>
          </el-table>
        </div>

        <div class="detail-block">
          <div class="detail-title">支付记录</div>
          <el-table :data="data.detail.payments" stripe size="small" empty-text="暂无记录">
            <el-table-column label="订单号" prop="orderNo"></el-table-column>
            <el-table-column label="套餐名称" prop="packageName"></el-table-column>
            <el-table-column label="支付金额" prop="amount"></el-table-column>
            <el-table-column label="支付方式" prop="payType"></el-table-column>
            <el-table-column label="状态" prop="status"></el-table-column>
            <el-table-column label="支付时间" prop="payTime"></el-table-column>
          </el-table>
        </div>
      </div>
    </el-drawer>

  </div>
</template>

<script setup>
import {reactive} from "vue";
import {ElMessage, ElMessageBox} from "element-plus";
import request from "@/utils/request";

const uploadUrl = import.meta.env.VITE_BASE_URL + '/user/import'

const query = reactive({
  username: null,
  name: null,
  status: null,
  pageNum: 1,
  pageSize: 10
})

const data = reactive({
  tableData: [],
  total: 0,
  formVisible: false,
  detailVisible: false,
  form: {
    status: 1
  },
  detail: null
})

const load = () => {
  request.get('/user/selectPage', {
    params: {
      ...query
    }
  }).then(res => {
    if (res.code === '200') {
      data.tableData = res.data?.list || []
      data.total = res.data?.total || 0
    }
  })
}

const reset = () => {
  query.username = null
  query.name = null
  query.status = null
  query.pageNum = 1
  load()
}

const handleAdd = () => {
  data.form = {
    status: 1
  }
  data.formVisible = true
}

const handleEdit = (row) => {
  data.form = JSON.parse(JSON.stringify(row))
  data.formVisible = true
}

const add = () => {
  request.post('/user/add', data.form).then(res => {
    if (res.code === '200') {
      ElMessage.success('操作成功')
      data.formVisible = false
      load()
    } else {
      ElMessage.error(res.msg)
    }
  })
}

const update = () => {
  request.put('/user/update', data.form).then(res => {
    if (res.code === '200') {
      ElMessage.success('操作成功')
      data.formVisible = false
      load()
    } else {
      ElMessage.error(res.msg)
    }
  })
}

const save = () => {
  data.form.id ? update() : add()
}

const handleDelete = (id) => {
  ElMessageBox.confirm('删除后数据无法恢复，确定删除该用户吗？', '删除确认', { type: 'warning' }).then(() => {
    request.delete(`/user/delete/${id}`).then(res => {
      if (res.code === '200') {
        ElMessage.success('删除成功')
        load()
      } else {
        ElMessage.error(res.msg)
      }
    })
  }).catch(() => {})
}

const handleResetPassword = (id) => {
  ElMessageBox.confirm('确认将该用户密码重置为默认值 123456 吗？', '重置密码', { type: 'warning' }).then(() => {
    request.put(`/user/resetPassword/${id}`).then(res => {
      if (res.code === '200') {
        ElMessage.success('密码已重置')
      } else {
        ElMessage.error(res.msg)
      }
    })
  }).catch(() => {})
}

const handleStatusChange = (row, value) => {
  request.put('/user/updateStatus', { id: row.id, status: value }).then(res => {
    if (res.code === '200') {
      ElMessage.success('状态更新成功')
    } else {
      ElMessage.error(res.msg)
      row.status = row.status === 1 ? 0 : 1
    }
  })
}

const handleDetail = (id) => {
  request.get(`/user/detail/${id}`).then(res => {
    if (res.code === '200') {
      data.detail = res.data
      data.detailVisible = true
    } else {
      ElMessage.error(res.msg)
    }
  })
}

const handleImportSuccess = (res) => {
  if (res.code === '200') {
    ElMessage.success(`成功导入 ${res.data} 条用户数据`)
    load()
  } else {
    ElMessage.error(res.msg || '导入失败')
  }
}

const handleImportError = () => {
  ElMessage.error('导入失败，请检查文件格式')
}

const downloadTemplate = () => {
  const header = ['账号', '姓名', '密码(可选)', '手机号', '邮箱', '宿舍', '状态(1启用/0禁用)', '创建时间(yyyy-MM-dd HH:mm:ss)']
  const rows = [header, ['20230001', '张三', '123456', '13800000000', 'example@school.edu', '一公寓-101', '1', '2024-09-01 08:00:00']]
  const content = rows.map(row => row.join(',')).join('\n')
  const blob = new Blob([content], { type: 'text/csv;charset=utf-8;' })
  const link = document.createElement('a')
  link.href = URL.createObjectURL(blob)
  link.download = '用户导入模板.csv'
  link.click()
  URL.revokeObjectURL(link.href)
  ElMessage.success('模板已下载 (CSV)')
}

load()
</script>

<style scoped>
.detail-block {
  margin-bottom: 20px;
}

.detail-title {
  font-weight: bold;
  margin-bottom: 10px;
}
</style>


