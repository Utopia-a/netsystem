<template>
  <div class="card" style="padding: 20px">
    <div style="display: flex; align-items: center; justify-content: space-between; margin-bottom: 16px">
      <div style="font-weight: bold; font-size: 18px;">设备管理</div>
      <div>
        <el-input v-model="data.form.deviceName" placeholder="设备名称" style="width: 200px; margin-right: 8px" />
        <el-input v-model="data.form.macAddress" placeholder="MAC 地址" style="width: 220px; margin-right: 8px" />
        <el-button type="primary" @click="bind">绑定设备</el-button>
      </div>
    </div>
    <el-alert type="info" show-icon :closable="false" style="margin-bottom: 16px">
      单账号最多绑定 5 台设备，重复 MAC 将会提示绑定失败。
    </el-alert>
    <el-table :data="data.list" stripe>
      <el-table-column label="设备名称" prop="deviceName"></el-table-column>
      <el-table-column label="MAC 地址" prop="macAddress"></el-table-column>
      <el-table-column label="状态" prop="status" width="120"></el-table-column>
      <el-table-column label="绑定时间" prop="bindTime" width="200"></el-table-column>
      <el-table-column label="操作" width="120" align="center">
        <template #default="{ row }">
          <el-button type="danger" @click="unbind(row.id)">解绑</el-button>
        </template>
      </el-table-column>
    </el-table>
    <el-empty description="暂无绑定设备" v-if="!data.list.length" />
  </div>
</template>

<script setup>
import {reactive} from "vue";
import request from "@/utils/request";
import {ElMessage, ElMessageBox} from "element-plus";

const user = JSON.parse(localStorage.getItem('system-user') || '{}')

const data = reactive({
  list: [],
  form: {
    deviceName: '',
    macAddress: ''
  }
})

const load = () => {
  if (!user?.id) return
  request.get(`/userCenter/device/list/${user.id}`).then(res => {
    if (res.code === '200') {
      data.list = res.data || []
    }
  })
}

const bind = () => {
  if (!data.form.deviceName || !data.form.macAddress) {
    ElMessage.error('请输入设备名称和 MAC 地址')
    return
  }
  request.post('/userCenter/device/bind', {
    ...data.form,
    userId: user.id
  }).then(res => {
    if (res.code === '200') {
      ElMessage.success('绑定成功')
      data.form = { deviceName: '', macAddress: '' }
      load()
    } else {
      ElMessage.error(res.msg)
    }
  })
}

const unbind = (id) => {
  ElMessageBox.confirm('确认解绑该设备吗？', '提示', { type: 'warning' }).then(() => {
    request.delete(`/userCenter/device/unbind/${id}`).then(res => {
      if (res.code === '200') {
        ElMessage.success('解绑成功')
        load()
      } else {
        ElMessage.error(res.msg)
      }
    })
  }).catch(() => {})
}

load()
</script>


