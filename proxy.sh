#!/bin/bash
# proxychains4 + privoxy
# HTTP_PROXY=http://127.0.0.1:8118 HTTPS_PROXY=http://127.0.0.1:8118 codex
set -e

SOCKS_HOST="127.0.0.1"
SOCKS_PORT="1080"
LISTEN_ADDR="127.0.0.1:8118"
PRIVOXY_CONF="/etc/privoxy/config"
PROXYCHAINS_DIR="$HOME/.proxychains"
PROXYCHAINS_CONF="$PROXYCHAINS_DIR/proxychains.conf"

sudo apt update
sudo apt install -y proxychains4 privoxy

mkdir -p "$PROXYCHAINS_DIR"
if [ ! -f "$PROXYCHAINS_CONF" ]; then
    printf '[ProxyList]\nsocks5 %s %s\n' "$SOCKS_HOST" "$SOCKS_PORT" > "$PROXYCHAINS_CONF"
fi

# 备份一次原始配置
[ -f "$PRIVOXY_CONF.orig" ] || sudo cp "$PRIVOXY_CONF" "$PRIVOXY_CONF.orig"

# 删除所有已有的 listen-address / forward-socks5t（包括默认的 [::1]:8118），再各写一行
sudo sed -i -E '/^\s*listen-address\s+/d; /^\s*forward-socks5t\s+\/\s+/d' "$PRIVOXY_CONF"
# 只监听本机，避免变成局域网/公网开放代理
echo "listen-address  $LISTEN_ADDR" | sudo tee -a "$PRIVOXY_CONF" >/dev/null
echo "forward-socks5t / $SOCKS_HOST:$SOCKS_PORT ." | sudo tee -a "$PRIVOXY_CONF" >/dev/null

# 检查结果：各应只有 1 行
grep -nE '^\s*(listen-address|forward-socks5t)\s' "$PRIVOXY_CONF"

sudo systemctl enable privoxy
sudo systemctl restart privoxy
systemctl --no-pager status privoxy | head -n 5
