# 鸽子下载 · iOS

把开源项目 [GeZi-downloader](https://github.com/huaotem-bot/GeZi-downloader) 的能力重写成原生 iOS App：
粘贴夸克 / UC 网盘分享链接，免转存取直链，多连接分段下载，断点续传。

## 能做什么

- 识别夸克、UC 分享链接，自动提取 `pwd_id` 与提取码（整段分享文案也能直接粘）
- 取分享凭证 → 列目录（可进子文件夹、分页加载）→ 取文件直链
- 8 路（可调）分段下载，暂停 / 继续 / 删除，任务和进度本地持久化
- 下载完成文件落在 App 文档目录 `下载`，可直接播放、预览、分享给其它 App

## 不做什么

- 阿里云盘、迅雷云盘的分享：需要账号登录与签名，这一版没有实现，链接会被识别并提示
- 网页壳：界面全部 SwiftUI 重写，不加载任何网页做外壳

## 构建

CI 产出未签名 ipa（`.github/workflows/build-ipa.yml`，Actions 里手动 Run workflow）：
`xcodebuild -project GeZi.xcodeproj -scheme GeZi -configuration Release -sdk iphoneos CODE_SIGNING_ALLOWED=NO`

本地若改动了文件清单，重新生成工程：
`python3 tools/gen_project.py`

## 许可

本仓库是 GeZi-downloader 的衍生作品，同样以 **AGPL-3.0** 发布，见 `LICENSE` 与 `NOTICE`。
仅用于下载你本人有权访问的内容。
