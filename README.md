# XingyiStarry Model Zoom

《湮灭之战》1.0.12 的独立 BepInEx 5 mod。单位模型切换为兵牌的相机高度阈值增加 40%。倍率硬编码，无配置文件，不依赖 MP、Rebalance 或 EarlyPatcher。

插件在游戏场景初始化时将原版 `zoom_2d_height` 乘以 `1.4`。模型、兵牌及护盾显示继续使用原版切换逻辑。

## 安装

也可直接在 [ANNW Mod Manager](https://github.com/xingyi-starry/annw-mod-manager/releases/latest) 中安装。

从 [GitHub Releases](https://github.com/xingyi-starry/annw-model-zoom/releases/latest) 下载 `XingyiStarry-Model-Zoom-<版本>-annw.zip`。此包只包含插件 DLL，需要 Windows x64 游戏已安装 BepInEx 5。

退出游戏，将 ZIP 内的 `BepInEx` 目录解压到 `AnnW.exe` 所在目录，然后重新启动游戏并进入战斗。不要将仓库源码或整个下载 ZIP 当作插件目录复制。

卸载时退出游戏，删除 `BepInEx/plugins/XingyiStarry.ModelZoom` 文件夹。

## 从源码构建

需要 .NET SDK 8。默认构建使用 `game-references.json` 固定并校验的 1.0.12 游戏程序集，并获取、校验官方 BepInEx 5.4.23.5；游戏 DLL 和 BepInEx 文件不会进入插件输出。

```powershell
.\build.ps1 -Configuration Release
.\package.ps1
```

固定游戏引用通过 GitHub Packages 获取，首次还原需要包读取权限：可登录 `gh`，或设置 `GH_PACKAGES_TOKEN`。也可使用自己已有的同版本游戏目录，脚本仍会核对引用文件的大小和 SHA-256：

```powershell
.\build.ps1 -Configuration Release -GameRoot 'D:\path\to\Tactical Annihilation'
```

生成 DLL 位于 `dist/BepInEx/plugins/XingyiStarry.ModelZoom/`，标准 ZIP 和 SHA-256 清单位于 `releases/`。

退出目标游戏后也可运行 `./install.ps1`，默认安装到相邻的 `Tactical Annihilation`，或用 `-GameRoot` 指定目录。

## 许可

本项目使用 [MIT License](LICENSE)。第三方编译与运行时依赖说明见 [THIRD-PARTY-NOTICES.md](THIRD-PARTY-NOTICES.md)。
