<template>
  <div>

    <div class="card" style="margin-bottom: 5px;">
      <el-input v-model="query.title" style="width: 240px; margin-right: 10px" placeholder="公告标题"></el-input>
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
      <el-button type="info" style="margin: 0 10px" @click="reset">重置</el-button>
    </div>

    <div class="card" style="margin-bottom: 5px">
      <div style="margin-bottom: 10px">
        <el-button type="primary" @click="handleAdd">新增公告</el-button>
      </div>
      <el-table :data="data.tableData" stripe>
        <el-table-column label="标题" prop="title"></el-table-column>
        <el-table-column label="发布时间" prop="time" width="180"></el-table-column>
        <el-table-column label="内容">
          <template #default="{ row }">
            <el-tooltip class="box-item" effect="dark" :content="row.content" placement="top-start">
              <span class="ellipsis">{{ row.content }}</span>
            </el-tooltip>
          </template>
        </el-table-column>
        <el-table-column label="操作" width="200" align="center">
          <template #default="{ row }">
            <el-button type="primary" @click="handleEdit(row)">编辑</el-button>
            <el-button type="danger" @click="handleDelete(row.id)">删除</el-button>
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

    <el-dialog title="系统公告" width="40%" v-model="data.formVisible" :close-on-click-modal="false" destroy-on-close>
      <el-form :model="data.form" label-width="100px" style="padding-right: 30px">
        <el-form-item label="公告标题">
          <el-input v-model="data.form.title" autocomplete="off" />
        </el-form-item>
        <el-form-item label="公告时间">
          <el-date-picker v-model="data.form.time"
                          type="datetime"
                          value-format="YYYY-MM-DD HH:mm:ss"
                          placeholder="选择时间"
                          style="width: 100%" />
        </el-form-item>
        <el-form-item label="公告内容">
          <el-input type="textarea" v-model="data.form.content" :rows="6" />
        </el-form-item>
      </el-form>
      <template #footer>
      <span class="dialog-footer">
        <el-button @click="data.formVisible = false">取消</el-button>
        <el-button type="primary" @click="save">保存</el-button>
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
  title: null,
  timeRange: [],
  pageNum: 1,
  pageSize: 10
})

const data = reactive({
  tableData: [],
  total: 0,
  formVisible: false,
  form: {}
})

const load = () => {
  request.get('/notice/selectPage', {
    params: {
      title: query.title,
      startTime: query.timeRange?.[0],
      endTime: query.timeRange?.[1],
      pageNum: query.pageNum,
      pageSize: query.pageSize
    }
  }).then(res => {
    if (res.code === '200') {
      data.tableData = res.data?.list || []
      data.total = res.data?.total || 0
    }
  })
}

const reset = () => {
  query.title = null
  query.timeRange = []
  query.pageNum = 1
  load()
}

const handleAdd = () => {
  data.form = {}
  data.formVisible = true
}

const handleEdit = (row) => {
  data.form = JSON.parse(JSON.stringify(row))
  data.formVisible = true
}

const add = () => {
  request.post('/notice/add', data.form).then(res => {
    if (res.code === '200') {
      ElMessage.success('新增成功')
      data.formVisible = false
      load()
    } else {
      ElMessage.error(res.msg)
    }
  })
}

const update = () => {
  request.put('/notice/update', data.form).then(res => {
    if (res.code === '200') {
      ElMessage.success('更新成功')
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
  ElMessageBox.confirm('删除后数据无法恢复，确认删除该公告吗？', '删除确认', { type: 'warning' }).then(() => {
    request.delete(`/notice/delete/${id}`).then(res => {
      if (res.code === '200') {
        ElMessage.success('删除成功')
        load()
      } else {
        ElMessage.error(res.msg)
      }
    })
  }).catch(() => {})
}

load()
</script>

<style scoped>
.ellipsis {
  display: inline-block;
  max-width: 320px;
  overflow: hidden;
  text-overflow: ellipsis;
  white-space: nowrap;
  vertical-align: bottom;
}
</style>


