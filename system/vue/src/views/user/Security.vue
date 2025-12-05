<template>
  <div class="card" style="padding: 20px; max-width: 700px">
    <div style="font-weight: bold; font-size: 18px; margin-bottom: 16px">账号安全</div>
    <el-alert type="success" show-icon :closable="false" style="margin-bottom: 16px">
      <template #title>账号状态</template>
      <div>当前状态：
        <el-tag :type="data.status.disabled ? 'danger' : 'success'">
          {{ data.status.disabled ? '已禁用' : '正常' }}
        </el-tag>
      </div>
      <div style="margin-top: 8px">套餐到期时间：{{ data.status.expireTime || '暂无订阅' }}</div>
    </el-alert>

    <el-form :model="data.pwd" label-width="100px" style="padding-right: 40px">
      <el-form-item label="原密码">
        <el-input v-model="data.pwd.password" show-password />
      </el-form-item>
      <el-form-item label="新密码">
        <el-input v-model="data.pwd.newPassword" show-password />
      </el-form-item>
      <el-form-item label="确认新密码">
        <el-input v-model="data.pwd.confirm" show-password />
      </el-form-item>
      <div style="text-align: center">
        <el-button type="primary" @click="changePassword">修改密码</el-button>
      </div>
    </el-form>
  </div>
</template>

<script setup>
import {reactive} from "vue";
import {ElMessage} from "element-plus";
import request from "@/utils/request";

const user = JSON.parse(localStorage.getItem('system-user') || '{}')

const data = reactive({
  status: {},
  pwd: { password: '', newPassword: '', confirm: '' }
})

const loadStatus = () => {
  if (!user?.id) return
  request.get(`/userCenter/status/${user.id}`).then(res => {
    if (res.code === '200') {
      data.status = res.data || {}
    }
  })
}

const changePassword = () => {
  if (!user?.id) {
    ElMessage.error('请先登录')
    return
  }
  if (data.pwd.newPassword !== data.pwd.confirm) {
    ElMessage.error('确认新密码错误')
    return
  }
  const payload = {
    id: user.id,
    username: user.username,
    role: 'USER',
    password: data.pwd.password,
    newPassword: data.pwd.newPassword
  }
  request.put('/userCenter/password', payload).then(res => {
    if (res.code === '200') {
      ElMessage.success('密码修改成功')
      data.pwd = { password: '', newPassword: '', confirm: '' }
    } else {
      ElMessage.error(res.msg)
    }
  })
}

loadStatus()
</script>

