# 套餐与计费管理模块说明

## 功能概述

管理员可在后台执行以下操作：

- 新增 / 编辑 / 删除套餐，配置价格、带宽、流量、描述等信息
- 控制套餐上下架状态（上架 `UP` / 下架 `DOWN`）
- 在「手动订阅」对话框中，为用户分配套餐（支持免费或优惠订阅）
- 查看套餐列表、筛选名称、按状态过滤，并直接切换上下架

前端页面入口：`用户管理 -> 套餐管理`（`src/views/manager/Package.vue`）。
后端接口：`PackageController`，业务逻辑集中在 `PackageService`。

## 数据库表

参考 `project_overview.md` 中的统一 DDL。重点关注以下两张表：

```sql
-- 套餐信息
create table net_package (
  id            int primary key auto_increment,
  name          varchar(128)  not null,
  price         decimal(10,2) not null default 0,
  bandwidth     varchar(64)   null,
  traffic_limit varchar(64)   null,
  description   varchar(255)  null,
  status        varchar(16)   not null default 'UP',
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
```

> `user_package` 的 `status` 可扩展为 `ACTIVE`（生效）、`PAUSE`（暂停）、`EXPIRED`（过期）等；`price` 用于记录实际结算价（允许 0 表示免费）。

## 后端接口

| 方法 | URL | 描述 |
| ---- | --- | ---- |
| `POST` | `/package/add` | 新增套餐 |
| `PUT` | `/package/update` | 编辑套餐 |
| `DELETE` | `/package/delete/{id}` | 删除套餐 |
| `GET` | `/package/selectPage` | 分页查询，支持 `name` / `status` 条件 |
| `GET` | `/package/selectAll` | 查询全部套餐（下拉使用） |
| `PUT` | `/package/updateStatus` | 上架/下架，`status` 取值 `UP` / `DOWN` |
| `POST` | `/package/subscribe` | 手动订阅，参数如下 |

### `/package/subscribe` 请求体

```json
{
  "userId": 1001,
  "packageId": 3,
  "status": "ACTIVE",
  "startTime": "2025-01-01 00:00:00",
  "expireTime": "2025-06-30 23:59:59",
  "remark": "教职工免费套餐"
}
```

- `status` 为空时默认 `ACTIVE`
- `startTime` 为空时默认当前时间
- `expireTime` 可选
- 接口会自动回填 `package_name`、`bandwidth`、`traffic_limit`、`price`

## 前端交互说明

1. **新增/编辑**：点击「新增套餐」或「编辑」，在弹窗内维护套餐信息，价格支持小数，状态默认上架。
2. **上下架开关**：列表内的 `el-switch` 直接调用 `/package/updateStatus`，并提示结果。
3. **手动订阅**：
   - 点击「手动订阅」打开对话框，系统预填套餐信息。
   - 下拉框支持远程搜索用户（按账号/姓名模糊匹配 `user/selectAll` 接口）。
   - 设置有效期（可为空），选择订阅状态与备注，提交后调用 `/package/subscribe`。
4. **筛选查询**：支持名称关键字与状态筛选，分页组件可调整页大小。

配套的用户详情页会展示 `user_package` 内的订阅结果（在 `User.vue` 的详情抽屉中），便于排查用户套餐状态。

## 注意事项

- 删除套餐前请确认是否存在关联订阅；目前逻辑未做限制，必要时可增加外键或业务校验。
- 手动订阅不会自动生成支付流水，后续如需计费记录，可在 `payment_record` 表中补充写入逻辑。
- 若后续接入自动计费或续费流程，可在 `PackageService.subscribe` 中扩展事务逻辑或添加审批流程。

至此，套餐与计费模块即可支撑管理员日常维护及教职工等特殊用户的手工订阅操作。***

