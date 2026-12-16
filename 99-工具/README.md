# 99-工具

## 截图放进笔记（save-clipboard-image）

你的 markdown 里放不进图片，是因为 markdown 只会引用**本地文件路径**，而聊天窗口里贴的图不在你的文件系统里（它们在 `C:\Users\12977\.dsh\attachments\`，属于聊天，不属于仓库）。

两种解决办法，随便挑一种：

### 办法一：发给我（最省事）

截图直接贴聊天里，说一句"这张放进 DC-1.md 的操作日志"。我来保存 + 在文件里插好引用。
你不用碰路径、不用管格式。

### 办法二：自己一键存（不依赖我）

1. `Win + Shift + S` 截图（自动进剪贴板）
2. 双击 [`save-clipboard-image.cmd`](save-clipboard-image.cmd)
3. 回到 md 文件里 `Ctrl + V`

脚本会做两件事：
- 把图片存成 `D:\agent\assets\shot-<日期>-<时间>.png`
- 把对应的 markdown 引用放进剪贴板：`![](../assets/shot-....png)`

**为什么图片存在 `D:\agent\assets` 而不是 `sec-notes` 里？**
`sec-notes` 目录对子进程写入有额外限制，脚本存不进去；`D:\agent\assets` 没有这个限制。所以统一放这里，引用写成 `../assets/xxx.png`（从 `sec-notes/` 下的文件看，正好是上一级）。

### 写进卡片时的格式

```markdown
## 二、操作日志

### 步骤 2：识别 80 端口的 CMS

- **我看到**：`nmap -sV` 报告 Apache 2.4.x，页面底部有 Drupal 字样
- **我判断**：先确认 CMS 再决定打哪个洞
- **证据**：

![](../assets/shot-2026-12-13-235032.png)
```

图片下面那句话写"这张图证明了什么"，比图本身值钱——面试官看的也是这个。

---

## 其他工具

| 文件 | 用途 |
|---|---|
| [`save-clipboard-image.cmd`](save-clipboard-image.cmd) | 剪贴板截图 → assets + markdown 引用 |
| [`dvwa-check.sh`](dvwa-check.sh) | 在 Kali 里排查 DVWA 环境（服务 / 端口 / 容器 / HTTP 状态） |
