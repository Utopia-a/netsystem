<template>
  <div>
    <div class="card" style="line-height: 30px">
      <div>欢迎您，{{ data.user.name }}，祝您今天过得开心！</div>
    </div>

    <div class="card" style="margin-top: 10px">
      <div class="notice-header">系统公告</div>
      <div v-if="data.loading" class="notice-loading">
        <el-skeleton :rows="4" animated />
      </div>
      <div v-else>
        <div v-if="displayNotices.length" class="notice-timeline">
          <div
              v-for="(item, index) in displayNotices"
              :key="index"
              class="notice-item"
          >
            <div class="notice-axis">
              <span class="axis-dot"></span>
              <span class="axis-line" :class="{ 'is-last': index === displayNotices.length - 1 }"></span>
            </div>
            <div class="notice-content">
              <div class="item-time">{{ item.time }}</div>
              <div class="item-card">
                <div class="item-title">{{ item.title }}</div>
                <div class="item-body">{{ item.content }}</div>
              </div>
            </div>
          </div>
        </div>
        <el-empty v-else description="暂无公告" />
      </div>
    </div>
  </div>
</template>

<script setup>
import { reactive, computed } from "vue";
import request from "@/utils/request";

const defaultNotices = [
  {
    time: "2024-07-01 15:00:00",
    title: "好物上新！新鲜黄桃低至5元起！",
    content: "好物上新！新鲜黄桃低至5元起！甄选黄桃，口味绝佳，夏日必备！"
  },
  {
    time: "2024-07-02 15:00:00",
    title: "夏天最适合吃什么？当然是西瓜更配！",
    content: "新鲜无籽麒麟籽西瓜新鲜上时！农家自种，现摘现发，无添加更健康！"
  }
]

const data = reactive({
  user: JSON.parse(localStorage.getItem('system-user') || '{}'),
  notices: [],
  loading: true
})

const displayNotices = computed(() => {
  if (data.notices && data.notices.length) {
    return data.notices
  }
  return defaultNotices
})

const loadNotices = () => {
  data.loading = true
  request.get('/notice/selectAll').then(res => {
    if (res.code === '200') {
      data.notices = res.data?.length ? res.data : []
    }
  }).finally(() => {
    data.loading = false
  })
}

loadNotices()
</script>

<style scoped>
.notice-header {
  font-weight: bold;
  font-size: 18px;
  margin-bottom: 16px;
}

.notice-loading {
  padding: 10px 0;
}

.notice-timeline {
  position: relative;
  padding-left: 30px;
}

.notice-item {
  display: flex;
  position: relative;
  margin-bottom: 24px;
}

.notice-axis {
  position: absolute;
  left: 0;
  top: 0;
  bottom: 0;
  width: 30px;
  display: flex;
  align-items: flex-start;
  justify-content: center;
  flex-direction: column;
}

.axis-dot {
  width: 12px;
  height: 12px;
  border-radius: 50%;
  background-color: #4b86f2;
  margin-left: 4px;
  z-index: 1;
}

.axis-line {
  flex: 1;
  width: 2px;
  background-color: #d7e2ff;
  margin: 4px auto 0;
}

.axis-line.is-last {
  background-color: transparent;
}

.notice-content {
  margin-left: 20px;
  width: 100%;
}

.item-time {
  color: #909399;
  font-size: 14px;
  margin-bottom: 8px;
}

.item-card {
  background-color: #ffffff;
  box-shadow: 0 4px 12px rgba(75, 134, 242, 0.15);
  border-radius: 12px;
  padding: 16px 20px;
  line-height: 1.6;
}

.item-title {
  font-weight: 600;
  margin-bottom: 6px;
  font-size: 16px;
}

.item-body {
  color: #606266;
  font-size: 14px;
}
</style>