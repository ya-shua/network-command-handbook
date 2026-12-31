# 网络命令手册

个人学习用的命令整理，按学习顺序排，更新后同步到这里。

## 内容

- `browser.html`：网页版三分页（eNSP / PT / 习题），双击用浏览器离线打开，不用 VS Code
- `eNSP.md`：华为 eNSP 命令（进出改名 → 文件操作 → 查看命令 → 配 IP → 静态路由 → OSPF → VLAN → DHCP → ACL/NAT）
- `PT.md`：思科 Packet Tracer 命令，同顺序同分类
- `eNSP-work.md`：5 道课后习题，答案折叠在最后
- `eNSP-requirements.md`：习题要求与打分标准，满分 100，PT 式检查点；做完实验把导出文件连同这份发给 AI 对照打分

## 本地更新方法（Windows）

第一次用：

1. 先装 Git：https://git-scm.com/download/win （一路下一步就行）
2. 把 `更新.bat` 放到你想存文档的文件夹里，双击它
3. 脚本会自动把仓库下载到同目录的 `network-command-handbook` 文件夹

以后更新：开着加速器，双击 `更新.bat`，它会自动拉最新版。

注意：

- 更新时需要开加速器（GitHub 在国内要加速器才能连）
- 更新完文档就在你电脑本地，关了加速器也能离线打开看
- 不要直接改本地仓库里的文档，改了下次更新可能冲突；要改内容跟牙膏说
