# PrisonFLEX Ning 修复版

基于公开的 [FLEXTool/FLEX](https://github.com/FLEXTool/FLEX) 与 [Uraniumm/PrisonFLEX](https://github.com/Uraniumm/PrisonFLEX)。

## 本版改动

- FLEX 中文界面：工具栏、窗口管理、视图层级、网络历史、文件、数据库、运行时、日志、钥匙串和常用弹窗文案。
- 选择窗口不再依赖私有 `allWindowsIncludingInternalWindows:onlyVisibleWindows:`；同时收集 UIApplication 窗口与连接场景窗口。
- 选择点改用目标视图的实际坐标和 `pointInside:`，修复弹窗/键盘/变换视图层级容易抓不到的问题。
- FLEX 窗口层级提升到状态栏之上，避免 Alert/键盘覆盖在 FLEX 上方导致无法选择。
- 三指长按 loader 增加 Scene 兜底；FLEX 自己的窗口不重复挂手势。

## 触发

注入后将 App 置于前台，使用三指长按约 0.35 秒呼出 FLEX。进入「选择」模式后点击弹窗或键盘区域，随后用工具栏查看层级/对象。

## 许可证

FLEX 原项目许可证与原作者署名保留；loader 使用原 PrisonFLEX MIT 许可。作者：Ning；原作者署名为 Ning&temp1122-sys。
