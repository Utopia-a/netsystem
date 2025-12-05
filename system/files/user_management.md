# 管理员用户管理模块说明

## 模块概览

本次新增管理员端“用户管理”能力，涵盖以下功能：

- 用户列表筛选、分页展示（账号、姓名、状态）
- 用户新增 / 编辑 / 删除
- 批量导入学生信息（支持 Excel 表格，提供 CSV 模板下载）
- 重置用户密码（默认重置为 `123456`）
- 启用 / 禁用账号（状态即时生效）
- 查看用户详情（设备绑定、套餐订阅、支付记录）

前端入口位于 `用户管理 -> 用户信息`，对应页面 `src/views/manager/User.vue`。
后端接口由 `UserController` 提供，业务逻辑集中在 `UserService`。

## 数据结构与数据库准备

请在数据库中手动创建以下表（字段可按需扩展）：

```sql
create table sys_user (
  id           int primary key auto_increment,
  username     varchar(64)  not null unique comment '账号',
  password     varchar(128) not null comment '密码（默认123456）',
  name         varchar(64)  not null comment '姓名',
  avatar       varchar(255) null comment '头像地址',
  role         varchar(32)  not null default 'USER' comment '角色标识',
  phone        varchar(32)  null comment '手机号',
  email        varchar(128) null comment '邮箱',
  dorm         varchar(128) null comment '宿舍地址',
  status       tinyint      not null default 1 comment '1启用 0禁用',
  create_time  datetime     not null default current_timestamp comment '创建时间'
) comment='普通用户';

create table user_device_binding (
  id           int primary key auto_increment,
  user_id      int          not null,
  device_name  varchar(128) not null,
  mac_address  varchar(64)  not null,
  status       varchar(32)  not null default 'ONLINE',
  bind_time    datetime     not null default current_timestamp,
  constraint fk_device_user foreign key (user_id) references sys_user(id)
) comment='用户设备绑定';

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
  constraint fk_package_user foreign key (user_id) references sys_user(id)
) comment='用户套餐订阅';

create table payment_record (
  id            int primary key auto_increment,
  user_id       int           not null,
  order_no      varchar(64)   not null,
  package_name  varchar(128)  null,
  amount        decimal(10,2) not null,
  pay_type      varchar(32)   not null comment 'WECHAT/ALIPAY等',
  status        varchar(32)   not null comment 'PAID/REFUND/PROCESSING',
  pay_time      datetime      null,
  constraint fk_payment_user foreign key (user_id) references sys_user(id)
) comment='用户支付记录';
```

> 说明：设备、套餐、支付数据目前仅用于展示，后续业务对接时可按实际需求补充字段。

## 后端接口

所有接口均返回 `Result` 统一响应结构，路径前缀为 `/user`：

| 接口 | 方法 | 描述 |
| ---- | ---- | ---- |
| `/add` | POST | 新增用户 |
| `/update` | PUT | 编辑用户 |
| `/delete/{id}` | DELETE | 删除用户 |
| `/selectPage` | GET | 分页查询，支持 `username`、`name`、`status` 过滤 |
| `/selectAll` | GET | 查询全部（同上过滤，主要给导出扩展使用） |
| `/resetPassword/{id}` | PUT | 将密码重置为默认值 `123456` |
| `/updateStatus` | PUT | 请求体 `{ id, status }`，启用或禁用账号 |
| `/import` | POST | 批量导入，表单字段名需为 `file` |
| `/detail/{id}` | GET | 返回用户基础信息 + 设备 + 套餐 + 支付列表 |

### Excel / CSV 导入格式

导入文件至少包含如下列（顺序固定，首行标题）：

1. 账号（必填）
2. 姓名（为空时默认账号）
3. 密码（可选，空则设为默认值）
4. 手机号
5. 邮箱
6. 宿舍
7. 状态（1启用 / 0禁用 / “启用” / “禁用”）
8. 创建时间（格式 `yyyy-MM-dd HH:mm:ss`，为空则取导入时间）

前端提供 CSV 模板下载，可直接用 Excel 打开编辑，再另存为 Excel 或 CSV 上传。

## 前端使用说明

1. 登录后台后，左侧导航进入 `用户管理 -> 用户信息`。
2. 顶部查询条件可按账号、姓名、状态筛选。
3. 通过“新增”按钮录入单个用户；新增时可手动指定初始密码。
4. 通过“批量导入”上传 Excel / CSV 批量录入；导入成功会提示成功条数。
5. 用户列表内可直接通过开关控件启用/禁用账号。
6. “重置密码”按钮会弹出确认框，确认后密码重置为 `123456`。
7. “详情”按钮可查看该用户的设备、套餐、支付记录。

## 额外说明

- 目前登录/注册仍仅支持管理员账号；后续接入普通用户登录时，可复用 `sys_user` 表。
- 批量导入时会校验 Excel 内部是否有重复账号，同时校验系统中是否已有同名账号。
- 导入、状态更新、密码重置均在后端进行事务控制，如遇异常会统一返回错误提示。
- 若需对接真实设备/套餐/支付数据，可在对应 mapper 中扩展查询逻辑或改为调用业务服务。

如需进一步扩展其他统计或批量操作，请在 `UserService` 中补充对应方法并在前端创建交互入口。现在可以通知管理员同事开始联调测试。祝开发顺利！


