# 用户端 - 个人中心说明

## 功能概述

用户可在个人中心完成以下操作：

- 查看 / 编辑个人资料（手机号、邮箱、宿舍地址、姓名）
- 修改登录密码（校验原密码）
- 绑定 / 解绑上网设备（最多 5 台，按 MAC 地址唯一）
- 查看账号状态（是否禁用）与套餐到期时间
- 浏览可购买的套餐并发起支付，查看订阅与支付历史
- 充值成功将生成支付记录、订阅记录，并在消息中心出现通知

- 前端页面统一挂在 `/user/*` 路由下：
  - `/user/home`：用户首页（通知、公告、状态概览）
  - `/user/packages`：套餐列表与当前订阅
  - `/user/profile`：个人资料（姓名、联系方式、宿舍地址）
  - `/user/security`：账号安全（修改密码、查看账号状态）
  - `/user/devices`：设备管理（绑定/解绑 MAC）
  - `/user/payments`：支付记录

后端接口聚合在 `UserCenterController` 下，路径前缀 `/userCenter`。
套餐相关接口由 `PortalPackageController` 暴露，路径前缀 `/portal/package`。

## 接口清单

| 方法 | URL | 说明 |
| ---- | --- | ---- |
| `GET` | `/userCenter/profile/{userId}` | 获取个人资料 |
| `PUT` | `/userCenter/profile/update` | 更新个人资料 |
| `PUT` | `/userCenter/password` | 修改密码（需提供原密码与新密码，见请求体） |
| `GET` | `/userCenter/device/list/{userId}` | 查询我的设备 |
| `POST` | `/userCenter/device/bind` | 绑定设备（校验最多 5 台且 MAC 唯一） |
| `DELETE` | `/userCenter/device/unbind/{id}` | 解绑设备 |
| `GET` | `/userCenter/status/{userId}` | 账号禁用状态 + 套餐到期时间 |

### 修改密码请求体（示例）

```json
{
  "id": 1001,
  "username": "20230001",
  "role": "USER",
  "password": "oldPwd",
  "newPassword": "newPwd123"
}
```

### 套餐与缴费接口

| 方法 | URL | 说明 |
| ---- | --- | ---- |
| `GET` | `/portal/package/list` | 获取当前上架的套餐 |
| `GET` | `/portal/package/detail/{id}` | 套餐详情（支付页面使用） |
| `POST` | `/portal/package/order` | 提交订单并模拟支付（生成支付记录 + 订阅记录） |
- 消息通知从 `user_message` 表读取，支付成功等事件会写入一条消息。
| `GET` | `/portal/package/subscription/{userId}` | 查询我的订阅 |
| `GET` | `/portal/package/paymentHistory/{userId}` | 查询支付历史 |

## 数据校验与规则

- 设备绑定数量限制为 5 台；重复 MAC 将被拒绝。
- 修改密码需要验证原密码；成功后立即生效。
- 套餐到期时间为 `user_package` 中最新的 `expire_time`（如无则显示为空）。
- 套餐支付成功后自动生成 30 天有效期（可按业务调整）。
- 支付记录默认状态为 `PAID`，支付方式支持 `WECHAT` / `ALIPAY`。

## 使用指引

1. 用户登录后直接访问 `/ucenter`。
2. 编辑资料点击“保存资料”后立即生效。
3. 设备绑定需填写“设备名称”和“MAC 地址”；绑定成功后显示在列表，支持“解绑”。
4. “账号状态”卡片展示禁用状态与套餐到期时间，便于及时续费。
5. 在 `/user/packages` 页面浏览可购买套餐，点击“立即购买”跳转至 `/user/recharge`（已内置于侧边栏）确认支付。
6. 支付完成后订阅表与支付记录会即时更新，`/user/security` 中的状态也会同步显示最新到期时间。

如需接入真实认证/网关策略，可在设备绑定成功后同步调用网关侧接口，实现准入控制。***

