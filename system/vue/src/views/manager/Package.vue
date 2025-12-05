<template>
  <div>

    <div class="card" style="margin-bottom: 5px;">
      <el-input v-model="query.name" style="width: 240px; margin-right: 10px" placeholder="套餐名称"></el-input>
      <el-select v-model="query.status" clearable placeholder="上下架状态" style="width: 160px; margin-right: 10px">
        <el-option value="UP" label="上架"></el-option>
        <el-option value="DOWN" label="下架"></el-option>
      </el-select>
      <el-button type="primary" @click="load">查询</el-button>
      <el-button type="info" style="margin: 0 10px" @click="reset">重置</el-button>
    </div>

    <div class="card" style="margin-bottom: 5px">
      <div style="margin-bottom: 10px">
        <el-button type="primary" @click="handleAdd">新增套餐</el-button>
      </div>
      <el-table :data="data.tableData" stripe>
        <el-table-column label="套餐名称" prop="name"></el-table-column>
        <el-table-column label="价格(元)" prop="price"></el-table-column>
        <el-table-column label="带宽" prop="bandwidth"></el-table-column>
        <el-table-column label="流量" prop="trafficLimit"></el-table-column>
        <el-table-column label="状态" width="160">
          <template #default="{ row }">
            <el-switch
                v-model="row.status"
                :active-value="'UP'"
                :inactive-value="'DOWN'"
                @change="(value) => handleStatusChange(row, value)"
            />
            <span style="margin-left: 6px">{{ row.status === 'UP' ? '上架' : '下架' }}</span>
          </template>
        </el-table-column>
        <el-table-column label="更新时间" prop="updateTime"></el-table-column>
        <el-table-column label="操作" width="260" align="center">
          <template #default="{ row }">
            <el-button type="primary" @click="handleEdit(row)">编辑</el-button>
            <el-button type="danger" @click="handleDelete(row.id)">删除</el-button>
            <el-button type="success" @click="handleSubscribe(row)">手动订阅</el-button>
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

    <el-dialog title="套餐信息" width="40%" v-model="data.formVisible" :close-on-click-modal="false" destroy-on-close>
      <el-form :model="data.form" label-width="100px" style="padding-right: 50px">
        <el-form-item label="套餐名称">
          <el-input v-model="data.form.name" autocomplete="off" />
        </el-form-item>
        <el-form-item label="价格(元)">
          <el-input-number v-model="data.form.price" :precision="2" :step="0.5" :min="0" style="width: 100%" />
        </el-form-item>
        <el-form-item label="有效天数">
          <el-input-number v-model="data.form.validDays" :min="1" />
        </el-form-item>
        <el-form-item label="带宽">
          <el-input v-model="data.form.bandwidth" autocomplete="off" placeholder="如 100M" />
        </el-form-item>
        <el-form-item label="流量">
          <el-input v-model="data.form.trafficLimit" autocomplete="off" placeholder="如 500GB" />
        </el-form-item>
        <el-form-item label="套餐描述">
          <el-input type="textarea" v-model="data.form.description" :rows="3" />
        </el-form-item>
        <el-form-item label="状态">
          <el-radio-group v-model="data.form.status">
            <el-radio label="UP">上架</el-radio>
            <el-radio label="DOWN">下架</el-radio>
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

    <el-dialog title="手动订阅套餐" width="40%" v-model="data.subscribeVisible" :close-on-click-modal="false" destroy-on-close>
      <el-form :model="data.subscribeForm" label-width="100px" style="padding-right: 50px">
        <el-form-item label="套餐">
          <el-input v-model="data.subscribeForm.packageName" disabled />
        </el-form-item>
        <el-form-item label="订阅用户">
          <el-select
              v-model="data.subscribeForm.userId"
              filterable
              remote
              reserve-keyword
              placeholder="搜索用户名或姓名"
              :remote-method="loadUsers"
              :loading="data.userLoading"
              style="width: 100%"
          >
            <el-option
                v-for="item in data.userOptions"
                :key="item.id"
                :label="`${item.username} (${item.name})`"
                :value="item.id"
            />
          </el-select>
        </el-form-item>
        <el-form-item label="有效期">
          <el-date-picker
              v-model="data.subscribeForm.timeRange"
              type="datetimerange"
              range-separator="至"
              start-placeholder="开始时间"
              end-placeholder="结束时间"
              value-format="YYYY-MM-DD HH:mm:ss"
              style="width: 100%"
          />
        </el-form-item>
        <el-form-item label="订阅状态">
          <el-radio-group v-model="data.subscribeForm.status">
            <el-radio label="ACTIVE">生效</el-radio>
            <el-radio label="PAUSE">暂停</el-radio>
            <el-radio label="EXPIRED">过期</el-radio>
          </el-radio-group>
        </el-form-item>
        <el-form-item label="备注">
          <el-input type="textarea" v-model="data.subscribeForm.remark" :rows="3" />
        </el-form-item>
      </el-form>
      <template #footer>
      <span class="dialog-footer">
        <el-button @click="data.subscribeVisible = false">取消</el-button>
        <el-button type="primary" @click="submitSubscribe">确认订阅</el-button>
      </span>
      </template>
    </el-dialog>

  </div>
</template>

<script setup>
import {reactive} from "vue";
import {ElMessage, ElMessageBox} from "element-plus";
import request from "@/utils/request";

const query = reactive({
  name: null,
  status: null,
  pageNum: 1,
  pageSize: 10
})

const data = reactive({
  tableData: [],
  total: 0,
  formVisible: false,
  subscribeVisible: false,
  form: {
    status: 'UP',
    price: 0,
    validDays: 30
  },
  subscribeForm: {
    packageId: null,
    packageName: '',
    userId: null,
    status: 'ACTIVE',
    timeRange: [],
    remark: ''
  },
  userOptions: [],
  userLoading: false
})

const load = () => {
  request.get('/package/selectPage', {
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
  query.name = null
  query.status = null
  query.pageNum = 1
  load()
}

const handleAdd = () => {
  data.form = {
    status: 'UP',
    price: 0,
    validDays: 30
  }
  data.formVisible = true
}

const handleEdit = (row) => {
  data.form = JSON.parse(JSON.stringify(row))
  data.formVisible = true
}

const add = () => {
  request.post('/package/add', data.form).then(res => {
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
  request.put('/package/update', data.form).then(res => {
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
  ElMessageBox.confirm('删除后数据无法恢复，确认删除该套餐吗？', '删除确认', { type: 'warning' }).then(() => {
    request.delete(`/package/delete/${id}`).then(res => {
      if (res.code === '200') {
        ElMessage.success('删除成功')
        load()
      } else {
        ElMessage.error(res.msg)
      }
    })
  }).catch(() => {})
}

const handleStatusChange = (row, value) => {
  request.put('/package/updateStatus', { id: row.id, status: value }).then(res => {
    if (res.code === '200') {
      ElMessage.success('状态更新成功')
    } else {
      ElMessage.error(res.msg)
      row.status = row.status === 'UP' ? 'DOWN' : 'UP'
    }
  })
}

const handleSubscribe = (row) => {
  data.subscribeForm = {
    packageId: row.id,
    packageName: row.name,
    userId: null,
    status: 'ACTIVE',
    timeRange: [],
    remark: ''
  }
  data.subscribeVisible = true
  loadUsers('')
}

const loadUsers = (keyword) => {
  data.userLoading = true
  request.get('/user/selectAll', {
    params: {
      username: keyword,
      name: keyword
    }
  }).then(res => {
    if (res.code === '200') {
      data.userOptions = res.data || []
    }
  }).finally(() => {
    data.userLoading = false
  })
}

const submitSubscribe = () => {
  if (!data.subscribeForm.userId) {
    ElMessage.error('请选择订阅用户')
    return
  }
  const payload = {
    userId: data.subscribeForm.userId,
    packageId: data.subscribeForm.packageId,
    status: data.subscribeForm.status,
    startTime: data.subscribeForm.timeRange?.[0] || null,
    expireTime: data.subscribeForm.timeRange?.[1] || null,
    remark: data.subscribeForm.remark
  }
  request.post('/package/subscribe', payload).then(res => {
    if (res.code === '200') {
      ElMessage.success('订阅成功')
      data.subscribeVisible = false
    } else {
      ElMessage.error(res.msg)
    }
  })
}

load()
</script>


