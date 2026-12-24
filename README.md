# 校园实验室设备借用管理系统

Java EE 课程设计作品。围绕「实验室设备台账 → 借用申请 → 管理员审核 → 归还确认」这条主线，实现设备与借用两类业务的全流程管理。

- 题目编号：待按抽题记录填写（例：JD-2025-XX）
- 技术栈：Java 17 + Jakarta Servlet 6.0 / JSP 3.1 / JSTL 3.0 + MySQL 8.0 + Druid 连接池 + Apache Commons DbUtils + Maven + Tomcat 11
- 运行环境：JDK 17 及以上、Maven 3.8 及以上、MySQL 8.0、Tomcat 10.1 及以上（本机验证使用 Tomcat 11 + JDK 24）

## 一、功能概览

| 角色 | 功能 |
| --- | --- |
| 学生 | 注册、登录、浏览与筛选设备、提交借用申请、查看我的借用、撤销待审核申请 |
| 管理员 | 登录、设备台账增删改查、按类别/状态/关键词筛选、借用审核（通过/拒绝）、归还确认、借用记录管理 |

状态机：

- 设备状态：`0 空闲` / `1 借出中` / `2 维修中`
- 借用状态：`0 待审核` → `1 已通过` → `4 已归还`；`0 待审核` → `2 已拒绝`；`0 待审核` → `3 已撤销`

业务规则：

1. 仅「空闲」设备可被申请；同一用户对同一设备在待审核或已通过期间不允许重复申请。
2. 借用日期不得早于当天，归还日期不得早于借用日期，单次借用不超过 90 天，用途为必填项。
3. 审核通过后设备自动置为「借出中」，归还确认后设备自动恢复「空闲」。
4. 学生只能撤销自己的、状态为「待审核」的申请；审核类操作仅管理员可执行。
5. 设备增删改、审核操作全部做服务端校验，非法参数不会触发 500。

## 二、数据库初始化

1. 确认 MySQL 已启动，执行建库与初始化脚本：

```bash
mysql -uroot -p < db/lab_borrow.sql
```

2. 修改数据源配置 `src/main/resources/druid.properties` 中的连接地址、用户名与口令（该文件含本地口令，已在 `.gitignore` 中排除，仓库内仅提供 `druid.properties.example` 模板）。

3. 演示账号（初始化脚本内置）：

| 账号 | 口令 | 角色 |
| --- | --- | --- |
| admin | 123456 | 管理员 |
| student | 123456 | 学生 |
| lisi | 123456 | 学生 |

## 三、编译与运行

```bash
# 1. 编译打包
mvn clean package

# 2. 部署到 Tomcat（两种方式任选其一）
#    方式一：把 target/lab-borrow-system.war 复制到 $CATALINA_HOME/webapps/ 后启动 Tomcat
#    方式二：IDEA 中使用 SmartTomcat 插件，Context Path 设为 /lab-borrow-system
```

启动后访问：

```
http://localhost:8080/lab-borrow-system/login
```

其他同学复现时若出现 404，请先确认 Tomcat 版本不低于 10.1（本项目使用 Jakarta 命名空间，Tomcat 9 及以下无法运行）以及 Context Path 是否为 `/lab-borrow-system`。

## 四、目录说明

```
lab-borrow-system/
├─ src/main/java/com/lab/
│  ├─ entity/      实体类（User、Equipment、Borrow）
│  ├─ dao/         数据访问层（基于 DbUtils 的 CRUD）
│  ├─ servlet/     控制层（登录、注册、设备、借用、审核、注销）
│  ├─ filter/      编码过滤、登录校验、管理员权限校验
│  ├─ listener/    ServletContext 与在线用户监听
│  └─ util/        JDBCUtils（Druid 数据源）
├─ src/main/resources/
│  ├─ druid.properties        数据源配置（本地文件，不入库）
│  └─ static/js/app.js        页面交互脚本
├─ src/main/webapp/
│  ├─ login.jsp / register.jsp
│  └─ WEB-INF/jsp/            设备、借用、审核等受保护页面
├─ db/              建库与初始化脚本
├─ docs/            需求、设计、测试文档
├─ AI_LOG.md        AI 协作记录
└─ pom.xml
```

分层约束：JSP 只做展示，Servlet 负责参数校验与流程编排，DAO 负责 SQL，实体类不依赖 Web 层。

## 五、文档索引

| 文档 | 路径 |
| --- | --- |
| 需求规格说明书 | `docs/需求/需求规格说明书.md` |
| 架构设计说明书 | `docs/设计/架构设计说明书.md` |
| 数据库设计说明书 | `docs/设计/数据库设计说明书.md` |
| 接口清单 | `docs/设计/接口清单.md` |
| 测试报告 | `docs/测试/测试报告.md` |

## 六、AI 工具使用声明

本项目在开发过程中使用 AI 编程助手辅助完成以下工作，均属于课程规定的 L1/L2 级使用：

- L1（无需逐条记录）：代码补全、API 用法查询、报错解释、页面样式润色；
- L2（逐条记录）：页面结构改造方案、表单校验与异常处理设计、文档骨架生成。相关记录见 `AI_LOG.md`。

所有 AI 产出的代码在使用前均经过阅读、调试与修改，核心业务逻辑（状态流转、权限校验、重复提交控制）由本人逐行核对并可在答辩中解释。

## 七、版本里程碑

| 标签 | 含义 |
| --- | --- |
| v0.1 | 需求冻结 |
| v0.2 | 架构评审通过 |
| v0.5 | 中期可运行版本 |
| v1.0 | 答辩版本 |
