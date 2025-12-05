# 项目总览文档

本文对当前 Spring Boot + Vue3 校园网管理项目的数据库结构与核心接口进行统一说明。各子模块的详细功能、交互与操作说明，请参见对应的专题文档（例如 `user_management.md`, `package_billing.md`）。

## 数据库结构

> 以下 DDL 仅供参考，可根据实际部署环境调整字段类型、索引及注释。

```sql
-- 管理员
create table admin (
  id          int primary key auto_increment,
  username    varchar(64)  not null unique,
  password    varchar(128) not null,
  name        varchar(64)  not null,
  avatar      varchar(255) null,
  role        varchar(32)  not null default 'ADMIN'
);

-- 公告
create table notice (
  id       int primary key auto_increment,
  title    varchar(128) not null,
  content  text         not null,
  time     datetime     not null default current_timestamp
);

-- 普通用户
create table sys_user (
  id           int primary key auto_increment,
  username     varchar(64)  not null unique,
  password     varchar(128) not null,
  name         varchar(64)  not null,
  avatar       varchar(255) null,
  role         varchar(32)  not null default 'USER',
  phone        varchar(32)  null,
  email        varchar(128) null,
  dorm         varchar(128) null,
  status       tinyint      not null default 1,
  create_time  datetime     not null default current_timestamp
);

-- 用户设备绑定
create table user_device_binding (
  id           int primary key auto_increment,
  user_id      int          not null,
  device_name  varchar(128) not null,
  mac_address  varchar(64)  not null,
  status       varchar(32)  not null default 'ONLINE',
  bind_time    datetime     not null default current_timestamp,
  constraint fk_device_user foreign key (user_id) references sys_user(id)
);

-- 套餐信息
create table net_package (
  id            int primary key auto_increment,
  name          varchar(128)  not null,
  price         decimal(10,2) not null default 0,
  bandwidth     varchar(64)   null,
  traffic_limit varchar(64)   null,
  description   varchar(255)  null,
  status        varchar(16)   not null default 'UP',
  valid_days    int           not null default 30,
  create_time   datetime      not null default current_timestamp,
  update_time   datetime      not null default current_timestamp
);

-- 用户套餐订阅
create table user_package (
  id             int primary key auto_increment,
  user_id        int           not null,
  package_id     int           not null,
  package_name   varchar(128)  not null,
  bandwidth      varchar(64)   null,
  traffic_limit  varchar(64)   null,
  price          decimal(10,2) not null default 0,
  status         varchar(32)   not null default 'ACTIVE',
  start_time     datetime      null,
  expire_time    datetime      null,
  remark         varchar(255)  null,
  constraint fk_user_package_user foreign key (user_id) references sys_user(id),
  constraint fk_user_package_package foreign key (package_id) references net_package(id)
);

-- 操作日志
create table operation_log (
  id           bigint primary key auto_increment,
  user_id      int           null,
  role         varchar(32)   not null,
  action       varchar(64)   not null,
  module       varchar(64)   not null,
  detail       varchar(512)  not null,
  ip           varchar(64)   null,
  result       varchar(16)   not null default 'SUCCESS',
  extra        varchar(255)  null,
  create_time  datetime      not null default current_timestamp
);

-- 用户消息通知
create table user_message (
  id           bigint primary key auto_increment,
  user_id      int           not null,
  title        varchar(128)  not null,
  content      varchar(255)  not null,
  type         varchar(32)   not null default 'INFO',
  status       varchar(16)   not null default 'UNREAD',
  create_time  datetime      not null default current_timestamp,
  constraint fk_message_user foreign key (user_id) references sys_user(id)
);

-- 支付记录
create table payment_record (
  id            int primary key auto_increment,
  user_id       int           not null,
  order_no      varchar(64)   not null,
  package_name  varchar(128)  null,
  amount        decimal(10,2) not null,
  pay_type      varchar(32)   not null,
  status        varchar(32)   not null,
  pay_time      datetime      null,
  constraint fk_payment_user foreign key (user_id) references sys_user(id)
);
```

## 接口一览

### 基础认证接口

| 模块 | 方法 | URL | 说明 |
| ---- | ---- | --- | ---- |
| WebController | `POST` | `/login` | 管理员登录 |
| WebController | `POST` | `/register` | 注册（待实现） |
| WebController | `PUT` | `/updatePassword` | 修改密码 |

### 管理员管理

| 模块 | 方法 | URL | 说明 |
| ---- | ---- | --- | ---- |
| AdminController | `POST` | `/admin/add` | 新增管理员 |
| AdminController | `PUT` | `/admin/update` | 编辑管理员 |
| AdminController | `DELETE` | `/admin/delete/{id}` | 删除管理员 |
| AdminController | `GET` | `/admin/selectPage` | 分页查询 |
| AdminController | `GET` | `/admin/selectAll` | 列表查询 |

### 用户管理

| 模块 | 方法 | URL | 说明 |
| ---- | ---- | --- | ---- |
| UserController | `POST` | `/user/add` | 新增用户 |
| UserController | `PUT` | `/user/update` | 编辑用户 |
| UserController | `DELETE` | `/user/delete/{id}` | 删除 |
| UserController | `GET` | `/user/selectPage` | 分页查询 |
| UserController | `GET` | `/user/selectAll` | 列表查询（筛选条件同上） |
| UserController | `PUT` | `/user/resetPassword/{id}` | 重置密码为默认值 |
| UserController | `PUT` | `/user/updateStatus` | 启用/禁用账号 |
| UserController | `POST` | `/user/import` | 批量导入（Excel/CSV） |
| UserController | `GET` | `/user/detail/{id}` | 用户详情（设备、套餐、支付） |

### 套餐与计费管理

| 模块 | 方法 | URL | 说明 |
| ---- | ---- | --- | ---- |
| PackageController | `POST` | `/package/add` | 新增套餐 |
| PackageController | `PUT` | `/package/update` | 编辑套餐 |
| PackageController | `DELETE` | `/package/delete/{id}` | 删除套餐 |
| PackageController | `GET` | `/package/selectPage` | 分页查询 |
| PackageController | `GET` | `/package/selectAll` | 列表查询（用于下拉） |
| PackageController | `PUT` | `/package/updateStatus` | 上架/下架 |
| PackageController | `POST` | `/package/subscribe` | 手动为用户订阅套餐 |

### 公告管理

| 模块 | 方法 | URL | 说明 |
| ---- | ---- | --- | ---- |
| NoticeController | `POST` | `/notice/add` | 新增公告 |
| NoticeController | `PUT` | `/notice/update` | 编辑公告 |
| NoticeController | `DELETE` | `/notice/delete/{id}` | 删除公告 |
| NoticeController | `GET` | `/notice/selectPage` | 分页查询 |
| NoticeController | `GET` | `/notice/selectAll` | 列表查询 |
| NoticeController | `GET` | `/notice/selectById/{id}` | 详情 |

### 日志审计

| 模块 | 方法 | URL | 说明 |
| ---- | ---- | --- | ---- |
| OperationLogController | `GET` | `/operationLog/selectPage` | 分页查询操作日志，支持条件过滤 |
| OperationLogController | `GET` | `/operationLog/selectAll` | 列表查询（导出/统计可用） |
| OperationLogController | `POST` | `/operationLog/record` | 手动记录日志（预留，调试使用） |

## 文档索引

- `user_management.md`：管理员端用户管理（批量导入、详情、密码重置等）
- `package_billing.md`：套餐与计费功能（上下架、手动订阅、前端操作流程）
- `notice_management.md`：系统公告管理（公告 CRUD、前台时间轴展示）
- `log_audit.md`：日志审计模块（日志结构、查询过滤、前端页面说明）
- `user_portal.md`：用户端个人中心（资料、密码、设备绑定、账号状态）

后续新增模块请同步更新本总览文档的数据库结构及接口列表，并在 `system/files/` 下补充对应的专题说明。这样即可确保团队对系统架构有统一的认知基础。***

