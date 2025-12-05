<template>
  <div class="card" style="padding: 20px">
    <div style="display: flex; justify-content: space-between; align-items: center; margin-bottom: 10px">
      <div style="font-weight: bold; font-size: 18px;">支付记录</div>
      <el-button type="primary" @click="load">刷新</el-button>
    </div>
    <el-table :data="data.list" stripe>
      <el-table-column label="订单号" prop="orderNo" width="200"></el-table-column>
      <el-table-column label="套餐名称" prop="packageName"></el-table-column>
      <el-table-column label="金额(元)" prop="amount" width="120"></el-table-column>
      <el-table-column label="支付方式" prop="payType" width="140">
        <template #default="{ row }">
          {{ payTypeLabel(row.payType) }}
        </template>
      </el-table-column>
      <el-table-column label="状态" prop="status" width="120">
        <template #default="{ row }">
          <el-tag :type="row.status === 'PAID' ? 'success' : 'info'">{{ row.status }}</el-tag>
        </template>
      </el-table-column>
      <el-table-column label="支付时间" prop="payTime" width="180"></el-table-column>
    </el-table>
    <el-empty description="暂无支付记录" v-if="!data.list.length" />
  </div>
</template>

<script setup>
import {reactive} from "vue";
import request from "@/utils/request";
import {ElMessage} from "element-plus";

const user = JSON.parse(localStorage.getItem('system-user') || '{}')

const data = reactive({
  list: []
})

const load = () => {
  if (!user?.id) {
    ElMessage.error('请先登录')
    return
  }
  request.get(`/portal/package/paymentHistory/${user.id}`).then(res => {
    if (res.code === '200') {
      data.list = res.data || []
    }
  })
}

const payTypeLabel = (value) => {
  if (value === 'WECHAT') return '微信支付'
  if (value === 'ALIPAY') return '支付宝'
  return value || '-'
}

load()
</script>


