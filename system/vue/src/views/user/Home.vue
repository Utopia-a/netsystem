<template>
  <div>
    <el-row :gutter="20">
      <el-col :span="8">
        <div class="card panel">
          <div class="panel-title">
            套餐到期提醒
          </div>
          <div class="panel-body">
            <div class="expire-time">
              <el-icon class="icon"><Timer /></el-icon>
              <div>
                <div class="label">到期时间</div>
                <div class="value">{{ data.status.expireTime || '暂无订阅' }}</div>
              </div>
            </div>
            <el-alert
                v-if="data.status.expireTime"
                type="warning"
                show-icon
                :closable="false"
                style="margin-top: 10px">
              请在到期前及时续费，以免影响上网服务。
            </el-alert>
          </div>
        </div>
      </el-col>
      <el-col :span="8">
        <div class="card panel">
          <div class="panel-title">
            最近支付
          </div>
          <div class="panel-body">
            <empty-state v-if="!data.latestPayment"></empty-state>
            <div v-else class="payment-info">
              <div class="amount">¥ {{ data.latestPayment.amount || 0 }}</div>
              <div class="meta">
                <div>套餐：{{ data.latestPayment.packageName }}</div>
                <div>时间：{{ data.latestPayment.payTime }}</div>
                <div>方式：{{ payTypeLabel(data.latestPayment.payType) }}</div>
              </div>
              <el-tag type="success">支付成功</el-tag>
            </div>
          </div>
        </div>
      </el-col>
      <el-col :span="8">
        <div class="card panel">
          <div class="panel-title">
            账号状态
          </div>
          <div class="panel-body">
            <div class="status-item">
              <span>当前状态：</span>
              <el-tag :type="data.status.disabled ? 'danger' : 'success'">
                {{ data.status.disabled ? '已禁用' : '正常' }}
              </el-tag>
            </div>
            <div class="status-item">
              <span>上次登录：</span>
              <span>{{ data.lastLogin || '近期无记录' }}</span>
            </div>
          </div>
        </div>
      </el-col>
    </el-row>

    <div class="card" style="margin-top: 20px">
      <div class="card-title">消息通知</div>
      <el-timeline v-if="data.timeline.length">
        <el-timeline-item
            v-for="item in data.timeline"
            :key="item.time + item.type"
            :color="item.type === 'PAY' ? '#67c23a' : '#409eff'"
            :timestamp="item.time">
          <div class="timeline-title">{{ item.title }}</div>
          <div class="timeline-content">{{ item.content }}</div>
        </el-timeline-item>
      </el-timeline>
      <el-empty v-else description="暂无通知" />
    </div>

    <div class="card" style="margin-top: 20px">
      <div class="card-title">系统公告</div>
      <el-empty description="暂无公告" v-if="!data.notices.length" />
      <el-row :gutter="20" v-else>
        <el-col :span="8" v-for="notice in data.notices" :key="notice.id">
          <el-card shadow="hover" class="notice-card">
            <div class="notice-time">{{ notice.time }}</div>
            <div class="notice-title">{{ notice.title }}</div>
            <div class="notice-content">{{ notice.content }}</div>
          </el-card>
        </el-col>
      </el-row>
    </div>
  </div>
</template>

<script setup>
import {onMounted, reactive} from "vue";
import request from "@/utils/request";
import {ElMessage} from "element-plus";
import {Timer} from "@element-plus/icons-vue";
import emptyState from "@/views/user/components/EmptyState.vue";

const user = JSON.parse(localStorage.getItem('system-user') || '{}')

const data = reactive({
  status: {},
  payments: [],
  latestPayment: null,
  notices: [],
  timeline: [],
  lastLogin: null
})

const buildTimeline = () => {
  const timeline = []
  if (data.status.expireTime) {
    timeline.push({
      type: 'EXPIRE',
      time: data.status.expireTime,
      title: '套餐到期提醒',
      content: '您的套餐将在该时间到期，请及时续费。'
    })
  }
  const payList = data.payments.slice(0, 3)
  payList.forEach(pay => {
    timeline.push({
      type: 'PAY',
      time: pay.payTime,
      title: '支付成功',
      content: `成功支付 ${pay.packageName}，金额 ¥${pay.amount || 0}`
    })
  })
  data.timeline = timeline.sort((a, b) => {
    return new Date(b.time || '').getTime() - new Date(a.time || '').getTime()
  })
}

const load = () => {
  if (!user?.id) {
    ElMessage.error('请先登录')
    return
  }
  request.get(`/userCenter/status/${user.id}`).then(res => {
    if (res.code === '200') {
      data.status = res.data || {}
      buildTimeline()
    }
  })
  request.get(`/portal/package/paymentHistory/${user.id}`).then(res => {
    if (res.code === '200') {
      data.payments = res.data || []
      data.latestPayment = data.payments.length ? data.payments[0] : null
      buildTimeline()
    }
  })
  request.get('/notice/selectAll').then(res => {
    if (res.code === '200') {
      data.notices = (res.data || []).slice(0, 6)
    }
  })
  request.get(`/user/message/list/${user.id}`).then(res => {
    if (res.code === '200') {
      const messages = res.data || []
      messages.forEach(msg => {
        data.timeline.push({
          type: msg.type || 'INFO',
          time: msg.createTime,
          title: msg.title,
          content: msg.content
        })
      })
      data.timeline.sort((a, b) => new Date(b.time || '').getTime() - new Date(a.time || '').getTime())
    }
  })
  request.get('/operationLog/selectAll', {
    params: { role: 'USER', action: 'LOGIN', userId: user.id, pageSize: 1 }
  }).then(res => {
    if (res.code === '200' && res.data?.length) {
      data.lastLogin = res.data[0].createTime
    }
  })
}

const payTypeLabel = (value) => {
  if (value === 'WECHAT') return '微信支付'
  if (value === 'ALIPAY') return '支付宝'
  return value || '-'
}

onMounted(load)
</script>

<style scoped>
.panel {
  height: 220px;
}
.panel-title {
  font-weight: bold;
  font-size: 16px;
  margin-bottom: 16px;
}
.panel-body {
  font-size: 14px;
  color: #606266;
}
.expire-time {
  display: flex;
  align-items: center;
  gap: 12px;
}
.expire-time .icon {
  font-size: 24px;
  color: #409eff;
}
.expire-time .label {
  color: #909399;
}
.expire-time .value {
  font-size: 20px;
  font-weight: bold;
  margin-top: 4px;
}
.payment-info {
  display: flex;
  flex-direction: column;
  gap: 10px;
}
.payment-info .amount {
  font-size: 26px;
  color: #67c23a;
  font-weight: bold;
}
.payment-info .meta {
  color: #606266;
  line-height: 1.6;
}
.status-item {
  display: flex;
  justify-content: space-between;
  margin-bottom: 12px;
}
.card-title {
  font-weight: bold;
  font-size: 18px;
  margin-bottom: 12px;
}
.notice-card {
  min-height: 180px;
}
.notice-time {
  color: #909399;
  margin-bottom: 8px;
}
.notice-title {
  font-weight: 600;
  margin-bottom: 6px;
}
.notice-content {
  color: #606266;
  line-height: 1.6;
}
</style>


