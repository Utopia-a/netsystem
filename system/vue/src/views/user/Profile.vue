<template>
  <div class="card" style="padding: 20px; max-width: 700px">
    <div style="font-weight: bold; font-size: 18px; margin-bottom: 16px">个人资料</div>
    <el-form :model="data.form" label-width="100px" style="padding-right: 40px">
      <el-form-item label="账号">
        <el-input v-model="data.form.username" disabled />
      </el-form-item>
      <el-form-item label="姓名">
        <el-input v-model="data.form.name" />
      </el-form-item>
      <el-form-item label="手机号">
        <el-input v-model="data.form.phone" />
      </el-form-item>
      <el-form-item label="邮箱">
        <el-input v-model="data.form.email" />
      </el-form-item>
      <el-form-item label="宿舍地址">
        <el-input v-model="data.form.dorm" />
      </el-form-item>
      <div style="text-align: center">
        <el-button type="primary" @click="save">保存资料</el-button>
      </div>
    </el-form>
  </div>
</template>

<script setup>
import {reactive} from "vue";
import request from "@/utils/request";
import {ElMessage} from "element-plus";

const user = JSON.parse(localStorage.getItem('system-user') || '{}')

const data = reactive({
  form: JSON.parse(JSON.stringify(user || {}))
})

const load = () => {
  if (!user?.id) return
  request.get(`/userCenter/profile/${user.id}`).then(res => {
    if (res.code === '200') {
      data.form = res.data || data.form
      localStorage.setItem('system-user', JSON.stringify(data.form))
    }
  })
}

const save = () => {
  request.put('/userCenter/profile/update', data.form).then(res => {
    if (res.code === '200') {
      ElMessage.success('资料已更新')
      localStorage.setItem('system-user', JSON.stringify(data.form))
    } else {
      ElMessage.error(res.msg)
    }
  })
}

load()
</script>


