<template>
  <div>
    <div class="card" style="padding: 20px">
      <div style="display: flex; align-items: center; justify-content: space-between; margin-bottom: 20px">
        <div style="font-weight: bold; font-size: 18px;">可购买的套餐</div>
        <el-button type="primary" @click="load">刷新</el-button>
      </div>
      <el-row :gutter="20">
        <el-col :span="8" v-for="pkg in data.packages" :key="pkg.id">
          <el-card shadow="hover">
            <div class="pkg-title">{{ pkg.name }}</div>
            <div class="pkg-price">¥ {{ pkg.price || 0 }}</div>
            <div class="pkg-info">
              <div>带宽：{{ pkg.bandwidth || '-' }}</div>
              <div>流量：{{ pkg.trafficLimit || '-' }}</div>
              <div>描述：{{ pkg.description || '—' }}</div>
            </div>
            <div style="text-align: right">
              <el-button type="primary" @click="goPay(pkg)">立即购买</el-button>
            </div>
          </el-card>
        </el-col>
      </el-row>
      <el-empty description="暂无可售套餐" v-if="!data.packages.length" />
    </div>

    <div class="card" style="padding: 20px; margin-top: 10px">
      <div style="font-weight: bold; font-size: 18px; margin-bottom: 10px">当前订阅</div>
      <el-table :data="data.subscriptions" stripe>
        <el-table-column label="套餐名称" prop="packageName"></el-table-column>
        <el-table-column label="带宽" prop="bandwidth"></el-table-column>
        <el-table-column label="流量" prop="trafficLimit"></el-table-column>
        <el-table-column label="价格(元)" prop="price"></el-table-column>
        <el-table-column label="状态" prop="status" width="120"></el-table-column>
        <el-table-column label="开始时间" prop="startTime" width="180"></el-table-column>
        <el-table-column label="到期时间" prop="expireTime" width="180"></el-table-column>
      </el-table>
      <el-empty description="暂无订阅套餐" v-if="!data.subscriptions.length" />
    </div>

    <el-dialog
        title="确认支付"
        v-model="data.payDialogVisible"
        width="400px"
        :close-on-click-modal="false">
      <el-descriptions :column="1" border>
        <el-descriptions-item label="套餐">{{ data.payForm.packageName }}</el-descriptions-item>
        <el-descriptions-item label="金额">¥ {{ data.payForm.price }}</el-descriptions-item>
      </el-descriptions>
      <div style="margin-top: 20px">
        <div style="margin-bottom: 10px; font-weight: bold;">支付方式</div>
        <el-radio-group v-model="data.payForm.payType">
          <el-radio-button label="WECHAT">微信支付</el-radio-button>
          <el-radio-button label="ALIPAY">支付宝</el-radio-button>
        </el-radio-group>
      </div>
      <template #footer>
        <span class="dialog-footer">
          <el-button @click="data.payDialogVisible = false">取 消</el-button>
          <el-button type="primary" @click="submitPay">确认支付</el-button>
        </span>
      </template>
    </el-dialog>
  </div>
</template>

<script setup>
import {onMounted, reactive} from "vue";
import {ElMessage} from "element-plus";
import router from "@/router";
import request from "@/utils/request";

const user = JSON.parse(localStorage.getItem('system-user') || '{}')

const data = reactive({
  packages: [],
  subscriptions: [],
  payDialogVisible: false,
  payForm: {
    packageId: null,
    packageName: '',
    price: 0,
    payType: 'WECHAT'
  }
})

const loadPackages = () => {
  request.get('/portal/package/list').then(res => {
    if (res.code === '200') {
      data.packages = res.data || []
    } else {
      data.packages = []
    }
  })
}

const loadSubscriptions = () => {
  if (!user?.id) {
    data.subscriptions = []
    return
  }
  request.get(`/portal/package/subscription/${user.id}`).then(res => {
    if (res.code === '200') {
      data.subscriptions = res.data || []
    } else {
      data.subscriptions = []
    }
  })
}

const load = () => {
  loadPackages()
  loadSubscriptions()
}

const goPay = (pkg) => {
  if (!user?.id) {
    ElMessage.error('请先登录')
    router.push('/login')
    return
  }
  data.payForm.packageId = pkg.id
  data.payForm.packageName = pkg.name
  data.payForm.price = pkg.price || 0
  data.payDialogVisible = true
}

const submitPay = () => {
  request.post('/portal/package/order', {
    userId: user.id,
    packageId: data.payForm.packageId,
    payType: data.payForm.payType
  }).then(res => {
    if (res.code === '200') {
      ElMessage.success('支付成功，套餐已开通')
      data.payDialogVisible = false
      load()
    } else {
      ElMessage.error(res.msg || '支付失败')
    }
  })
}

onMounted(load)
</script>

<style scoped>
.pkg-title {
  font-weight: bold;
  font-size: 18px;
}
.pkg-price {
  font-size: 24px;
  color: #f56c6c;
  margin: 10px 0;
}
.pkg-info {
  color: #606266;
  line-height: 1.8;
  min-height: 80px;
}
</style>


