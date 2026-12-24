# 游戏社区交流系统

一个面向玩家交流的 JavaEE系统：分享攻略、寻找队友、评论互动、积分兑换个性装扮，并由管理员完成帖子审核与评论举报复核。

> 技术栈为 **JDK 11 + Tomcat 9 + Maven 3.8.8 + MySQL 8.0**，采用 **Servlet / JSP / JSTL / JDBC** 实现标准 MVC 分层。源码与依赖全部使用 Java EE 的 `javax.*` 命名空间。

> 课程设计提交的 Word 文档清单见 [docs/提交文件清单.docx](docs/提交文件清单.docx)；需求、设计、测试文档分别放在 `docs/需求`、`docs/设计`、`docs/测试` 下。AI 使用记录见 [AI_LOG.md](AI_LOG.md)。

## 目录

- [项目简介](#项目简介)
- [功能清单](#功能清单)
- [技术栈与约束](#技术栈与约束)
- [架构设计](#架构设计)
- [数据库设计](#数据库设计)
- [安全设计与关键实现](#安全设计与关键实现)
- [AI 工具使用声明](#ai-工具使用声明)
- [演示账号](#演示账号)
- [从零开始部署运行](#从零开始部署运行)
- [验收与测试](#验收与测试)
- [目录结构](#目录结构)
- [配置项](#配置项)
- [设计边界与注意事项](#设计边界与注意事项)

## 项目简介

系统全称为**游戏社区交流系统**。系统支持普通用户与管理员两类身份：

- **普通用户**：注册/登录/注销、修改资料与头像、重置密码、浏览/搜索帖子、发布带图帖子、编辑/删除自己的帖子、点赞/收藏、评论与楼中楼回复、评论点赞/举报、每日签到、积分流水、积分商城兑换、订单记录、佩戴称号与勋章、关注其他玩家、查看系统/互动通知。
- **管理员**：拥有普通用户的全部功能权限，额外拥有帖子审核、评论举报复核（扣积分 / 封禁评论权限 / 反馈未发现不良言行）、普通用户账号管理（停用/恢复、封禁/解除评论权限）以及平台系统通知群发/定向发送权限。

系统内置 6 个帖子分类、21 个演示标签、8 件虚拟装扮（称号/勋章）、7 个演示账号、9 篇不同状态的演示帖子和 81 条积分流水演示数据。

## 功能清单

| 模块 | 已实现功能 |
| --- | --- |
| 用户中心 | 账号注册；用户名/邮箱登录；注销；修改昵称、邮箱、个人简介；上传/更换头像；重置密码（校验当前密码）；公开个人主页；关注/取消关注 |
| 权限管控 | 普通用户与管理员两种角色；`ADMIN` 专属审核/用户管理/平台通知权限；服务端 `AdminGuardFilter` + 业务层二次角色校验；每个请求从数据库刷新用户状态与角色 |
| 社区帖子 | 发布（标题、正文、分类、标签、最多 6 张图片）；编辑/删除自己的帖子；待审核 -> 通过/驳回；列表分页；标题/正文/标签关键词搜索；分类筛选；最新/热门排序；详情查看；点赞/取消点赞/再次点赞；收藏/取消收藏；我的帖子与我的收藏 |
| 评论互动 | 评论无需预先审核，可自由发表；顶层评论与楼中楼回复（`root_id` + `parent_id` + `reply_to_user_id`）；回复对象展示；“回复 @用户”；评论点赞/取消；举报评论（原因 + 补充说明，同一用户同一评论只能举报一次）；评论分页 |
| 积分体系 | 首次登录成功 100 积分；每日签到 10 积分；发帖 5 积分（每日上限 5 次）；首次点赞他人 1 积分（每日上限 30 次）；帖子首次被他人点赞 2 积分（每日上限 30 次）；每笔变动记录积分流水和变动后余额；幂等键防重复发放 |
| 积分商城 | 商品列表与称号/勋章筛选；积分兑换（库存、余额、重复拥有校验）；订单号与价格/商品快照；兑换订单分页；已拥有状态与库存展示；“我的装扮”佩戴/启用、卸下与实时预览 |
| 通知模块 | 平台系统通知（管理员群发/定向）与互动通知（帖子被点赞、收到评论、评论被回复、新粉丝、帖子审核通过/驳回、举报处理结果）两大类；未读数、分类筛选、只看未读、全部已读、点击自动已读并跳转 |
| 审核模块 | 待审核帖子队列；通过并公开（通知作者）；驳回（必须填写原因并通知作者）；帖子编辑后重新进入审核；待处理举报按评论聚合；三种处置：扣积分并移除评论、封禁评论权限并移除评论、未发现不良言行（保持展示并反馈）；完整审核日志 |
| 账号管理 | 普通用户列表、关键词/状态筛选；停用账号（立即使会话失效）；恢复账号；封禁/解除评论权限；管理员账号不能被此处操作；操作日志与系统通知 |

### 积分规则

积分规则保存在 `points_rules` 表，由 `PointsService` 按规则编码统一发分；规则关闭后不再发放。

| 规则编码 | 名称 | 单次积分 | 每日上限 | 说明 |
| --- | --- | ---: | ---: | --- |
| `REGISTER_LOGIN` | 首次登录奖励 | +100 | — | 新用户首次登录成功发放一次；幂等键 `REGISTER_LOGIN:{userId}` |
| `DAILY_CHECKIN` | 每日签到 | +10 | 1 次 | 按自然日签到一次；`daily_checkins` 唯一键 + 积分幂等键双重保证 |
| `PUBLISH_POST` | 发布帖子 | +5 | 5 次 | 发帖进入待审核时发放；编辑/删除不重复发分、不扣回 |
| `LIKE_POST` | 点赞他人 | +1 | 30 次 | 对同一帖子仅首次点赞发分；取消后再点赞不重复发分 |
| `POST_LIKED` | 帖子被点赞 | +2 | 30 次 | 对同一“作者-帖子-点赞人”仅发一次 |
| `MALL_REDEEM` | 积分商城兑换 | 按商品价格扣减 | — | 生成订单号，幂等键 `MALL_REDEEM:{orderNo}` |
| `REPORT_PENALTY` | 违规扣分 | 管理员设定 1-100 | — | 余额不足时扣至 0；幂等键 `REPORT_PENALTY:COMMENT:{commentId}` |

> 评论和评论点赞不发放积分；被举报并判定违规后才会扣分/禁评。取消点赞不会扣回已发积分，避免反复刷分。

## 技术栈与约束

| 项目 | 版本/说明 |
| --- | --- |
| JDK | 11（Maven `release=11`） |
| Web 容器 | Apache Tomcat 9.0.124（Servlet 4.0 / JSP 2.3 |
| 构建工具 | Apache Maven 3.8.8 |
| 数据库 | MySQL 8.0（验收版本 8.0.13，InnoDB，`utf8mb4_unicode_ci`） |
| 数据访问 | 原生 JDBC + 自研轻量 `Database` / `Jdbc` 模板，无 ORM |
| 视图层 | JSP + JSTL 1.2（`javax.servlet.jsp.jstl.*`）+ 自定义 EL 函数，JSP 全部位于 `/WEB-INF/views` 下不可直接访问 |
| 前端 | 原生 HTML5 / CSS3 / JavaScript（无 jQuery、无外部 CDN，离线可运行）；演示配图为项目内 SVG |
| 密码 | `PBKDF2WithHmacSHA256`，120000 次迭代，16 字节随机盐，恒定时间比较 |
| 依赖 | `javax.servlet:javax.servlet-api:4.0.1 (provided)`、`javax.servlet:jstl:1.2`、`com.mysql:mysql-connector-j:8.0.33`、JUnit Jupiter 5.10.2（test） |

> 依赖和源码只使用 `javax.*` API；WAR 的 `WEB-INF/lib` 中只有 `jstl-1.2.jar`、`mysql-connector-j-8.0.33.jar` 及其传递依赖 `protobuf-java-3.21.9.jar`，没有引入任何其他 Servlet/JSP 命名空间。

## 架构设计

标准 MVC 分层，Controller 只做参数读取、校验转发与重定向；业务规则集中在 Service；DAO 只负责 SQL 和行映射；JSP 只做展示。

```mermaid
flowchart LR
    B[Browser / 浏览器] -->|HTTP| F[AppContextFilter<br/>UTF-8 · 会话 · CSRF · Flash · 登录态刷新]
    F --> G{AdminGuardFilter<br/>/admin/*}
    G --> C[Controller / Servlet 层<br/>Home, Post, Comment, User, Mall, Notification, Admin...]
    C --> S[Service 层<br/>User / Post / Comment / Points / Mall / Notification / Moderation]
    S --> D[DAO 层<br/>UserDao · PostDao · CommentDao · ProductDao · PointsDao · NotificationDao · ModerationDao]
    D -->|JDBC PreparedStatement| M[(MySQL 8.0<br/>game_share · 20 张表)]
    C -->|forward| V[JSP / JSTL 视图<br/>/WEB-INF/views/**]
    C -->|multipart 上传| U[StorageService<br/>外部上传目录]
    U -->|UploadServlet /uploads/*| B
```

### 分层职责

| 包 | 职责 |
| --- | --- |
| `com.gameshare.entity` | 实体与页面模型：`User`、`Post`、`Comment`、`CommentView`、`Product`、`UserDecoration`、`MallOrder`、`PointsLedger`、`Notification`、`CommentReport`、`ReportedCommentView`、`ModerationLog`、`DashboardStats`、`Page<T>` 等 |
| `com.gameshare.dao` | 7 个 DAO，全部使用 `PreparedStatement` 参数绑定；提供行锁查询（`FOR UPDATE`）与原子计数更新 |
| `com.gameshare.service` | 7 个 Service：用户、帖子、评论、积分、商城、通知、审核；以及文件存储 `StorageService` |
| `com.gameshare.web` | 25 个 Servlet 控制器、2 个 Filter、1 个启动检查 Listener、`BaseServlet` 基类 |
| `com.gameshare.util` | 数据库与事务、密码、校验、CSRF、Web 参数与安全回跳、JSP EL 函数等 |
| `/WEB-INF/views` | 21 个 JSP 页面 + 5 个公共 JSPF 片段（header/footer/post-card/comment-item/pagination） |

### 请求处理链路

1. `AppContextFilter` 设置 UTF-8、HTTP 安全响应头、创建/读取会话、生成 CSRF Token、读取登录用户（每次从数据库刷新角色、状态、`token_version` 和已佩戴装扮）。
2. 对 POST/PUT/PATCH/DELETE 校验 CSRF；`multipart/form-data` 的发帖、编辑、资料页三个入口由对应 Servlet 解析后再次校验，避免绕过。
3. `/admin/*` 经过 `AdminGuardFilter`；未登录或非管理员返回 403 自定义错误页。业务层 `ModerationService` 仍会再次确认操作者角色。
4. Servlet 调用 Service；Service 中需要原子性的写操作统一在 `Database.tx(...)` 事务里完成。
5. 成功后使用 Post/Redirect/Get（PRG）重定向并写入会话级 Flash；失败时重定向回原列表或转发回原表单并保留已填写内容。
6. JSP 只从 request 属性读取数据，所有用户输入输出使用 `<c:out>` 或 `fn:escapeXml`。

### 事务与并发要点

- 积分发放、签到、商城兑换、审核处置都在事务中执行；积分变动先 `SELECT ... FOR UPDATE` 锁定用户行，再更新余额和插入流水，保证 `users.points = 最后一条流水.balance_after`。
- 发帖/评论/点赞/收藏在事务中更新帖子的冗余计数，并用 `GREATEST(..., 0)` 防止计数为负。
- 帖子审核、举报处理、账号管理都有行锁和状态检查，重复点击/并发处理会提示“已处理，请刷新”。
- 账号停用与密码重置会自增 `users.token_version`；过滤器在下一请求发现会话版本不一致时立即注销旧会话。

## 数据库设计

完整的 ER 图、20 张表的字段字典、枚举、索引、事务与幂等设计见：

➡ **[docs/database-design.md](docs/database-design.md)**

可直接执行的脚本：

- [sql/schema.sql](sql/schema.sql)：重建 `game_share` 数据库与 20 张表（含外键、唯一键、索引、注释），执行前会 `DROP DATABASE IF EXISTS game_share`。
- [sql/seed.sql](sql/seed.sql)：演示数据，由 [scripts/generate_seed.py](scripts/generate_seed.py) 生成；其中演示用户密码摘要、积分余额、订单、积分流水、通知均保持一致。
- 一键重置（PowerShell）：`powershell -ExecutionPolicy Bypass -File scripts\init-db.ps1`

数据库默认连接配置在 [src/main/resources/db.properties](src/main/resources/db.properties)（`root / 123456`，库 `game_share`），可用环境变量或 JVM 参数覆盖。

## 安全设计与关键实现

| 风险 | 措施 |
| --- | --- |
| 密码泄露 | PBKDF2-HMAC-SHA256 120000 次迭代 + 每用户随机盐；不存储明文；恒定时间比较；演示数据也只存摘要 |
| 会话固定 | 登录成功后 `invalidate()` 旧会话并新建会话；Cookie `HttpOnly`，仅使用 Cookie 跟踪会话 |
| 会话失效 | 停用账号、重置密码时 `token_version` 自增；过滤器每请求校验状态与版本；被停用用户的现有会话立即失效 |
| CSRF | 每个会话一个随机 24 字节 token；所有写表单包含 `_csrf`；过滤器校验 URL-encoded 请求，三个 multipart 入口在 Servlet 解析后校验 |
| 越权 | `/admin/*` 过滤器隔离；帖子编辑/删除校验所有者；管理普通用户账号时拒绝管理员账号；点赞/收藏/回复/举报都做服务端状态校验 |
| SQL 注入 | 所有 SQL 使用 `PreparedStatement` + 参数绑定；排序只接受固定白名单值；LIKE 关键词转义 `%`、`_`、`\\` |
| XSS | JSP 输出用户内容统一 `<c:out>` / `fn:escapeXml`；帖子正文按纯文本渲染并保留换行；上传不接收 SVG/HTML |
| 恶意文件 | 仅接收 JPG/PNG/GIF/WEBP，读取文件头魔数判定类型；随机 UUID 文件名；最大 5MB/张（头像 2MB）；保存到 Web 应用外部目录；`UploadServlet` 只读取上传根目录内常规文件并防路径穿越 |
| 开放重定向 | 登录 `next` 与写操作 `returnUrl` 只接受本站 contextPath 下的相对路径；通知链接仅允许 `/` 开头站内相对地址 |
| 重复提交/刷分 | 积分流水 `idempotency_key` 唯一键；点赞记录 `active` 保留历史；签到唯一键；管理员处置对评论加行锁并检查待处理举报；所有关键表单操作有确认提示（JS 增强） |


## AI 工具使用声明

开发过程中使用了 DeepSeek Harness（AI 编程助手）辅助需求整理、代码初稿、测试脚本和文档起草。所有代码、数据库脚本、文档和测试结果都由本人核对，并经过实际运行验证。完整的 AI 协作记录见 [AI_LOG.md](AI_LOG.md)。

## 从零开始部署运行

这一节面向一台还没有安装任何项目环境的电脑（Windows 10/11、Linux 或 macOS）。按下面顺序操作即可，不需要提前准备其他本地配置文件。如果某一项已经装好，可以直接跳到对应步骤。

### 1. 安装软件并配置环境变量

| 软件 | 版本要求 | 说明 |
| --- | --- | --- |
| JDK | 11 | 安装 OpenJDK 11 或 Oracle JDK 11，例如 Adoptium Temurin 11。 |
| Maven | 3.8.8 | 解压 apache-maven-3.8.8 的 zip / tar.gz，把解压后的 `bin` 目录加入 PATH。 |
| Tomcat | 9.x | 解压 Apache Tomcat 9 的 zip / tar.gz 到纯英文目录。必须用 Tomcat 9，不能用 Tomcat 10/11。 |
| MySQL | 8.0 | 安装 MySQL Community Server 8.0 和命令行客户端 mysql，启动服务并记住 root 密码。 |
| Git | 较新版本 | 用于 clone 仓库；也可以直接在 GitHub 页面下载 ZIP。 |
| Python 3 | 3.8 或以上（可选） | 只有运行端到端测试脚本时才需要，脚本只用标准库。 |

官方下载页面（任选镜像/安装包）：
- JDK 11：<https://adoptium.net/temurin/releases/?version=11>
- Maven 3.8.8：<https://archive.apache.org/dist/maven/maven-3/3.8.8/binaries/>
- Tomcat 9：<https://tomcat.apache.org/download-90.cgi>
- MySQL 8.0：<https://dev.mysql.com/downloads/mysql/8.0.html>
- Git：<https://git-scm.com/downloads>

安装时记下 JDK、Maven、Tomcat 的实际目录。下面的 `D:\dev\...` 和 `$HOME/dev/...` 只是示例，请换成你自己的安装路径。在**当前终端**设置环境变量：

**Windows（PowerShell）：**

```powershell
$env:JAVA_HOME = "D:\dev\jdk-11"
$env:Path = "$env:JAVA_HOME\bin;D:\dev\apache-maven-3.8.8\bin;$env:Path"
$env:CATALINA_HOME = "D:\dev\apache-tomcat-9.0.124"
```

**Linux / macOS（bash 或 zsh）：**

```bash
export JAVA_HOME="$HOME/dev/jdk-11"
export PATH="$JAVA_HOME/bin:$HOME/dev/apache-maven-3.8.8/bin:$PATH"
export CATALINA_HOME="$HOME/dev/apache-tomcat-9.0.124"
```

> 上面的设置只在当前终端有效，后面启动 Tomcat 也要在这个终端里进行。想永久生效，Windows 可在“系统属性 → 环境变量”中设置 `JAVA_HOME` 并编辑 `Path`，Linux/macOS 可写入 `~/.bashrc` 或 `~/.zshrc`。Windows 如果找不到 `mysql` 命令，把 MySQL 的 `bin` 目录（例如 `C:\Program Files\MySQL\MySQL Server 8.0\bin`）也加入 `Path`。

检查是否配置正确（Windows/Linux/macOS 通用）：

```text
java -version
mvn -version
mysql --version
```

应看到 Java 11、Apache Maven 3.8.8、MySQL 8.0 的版本信息。

### 2. 获取项目源码

```text
git clone https://github.com/FailingorNO/javaee-cd-2026-24110741032-lizhangjian.git
cd javaee-cd-2026-24110741032-lizhangjian
```

没有 Git 时，打开 <https://github.com/FailingorNO/javaee-cd-2026-24110741032-lizhangjian>，点 Code → Download ZIP，解压后进入项目目录。后面的命令都在项目根目录执行。

### 3. 初始化数据库

确保 MySQL 服务已启动。`sql/schema.sql` 会创建 `game_share` 数据库和 20 张表（如果已有同名库会重建，里面的原数据会清空），`sql/seed.sql` 导入演示数据。在项目根目录执行（Windows PowerShell、Linux、macOS 都适用）：

```text
mysql --default-character-set=utf8mb4 -u root -p -e "source sql/schema.sql"
mysql --default-character-set=utf8mb4 -u root -p -e "source sql/seed.sql"
```

按提示输入 MySQL root 密码即可。如果使用 cmd 或 bash，也可以写成 `mysql -u root -p < sql/schema.sql`；PowerShell 不支持 `<`，请使用上面的 `-e "source ..."` 写法。
项目里的 `scripts/init-db.ps1` 只是 Windows 下的快捷脚本，默认寻找 MySQL 安装路径和 root/123456，不是必须的；如果使用它，可以传参数，例如 `powershell -File scripts\init-db.ps1 -Mysql "C:\Program Files\MySQL\MySQL Server 8.0\bin\mysql.exe" -DbPassword "你的密码"`。

### 4. 配置数据库连接和上传目录

程序默认读取 `src/main/resources/db.properties`（默认连接 `127.0.0.1:3306/game_share`，用户 `root`，密码 `123456`）。新电脑的 MySQL 密码一般不同，**推荐不改源码，启动前用环境变量覆盖**；环境变量只对同一个终端里启动的 Tomcat 生效。

**Windows（PowerShell）：**

```powershell
$env:GAMESHARE_DB_URL = "jdbc:mysql://127.0.0.1:3306/game_share?useUnicode=true&characterEncoding=UTF-8&useSSL=false&allowPublicKeyRetrieval=true&serverTimezone=Asia/Shanghai"
$env:GAMESHARE_DB_USERNAME = "root"
$env:GAMESHARE_DB_PASSWORD = "你的MySQL密码"
$env:GAMESHARE_UPLOAD_DIR = "D:\gameshare\uploads"
New-Item -ItemType Directory -Force $env:GAMESHARE_UPLOAD_DIR | Out-Null
```

**Linux / macOS：**

```bash
export GAMESHARE_DB_URL="jdbc:mysql://127.0.0.1:3306/game_share?useUnicode=true&characterEncoding=UTF-8&useSSL=false&allowPublicKeyRetrieval=true&serverTimezone=Asia/Shanghai"
export GAMESHARE_DB_USERNAME="root"
export GAMESHARE_DB_PASSWORD="你的MySQL密码"
export GAMESHARE_UPLOAD_DIR="$HOME/gameshare/uploads"
mkdir -p "$GAMESHARE_UPLOAD_DIR"
```

如果 MySQL 不在本机 3306 端口，请修改 URL 里的地址和端口。也可以直接编辑 `db.properties` 的 `jdbc.url`、`jdbc.username`、`jdbc.password`；环境变量或 `-D` JVM 参数的优先级高于配置文件。上传目录要保证启动 Tomcat 的用户有写权限；不设置时默认为 `${catalina.base}/gameshare-uploads`。

### 5. 构建项目

在项目根目录执行（Windows / Linux / macOS 相同）：

```text
mvn clean package -DskipTests
```

第一次构建需要联网，Maven 会自动下载依赖。如果依赖已经在本地 Maven 缓存里，可以加 `-o` 离线构建：`mvn -o clean package -DskipTests`；也可以用 `mvn test` 运行单元测试。
成功后产物为 `target/GameShareSystem.war`。如果提示找不到 `JAVA_HOME`，请回到第 1 步重新设置 JDK 11。

### 6. 部署并启动 Tomcat

先停止正在运行的 Tomcat（如果还没有启动则跳过），把生成的 WAR 复制到 Tomcat 的 `webapps` 目录：

**Windows（PowerShell）：**

```powershell
Copy-Item target\GameShareSystem.war "$env:CATALINA_HOME\webapps\GameShareSystem.war"
& "$env:CATALINA_HOME\bin\catalina.bat" run
```

**Linux / macOS：**

```bash
cp target/GameShareSystem.war "$CATALINA_HOME/webapps/GameShareSystem.war"
chmod +x "$CATALINA_HOME"/bin/*.sh
"$CATALINA_HOME/bin/catalina.sh" run
```

> 启动前请确认第 4 步的数据库和上传目录环境变量仍在同一个终端里。`run` 会在当前窗口显示启动日志，按 `Ctrl+C` 可停止；也可以改用 `startup.bat` / `startup.sh` 后台启动。
>
> 本项目使用 Tomcat 9 部署 WAR，没有配置 `tomcat7-maven-plugin`，**不要执行 `mvn tomcat7:run`**。

### 7. 打开系统

看到日志里出现 `GameShare 启动成功` 或 `Server startup in` 后，用浏览器访问：

<http://localhost:8080/GameShareSystem/>

（如果修改过 `$CATALINA_HOME/conf/server.xml` 的端口，请把 8080 换成新端口。）
演示账号：管理员 `admin / Admin@123456`，普通用户 `linxiaoyu / User@123456`；更多账号见[演示账号](#演示账号)。

### 8. 验证部署（可选）

- 首页能打开并显示“星游社”和帖子列表，说明部署成功。
- 复跑端到端测试前先按第 3 步重置演示数据库（脚本会注册测试用户、修改积分和帖子），运行完建议再重置一次。Linux/macOS 执行 `python3 scripts/e2e_test.py`，Windows 执行 `python scripts\e2e_test.py`；默认地址为 `http://127.0.0.1:8080/GameShareSystem`，也可以把地址作为参数传入。
- 只验证发帖积分每日上限可执行 `python3 scripts/verify_publish_limit.py`（Windows 用 `python`）；结果应为前 5 次发帖各 +5 分，第 6 次不加分。
- 有网络的电脑可以直接执行 `mvn test` 运行 8 项单元测试。

### 9. 常见问题

- **`java -version`、`mvn -version` 或 `mysql --version` 找不到命令**：检查第 1 步的 `JAVA_HOME`/`Path` 是否设置正确，设置后重新打开终端；Windows 的 mysql 需要把 MySQL `bin` 目录加入 `Path`。
- **数据库连接失败或 Access denied**：确认 MySQL 服务已启动、第 3 步导入成功、第 4 步密码和用户名正确，并且设置环境变量的终端与启动 Tomcat 的终端是同一个。
- **8080 端口被占用**：编辑 `$CATALINA_HOME/conf/server.xml`，把 `Connector` 的 `port="8080"` 改成其他空闲端口后重启，并访问新端口。
- **能打开页面但无法上传图片**：检查 `GAMESHARE_UPLOAD_DIR` 目录存在且 Tomcat 用户有写权限；不要使用 `C:\Program Files` 等需要管理员权限的目录作为上传目录。
- **不要使用 Tomcat 10 或 11**：本项目是 `javax.*` 的 Servlet 4.0 项目，Tomcat 9 才对应这个命名空间。

## 验收与测试

### 端到端验收脚本

[scripts/e2e_test.py](scripts/e2e_test.py) 使用 Python 3 标准库（`urllib` + CookieJar，无需安装第三方包）通过真实 HTTP 请求完成 15 组、**217 项断言**，覆盖：

1. 匿名访问、首页/搜索/分类/详情/权限隔离/CSRF 伪造；
2. 注册、错误密码、首次登录奖励、重复登录不重复发分、注销；
3. 每日签到、流水、重复签到幂等；
4. 带图发帖、待审核对匿名用户隐藏、管理员驳回原因校验、驳回、作者查看原因与通知、编辑重提、保留配图、审核通过、首页公开；
5. 点赞 +1、作者被点赞 +2、取消不扣回、重新点赞不重复发分、收藏；
6. 顶层评论、楼中楼回复与 @ 对象、评论点赞、回复通知；
7. 举报评论、重复举报拦截、后台聚合多条举报、未发现不良言行反馈、评论保持展示；
8. 管理员扣积分并移除评论、流水与通知、封禁评论权限、服务端拦截被禁评用户的评论请求、解除封禁与通知；
9. 积分商城兑换、订单记录、个人装扮佩戴与实时预览、重复兑换拦截、积分不足拦截；
10. 修改昵称/简介/头像、头像访问、重置密码、其他设备旧会话立即失效、旧密码失效；
11. 关注/取消关注、新粉丝通知、收藏保持、全部已读与未读筛选；
12. 定向和全体平台系统通知、点击通知自动已读；
13. 普通用户账号停用、现有会话失效、禁止再次登录、恢复账号、管理员账号不可被管理；
14. 删除自己的帖子（软删除）、已删除帖子不出现在审核队列、不能删除他人帖子、普通用户直接构造后台审核请求被 403；
15. 最终公开主页一致性抽查。

运行方式（会注册测试用户并修改数据，**请只对测试数据库或演示库执行**）：

Linux/macOS：

```bash
# 运行前按“从零开始部署运行”第 3 步重置演示库
python3 scripts/e2e_test.py
```

Windows：

```powershell
# 运行前按“从零开始部署运行”第 3 步重置演示库
python scripts\e2e_test.py
```

验收实测结果（2026-12-21）：`全部 217 项端到端断言通过。`；验证环境：JDK 11.0.33 + Tomcat 9.0.124 + MySQL 8.0.13，上下文路径 `/GameShareSystem`。最终验收日志保存在 [docs/verification/e2e-test.txt](docs/verification/e2e-test.txt)，构建与单元测试日志见 [docs/verification/build.txt](docs/verification/build.txt)、[docs/verification/unit-tests.txt](docs/verification/unit-tests.txt)。

### 评审反馈核对（2026-12-24）

- **发帖积分每日上限 5 次已实现**：`points_rules` 的 `PUBLISH_POST` 行 `daily_limit=5`；`PointsService.grant(...)` 在发放前用 `countAwardsToday(...)` 判断当日已发次数（达到上限返回 0）；`PostService.createPost(...)` 同在事务内调用。已补充真实 HTTP 实测：新用户前 5 次发帖各 +5，第 6 次仍可发帖但不再加分，积分保持 125，当天 `PUBLISH_POST` 流水为 5 条。记录见 [docs/verification/review-check.txt](docs/verification/review-check.txt)，可复跑脚本为 [scripts/verify_publish_limit.py](scripts/verify_publish_limit.py)。
- **`moderation_logs` 表并未缺失**：`sql/schema.sql` 中存在 `CREATE TABLE moderation_logs`（`admin_id`、`target_type`、`target_id`、`action`、`detail`、`created_at` 等），由 `ModerationDao` 写入和查询。记录见同一个核对文件。
- 评审提到的类名 `PointService` 实际为 `PointsService`；架构决策记录 ADR-02 已说明选择原生 JDBC 的原因；[AI_LOG.md](AI_LOG.md) 已在仓库根目录并补充了本次复查记录。

## 目录结构

```text
GameShareSystem/
├─ pom.xml                         Maven WAR 工程配置
├─ README.md
├─ AI_LOG.md                       AI 使用记录（开发与复查）
├─ docs/
│  ├─ 提交文件清单.docx             提交文件清单
│  ├─ 需求/需求规格说明书.docx      简化版需求规格说明书
│  ├─ 设计/                         架构设计说明书、数据库设计说明书、接口清单
│  ├─ 测试/                         测试用例集、测试报告、缺陷登记与回归记录
│  ├─ 部署说明.docx、工程总结报告.docx、答辩提纲.docx、AI使用日志.docx
│  ├─ database-design.md           完整数据库设计（ER 图 + 字段字典 + 事务/幂等）
│  └─ verification/                验收日志和 review-check.txt
├─ sql/
│  ├─ schema.sql                   20 张表 DDL（重建 game_share）
│  └─ seed.sql                     演示数据（生成器输出）
├─ scripts/
│  ├─ generate_seed.py             可复现生成演示数据与积分账本
│  ├─ init-db.ps1                  重建数据库并导入演示数据
│  ├─ run-unit-tests.ps1           离线执行 JUnit 断言
│  ├─ smoke_lib.py                 零依赖 HTTP 会话工具
│  ├─ verify_publish_limit.py     发帖积分每日上限补充验证脚本
│  └─ e2e_test.py                  217 项端到端验收脚本
├─ src/main/java/com/gameshare/
│  ├─ entity/                      实体与页面 DTO
│  ├─ dao/                         7 个 JDBC DAO
│  ├─ service/                     7 个业务 Service + StorageService
│  ├─ web/                         Servlet / Filter / Listener
│  └─ util/                        Database、Jdbc、PasswordUtil、Csrf 等
├─ src/main/resources/db.properties
├─ src/main/webapp/
│  ├─ WEB-INF/web.xml              过滤器/会话/错误页/欢迎页配置
│  ├─ WEB-INF/tld/                 EL 函数 TLD
│  ├─ WEB-INF/views/               21 个 JSP + 5 个公共 JSPF 片段
│  ├─ static/css/app.css           完整响应式样式（深色游戏社区主题）
│  ├─ static/js/app.js             原生 JS 交互增强
│  ├─ static/img/seed/*.svg        9 张项目内置演示配图
│  └─ index.jsp                    转发到 /home
├─ src/test/java/com/gameshare/    JUnit 测试 + 离线 TestMain
├─ data/uploads/                   运行后上传的图片（按日期分目录，外部存储）
└─ target/                         Maven 构建产物（GameShareSystem.war 等）
```

## 配置项

| 配置 | 位置/环境变量 | 默认值 |
| --- | --- | --- |
| 数据库 URL | `-Dgameshare.db.url` / `GAMESHARE_DB_URL` / `db.properties` | `jdbc:mysql://127.0.0.1:3306/game_share?...&serverTimezone=Asia/Shanghai` |
| 数据库用户 | `-Dgameshare.db.username` / `GAMESHARE_DB_USERNAME` / `db.properties` | `root` |
| 数据库密码 | `-Dgameshare.db.password` / `GAMESHARE_DB_PASSWORD` / `db.properties` | `123456` |
| JDBC 驱动 | `-Dgameshare.db.driver` / `db.properties` | `com.mysql.cj.jdbc.Driver` |
| 上传根目录 | `-Dgameshare.upload.dir` / `GAMESHARE_UPLOAD_DIR` | `${catalina.base}/gameshare-uploads`，无 catalina.base 时 `~/.gameshare/uploads` |
| 会话超时 | `web.xml` | 30 分钟 |
| 单张图片上限 | 注解 `@MultipartConfig` + `StorageService` | 帖子 5MB，头像 2MB |
| 每帖图片上限 | `PostService.MAX_IMAGES` | 6 张 |
| 积分规则/每日上限 | `points_rules` 表 | 见上文积分规则表 |
| 时间区域 | `Database.getConnection()` 会话时区、连接串、`PointsService.ZONE` | `Asia/Shanghai`（+08:00） |

## 设计边界与注意事项

- **密码重置**：当前为登录后“当前密码 + 新密码”的重置方式（验证当前密码），未接入邮件/短信验证码；这符合“用户可以重置密码”的课程系统范围。
- **积分发帖奖励**：按“发布帖子成功即发 5 分”的规则在进入待审核时发放；编辑、删除或驳回均不追溯扣回；每日 5 次上限防刷。
- **点赞积分幂等**：点赞记录保留 `active` 历史，取消后再点赞不会重复获得 +1/+2；取消点赞也不扣回已发积分。
- **评论发布与审核**：评论无需预先审核；被举报后进入人工复核。判定扣积分/禁评时评论被移除并显示占位；判定未发现不良言行时评论保持展示并反馈给举报人和作者。封禁评论权限不影响浏览、发帖、签到和点赞其他内容。
- **虚拟商品**：兑换立即发放，订单保留商品名称/类型/价格快照，不支持退款；同一用户同一商品不可重复兑换；称号和勋章各同时启用一个。
- **后台范围**：商品、分类、积分规则等基础数据通过 SQL 脚本维护，未实现商品/分类的后台管理界面（需求未要求）；审核日志只追加不删除。
- **文件与隐私**：上传目录不应放在 Web 应用部署目录内；当前实现采用文件头魔数校验图片类型，未做二次转码或病毒扫描，生产部署建议增加图片转码、病毒扫描、对象存储与 CDN。
- **生产安全**：请修改默认数据库密码、启用 HTTPS 并在 `web.xml` 的 Cookie 配置中把 `secure` 设为 `true`；演示账号仅用于课程验收。
- **浏览器兼容**：适配现代 Chromium / Edge / Firefox；`loading="lazy"`、`aspect-ratio`、原生 JS 的 `DataTransfer` 用于图片预览，在很旧的浏览器上会优雅降级（由服务端再次校验数量/大小/格式）。

---

**系统全称**：游戏社区交流系统 · **技术栈**：JDK 11 · Tomcat 9 · Maven 3.8.8 · MySQL 8.0 · Servlet/JSP/JSTL/JDBC · MVC
