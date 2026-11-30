import Foundation

/// 版本号唯一来源 —— 复用飞牛流水线约定。
/// 每次交付 version 必须 +1，禁止重复版本号（一个版本号 = 一个唯一构建产物）。
/// 用户可在设置面板核对当前版本。
enum DYBuild {
    static let version = "v237"
    static let changes = "v237: 修①移动端推荐流合集慢/拒载+②主页作品不全(两条 v236 真机日志实锤)。①合集慢真凶=移动端 f14/f6 提的部分 mix_id 是老式 16 位 ID,series/aweme 200 len=159 {\"aweme_list\":null,\"fail_reason\":\"参数不合法\"} 直接拒(真机 mix_id=1569724621803521/1656409646504968 恒拒;19 位 7702234117978474538 则 len=1.16MB 秒回)→原生链空手只剩慢速 WebView 泵(mix/aweme 同样拒)=加载不出/极慢。修=fetchNativeMixPage 首页检测 aweme_list 空→用手里 19 位视频 id 走原生 aweme/detail(u11:3992,新增 fetchAwemeDetailNative)权威解析 aweme_detail.mix_info.mix_id 重打 series/aweme(fetchMix 记 pendingMixAwemeId,nativeMixResolveTried 防死循环)。②作品不全=v236 uifid 竞态修复已生效(403 'Uifid Not Found' 彻底消失、seed diag uifid=yes 落罐)但 post 仍 200 len=0=缺完整浏览器 cookie 上下文(罐里只有 ttwid+UIFID_TEMP,页面泵有全套所以能拿 post 数据)。修=方向A cookie 收割:首页 works 前台后台队列调 DYWebKitCookieHeader()(v228 为 TikTok 建的现成收割,含 HttpOnly msToken/odin_tt/s_v_web_id)灌进 DYProfileClient 罐(absorbWebKitHeader),原生请求与页面同源;fireWorksGET/detail 的 msToken 参数改用罐里真值(cookie+param 同源,随机假 token 与真 cookie 并存=自相矛盾指纹 v158 同款教训)"
}
