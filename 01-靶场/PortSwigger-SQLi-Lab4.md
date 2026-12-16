# PortSwigger SQLi Lab 4 记录（2026-12-16）

## 元信息

| 项 | 内容 |
|---|---|
| 题目 | SQL injection UNION attack, finding a column containing text |
| 链接 | https://portswigger.net/web-security/sql-injection/union-attacks/lab-find-column-containing-text |
| 时间 | 2026-12-16 23:15–23:40 |
| 独立完成 | 是（最后一步由教练确认 URL 编码） |
| 结果 | ✅ Solved |

## 题目要求

Lab 给出一个随机字符串（本次为 `E9Rxv1`），要求让它出现在查询结果里。
3 列（上一题结论），需要找出哪一列能放字符串。

## 试过的 payload 与结果

| payload（URL 解码后） | 结果 | 说明 |
|---|---|---|
| `Gifts' union select 'E9Rxv1',2,3-- -` | 页面把整串显示成分类名，等于没注入 | 浏览器地址栏把单引号吞了，URL 里没有 `%27`，SQL 没被改写 |
| 手写 `%27` 后：`Gifts%27%20union%20select%20%27E9Rxv1%27,2,3--%20-` | 500 | 第一列不是文本类型，放字符串报错 |
| `Gifts' union select NULL,'E9Rxv1',NULL-- -`（编码后） | ✅ 页面出现 `E9Rxv1`，Solved | **第 2 列是文本列（回显位）** |

## 卡点 / 结论

1. **地址栏会吞/不编码单引号**——手动写 `%27`，或改用 Burp Repeater 改参数（更稳）。
2. 判列数用 `NULL` 是因为它兼容所有类型，**看不出类型差异**；要找文本列必须**逐个塞字符串**，
   报错的那列就不是文本类型（官方原话：If an error occurs, move on to the next null）。
3. 页面顶部显示的 `Gifts union select E9Rxv1,2,3-- -` 只是分类名被原样回显，**不是查询结果**，
   不能当"第一列是文本"的证据。
4. 结果：第 1 列数字，**第 2 列文本**（回显位），第 3 列未测。

## 下一步

- Lab 5: SQL injection UNION attack, retrieving data from other tables（卡住，待续）
