# LuCI App Esurfing-Go

以 [Esurfing-go](https://github.com/DreamwareN/Esurfing-go) 项目为核心的 OpenWrt LuCI App

> 2026.8.30 [Esurfing-go](https://github.com/DreamwareN/Esurfing-go) 由于未知原因原项目在前一段时间已被作者设为 Private，不巧前些天 WYU 的认证发生部分变动，紧急更新见 [Esurfing-go](https://github.com/Quiet-of-far/Esurfing-go)  
> 下个版本的核心在线安装链接将会指向 [Esurfing-go](https://github.com/Quiet-of-far/Esurfing-go)，目前用户先可自行上传最新核心

提供开箱即用的web界面

## 快速开始

从本项目的 Releases[下载最新的ipk](https://github.com/Quiet-of-far/luci-app-esurfing-go/releases/download/v2/esurfing-go_25.11.4-r1_all.ipk)，上传至 OpenWrt 安装  
随后在服务一栏找到 Esurfing-go，选择对应架构的核心在线安装，勾选启用服务，填写好参数信息后保存并应用即可  
填写参数前请先查阅 ~~[Esurfing-go README](https://github.com/DreamwareN/Esurfing-go)~~ [Esurfing-go README](https://github.com/Quiet-of-far/Esurfing-go) 底部说明  
注意，如果你无法在认证前获取到网络或难以访问 GitHub，请提前 ~~[下载 Esurfing-go 核心](https://github.com/DreamwareN/Esurfing-go/releases)~~ [下载 Esurfing-go 核心](https://github.com/Quiet-of-far/Esurfing-go/releases) 手动上传  
![p1](/image/p1.png "界面展示")

## 构建

获取与你的设备版本匹配的 [OpenWrt SDK](https://downloads.openwrt.org)

1. 将 SDK 解压至项目根目录
2. 执行：

```bash
chmod +x ./build.sh
./build.sh
```

脚本会自动：

- 同步 `esurfing-go` 包源码到 `SDK/package/esurfing-go`
- 触发编译 `make package/esurfing-go/compile V=s`
- 输出生成的 ipk 路径

如需指定 SDK 路径：

```bash
./build.sh /path/to/openwrt-sdk-24.xx
```

支持通用壳包（`PKGARCH=all`）：

- 同一个 ipk 可用于不同 CPU 架构的 OpenWrt（前提是 OpenWrt 主版本兼容）

## 常见问题

#### Q：服务无法启动，如何查看日志？

```bash
# 查看实时日志
logread -f | grep Esurfing-go

# 查看历史日志
logread | grep Esurfing-go

# 检查服务状态
/etc/init.d/esurfing-go status
```

## 相关资源

- [Esurfing-go](https://github.com/DreamwareN/Esurfing-go)
- [OpenWrt](https://openwrt.org)
- [LuCI](https://github.com/openwrt/luci)

## 许可证

- Apache License 2.0

详见 [LICENSE](LICENSE)

## 免责声明

本项目仅用于学习和研究

使用者需自行承担使用本软件的所有法律责任和后果
