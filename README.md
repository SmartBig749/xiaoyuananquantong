# 校园安全通自动答题工具 (xiaoyuananquantong)

「校园安全通」平台（xiaoyuananquantong.com）始业教育自动答题工具：自动完成未完成章节、参加正式考试并获取证书。本地运行，零第三方依赖（纯 Python 标准库）。

> 本项目基于 [yuaiccc/HDU-xiaoyuananquantong](https://github.com/yuaiccc/HDU-xiaoyuananquantong) 修改而来，主要变更：
> - **高校 College ID 支持手动填写**（不再写死单一学校）
> - **保留 SESSION Cookie 填入选项**
> - 适配平台新增的**微信验证**（详见下方说明与抓包教程）
> - 新增批量任务队列（多个链接按顺序执行）、系统状态接口

---

## ⚠️ 重要：平台已启用微信验证

平台新增微信验证后，**在电脑浏览器直接打开课程链接通常无法进入**（会被拦截或跳转登录）。因此本工具所需的关键参数（`collegeId`、`SESSION`）需要你在**手机/微信内正常进入安全教育平台时抓包获取**。请先阅读下面的[抓包获取凭证](#-抓包获取凭证collegeidsession)章节。

## 关键参数说明

| 参数 | 说明 | 来源 |
|------|------|------|
| `userId` | 学号/用户 ID | 课程页链接 `...?userid=xxx&ah=xxx` 中 |
| `ah` | 登录 token（有效期较短，过期需重新复制链接） | 课程页链接中 |
| `collegeId` | 高校 ID，**不同学校不同** | 抓包请求体中（默认值为中国计量大学 `1547511711886512129`） |
| `SESSION` | 会话 Cookie（可选，微信验证后建议填写） | 抓包请求头 `Cookie: SESSION=...` |

## 📡 抓包获取凭证（CollegeId / SESSION）

推荐两种方式，任选其一：

### 方式一：手机抓包 App（推荐）

1. 安装抓包工具：
   - iOS：**Stream**（App Store 免费）或 **Thor**
   - Android：**HttpCanary（黄鸟）** 或 Fiddler/Charles 的手机代理模式
2. 开启抓包，然后在**微信内**进入「安全教育」公众号 → 服务师生 → 新生安全 → 学习课程，正常进入课程页面。
3. 回到抓包工具，查看最近的请求：
   - 找 `POST http://wap.xiaoyuananquantong.com/guns-vip-main/wap/compulsory/list`（或 `/wap/directory/list` 等任意 `/wap/` 接口）：
     - 请求体（表单）中的 `collegeId=xxxxxxxx` → 这就是**手动填写的 College ID**
     - 请求头 `Cookie: SESSION=xxxxxxxx` → 这就是 **SESSION Cookie** 的值
   - 课程页面 URL 中 `userid=` 和 `ah=` 的值用于构成完整链接。
4. 组合完整链接粘贴到本工具：

   ```
   http://wap.xiaoyuananquantong.com/guns-vip-main/wap/home?userid=你的userId&ah=你的ah
   ```

### 方式二：电脑微信 + Fiddler/Charles

1. 电脑安装 Fiddler（Windows）或 Charles（macOS）。
2. 在电脑版微信中打开「安全教育」课程页面（微信内置浏览器会走系统代理）。
3. 其余同上，在抓包列表中找 `/wap/` 请求，读取 `collegeId` 与 `Cookie: SESSION=`。

### 填写方式

- **College ID**：在「单人答题」页的「高校 College ID」输入框中手动填写（10~25 位数字）。留空或格式非法时自动回退默认值。
- **SESSION Cookie**：填入「SESSION Cookie（可选）」输入框。若链接本身能正常工作（未被微信验证拦截），可不填。
- 批量处理时：College ID 沿用单人答题页的值，SESSION 在批量页单独填写（整批共用）。

## 快速开始

### 环境要求

- Python 3.8+（无需 pip 安装任何依赖）
- 现代浏览器

### 安装并运行

Windows CMD：

```bat
curl.exe -fsSL https://raw.githubusercontent.com/你的用户名/xiaoyuananquantong/main/install.cmd -o "%TEMP%\xy-install.cmd" && call "%TEMP%\xy-install.cmd"
```

macOS / Linux / Windows Git Bash：

```bash
curl -fsSL https://raw.githubusercontent.com/你的用户名/xiaoyuananquantong/main/install.sh | bash
```

或手动运行：

```bash
python server.py        # Windows: python server.py / 其他: python3 server.py
```

然后浏览器打开 <http://localhost:8090>。

## 使用步骤

1. 启动服务后打开 <http://localhost:8090>。
2. 在微信内进入安全教育课程页面并复制链接，粘贴到「单人答题」。
3. 按需填写 College ID 与 SESSION Cookie（获取方式见上文）。
4. 点击「开始答题」。工具会跳过已完成课程，完成剩余章节和考试，并展示证书。
5. `ah` 过期时：重新在微信内复制新链接即可。

### 批量处理

在「批量处理」标签页中，每行粘贴一个链接，点击开始。任务会**按顺序排队执行**（同一时间只运行一个，避免平台侧冲突），可在统计卡片中查看进度；解析失败的链接（缺少 userId/ah）会被跳过并提示。

## 项目结构

```
xiaoyuananquantong/
├── server.py       # Web 服务：任务调度、SSE 日志推送、批量队列、状态接口
├── xy_auto.py      # 核心逻辑：课程/考试流程、题库学习、AI 兜底答题
├── xy_bank.json    # 题库（自动积累，越用越准，可备份复用）
├── index.html      # 前端界面（手动 CollegeId / SESSION 输入）
├── install.cmd / install.sh  # 安装脚本
├── start.cmd       # Windows 一键启动
└── README.md
```

## 常见问题

- **提示「链接已失效」**：`ah` token 过期，重新复制新链接。
- **提示「考试次数已用完」**：本学期正式考试次数耗尽；若已有合格证书，工具会直接把证书展示给你。
- **请求全部失败 / token 报错**：大概率是微信验证导致会话无效，请按抓包教程填写 SESSION Cookie，并确认链接来自微信内打开的课程页。
- **其他学校能用吗**：可以，手动填写你学校的 collegeId 即可；collegeId 通过抓包获取（见上文）。
- **批量模式**：同一时间只执行一个任务，队列中的任务会在前一个结束后自动开始。

## 免责声明

本项目仅供学习与技术交流。请自行确认学校是否允许使用自动化工具，并对使用后果负责。
