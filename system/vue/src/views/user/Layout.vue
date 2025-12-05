
<template>
  <div class="user-layout">
    <div class="sidebar">
      <div class="logo">
        <img src="@/assets/imgs/logo.png" alt="logo">
        <span>用户控制台</span>
      </div>
      <el-menu
          router
          :default-active="activeMenu"
          class="menu"
          :collapse="false">
        <el-menu-item index="/user/home">
          <el-icon><HomeFilled /></el-icon>
          <span>首页</span>
        </el-menu-item>
        <el-menu-item index="/user/packages">
          <el-icon><Tickets /></el-icon>
          <span>套餐订阅</span>
        </el-menu-item>
        <el-menu-item index="/user/profile">
          <el-icon><User /></el-icon>
          <span>个人资料</span>
        </el-menu-item>
        <el-menu-item index="/user/security">
          <el-icon><Lock /></el-icon>
          <span>账号安全</span>
        </el-menu-item>
        <el-menu-item index="/user/devices">
          <el-icon><Monitor /></el-icon>
          <span>设备管理</span>
        </el-menu-item>
        <el-menu-item index="/user/payments">
          <el-icon><Document /></el-icon>
          <span>支付记录</span>
        </el-menu-item>
      </el-menu>
    </div>
    <div class="content">
      <div class="topbar">
        <div class="breadcrumb">
          <el-breadcrumb separator="/">
            <el-breadcrumb-item>{{ currentTitle }}</el-breadcrumb-item>
          </el-breadcrumb>
        </div>
        <div class="user-info">
          <el-avatar :src="user.avatar || defaultAvatar" size="small" />
          <span class="name">{{ user.name || user.username }}</span>
          <el-dropdown trigger="click">
            <span class="el-dropdown-link">
              更多操作<el-icon><ArrowDown /></el-icon>
            </span>
            <template #dropdown>
              <el-dropdown-menu>
                <el-dropdown-item @click="gotoProfile">个人中心</el-dropdown-item>
                <el-dropdown-item divided @click="logout">退出登录</el-dropdown-item>
              </el-dropdown-menu>
            </template>
          </el-dropdown>
        </div>
      </div>
      <div class="page-body">
        <router-view @updateUser="refreshUser" />
      </div>
    </div>
  </div>
</template>

<script setup>
import {computed, reactive} from "vue";
import router from "@/router";
import {useRoute} from "vue-router";
import {ElMessage, ElMessageBox} from "element-plus";
import defaultAvatar from "@/assets/imgs/logo.png";
import {
  HomeFilled,
  User,
  Tickets,
  Document,
  ArrowDown,
  Lock,
  Monitor
} from "@element-plus/icons-vue";

const route = useRoute()

const state = reactive({
  user: JSON.parse(localStorage.getItem('system-user') || '{}')
})

if (!state.user?.id || state.user.role !== 'USER') {
  ElMessage.error('请使用用户账号登录')
  router.push('/login')
}

const activeMenu = computed(() => route.path)

const user = state.user

const titles = {
  "/user/home": "首页",
  "/user/packages": "套餐订阅",
  "/user/profile": "个人资料",
  "/user/security": "账号安全",
  "/user/devices": "设备管理",
  "/user/payments": "支付记录"
}

const currentTitle = computed(() => titles[route.path] || '用户控制台')

const gotoProfile = () => {
  router.push('/user/profile')
}

const logout = () => {
  ElMessageBox.confirm('确认退出登录吗？', '提示', { type: 'warning' }).then(() => {
    localStorage.removeItem('system-user')
    router.push('/login')
  }).catch(() => {})
}

const refreshUser = () => {
  state.user = JSON.parse(localStorage.getItem('system-user') || '{}')
}
</script>

<style scoped>
.user-layout {
  display: flex;
  min-height: 100vh;
  background: #f5f7fa;
}
.sidebar {
  width: 220px;
  background: #1f2d3d;
  color: #fff;
  display: flex;
  flex-direction: column;
}
.logo {
  display: flex;
  align-items: center;
  padding: 20px;
  font-weight: bold;
  font-size: 16px;
}
.logo img {
  width: 32px;
  margin-right: 10px;
}
.menu {
  background: transparent;
  border: none;
  flex: 1;
}
.menu :deep(.el-menu-item) {
  color: #c5d0dc;
}
.menu :deep(.el-menu-item.is-active) {
  background-color: rgba(64, 158, 255, 0.2);
  color: #fff;
}
.content {
  flex: 1;
  display: flex;
  flex-direction: column;
}
.topbar {
  height: 60px;
  background: #fff;
  box-shadow: 0 1px 4px rgba(0,0,0,.08);
  display: flex;
  align-items: center;
  justify-content: space-between;
  padding: 0 20px;
}
.user-info {
  display: flex;
  align-items: center;
  gap: 12px;
}
.user-info .name {
  font-weight: 500;
}
.page-body {
  flex: 1;
  padding: 20px;
  overflow-y: auto;
}
.el-dropdown-link {
  cursor: pointer;
  color: #409eff;
  display: flex;
  align-items: center;
  gap: 4px;
}
</style>


