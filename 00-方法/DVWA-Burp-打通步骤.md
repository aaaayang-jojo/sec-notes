# 打通 DVWA → Burp 的步骤（2026-12-13）

> 目标只有一个：**浏览器访问 DVWA 时，Burp 的 HTTP history 里能看到这条请求。**

## 先纠正两件事

1. **DVWA 是 HTTP（42001 端口），不是 HTTPS。** 所以**根本不需要导入 CA 证书**，也不需要担心证书报警。
   CA 证书是后面打 HTTPS 站点时才用的事，别在这一步卡住。
2. **Burp 不许主动去连 DVWA。** Burp 是被动收流量的：浏览器把请求发给 Burp，Burp 转给 DVWA。
   所以不需要配上游代理、不需要配 SOCKS。

## 正确链路

```
Firefox ──代理 127.0.0.1:8080──► Burp ──直连──► dvwa.local:42001
```

## 第一步：确认服务端是通的（先别开 Burp）

在 Kali 里跑：

```bash
curl -s -o /dev/null -w '%{http_code}\n' http://dvwa.local:42001/
```

- 返回 `200` / `301` / `302` → 服务好的，直接跳到第二步
- 返回 `000` 或报错 → **问题不在 Burp**，先修服务端：

```bash
grep -i dvwa /etc/hosts     # 没有就补：echo '127.0.0.1 dvwa.local' | sudo tee -a /etc/hosts
ss -ltnp | grep 42001       # 没人听 → 容器没起
docker ps -a                # 看 dvwa 容器状态，Exited 就 docker start <名字>
```

`bash dvwa-check.sh` 可以一次把上面这些全查完。

## 第二步：Burp 保持现在的样子

已经确认过，`Proxy → Proxy listeners` 里是这样就对了，**不要改**：

| 项 | 值 |
|---|---|
| Running | ✅ |
| Interface | `127.0.0.1:8080` |
| Upstream proxy | 留空（已确认是空的） |

## 第三步：Firefox 设代理

`Firefox → Settings → General → Network Settings → Settings…`

- 选 **Manual proxy configuration**
- HTTP Proxy：`127.0.0.1`　Port：`8080`
- 勾 **Also use this proxy for HTTPS**
- No proxy for 留空

> 别用系统代理，别用 FoxyProxy 插件——多一层就多一个出错的地方。

## 第四步：访问并验收

Firefox 地址栏输入：

```
http://dvwa.local:42001/
```

看到 DVWA 登录页（默认 `admin` / `password`），然后切到 Burp 看：

- `Proxy → HTTP history` 里出现 `GET http://dvwa.local:42001/` 这条
- 点开能看到 Request / Response

**三条都成立 = 打通了。**

---

## 关于那个 "Failed to connect to dvwa.local:42001"

上游代理和 SOCKS 都确认是空的，所以不是那两处。剩下的可能：

- Burp 内嵌浏览器（`Open browser`）的起始页被设成了这个地址
- 某个旧项目文件里存了这个目标地址

**它不影响抓包。** 处理办法有两个，选一个：

1. **不管它**，用 Firefox 走第三步（推荐，最省事）
2. 一定要用内嵌浏览器：点 `Open browser` 后，**在地址栏里手动敲** `http://dvwa.local:42001/`，别用自动打开的标签

等真需要 HTTPS 打靶时，再回来导入 CA 证书，那时它才有意义。
