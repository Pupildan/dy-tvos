import Foundation

/// 版本号唯一来源 —— 复用飞牛流水线约定。
/// 每次交付 version 必须 +1，禁止重复版本号（一个版本号 = 一个唯一构建产物）。
/// 用户可在设置面板核对当前版本。
enum DYBuild {
    static let version = "v234"
    static let changes = "v234: 作者作品/合集翻墙重开(推翻v180判死)。真因non算法版本而是shim的navigator.platform: 我们Linux armv8l→a_bogus 180被软拒, myDV抓包Win32→168验签过; 签名JS三件SHA256与myDV完全一致。开发机Node隔离探针实证init后改platform即180↔168。修=DYSigner.sign加platform参数(严格链临时切Win32签完还原,其余链不动)+全链打a_bogus长度日志供真机验;DYProfileClient新增4个原生直连接口(作品post/合集list/detail/aweme,参数1:1照抄u11.k0/h0/U/T,platform=Win32);DYWorksCapture.fetch/fetchMix并联原生直连喂现有handleWorks/handleMix解析,按响应cursor递归翻页(20页+1s节流),UI零改动;WebView泵保留兜底"
}
