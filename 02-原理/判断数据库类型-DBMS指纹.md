# 原理卡：怎么判断数据库类型（DBMS 指纹）

> 建立 2026-12-20。起因：Lab 5/6 上把 MySQL 的 `database()`、`group_concat` 用在别的库上直接 500。
> **payload 可以从网上抄/让 AI 生成，但"先判断是什么库、再选对语法"必须会。**

---

## 速记表（先背这 5 行）

|  | MySQL | PostgreSQL | Oracle | MSSQL |
|---|---|---|---|---|
| 版本 | `@@version` | `version()` | `FROM v$version`（`banner`） | `@@version` |
| 当前库 | `database()` | `current_database()` | 无此函数（库=用户/schema） | `DB_NAME()` |
| 多行拼一行 | `group_concat(x)` | `string_agg(x, ',')` | `LISTAGG` | `STRING_AGG`（2017+） |
| `SELECT 1` 不带 FROM | 可以 | 可以 | **不行，要 `FROM dual`** | 可以 |
| 延时（盲注） | `SLEEP(5)` | `pg_sleep(5)` | `DBMS_PIPE.RECEIVE_MESSAGE` / `DBMS_LOCK.SLEEP` | `WAITFOR DELAY '0:0:5'` |

补充：字符串拼接 —— Oracle/PG `a || b`，MySQL `CONCAT(a,b)`，MSSQL `a + b`；注释 —— `#` 只有 MySQL 认。

**判断顺序：① 报错特征 → ② 上面的语法探针 → ③ 题面标题。先指纹、后函数。**

---

## 为什么要先判库

同一件事，各家 SQL 的写法不同：

| 你想干嘛 | MySQL / MariaDB | PostgreSQL | Oracle | SQL Server (MSSQL) |
|---|---|---|---|---|
| 当前库 | `database()` | `current_database()` | 无此函数（库=用户/schema） | `DB_NAME()` |
| 版本 | `@@version` / `version()` | `version()` | `SELECT banner FROM v$version` | `@@version` |
| 多行拼一行 | `group_concat()` | `string_agg(x, ',')` | `LISTAGG` | `STRING_AGG`（2017+） |
| 字符串拼接 | `CONCAT(a,b)` | `a \|\| b` | `a \|\| b` | `a + b` 或 `CONCAT` |
| `SELECT 1` 不带 FROM | 可以 | 可以 | **不行**，要 `FROM dual` | 可以 |
| 注释 | `-- `（必须空格）、`#`、`/* */` | `--`、`/* */` | `--`、`/* */` | `--`、`/* */` |
| 分页 | `LIMIT n` | `LIMIT n OFFSET m` | `ROWNUM` / `FETCH FIRST` | `TOP n` / `OFFSET FETCH` |
| 数据字典 | `information_schema` | `information_schema` + `pg_catalog` | `user_tables` / `all_tables` / `dba_tables` | `information_schema` / `sysobjects` |
| 延时（盲注） | `SLEEP(5)` | `pg_sleep(5)` | `DBMS_PIPE.RECEIVE_MESSAGE(...)` / `DBMS_LOCK.SLEEP` | `WAITFOR DELAY '0:0:5'` |
| 数字转文本 | 隐式 | `::text` | `TO_CHAR(x)` | `CONVERT` / `CAST` |

---

## 方法一：看报错（最直接）

| 报错特征 | 库 |
|---|---|
| `You have an error in your SQL syntax ... near '...'` | MySQL / MariaDB |
| `syntax error at or near "..."` / `column "..." does not exist` / `function xxx does not exist` | PostgreSQL |
| `ORA-01756`、`ORA-00933`、`ORA-00904`… 等 `ORA-` 开头 | Oracle |
| `Unclosed quotation mark after the character string` / `Incorrect syntax near` | MSSQL |
| `near "...": syntax error` / `sqlite_master` | SQLite |

> PortSwigger 的 Lab 页面常把 500 统一显示成 "Internal Server Error"，看不到原始报错——那就用下面的探针。

## 方法二：语法探针（盲猜）

按顺序做成败测试（有回显看回显；没回显看状态码/时间）：

1. **字符串拼接**：`'abc'||'def'` 能成功 → Oracle/PG/SQLite；报错 → MySQL/MSSQL（换 `CONCAT` / `+`）。
2. **不带 FROM 的 SELECT**：`UNION SELECT 1,2` 报错而 `UNION SELECT 1,2 FROM dual` 正常 → **Oracle**。
3. **版本函数**：`@@version`（MySQL/MSSQL） → `version()`（PG） → `v$version`（Oracle）。
4. **注释/引号**：`#` 能被当注释 → MySQL；`table_schema=database()` 能跑 → MySQL。
5. **延时盲测**：`SLEEP` → `pg_sleep` → `WAITFOR DELAY` → DBMS 管道。
6. **看题面**：PortSwigger 的 Lab 标题/描述会明说（"on Oracle"、"on MySQL and Microsoft"）。

---

## 实战里是怎么一步步来的

1. `'` 触发报错 → 确认引号闭合、拿到报错特征 → 先判库。
2. 判库失败（回显被盖）→ 用拼接、版本函数、dual 这类探针逐条试。
3. 确定库后，再选对应的：查库 / 查表 / 查列 / 查数据 / 盲注延时函数 / 注释样式。

---

## 一句话

**先指纹、后函数。** 不知道库就上 `database()`/`group_concat` 是在赌运气；
`' UNION SELECT NULL,NULL-- -` 这类只依赖标准 SQL 的 payload 才是各库通用的探路写法。
