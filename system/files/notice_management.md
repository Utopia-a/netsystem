# 系统公告管理模块说明

## 功能概述

管理员可以通过后台对系统公告进行维护，并在首页以时间轴方式展示公告通知。主要能力包括：

- 新增 / 编辑 / 删除公告
- 按标题关键字、时间范围筛选公告并分页浏览
- 在系统首页查看公告时间轴，支持空态和加载态提示

前端页面：
- `src/views/manager/Home.vue`：首页公告时间轴（无公告时自动展示示例数据，确保展示效果）
- `src/views/manager/Notice.vue`：公告维护列表（可根据需要保留或隐藏导航入口）

后端核心：
- `NoticeController`、`NoticeService`、`NoticeMapper`

## 数据库表

公告表结构参见 `project_overview.md`，字段如下：

```sql
create table notice (
  id       int primary key auto_increment,
  title    varchar(128) not null,
  content  text         not null,
  time     datetime     not null default current_timestamp
);
```

`time` 字段表示公告发布时间，可在维护时自定义。不提供单独的状态字段，如需定时或上下线控制，可自行扩展。

## 后端接口

| 方法 | URL | 描述 |
| ---- | --- | ---- |
| `POST` | `/notice/add` | 新增公告，若未传 `time` 则由服务端补当前时间 |
| `PUT` | `/notice/update` | 编辑公告 |
| `DELETE` | `/notice/delete/{id}` | 删除公告 |
| `GET` | `/notice/selectPage` | 分页查询，支持参数：`title`、`startTime`、`endTime` |
| `GET` | `/notice/selectAll` | 查询全部公告（首页使用） |
| `GET` | `/notice/selectById/{id}` | 查看单条公告 |

> 新增的查询参数 `startTime`、`endTime` 仅用于筛选，不会影响表结构。

## 前端使用说明

1. 在侧栏点击「系统公告管理」，进入公告列表。
2. 顶部可按标题关键字或时间范围筛选，默认按发布时间倒序展示。
3. 「新增公告」弹窗可手动设定发布时间；不填写时将由后端自动填充当前时间。
4. 列表操作栏提供「编辑」「删除」功能，删除前会弹出确认提示。
5. 首页（系统首页）会自动加载全部公告并使用时间轴展示；若后台暂无数据，会展示默认示例内容，方便演示效果，可在有公告记录后自动替换。

## 注意事项

- 公告内容建议控制字数，前端列表对长文本会截断并提供悬浮提示，详情展示可根据需要扩展单独页面。
- 若需要公告生效/失效状态，可在 `notice` 表新增字段，并在 Mapper 与前端页面上配套调整。
- 为确保首页加载性能，`/notice/selectAll` 返回的数据未分页。公告数量较多时，建议限制最大返回条数或按需分页。

至此，系统公告的增删改查及首页展示均已完成，可根据运营需求随时维护公告内容。***

