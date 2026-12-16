# PortSwigger SQLi Lab 3 记录（2026-12-16）

## 元信息

| 项 | 内容 |
|---|---|
| 题目 | SQL injection UNION attack, determining the number of columns returned by the query |
| 链接 | https://portswigger.net/web-security/sql-injection/union-attacks/lab-determine-number-of-columns |
| 时间 | 2026-12-16 23:00 左右 |
| 完成方式 | 用 `order by` 判出 3 列 → 继续找库名卡住 → 看 solution（`union select NULL,NULL,NULL-- -`） |
| 是否独立完成 | **否**（看了 solution）→ 按规则需重打 |

---

## 过程与卡点

1. 用 `ORDER BY 1/2/3` 递增，到 3 仍正常 → **列数 = 3**。这一步方法和结果都对。
2. 想接着"找数据库名"——卡住。
3. 看 solution：对方用的是 `' UNION SELECT NULL,NULL,NULL-- -`，到这一步题目就判定通过了。

### 为什么 `ORDER BY` 判出了 3 列，题却没算过

这题的判定标准是：**注入后让查询返回一行"三列都是 NULL 的额外结果"**（即 `UNION SELECT NULL,NULL,NULL` 成功执行）。
`ORDER BY` 只是改变排序，不改变结果集的列结构，所以它虽然能让你"知道"列数是 3，
但平台检测不到 UNION 的成功，不算 Solved。

### 为什么接着查库名会卡住

原查询返回 **3 列**，`UNION` 两边列数必须一致。写 `union select database()` 只有 1 列 → 报错。
要在 3 列的 UNION 里查库名，得把其余两列占住：

```sql
1' UNION SELECT 1,database(),3-- -
```

但这道 Lab 并不要求查库名——它只要求"确定列数"。

---

## 正确做法（两种，都要会）

| 方法 | payload | 说明 |
|---|---|---|
| ORDER BY 递增 | `1' ORDER BY 1-- -` … `ORDER BY 3-- -` 正常，`ORDER BY 4-- -` 报错 | 报错前一个数字 = 列数 |
| UNION NULL 递增 | `1' UNION SELECT NULL-- -` 失败 → `NULL,NULL` 失败 → `NULL,NULL,NULL` 成功 | 成功那条的 NULL 个数 = 列数；且会被平台判 Solved |

---

## 结论 / 可迁移

1. **列数由原查询的 SELECT 列表决定**：`UNION` 必须在列数和类型上都对齐。
2. `ORDER BY` 能判列数，`UNION SELECT NULL,...` 也能判列数，**并且**能确认回显。
3. 判出列数是下一步（查库名 / 表名 / 回显位）的前置条件；下一步的 payload 里 UNION 的列数必须保持这个数。
4. 先看题目到底要什么——Lab 3 只要"确定列数"。

---

## 待办

- [ ] 重置 Lab 3，不看 solution 重打：直接 `' UNION SELECT NULL,NULL,NULL-- -`，看到 Solved 截图
- [ ] 进入下一页 Lab：UNION attack, finding a column containing text / 查库名版本
