# Open-Box 定制部署层

针对**本机实际网络环境**定制的 Open-Box 部署与修复脚本。

> 说明：Open-Box 的面板服务端是闭源 Go 二进制，本仓库**不是**对它的源码修改，
> 而是「部署层 + 配置 + 自愈修复」的定制组合。装完即得到适配本网络环境的版本。

## 本机环境

| 项 | 值 |
|---|---|
| 软路由 | iStoreOS 25.12.6，Open-Box v0.1.492 |
| 地址 | 192.168.2.4（旁路由，无 WAN 口，单臂） |
| 面板 | http://192.168.2.4:3036 |
| IPTV | http://192.168.2.4:1905/admin（Docker 容器 `iptv`） |
| 电视盒子 | 192.168.2.109 |
| 内网 | 192.168.2.0/24，上游网关 192.168.2.1 |

## 这套定制解决什么问题

### 1. 节点大面积不通（核心问题）

**症状**：面板「代理」页 48 个节点只有 1–2 个可用，测速报

```
lookup xxx.jiedddym.com: (exchange4: REFUSED | exchange6: REFUSED)
```

**根因**：面板的 `nodeDnsAutocurl` 会自动给订阅写入一个「节点专用私有 DoH」
（`scwlxzpd.jiedddym.com/private-node-dns/...`）。该 DoH 对所有节点域名返回
**REFUSED**，导致 sing-box 解析不出节点 IP，全部节点失效。

**为什么难搞**：
- 面板 UI 里没有开关（前端包中 `nodeDns` 命中 0 次）
- 手动 PATCH 会被 `autocurl` 覆盖
- v0.1.491 和 v0.1.500 都有这功能，降级无效
- 面板是闭源 Go 二进制，无法改代码

**本仓库的做法**：`scripts/fix-nodedns.sh` 检测到该 DoH 出现就清空并重启内核，
配合 cron 每 5 分钟巡检 + 订阅刷新后 2/5/10 分钟定点巡检。
实测修复后节点可用 **42–43 / 48**。

### 2. 面板抓不到节点的旧私有 DoH

`nodeDns` 清空后，节点改用 `dns.direct = 223.5.5.5` 解析，稳定可用。

### 3. IPTV 容器访问不到宿主代理

面板是 Docker 容器（172.17.0.3），而 sing-box 只监听 `127.0.0.1:7891`，
容器根本连不上。解决：`scripts/iptv-proxy.sh` 做 route_localnet + DNAT + fw4 放行，
把代理暴露为 `172.17.0.1:7891`，面板「代理」填这个地址。

## 脚本

| 文件 | 作用 |
|---|---|
| `scripts/fix-nodedns.sh` | 清掉订阅里被塞回来的私有 DoH 并重启内核 |
| `scripts/install-cron.sh` | 安装上面脚本的定时任务 |
| `scripts/apply-channels.sh` | 把 `channels/` 的清单发布到路由器 `/www` |
| `scripts/iptv-proxy.sh` | 让 IPTV 容器能用宿主代理（route_localnet + DNAT + fw4 放行，开机自启） |
| `scripts/install-all.sh` | 一键把以上全部应用 |

## 一键部署

```sh
# 在路由器上（ssh root@192.168.2.4）
cd /tmp && wget -O oc.tar.gz <本仓库打包地址>
tar xzf oc.tar.gz && cd openbox-custom
sh scripts/install-all.sh
```

## 已验证的频道清单

`channels/iptv-tv.m3u` —— **44 个港澳台频道，全部实测可播**：

| 组 | 数量 | 说明 |
|---|---|---|
| 香港 | 24 | 翡翠台、香港卫视、ViuTV、HOY TV、RTHK 31–34、TVB 系列、凤凰三台 |
| 澳门 | 7 | 澳视 6 台 + 澳门莲花卫视 |
| 台湾 | 13 | 中天、东森、TVBS、三立、民视、寰宇、环球等 |

电视端订阅地址：`http://192.168.2.4/iptv-tv.m3u`
（或在面板用 `http://192.168.2.4:1905/interface.m3u?relay=2`）

## 已知无法解决的问题

| 频道 | 原因 |
|---|---|
| 龙华电影/卡通/戏剧 | 上游播放列表冻结（`MEDIA-SEQUENCE` 不再增长），分片 502/404 |
| 明珠台 | `cdn.qd.je`、`t.freetv.fun` 域名解析到 Facebook IP（已失效/被劫持）；`cdn6/cdn9.163189.xyz` 返回「链接已失效」 |
| 腾讯中天旧源 | `iptv.4666888.xyz` 返回错误页 |

详见 `docs/known-issues.md`。
