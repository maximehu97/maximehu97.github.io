+++
title = "Ubuntu Git连接不上"
date = 2024-12-18T12:00:00+08:00
categories = ["编程", "Linux"]
tags = ["Linux", "工具配置"]
images = ['cover.webp']
+++

> [!TIP] 速查结论
>
> 在 Ubuntu 上拉取 GitHub 代码最常遇到两类报错：`Error 110` 多为 GnuTLS 握手或缓冲区异常，`Error 7` 则是 `raw.githubusercontent.com` 等域名 DNS 解析异常，按下方标签页对症处理即可。

## 排查思路

```pele
flowchart LR
  accTitle: GitHub 连接失败排查流程
  accDescr: 根据报错代码区分 TLS 握手问题与 DNS 解析问题。
  Start["git clone / curl 失败"] --> Check{"查看报错类型"}
  Check -->|"GnuTLS recv error (-110)"| TLS["安装 gnutls-bin 并调大 postBuffer"]
  Check -->|"curl (7) Connection refused"| DNS["查询真实 IP 并写入 /etc/hosts"]
  TLS --> OK["恢复正常访问"]
  DNS --> Restart["刷新 DNS 并重启网络"] --> OK
```

## 常见报错与解决方案

{{< tabs label="GitHub 连接报错解决方案" >}}
{{< tab title="Error 110（GnuTLS 握手异常）" >}}
执行 `git clone` 时出现以下错误提示：

```bash
fatal: unable to access 'https://github.com/****.git/': GnuTLS recv error (-110): The TLS connection was non-properly terminated.
```

安装 `gnutls-bin` 并调大 Git HTTP 缓冲区（如处于受限代理环境可按需关闭 SSL 校验）：

```bash {title="fix-error-110.sh"}
sudo apt-get update
sudo apt-get install gnutls-bin
git config --global http.sslVerify false
git config --global http.postBuffer 1048576000
```

> [!WARNING] 安全提示
>
> `http.sslVerify false` 仅建议作为临时排障手段；网络恢复后推荐改回 `true` 以保障传输安全。
{{< /tab >}}
{{< tab title="Error 7（DNS 解析受阻）" >}}
拉取脚本或资源时提示 `443` 连接被拒：

```bash
curl: (7) Failed to connect to raw.githubusercontent.com port 443: Connection refused
```

原因通常是 `raw.githubusercontent.com` 等域名的 DNS 解析异常，无法获取正确 IP。

| 步骤 | 操作说明 |
| :--- | :--- |
| 1. 查询真实 IP | 打开 [ipaddress.com](https://www.ipaddress.com/)，分别查询受阻域名对应的最新 IP |
| 2. 写入 Hosts | 编辑 `/etc/hosts`（桌面端也可用 SwitchHosts 管理） |
| 3. 刷新生效 | 清理本地 DNS 缓存并重启网络服务 |

```bash {title="/etc/hosts 示例"}
sudo nano /etc/hosts

# 追加映射（IP 以实时查询结果为准）
199.232.68.133 raw.githubusercontent.com
199.232.68.133 user-images.githubusercontent.com
199.232.68.133 avatars2.githubusercontent.com
199.232.68.133 avatars1.githubusercontent.com
```

保存后使配置生效：

```bash
sudo /etc/init.d/dns-clean start
sudo /etc/init.d/networking restart
```
{{< /tab >}}
{{< /tabs >}}

## 参考

- [https://github.com/hawtim/hawtim.github.io/issues/10](https://github.com/hawtim/hawtim.github.io/issues/10)
