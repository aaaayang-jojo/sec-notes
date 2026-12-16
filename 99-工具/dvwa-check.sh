#!/usr/bin/env bash
# dvwa-check.sh — 在 Kali 里运行：bash dvwa-check.sh
# 只读诊断，不改任何东西。每一段都会直接告诉你下一步该干什么。

set -u
PORT=42001
HOST=dvwa.local

echo "=============================================="
echo " 1. 主机名解析：${HOST} 指向哪里"
echo "=============================================="
if getent hosts "$HOST"; then
    :
else
    echo "  ✗ 解析不到 ${HOST}"
    echo "    → 修复：echo '127.0.0.1 ${HOST}' | sudo tee -a /etc/hosts"
fi

echo
echo "=============================================="
echo " 2. 端口监听：${PORT} 有没有人在听"
echo "=============================================="
if ss -ltnp 2>/dev/null | grep -q ":${PORT}"; then
    ss -ltnp 2>/dev/null | grep ":${PORT}"
else
    echo "  ✗ 没有进程监听 ${PORT}"
fi

echo
echo "=============================================="
echo " 3. Burp：8080 有没有在听"
echo "=============================================="
if ss -ltnp 2>/dev/null | grep -q ":8080"; then
    ss -ltnp 2>/dev/null | grep ":8080"
    echo "  ✓ Burp 正常监听"
else
    echo "  ✗ 8080 没人监听 → Burp 没起来，或 Proxy listener 没开"
fi

echo
echo "=============================================="
echo " 4. Docker 里的 DVWA 容器"
echo "=============================================="
if command -v docker >/dev/null 2>&1; then
    if docker ps -a --format '{{.Names}}\t{{.Status}}\t{{.Ports}}' 2>/dev/null | grep -qi dvwa; then
        docker ps -a --format 'table {{.Names}}\t{{.Status}}\t{{.Ports}}' | head -5
        echo "  → 容器是 Exited 就：docker start <名字>"
    else
        echo "  ✗ 没找到名字带 dvwa 的容器"
        docker ps -a --format 'table {{.Names}}\t{{.Status}}\t{{.Ports}}' 2>/dev/null | head -5
    fi
else
    echo "  （没有 docker，说明 DVWA 是直接装在系统里的）"
fi

echo
echo "=============================================="
echo " 5. 直接访问 DVWA"
echo "=============================================="
CODE=$(curl -s -o /dev/null -w '%{http_code}' --max-time 5 "http://${HOST}:${PORT}/" 2>/dev/null || echo 000)
echo "  HTTP 状态码：${CODE}"
case "$CODE" in
    200|301|302)
        echo "  ✓ DVWA 是通的。剩下的问题只可能在浏览器代理或 Burp 设置上，不在服务端。"
        ;;
    000)
        echo "  ✗ 连不上。服务没起，先解决第 2/4 段的问题，别碰 Burp。"
        ;;
    *)
        echo "  ⚠ 有响应但状态码异常（${CODE}），可能路径不对或需要登录。"
        ;;
esac

echo
echo "=============================================="
echo " 结论怎么读"
echo "=============================================="
echo "  第 5 段是 ✓  →  去浏览器设代理 127.0.0.1:8080，访问 http://${HOST}:${PORT}/"
echo "  第 5 段是 ✗  →  回头修第 2 段（没监听）或第 4 段（容器没起）"
echo "  两者都 ✓ 但浏览器打不开 → 浏览器代理填错了，或 FireFox 用了 HTTPS"
