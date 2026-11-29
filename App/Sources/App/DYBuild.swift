import Foundation

/// 版本号唯一来源 —— 复用飞牛流水线约定。
/// 每次交付 version 必须 +1，禁止重复版本号（一个版本号 = 一个唯一构建产物）。
/// 用户可在设置面板核对当前版本。
enum DYBuild {
    static let version = "v235"
    static let changes = "v235: 修作品原生直连403(合集已200全通1.7MB=platform=Win32的168签名实证有效)。v234真机日志实锤: NATIVE post http=403 'Uifid Not Found'——aweme/post走G0完整链要求uifid, 但UI直走DYWorksCapture、profile(for:)无人调用→DYProfileClient cookie罐恒空(会话无PROFILE seed日志佐证); 修=fetchWorksNative前置ensureUIFID(tab/feed seed下发UIFID_TEMP)+403时1.5s重试一次(防ensureUIFID inflight分支立即放行)。日志证据: NATIVE series/aweme http=200 len=1.75MB(合集完整)但NATIVE post 403→作品仍只有WebView泵首屏42/43条=显示不完整根因"
}
