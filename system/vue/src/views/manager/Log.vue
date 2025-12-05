<template>
  <div>
    <div class="card" style="margin-bottom: 5px;">
      <el-radio-group v-model="query.role" @change="handleRoleChange">
        <el-radio-button label="USER">用户操作日志</el-radio-button>
        <el-radio-button label="ADMIN">管理员操作日志</el-radio-button>
      </el-radio-group>
    </div>

    <div class="card" style="margin-bottom: 5px;">
      <el-input v-model="query.action" style="width: 200px; margin-right: 10px" placeholder="操作类型"></el-input>
      <el-select v-model="query.module" clearable placeholder="业务模块" style="width: 160px; margin-right: 10px">
        <el-option
            v-for="item in moduleOptions"
            :key="item.value"
            :label="item.label"
            :value="item.value"
        />
      </el-select>
      <el-select v-model="query.result" clearable placeholder="结果状态" style="width: 160px; margin-right: 10px">
        <el-option label="成功" value="SUCCESS" />
        <el-option label="失败" value="FAIL" />
      </el-select>
      <el-date-picker
          v-model="query.timeRange"
          type="datetimerange"
          range-separator="至"
          start-placeholder="开始时间"
          end-placeholder="结束时间"
          value-format="YYYY-MM-DD HH:mm:ss"
          style="margin-right: 10px"
      />
      <el-button type="primary" @click="load">查询</el-button>
      <el-button type="info" style="margin-left: 10px" @click="reset">重置</el-button>
    </div>

    <div class="card" style="margin-bottom: 5px">
      <el-table :data="data.tableData" stripe v-loading="data.loading">
        <template #empty>
          <el-empty description="暂无日志记录" />
        </template>
        <el-table-column label="时间" prop="createTime" width="180"></el-table-column>
        <el-table-column label="模块" prop="module" width="120">
          <template #default="{ row }">
            {{ moduleLabel(row.module) }}
          </template>
        </el-table-column>
        <el-table-column label="操作类型" prop="action" width="150"></el-table-column>
        <el-table-column label="用户ID" prop="userId" width="100"></el-table-column>
        <el-table-column label="角色" prop="role" width="100">
          <template #default="{ row }">
            <el-tag :type="row.role === 'ADMIN' ? 'success' : 'info'">
              {{ row.role === 'ADMIN' ? '管理员' : '用户' }}
            </el-tag>
          </template>
        </el-table-column>
        <el-table-column label="详情">
          <template #default="{ row }">
            <el-tooltip class="box-item" effect="dark" :content="row.detail" placement="top-start">
              <span class="ellipsis">{{ row.detail }}</span>
            </el-tooltip>
          </template>
        </el-table-column>
        <el-table-column label="结果" prop="result" width="100">
          <template #default="{ row }">
            <el-tag :type="row.result === 'SUCCESS' ? 'success' : 'danger'">
              {{ row.result === 'SUCCESS' ? '成功' : '失败' }}
            </el-tag>
          </template>
        </el-table-column>
        <el-table-column label="IP地址" prop="ip" width="150"></el-table-column>
        <el-table-column label="附加信息" prop="extra"></el-table-column>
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
  </div>
</template>

<script setup>
import {reactive} from "vue";
import {ElMessage} from "element-plus";
import request from "@/utils/request";

const moduleOptions = [
  { label: '认证登录', value: 'AUTH' },
  { label: '账号管理', value: 'ACCOUNT' },
  { label: '套餐管理', value: 'PACKAGE' },
  { label: '缴费管理', value: 'PAYMENT' },
  { label: '报修处理', value: 'REPAIR' },
  { label: '其他', value: 'OTHER' },
]

const query = reactive({
  role: 'USER',
  action: null,
  module: null,
  result: null,
  timeRange: [],
  pageNum: 1,
  pageSize: 10
})

const data = reactive({
  tableData: [],
  total: 0,
  loading: false
})

const moduleLabel = (value) => {
  const hit = moduleOptions.find(item => item.value === value)
  return hit ? hit.label : value || '-'
}

const load = () => {
  data.loading = true
  request.get('/operationLog/selectPage', {
    params: {
      role: query.role,
      action: query.action,
      module: query.module,
      result: query.result,
      startTime: query.timeRange?.[0],
      endTime: query.timeRange?.[1],
      pageNum: query.pageNum,
      pageSize: query.pageSize
    }
  }).then(res => {
    if (res.code === '200') {
      data.tableData = res.data?.list || []
      data.total = res.data?.total || 0
      if (!data.tableData.length) {
        ElMessage.info('暂无符合条件的日志记录')
      }
    }
  }).catch(() => {
    ElMessage.error('日志查询失败，请稍后再试')
  }).finally(() => {
    data.loading = false
  })
}

const reset = () => {
  query.action = null
  query.module = null
  query.result = null
  query.timeRange = []
  query.pageNum = 1
  load()
}

const handleRoleChange = () => {
  query.pageNum = 1
  load()
}

load()
</script>

<style scoped>
.ellipsis {
  display: inline-block;
  max-width: 240px;
  overflow: hidden;
  text-overflow: ellipsis;
  white-space: nowrap;
}
</style>


