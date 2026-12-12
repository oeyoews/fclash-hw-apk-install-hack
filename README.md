# FlClash 改包名重打包

在华为等机型上，原版 **FlClash**（安装包名 `com.follow.clash`）可能被系统安全扫描标记为「有毒」或高风险。本目录提供**仅修改安装包名**后的重签名 APK，以及一键重打包脚本，便于绕过基于包名黑名单的拦截。

> **说明**：重打包 APK 使用本地自签名证书，与官方签名不同；应用内部类名与 Flutter 通道仍为 `com.follow.clash.*`，仅 **AndroidManifest 中的安装身份（package）** 与相关 Provider / 权限前缀已变更。

## 包名对照

| 项目 | 值 |
|------|-----|
| 原版包名 | `com.follow.clash` |
| 修改后包名 | `com.oeyoews.netk` |
| 原版 APK | `FlClash-0.9.5-android-armv7.apk` |
| 可安装 APK | `FlClash-0.9.5-armv7-com.oeyoews.netk.apk` |

新包名可与原版**同时安装**（视为两个不同应用）。

## 安装（华为手机）

1. 将 `FlClash-0.9.5-armv7-com.oeyoews.netk.apk` 传到手机。
2. 在文件管理器中打开并安装；若提示「发现病毒」或风险应用，在纯净模式 / 应用安全相关设置中选择**继续安装**（或临时关闭「纯净模式」「增强防护」后再试，因机型与 EMUI/HarmonyOS 版本不同，菜单名称可能略有差异）。
3. 若仍无法安装：系统可能除包名外还根据 VPN 权限、应用特征或证书策略拦截，需从 [FlClash 源码](https://github.com/chen08209/FlClash) 自行修改 `applicationId` 与应用名称后编译。

## 目录说明

| 路径 | 说明 |
|------|------|
| `FlClash-0.9.5-armv7-com.oeyoews.netk.apk` | 已改包名并签名的安装包（推荐安装此文件） |
| `FlClash-0.9.5-android-armv7.apk` | 原始下载包（脚本默认输入） |
| `repack-change-package.sh` | 重打包脚本 |
| `tools/apktool.jar` | Apktool 2.9.3 |
| `tools/uber-apk-signer.jar` | APK 签名工具 |
| `tools/release.keystore` | 本地签名密钥库（密码见下文，**勿用于公开发布**） |
| `apk_nores/` | 脚本解包/构建临时目录（可删除） |

## 自行重打包

### 环境要求

- **Java 21**（本脚本通过 `mise exec java@21` 调用）
- **Python 3**
- `tools/` 下的 apktool、uber-apk-signer（未提交到 Git 时见仓库根目录 [.gitignore](.gitignore) 中的下载说明）；`release.keystore` 缺失时由脚本依赖的签名步骤报错，可用 `keytool` 按 README「签名密钥」一节自行生成

### 命令

```bash
cd /path/to/fclash
./repack-change-package.sh
```

指定其他源 APK：

```bash
./repack-change-package.sh /path/to/other-flclash.apk
```

成功后输出：`FlClash-0.9.5-armv7-com.oeyoews.netk.apk`。

### 签名密钥（仅本地测试）

脚本使用 `tools/release.keystore`，默认口令均为 `android`，别名 `release`。**不要将此 keystore 用于生产或上传商店。**

## 技术说明

1. 使用 `apktool d -r` 解包，**不重新链接资源**，避免改包名后 `aapt` 资源包名不一致导致编译失败。
2. 在二进制 `AndroidManifest.xml` 中对下列字符串做 **UTF-16 等长替换**（新包名必须与 `com.follow.clash` 同为 **16 个字符**）：
   - 根 `package`
   - 自定义权限与 Provider `authorities` 等前缀
3. 不修改 `Activity` / `Service` 的 `android:name`（仍为 `com.follow.clash.*`），以保证 Flutter 与原生代码中的 Method Channel（如 `com.follow.clash/core`）继续工作。
4. 使用 uber-apk-signer 进行 zipalign 与 v2/v3 签名。

### 更换其他包名

编辑 `repack-change-package.sh` 中的 `NEW_PKG`，**新字符串长度必须为 16**（与 `com.follow.clash` 一致）。例如：

- `com.oeyoews.netk`（当前使用）
- 自行设计的 16 字符包名（格式通常为 `com.xxx.yyyyyyy`）

修改后重新运行脚本即可。

## 限制与免责

- 本仓库**不包含** FlClash 源代码，仅对既有 APK 做 manifest 层面的安装身份修改。
- 华为等设备仍可能因 VPN/代理类权限、启发式检测或应用名称「FlClash」而报警，改包名**不能保证**在所有系统版本上通过扫描。
- 请遵守当地法律法规与软件许可协议，仅在你有权使用的副本上操作。

## 版本信息

- 基于 APK：`FlClash` **0.9.5**（`versionCode` 2026113607），**armeabi-v7a** 构建。