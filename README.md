# simei

软路由日常配置的存档仓库。

主要用于保存分流代理环境相关的脚本与配置，方便重装或迁移时快速恢复。

## 内容

```
channels/      频道清单
config/        面板配置
scripts/       维护脚本
```

## 说明

完整的安装包与部署流程已并入 [simei-box](https://github.com/simei502/simei-box)，
新环境请优先使用那边。

本仓库仅作配置留档。

## 脚本

| 文件 | 作用 |
|---|---|
| `scripts/fix-nodedns.sh` | 修正 DNS 解析相关配置 |
| `scripts/install-cron.sh` | 安装定时任务 |
| `scripts/iptv-proxy.sh` | 处理 IPTV 容器的网络访问 |
| `scripts/apply-channels.sh` | 发布频道清单 |
| `scripts/install-all.sh` | 一键应用以上全部 |
| `scripts/install-remote.sh` | 远程拉取并执行 |
