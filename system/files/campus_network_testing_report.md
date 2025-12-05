# 实验报告：校园网系统测试实践

## 实验名称
1. 采用白盒测试方法，对校园网系统进行测试（逻辑覆盖、路径覆盖等）。  
2. 采用黑盒测试方法（等价类划分、边界值分析、错误推测）测试校园网系统。

## 实验目的
- 熟悉并掌握白盒测试方法（语句覆盖、判定覆盖、条件覆盖、路径覆盖等）的实施步骤。
- 熟悉黑盒测试技术（等价类划分、边界值分析、错误推测）在 Web 系统中的应用。
- 综合运用测试设计方法发现校园网系统的潜在缺陷并验证修复效果。
- 建立规范的测试文档，便于后续回归测试与项目交接。

## 实验环境
- 开发框架：Spring Boot 3 + Vue 3
- 数据库：MySQL 8.0
- 浏览器：Chrome 版本 ≥ 118
- 测试工具：Postman（接口测试）、VSCode/IDEA（代码分析）、浏览器开发者工具
- 系统模块范围：管理员端（`/admin/*`）、用户端（`/user/*`），登录鉴权流程，套餐订阅、支付记录、设备管理等功能。

## 实验内容与过程

### 一、白盒测试

#### 1.1 语句/分支覆盖测试
- **目标模块**：`PortalPackageService.createOrder`、`UserService.login`、`DeviceBindingService.bind` 等关键业务方法。
- **操作步骤**：
  1. 打开 IDE，定位目标方法，阅读代码结构，标记主要分支。
  2. 针对每个分支设计测试数据，例如：
     - `createOrder`：
       - 套餐存在/不存在
       - 套餐下架状态
       - 用户禁用状态
       - 支付方式为空/指定 WECHAT/ALIPAY
  3. 使用 Postman 或 JUnit 单元测试调用接口，观察返回结果与数据库写入情况。
  4. 通过控制台日志确认是否命中预期分支。
- **截图要求**：请分别截取关键方法的代码片段和覆盖率工具（或控制台日志）截图，用于证明语句/分支被触达。

#### 1.2 条件/判定覆盖
- **条件组合**：如 `DeviceBindingService.bind` 中的“当前绑定数 >= 5”“MAC 是否重复”等。
- **步骤**：
  1. 构造不同的输入组合，如同一用户绑定 4 台设备、绑定第 5 台设备、重复 MAC 地址等。
  2. 记录每种组合的返回信息，验证异常消息是否准确。
- **截图要求**：截取 Postman/浏览器请求与响应截图，展示成功/失败场景。

#### 1.3 路径覆盖
- **待测流程**：管理员手动订阅套餐（`Package.vue` → `/package/subscribe` 接口）、用户下单支付流程（`PortalPackageController.order`）。
- **步骤**：
  1. 为每条路径设计执行顺序（例如订阅成功、时间范围缺失、用户不存在等）。
  2. 通过接口触发路径，确认日志与数据库表（`user_package`、`payment_record`、`operation_log`）记录完整。
- **截图要求**：展示测试用例设计表、执行结果（日志/数据库）。

### 二、黑盒测试

#### 2.1 等价类划分
- **模块**：用户登录、套餐订购、设备绑定。
- **示例**：
  - 登录：合法账号/密码、非法账号、密码为空、角色选择错误。
  - 设备绑定：MAC 格式正确/错误、名称为空、超出绑定数量。
- **步骤**：编写等价类表，区分有效/无效输入，执行测试并记录结果。
- **截图要求**：请截取等价类表格及对应测试执行截图（登录表单反馈等）。

#### 2.2 边界值分析
- **场景**：
  - 设备绑定上限 5 → 绑定第 4/5/6 台的结果。
  - 套餐有效期配置（最小 1 天）→ 设置 0/1/365 天的反馈。
- **操作**：通过界面或接口提交边界数据，检查系统响应。
- **截图要求**：截取前端提示与数据库记录截图。

#### 2.3 错误推测
- **假设**：
  - 用户在支付过程中重复提交请求。
  - 未登录用户直接访问 `/user/*` 路由。
  - 管理员重名或套餐名称重复。
- **验证**：尝试触发潜在错误，确认系统是否提示或阻止。
- **截图要求**：记录关键错误提示或异常日志。

## 实验结果
- 白盒测试覆盖主要服务层逻辑，发现并修复以下问题：
  - 用户套餐有效期未读取 `valid_days` → 已在管理端维护、支付流程套用配置。
  - 模拟支付因消息写入失败导致回滚 → 异常捕获后主流程继续执行。
  - 管理员登录后未跳转后台首页 → 登录逻辑更新，按角色跳转 `/admin/home`。
- 黑盒测试验证登录、套餐订阅、设备管理等核心场景，确保常见无效输入均有提示。
- 操作日志与消息通知同步记录用户行为，满足审计与通知需求。

## 实验总结
1. **测试方法结合**：白盒测试帮助定位隐藏逻辑缺陷，黑盒测试覆盖用户视角的实际使用场景，二者结合提升了测试深度与广度。
2. **缺陷修复经验**：系统性地记录缺陷与修复步骤（日志、数据库记录）能有效支撑回归测试与研发协同。
3. **文档重要性**：测试用例、执行结果与实验报告能为后续维护提供依据，并帮助新成员快速上手。
4. **后续建议**：
   - 引入自动化测试工具（如 Jest、JUnit + Jacoco）提升覆盖率。
   - 将黑盒测试用例整理成可复用脚本，支持持续集成环境。
   - 加强安全性测试（SQL 注入、XSS、越权访问）以及性能测试（高并发套餐订购、设备绑定）。

> **说明**：报告中标记“截图要求”的步骤，请在执行实验时根据实际界面和工具输出自行截图并归档，以便提交完整的实验材料。


---

## 附录一：模块说明书

| 模块 | 主要功能 | 关键接口 / 页面 | 备注 |
| ---- | ---- | ---- | ---- |
| **认证模块** | 登录、修改密码、角色校验 | `/login`、`/updatePassword` | 支持管理员、普通用户登录，按角色跳转不同控制台 |
| **管理员后台** | 套餐管理、公告管理、日志审计、用户管理 | `/admin/*` 路由 | 侧边栏：主页、公告、日志、用户管理、套餐管理、个人资料、修改密码 |
| **用户控制台** | 首页通知、套餐订阅、个人资料、账号安全、设备管理、支付记录 | `/user/*` 路由 | 统一布局，展示消息提醒、订阅信息、操作入口 |
| **套餐与计费** | 套餐列表、上下架、手动订阅、模拟支付 | `PackageController`、`PortalPackageController` | 支付成功自动生成订阅、支付、消息、操作日志 |
| **消息通知** | 用户消息中心 | `UserMessageController` | 支持支付成功、套餐到期提醒等消息记录 |
| **日志审计** | 管理员/用户操作日志查询 | `OperationLogController` | 覆盖登录、下单、设备绑定等关键行为 |

> 更多接口与字段详情可参考 `project_overview.md` 以及专项说明文档（`user_management.md`、`package_billing.md`、`notice_management.md`、`log_audit.md`、`user_portal.md`）。

## 附录二：系统结构图

> 请参考以下文字描述绘制结构图并粘贴截图：
> - 前端（Vue3 + Element Plus）  
>   - 管理端页面 `/admin/*`  
>   - 用户端页面 `/user/*`  
> - 后端（Spring Boot 3）  
>   - Controller → Service → Mapper → MySQL  
> - 数据库  
>   - 主要表：`admin`、`sys_user`、`net_package`、`user_package`、`payment_record`、`device_binding`、`notice`、`operation_log`、`user_message`

可使用 draw.io/Visio 等工具绘制三层架构图，并在此处插入系统结构图截图。

## 附录三：项目文件树（主要目录）

```
system/
├─ springboot/
│  ├─ src/main/java/com/example/
│  │  ├─ common/            # 统一响应、跨域配置
│  │  ├─ controller/        # 控制层（Web 接口）
│  │  ├─ entity/            # 实体类（Admin/User/NetPackage/...）
│  │  ├─ exception/         # 自定义异常处理
│  │  ├─ mapper/            # MyBatis Mapper 接口
│  │  └─ service/           # 业务逻辑层
│  └─ src/main/resources/
│     ├─ application.yml
│     └─ mapper/*.xml       # MyBatis XML
│
├─ vue/
│  ├─ src/
│  │  ├─ router/index.js    # 前端路由（/admin、/user、/login）
│  │  ├─ views/
│  │  │  ├─ manager/        # 管理端页面
│  │  │  └─ user/           # 用户端页面（Home/Profile/Security/Devices/Packages/Payments）
│  │  ├─ utils/request.js   # Axios 封装
│  │  └─ assets/            # 静态资源
│  └─ public/index.html
└─ files/                   # 上传文件目录
```

若需要生成完整的文件树，可使用 `tree` 命令或 IDE 插件，将输出粘贴到文档中。

## 附录四：数据库 ER 图

> 请根据下述实体关系绘制 ER 图并插入截图：
> - `admin` (管理员账户)
> - `sys_user` (普通用户)
> - `net_package` (套餐信息) 1 - n → `user_package` (用户订阅)
> - `payment_record` (支付记录) n - 1 ← `sys_user`, n - 1 ← `net_package`
> - `device_binding` (设备绑定) n - 1 ← `sys_user`
> - `notice` (系统公告)
> - `operation_log` (操作日志，记录管理员/用户行为)
> - `user_message` (消息通知)

可使用 PowerDesigner、Navicat、draw.io 等工具依据 `project_overview.md` 的 DDL 绘制 ER 图，并在此处插入最终截图。

## 附录五：核心代码片段

### 1. 统一响应格式（Result.java）

提供统一的 API 响应结构，包含状态码、消息和数据字段。

```java
package com.example.common;

public class Result {
    private String code;
    private String msg;
    private Object data;

    public static Result success() {
        Result result = new Result();
        result.setCode("200");
        result.setMsg("请求成功");
        return result;
    }

    public static Result success(Object data) {
        Result result = success();
        result.setData(data);
        return result;
    }

    public static Result error(String msg) {
        Result result = new Result();
        result.setCode("500");
        result.setMsg(msg);
        return result;
    }
}
```

### 2. 全局异常处理（GlobalExceptionHandler.java）

统一捕获并处理系统异常，将业务异常转换为友好的错误提示返回前端。

```java
@ControllerAdvice(basePackages = "com.example.controller")
public class GlobalExceptionHandler {
    private static final Log log = LogFactory.get();

    @ExceptionHandler(Exception.class)
    @ResponseBody
    public Result error(HttpServletRequest request, Exception e) {
        log.error("异常信息：", e);
        return Result.error();
    }

    @ExceptionHandler(CustomException.class)
    @ResponseBody
    public Result customError(HttpServletRequest request, CustomException e) {
        return Result.error(e.getMsg());
    }
}
```

### 3. 登录接口（WebController.java）

根据角色（ADMIN/USER）调用不同的登录服务，并记录操作日志。

```java
@PostMapping("/login")
public Result login(@RequestBody Account account, HttpServletRequest request) {
    Account ac = null;
    if ("ADMIN".equals(account.getRole())) {
        ac = adminService.login(account);
    } else if ("USER".equals(account.getRole())) {
        ac = userService.login(account, "USER");
    }
    if (ac != null) {
        OperationLog log = new OperationLog();
        log.setUserId(ac.getId());
        log.setRole(ac.getRole());
        log.setAction("LOGIN");
        log.setModule("AUTH");
        log.setDetail("账号登录：" + ac.getUsername());
        log.setResult("SUCCESS");
        log.setIp(getClientIp(request));
        operationLogService.record(log);
    }
    return Result.success(ac);
}
```

### 4. 用户注册（UserService.java）

校验账号唯一性，设置默认角色和状态，并记录创建时间。

```java
public void register(User user) {
    if (CharSequenceUtil.isBlank(user.getUsername()) || 
        CharSequenceUtil.isBlank(user.getPassword())) {
        throw new CustomException("账号或密码不能为空");
    }
    validateUsernameUnique(user.getUsername(), null);
    if (CharSequenceUtil.isBlank(user.getName())) {
        user.setName(user.getUsername());
    }
    user.setRole(USER_ROLE);
    if (ObjectUtil.isNull(user.getStatus())) {
        user.setStatus(1);
    }
    user.setCreateTime(LocalDateTime.now());
    userMapper.insert(user);
}
```

### 5. 用户登录验证（UserService.java）

验证用户存在性、密码正确性和账号状态，登录成功后记录操作日志。

```java
public Account login(Account account, String role) {
    User dbUser = userMapper.selectByUsername(account.getUsername());
    if (ObjectUtil.isNull(dbUser)) {
        throw new CustomException("用户不存在");
    }
    if (!account.getPassword().equals(dbUser.getPassword())) {
        throw new CustomException("账号或密码错误");
    }
    if (dbUser.getStatus() != null && dbUser.getStatus() == 0) {
        throw new CustomException("账号已禁用");
    }
    dbUser.setPassword(null);
    dbUser.setNewPassword(null);
    recordLog(dbUser.getId(), "LOGIN", "AUTH", 
              "用户登录：" + dbUser.getUsername(), "SUCCESS", role);
    return dbUser;
}
```

### 6. 套餐订购（PortalPackageService.java）

使用事务保证数据一致性，创建支付记录、订阅记录，并记录操作日志和发送消息通知。

```java
@Transactional(rollbackFor = Exception.class)
public void createOrder(PackageOrderRequest request) {
    if (request.getUserId() == null || request.getPackageId() == null) {
        throw new CustomException("请选择套餐");
    }
    NetPackage netPackage = detail(request.getPackageId());
    User user = userMapper.selectById(request.getUserId());
    if (user == null) {
        throw new CustomException("用户不存在");
    }
    String payType = CharSequenceUtil.isBlank(request.getPayType()) ? 
                     "WECHAT" : request.getPayType();
    LocalDateTime now = LocalDateTime.now();

    // 支付记录
    PaymentRecord record = new PaymentRecord();
    record.setUserId(user.getId());
    record.setOrderNo(generateOrderNo());
    record.setPackageName(netPackage.getName());
    record.setAmount(netPackage.getPrice() == null ? 
                     BigDecimal.ZERO : netPackage.getPrice());
    record.setPayType(payType);
    record.setStatus("PAID");
    record.setPayTime(now);
    paymentRecordMapper.insert(record);

    // 订阅记录
    UserPackage userPackage = new UserPackage();
    userPackage.setUserId(user.getId());
    userPackage.setPackageId(netPackage.getId());
    userPackage.setPackageName(netPackage.getName());
    userPackage.setBandwidth(netPackage.getBandwidth());
    userPackage.setTrafficLimit(netPackage.getTrafficLimit());
    userPackage.setPrice(netPackage.getPrice());
    userPackage.setStatus("ACTIVE");
    userPackage.setStartTime(now);
    int validDays = netPackage.getValidDays() == null || 
                    netPackage.getValidDays() <= 0 ? 30 : netPackage.getValidDays();
    userPackage.setExpireTime(now.plusDays(validDays));
    userPackage.setRemark("在线下单支付");
    userPackageMapper.insert(userPackage);

    recordLog(user.getId(), "PACKAGE_ORDER", "PACKAGE",
              "用户订购套餐：" + netPackage.getName() + "，支付方式：" + payType, "SUCCESS");
    try {
        userMessageService.addMessage(user.getId(), "支付成功",
                "您已成功订购套餐【" + netPackage.getName() + "】，有效期 " + 
                validDays + " 天。", "PAY");
    } catch (Exception e) {
        // 消息通知失败不影响主流程
    }
}
```

### 7. 设备绑定（DeviceBindingService.java）

校验设备绑定数量上限（最多5台）和MAC地址唯一性，防止重复绑定。

```java
public void bind(DeviceBinding binding) {
    List<DeviceBinding> list = deviceBindingMapper.selectByUserId(binding.getUserId());
    if (list != null && list.size() >= MAX_DEVICES) {
        throw new CustomException("最多绑定" + MAX_DEVICES + "台设备");
    }
    // 重复绑定校验（按 MAC）
    if (list != null) {
        for (DeviceBinding d : list) {
            if (d.getMacAddress() != null && 
                d.getMacAddress().equalsIgnoreCase(binding.getMacAddress())) {
                throw new CustomException("该设备已绑定");
            }
        }
    }
    binding.setStatus("ONLINE");
    binding.setBindTime(LocalDateTime.now());
    deviceBindingMapper.insert(binding);
}
```

### 8. 用户个人中心接口（UserCenterController.java）

提供用户资料查询、更新、密码修改、设备管理等 RESTful 接口。

```java
@RestController
@RequestMapping("/userCenter")
public class UserCenterController {
    @Resource
    private UserService userService;
    @Resource
    private DeviceBindingService deviceBindingService;

    @GetMapping("/profile/{userId}")
    public Result profile(@PathVariable Integer userId) {
        User user = userService.selectById(userId);
        return Result.success(user);
    }

    @PutMapping("/profile/update")
    public Result updateProfile(@RequestBody User user) {
        userService.updateProfile(user);
        return Result.success();
    }

    @PostMapping("/device/bind")
    public Result bind(@RequestBody DeviceBinding binding) {
        deviceBindingService.bind(binding);
        return Result.success();
    }

    @DeleteMapping("/device/unbind/{id}")
    public Result unbind(@PathVariable Integer id) {
        deviceBindingService.unbind(id);
        return Result.success();
    }
}
```

## 附录六：从当前环境到线上部署的完整流程

以下步骤以“单台 Linux 云服务器（4 核 8G，CentOS 7+/Ubuntu 20+）+ MySQL 8.0 + Nginx 反向代理”为示例，便于将本地开发成果上线。

### 1. 准备阶段
- **代码检查**：确认 `main` 分支无未提交的调试代码，执行 `mvn clean test`、`npm run lint`（若配置）确保通过。
- **配置梳理**：在 `application-prod.yml` 中配置生产数据库、Redis（如有）、`fileBaseUrl` 等；前端 `.env.production` 设置 `VITE_BASE_API` 指向后端地址。
- **密钥管理**：从代码库中移除数据库密码等敏感信息，改为环境变量或外部配置。

### 2. 数据库准备
1. 在云 MySQL 创建数据库 `netsystem`，执行 `system/files/project_overview.md` 中提供的建表 SQL，确保字符集统一为 `utf8mb4`。
2. 初始化基础数据：
   - 创建至少一个管理员账号（可在 `admin` 表插入）。
   - 预置套餐、公告等数据以便上线后可直接展示。
3. 配置备份策略：开启自动备份或使用 `mysqldump` 定期备份。

### 3. 后端部署
1. **打包**：在 `system/springboot` 下执行 `mvn clean package -DskipTests`，得到 `springboot-0.0.1-SNAPSHOT.jar`（名称以实际为准）。
2. **上传**：通过 `scp`/`rsync` 将 jar 与 `application-prod.yml` 上传到服务器 `/opt/netsystem/backend`。
3. **JDK 环境**：安装 OpenJDK 21（如 `yum install java-21-openjdk`）。
4. **启动脚本**（示例 `run.sh`）：
   ```bash
   #!/bin/bash
   nohup java -jar -Dspring.profiles.active=prod springboot.jar > app.log 2>&1 &
   ```
   使用 `chmod +x run.sh`，通过 `./run.sh` 启动；可结合 `systemd` 管理服务，配置自动拉起。
5. **日志与监控**：将 `app.log` 输出到 `/var/log/netsystem/`，使用 `journalctl`/`pm2` 等工具监控进程。

### 4. 前端部署
1. **构建**：在 `system/vue` 执行 `npm install`（或 `pnpm install`），然后 `npm run build`，生成 `dist/`。
2. **上传**：将 `dist` 内容上传到服务器 `/opt/netsystem/frontend`.
3. **Nginx 配置**（`/etc/nginx/conf.d/netsystem.conf`）：
   ```nginx
   server {
     listen 80;
     server_name your-domain.com;
     root /opt/netsystem/frontend;
     location / {
       try_files $uri $uri/ /index.html;
     }
     location /api/ {
       proxy_pass http://127.0.0.1:9090/;
       proxy_set_header Host $host;
       proxy_set_header X-Real-IP $remote_addr;
       proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;
     }
   }
   ```
   若后端直接暴露 9090，可将前端环境变量中的 `VITE_BASE_API` 设置为 `/api`，由 Nginx 代理转发。
4. **HTTPS**：使用 `certbot`/`acme.sh` 申请证书，Nginx `listen 443 ssl` 并配置 `ssl_certificate` 等字段，80 端口重定向至 443。

### 5. 文件上传与静态资源
- 若使用本地文件系统（`fileBaseUrl` 指向 `http://server/files/`），需在服务器创建上传目录（如 `/opt/netsystem/upload`），并在 Nginx 中添加：
  ```nginx
  location /files/ {
    alias /opt/netsystem/upload/;
  }
  ```
- 若迁移至对象存储（OSS/OBS），需修改 `FileController` 上传逻辑与配置。

### 6. 安全与运维
- **账号安全**：上线前修改默认管理员密码，开启 HTTPS、禁用数据库外网访问（或通过安全组/IP 白名单）。
- **日志审计**：确认 `operation_log` 表定期归档或清理，可使用定时任务删除 6 个月前数据。
- **备份策略**：数据库每日备份、上传/日志目录每周备份；可使用 `crontab` 调度。
- **监控告警**：对 CPU、内存、磁盘、后端健康检查配置监控；可接入企业微信/钉钉告警。

### 7. 验收与切换
- **预发布检查**：在测试环境执行回归测试，覆盖登录、套餐订购、设备绑定、消息通知等核心流程。
- **上线窗口**：选择低峰时段，执行部署脚本；观察应用日志、Nginx 访问日志，确认无异常后对外公布。
- **回滚方案**：保留上一版本 jar 与前端 dist，若出现重大问题立即回滚。

> 建议将上述步骤整理成标准化 SOP，并在 Git 仓库中维护 `DEPLOYMENT.md`，方便团队协作与交接。

## 附录七：真实支付功能接入指南

当前系统使用“模拟支付”以满足流程验证。若要上线真实支付（微信/支付宝），可参考以下步骤进行改造：

### 1. 业务与资质准备
- **选择支付渠道**：常见为微信支付服务商、支付宝开放平台，可同时接入以满足更多用户。
- **申请商户号**：企业需准备营业执照、开户许可证、法人/经办人身份证等材料，在微信商户平台、支付宝开放平台注册并通过审核。
- **获取密钥证书**：
  - 微信：下载 `APIv3 Key`、平台证书（`apiclient_cert.pem`、`apiclient_key.pem`）。
  - 支付宝：生成应用私钥、上传公钥，获取 `app_id`、支付宝公钥。

### 2. 系统架构调整
1. **后端增加支付网关模块**（建议新建 `payment` 包）：
   - 统一定义支付请求、订单号生成、回调处理等接口。
   - 根据渠道实现 `WeChatPayService` / `AlipayService`，调用官方 SDK 或 HTTPS API。
2. **数据库扩展**：
   - 在 `payment_record` 中新增字段：`transaction_id`（渠道订单号）、`pay_channel`、`notify_status`、`refund_status`、`extra_info`。
   - 如需分账/退款，增加 `refund_record` 表。
3. **配置与密钥管理**：
   - 在 `application-prod.yml` 中新增支付配置：
     ```yaml
     pay:
       wechat:
         mchId: xxx
         appId: xxx
         apiV3Key: xxx
         privateKeyPath: classpath:certs/apiclient_key.pem
         serialNo: xxx
         notifyUrl: https://your-domain.com/pay/wechat/notify
       alipay:
         appId: xxx
         privateKey: |
           -----BEGIN PRIVATE KEY-----
           ...
           -----END PRIVATE KEY-----
         alipayPublicKey: xxx
         notifyUrl: https://your-domain.com/pay/alipay/notify
     ```
   - 密钥文件不要提交到代码仓库，可通过环境变量/密钥管理服务注入。

### 3. 付款流程改造
1. **前端**：
   - 用户点击“立即购买”后，调用后端 `/portal/package/order` 获取预支付信息（例如微信 `prepay_id`、支付宝 `orderStr`）。
   - 前端根据返回的渠道参数调起对应 SDK：
     - 微信 JSAPI：`WeixinJSBridge.invoke('getBrandWCPayRequest', {...})`
     - H5/APP：跳转支付 URL 或调用移动端 SDK。
   - 支付完成后监听结果（成功/取消/失败），更新界面或提示用户进入“订单中心”查看状态。
2. **后端**（以微信 JSAPI 为例）：
   - 接口校验用户与套餐合法性 → 调用微信 “统一下单”：
     ```java
     TransactionsJsapiRequest request = new TransactionsJsapiRequest();
     request.setAppid(appId);
     request.setMchid(mchId);
     request.setDescription(pkg.getName());
     request.setOutTradeNo(orderNo);
     request.setNotifyUrl(notifyUrl);
     request.setAmount(new Amount().setTotal(amountFen));
     request.setPayer(new Payer().setOpenid(userOpenId));
     TransactionsJsapiResponse response = wechatPayService.transactionsJsapi(request);
     ```
   - 将 `prepay_id` 返回给前端：
     ```java
     Map<String, String> payParams = jsapiService.buildPayParams(response.getPrepayId());
     return Result.success(payParams);
     ```
   - 记录订单状态为 `UNPAID`，等待异步通知。

### 4. 异步通知（Notify）处理
1. 微信/支付宝会在支付成功后回调商户设置的 `notifyUrl`。
2. 后端需要：
   - 验签（微信使用平台证书解密通知体，支付宝使用公钥验签）。
   - 校验金额、订单号、商户号，防止伪造请求。
   - 更新 `payment_record`、`user_package` 状态，写入操作日志。
   - 返回规定格式（如微信需返回 `{"code":"SUCCESS","message":"成功"}`）确认通知成功。
3. 对于通知失败的情况，平台会多次重试，需确保接口幂等：使用订单号+支付渠道作为唯一键，重复通知不重复记账。

### 5. 主动查询与轮询
- 若通知长时间未到，可在后台提供“补单”脚本，调用微信/支付宝“订单查询”接口核对状态，避免订单丢失。
- 定时任务（如每 10 分钟）检查 `UNPAID` 且创建时间超过 15 分钟的订单，自动置为超时关单。

### 6. 退款/撤销（可选）
- 提供后台退款接口 → 调用渠道退款 API → 更新 `refund_record`、`payment_record` 状态。
- 退款同样需要异步通知和幂等处理。

### 7. 安全与合规
- **HTTPS**：所有支付相关接口必须在 HTTPS 下访问。
- **风控**：记录操作日志、限制同一用户短时间内的支付次数、防刷单。
- **合规**：遵循支付平台的《商户服务协议》《支付结算规范》，按要求展示商户信息。
- **监控告警**：对支付成功率、通知失败率设置阈值，异常时及时告警。

### 8. 开发调试建议
- 微信/支付宝均提供“沙箱环境”，先在沙箱中完成接口联调、签名验签，确认无误后切换生产。
- 建议抽象统一的 `PaymentService` 接口，方便未来扩展更多渠道或更换支付服务商。

通过以上步骤即可将模拟支付替换为真实支付。上线前务必在测试环境完成全链路联调，并准备详尽的监控与回滚方案。 
