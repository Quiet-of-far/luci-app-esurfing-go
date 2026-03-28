# LuCI App Esurfing-Go

基于 [esurfing-go](https://github.com/DreamwareN/Esurfing-go) 项目的 OpenWrt LuCI 应用。

为用户提供开箱即用的web界面。

## 快速开始

如果你的设备是x86-64，可以直接在releases中下载ipk安装

#### 其他设备架构

1. 从 esurfing-go 项目编译或下载你需要的架构的二进制
2. 将二进制放入 `files/usr/bin/esurfing-go`
3. 按以下方法构建 ipk

#### 前置要求

1. **OpenWrt SDK** - 与你的设备架构匹配
   - 下载：https://downloads.openwrt.org/

2. **Esurfing-go 二进制** - 对应你的设备架构
   - 下载：[Esurfing-go Releases](https://github.com/DreamwareN/Esurfing-go/releases)

#### 构建

##### 1 解压并进入 SDK

```bash
tar xf openwrt-sdk-*.tar.xz
cd openwrt-sdk-*/
```

##### 2 Clone 本仓库到 package 目录

```bash
git clone https://github.com/Quiet-of-far/luci-app-esurfing-go.git package/esurfing-go
```

##### 3 放入 esurfing-go

获取对应你设备架构的 `esurfing-go` 二进制文件，放入：

```bash
# 从发布版本下载（推荐）
https://github.com/DreamwareN/Esurfing-go/releases

# 设置执行权限
chmod +x package/esurfing-go/files/usr/bin/esurfing-go
```

##### 4 更新 feeds（如果需要）

```bash
./scripts/feeds update base luci packages
./scripts/feeds install -a
```

##### 5 执行构建

```bash
make package/esurfing-go/compile V=s
```

如果遇到错误，可以尝试清理后重新构建：

```bash
make package/esurfing-go/clean
make package/esurfing-go/compile V=s
```

##### 6 获取编译产物

生成的 `.ipk` 文件位置：

```bash
bin/packages/<ARCH>/base/esurfing-go_*.ipk
```

例如 x86-64：

```bash
bin/packages/x86_64/base/esurfing-go_25.11.4-r1_x86_64.ipk
```

## 常见问题

#### Q：能否直接使用网页上传二进制？

A：暂不支持。需在构建时手动放入 `esurfing-go` 二进制文件。未来可能考虑。

#### Q：编译时找不到依赖怎么办？

A：确保已执行：
```bash
./scripts/feeds update base luci packages
./scripts/feeds install -a
```

#### Q：服务无法启动，日志在哪看？

连接到路由器：

```bash
# 查看实时日志
logread -f | grep esurfing-go

# 查看历史日志
logread | grep esurfing-go

# 检查服务状态
/etc/init.d/esurfing-go status
```

## 相关资源

- [Esurfing-go](https://github.com/DreamwareN/Esurfing-go)
- [OpenWrt](https://openwrt.org)
- [LuCI](https://github.com/openwrt/luci)
- [OpenWrt Package 开发指南](https://openwrt.org/docs/guide-developer/packages)

## 许可证

- Apache License 2.0

详见 [LICENSE](LICENSE)。

## 免责声明

本项目仅用于学习和研究

使用者需自行承担使用本软件的所有法律责任和后果。
