# 日志审计模块说明

## 功能概述

日志审计模块用于记录并查询系统内关键操作，支持：

- 查看所有用户操作日志（默认展示普通用户的登录、缴费、报修等行为）
- 筛选管理员操作记录（例如修改套餐、禁用用户、批量导入等）
- 按操作类型、业务模块、结果状态、时间范围过滤
- 记录来源 IP、附加数据，方便定位问题

前端入口：侧栏「日志审计」，页面 `src/views/manager/Log.vue`。

后端接口：`OperationLogController`，业务实现见 `OperationLogService`。

## 数据库表

```sql
create table operation_log (
  id           bigint primary key auto_increment,
  user_id      int           null comment '执行人ID，可为空',
  role         varchar(32)   not null comment 'ADMIN / USER',
  action       varchar(64)   not null comment '操作类型，如 LOGIN、PACKAGE_UPDATE',
  module       varchar(64)   not null comment '业务模块，如 AUTH、ACCOUNT、PACKAGE',
  detail       varchar(512)  not null comment '操作描述',
  ip           varchar(64)   null comment '来源IP',
  result       varchar(16)   not null default 'SUCCESS' comment 'SUCCESS/FAIL',
  extra        varchar(255)  null comment '扩展信息（JSON）',
  create_time  datetime      not null default current_timestamp
);
```

> `user_id` 目前记录为触发者 ID，如无会写 `NULL`；`detail` 字段包含具体操作描述，便于快速定位。

## 后端接口说明

| 方法 | URL | 描述 | 常用参数 |
| ---- | --- | ---- | ---- |
| `GET` | `/operationLog/selectPage` | 分页查询日志 | `role`（ADMIN / USER）、`action`、`module`、`result`、`startTime`、`endTime` |
| `GET` | `/operationLog/selectAll` | 查询全部（导出/统计） | 同上 |
| `POST` | `/operationLog/record` | 手动写日志（调试用） | 请求体为 `OperationLog` |

日志写入位置示例：
- `WebController` 登录、修改密码
- `UserService` 新增/修改/删除/禁用用户、批量导入、查看用户详情
- `PackageService` 新增/编辑/删除/上下架套餐、手动订阅套餐

其他业务模块可通过注入 `OperationLogService` 调用 `record()` 方法追加日志。

## 前端页面说明

- 默认显示用户日志，可通过顶部单选切换到管理员日志。
- 支持按操作类型关键字、业务模块、结果状态、时间范围筛选。
- 列表展示字段：操作时间、模块、类型、用户ID、角色、详情、结果、IP、附加信息。
- 详情列提供悬浮提示，避免长文本撑开页面。
- 页脚分页支持修改每页数量，滚动加载时自动保持筛选条件。

如需扩展导出、订阅告警等功能，可在 `/operationLog/selectAll` 基础上增加导出或推送逻辑。***

