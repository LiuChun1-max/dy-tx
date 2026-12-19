# 抖音特效工作区

这里制作抖音特效和表情包。制作前查看[项目约定](AGENTS.md)，交付时按[预览验收](AGENTS.md#素材与预览验收)和[上传与发布授权](AGENTS.md#上传与发布授权)执行。

## 月光初雪

[当前作品目录](effects/moon-snow/) 对应本地网页预览版。已完成素材和网页模拟，尚未完成像塑工程、真机测试或发布。

- 打开[离线预览](effects/moon-snow/index.html)，检查月光叠层、飘雪循环、暂停与继续播放。选择本地照片后应能恢复默认背景。照片只在本地浏览器内处理。[静态预览图](effects/moon-snow/preview.png)仅供查看构图。
- [素材生成源文件](effects/moon-snow/build.py) 使用 Python 和 Pillow 重新生成素材。计划在像塑中将[月光贴图](effects/moon-snow/assets/moon.png)全屏铺底，再按文件名顺序叠加[飘雪序列帧](effects/moon-snow/assets/snow/)。这些素材用于制作工程，尚无可提交的工程包。
- 本版设计为 576 × 1024，中心留给人像，飘雪以 12 fps 自动循环，每轮 4 秒。平台投稿规格待核实。

## 表情包

[表情包目录](stickers/) 当前为空。生成方式见[表情包生成](AGENTS.md#表情包生成)。脚本将 PNG 原图和 `index.html` 写入 `stickers/<Project>/`。需要并存多个版本时，可用 `作品英文名-v2` 这样的项目标识区分目录。交付时链接到对应版本的预览页，投稿只选该版确认的成品。

## 像塑工具

运行 [studio.cmd](studio.cmd) 可启动 D:\ai\app\DouyinAR\Studio\electron 下的像塑 10.0.1。程序从已验证数字签名的官方安装包解压，未替换系统关联。安装包保存在 D:\ai\app\DouyinAR\setup。
