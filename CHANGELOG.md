# 版本变更记录

| 版本 | 内容 | 日期 |
| ---- |  ---- |  ---- |
| 0.0.1 | 第一个版本 | 2021-01-27 |
| 0.0.2 | 新增appstore判断 | 2026-06-12 |
| 0.0.3 | 修复屏幕宽、高度获取异常，支持 iOS 15 以上 | 2026-10-01 |
| 0.0.4 | 【破坏性变更】移除 HMNameSpace 命名空间，所有扩展方法和属性统一改为 hm_ 前缀直接调用（`.hm.xxx` → `.hm_xxx`）；Date 的 `changing` 更名为 `hm_changingOrNil`；UIButton 的 `target` 更名为 `hm_target`；UILabel 的 `getEstimatedWidth` 更名为 `hm_getEstimatedWidth` | 2026-12-28 |