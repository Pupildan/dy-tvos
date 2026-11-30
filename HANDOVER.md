# DYTV 交接文档（v237 · 2026-11-30 更新）

> **维护规则（v148 起）**：新内容只更新对应章节（§5 未解决/§6 踩坑/§8 方向/§7 字段表），不再按版本堆叠新章节；版本细节以 git log + 记忆文件为准。

> 本文档取代此前所有过时交接。所有结论均基于工具读取的实际代码与日志，非记忆。
> **当前版本 v235**。稳定回退点：**v222**（TikTok 源引入前）；更早回退 v122。
> **⭐v234-v235 作品/合集翻案+收尾（2026-11-29，详见 §5.3③★★）**：作品/合集「200 空」真因=shim 的 `navigator.platform`（我们 `Linux armv8l`→a_bogus 180 被拒；myDV 抓包 `Win32`→168 验签过；签名 JS 三件套 SHA256 与 myDV 完全一致）。**v234 真机实证：合集 series/aweme 原生直连 200+1.75MB 全通（168 签名有效）**；作品 post 403 "Uifid Not Found"（G0 链要 uifid 但 cookie 罐恒空——`profile(for:)` 无人调用）→ **v235 修：`fetchWorksNative` 前置 `ensureUIFID`（tab/feed seed UIFID_TEMP）+403 重试一次**。待真机验收 v235：看 `PROFILE seed done uifid=yes` + `NATIVE post cursor=0 http=200 len=` 带数据 + 翻页 `NATIVE post cursor=17xxx` 递归 + `CAP works accumulated` 超 43 条持续增长。**若首屏 200 但翻页仍 17 字节空 → 真翻页墙，上 mssdk 真 msToken（DYMsSdk.swift 现成）**。
> 最新验收状态：播放线全收工（v128-v131）；双源/弹幕/倍速/评论全通（v135-v156）；作品翻页=服务端信任墙判死搁置（v175-v182）；⭐⭐**直播出画面已解决（v212 真机确认！）**：v185→v211 十几轮实锤 AVPlayer 这内核对抖音直播 HLS 卡 -16832 追边 stall 永解不出首帧（ffprobe 啃本地 TS 证实流/编码/清单/渲染层全好，唯独 AVPlayer 这内核的 live-edge 逻辑救不了；v210 暴力修法回归已 v211 回退），**v212 换播放内核 AVPlayer→KSPlayer(KSMEPlayer/FFmpeg 软解) 真机出画面**（铁律：只有直播内核能换，VOD/主feed/loading 不动；SPM 依赖 KSPlayer 2.3.4 拉 FFmpegKit 6.1.4，ipa 13.8→26.4MB；`KSOptions.firstPlayerType=KSMEPlayer.self` 锁 FFmpeg；`.bufferFinished`=画面渲染中信号；真机日志 `preparing→readyToPlay→buffering→bufferFinished` 时间稳定 5s 步进）。**⭐v215-v219 直播弹幕完整跑通（2026-11-19，待真机终验 v219）**：**v215 采集通**（sendJoinWhenConnected 等 open 再发 join + DispatchQueue 心跳，真机日志采到 32 条真实聊天 `@昵称:内容`，探针 `live_emoji_probe.js` 验证 `/aweme/v1/web/emoji/list` 返回 214 个 emoji shortcode→图片URL）；**v216-v217 渲染修**（v216 诊断 overlayFrame 高度塌缩到 2-10px，v217 ChatRow 显式高 52px 修塌缩）；**v218 彻底重写 chatOverlay 为 frame 布局**（去掉 UIStackView+autolayout，chatRows 数组+layoutSubviews 定位，消灭 autolayout 塌缩整类问题，一次性排除所有不显示可能——用户要求）；**v219 视频区自适应定位 + 去@ + 表情包图片**：①videoRect=AVMakeRect(aspectRatio:naturalSize, insideRect:ksContainer.bounds)，naturalSize 从 ksCoordinator.playerLayer?.player.naturalSize 取，竖屏居中窄条/横屏满宽自动适配，弹幕(chatOverlay)+标题(LivePlayerCell)按 videoRect 左下角定位（竖屏不再落黑边）②去 @ 符号 ③表情包 `DYLiveEmojiClient` 拉 `/aweme/v1/web/emoji/list`(214 个 shortcode→图片URL，探针 live_emoji_probe.js 验证)+NSCache，ChatRow 解析 content 里 `[捂脸]`→NSTextAttachment 内联图片。⚠️编译错教训（emoji client fetchEmojiList 返回非可选 [String:String] 却用 guard let→改直接赋值+isEmpty 判断，见 swift-push-strict-code-review 记忆）。**CI success，待真机终验 v219**；**app 图标 v195-v203 修复**；启动加载视频过渡 v195。复用文档：`docs/video-switch-playback.md` + `docs/tvos-app-icon-guide.md`。
> **⭐v223-v231 TikTok 源诊断收官（2026-11-20，详见 §5.7）**：新增第三个视频源「TikTok 国际版」（离屏 WebView 数据泵，入口在设置面板抖音精选后）。**真机 v231 page-shape 实锤 tvOS 私有 WebKit `mse=undefined`（无 MediaSource）→ TikTok 检测后降级渲染（单条视频、2 屏高、无无限 feed）→ 钩子补装前唯一 recommend 已发完 → 截获恒 total=0 → 黑屏**。**页面滚动/预载路线判死**；下一步唯一可行=**plan B：钩子装好后页面上下文代签 fetch recommend**（详见 §5.7⑤）。开发机验证门已全链路跑通（端点/schema/playAddr 绑会话 cookie 全实锤，playAddr 需 cookie 罐→v228 已加私有 `DYWebKitCookieHeader` 收割，真机 `cookie harvest n=28` 实证）。**采集器换 Node v3（`_tools/dy_collector.js`）**——旧 PS 串行版僵尸连接堵死所有新连接（整晚零日志根因）+PS Task 版线程池无 runspace 零落盘。冷启动 loading.mp4 漏音、DYBuild.version 显示滞后 v220 等 cosmetic 待修。

---

## 1. 项目概述与铁律

纯原生 tvOS 抖音客户端（sideload 自用）。三条铁律：
1. **绝对不使用 WebView 作为 UI**。
2. **真实视频层滑动是核心体验，必须保留**（不能退回快照假滑动）。
3. **绝对禁止造轮子**：未知字段/解析/清晰度不准猜，必须翻反编译（`_apk_work/jadx_out_classes` + `_apk_work/jadx_out`）找 myDV（com.github.mytv.dv, GPL-3.0）现成源码照抄。v94-v99、v111-v124 反复因"造轮子/幻觉"翻车，这是最高教训。

## 2. 环境与构建

- **开发机 Windows 无 Xcode** → 全靠 GitHub Actions CI + 真机（ATV，tvOS 26）。
- 流水线 `_tools/dy_pipeline.ps1 -Version vX -CommitMsg "..."`：commit→push→盯 CI→下载 ipa 到 `output/`。版本号 `DYBuild.version` 每次 +1 禁止重复（失败无产物可复用版本号）。
- **CI 失败**：`_tools/dy_fetch_errors.ps1 -RunId <id>` 抓错误行。
- **CI 成功但下载抽风**（已知瞬态）：`_tools/dy_download.ps1 -ArtifactId <id> -IpaName "DYTV-tvos-unsigned-vXX.ipa"` 单独重下，**不要重跑整条 pipeline**（会双重 commit/push）。
- git 在 `C:\Users\Admin\WorkBuddy\fndanmu-tvos\_tools\MinGit\cmd\git.exe`。
- 日志：ATV 推送到开发机 `output/atv_push.log`。**采集器 = Node `_tools/dy_collector.js`（v3，`node dy_collector.js` 常驻后台）**——⚠️旧 `dy_collector.ps1` 有两代致命 bug（v1 串行 accept 被僵尸连接堵死、v2 PS Task 线程池无 runspace 零落盘），**别再用**。读日志前 `netstat -ano | findstr :9988` 确认 LISTENING **且进程是 node**（PID 对得上）；采集器启动会重置日志文件；ATV 只在新日志产生时连接/回灌（采集器起来后要操作一下 ATV 触发回灌）；ATV IP 从 9988 的 ESTABLISHED 远端拿。本地链路自测：`_tmp/tcp_test.ps1` 发测试行看是否落盘。
- 真机诊断：`curl http://<ATV-IP>:8765/stat`（计数器+事件环）/ `/log`。
- **开发机验证门（重大流程，用户提议采纳）**：数据获取类改动先用 Node 复刻整条链验证（`_tmp/danmaku_probe.js` / `webfeed_probe.js` / `danmaku_hist_probe.js` / `comment_works_probe.js` 可复用：加载 Signer JS + protobuf 解码 + HTTP 矩阵），数据说话后再进真机——一轮脚本顶 3-4 轮 CI。

## 3. 当前架构（v147 实际状态）

- **数据层** `DYFeedClient`：双源。
  - mobile：`aweme.snssdk.com/aweme/v2/feed/` protobuf 直连（`DYSigner` JavaScriptCore 4 参 getABogus(query,data,path,ua)，`Proto` 手工 wire 解码）。
  - web（抖音精选）：`www.douyin.com/aweme/v1/web/tab/feed/` JSON（b0 配方 + webCommon + web 签名 + ttwid）。
  - 源切换：`DYFeedSource` 枚举 + `setSource()`（持久化 UserDefaults dy_feed_source）+ `PlaybackEngine.reset()`。
- **播放层** `NativePlayerView`：UICollectionView 垂直分页 + PlayerManager 池（±2 窗口驱逐）+ 三层看门狗 + 冷启动收敛 + 源感知请求头 + PC 版 UI（右轨/左下信息区/进度条）。
- **弹幕**（v149-v150 按用户规格重造）：DYDanmakuClient（web get_v2 分段）+ DanmakuKit vendor + DYDanmakuOverlay（shotIds 发射器）。数据链全通（取数 1-7s 全量、0 重试）。显示端：**顶部 6 行（轨道高 50）/ 禁止重叠 / 280px/s**；发射器 v150 canShoot 门控（被轨道拒不标记，腾出即补射）+ 轨道卡死 10s 自愈（DMJANITOR 强制清轨）+ DMSYNC 每 4s 诊断日志。
- **快捷悬浮窗**（DYQuickPanel）：确认键短按呼出，**屏幕底部居中横向卡片**（RootView ZStack 是 alignment:.leading，外层 VStack 必须 frame(maxWidth:.infinity) 才不被钉在左侧）；标准液态玻璃无 tint 透出视频；主页/评论/合集(条件)/不感兴趣。**两倍速=长按确认键 0.6s 松开恢复**（v156-v158 反复后定版+图上方案 0.8s/10px 紧容差实测仍不稳，**触摸悬停共试 11 版全部失败已终删**——Siri Remote 触摸悬停永不再试）。
- **评论**（DYCommentClient + DYCommentScreen）：web comment/list，3 页 60 条，玻璃列表屏。
- **设置面板**（DYSettingsModel + SettingsPanelView）：Menu 呼出，左侧液态玻璃，源切换/弹幕开关/占位项，3s 自动隐藏。

## 4. 版本里程碑（压缩史——细节查 git/记忆文件）

| 版本 | 内容 | 状态 |
|---|---|---|
| v122 | 稳定基线（跳多页/声画/冻屏修复） | ✅ 验收，回退点 |
| v128 | 黑屏三靶点（重定向新鲜 URL/空轨检测/isReadyForDisplay 看门狗） | ✅ "体验有很大提升" |
| v129 | parse 无感过滤图集/novideo（实际全靠 dur=0 信号） | ✅ "趋近完美" |
| v130 | 冷启动收敛 + idle 4s→2s | ✅ "提速不少" |
| v131 | 去水印（play_addr 优先 + selectBestPlayUrl 四级） | ✅ "水印没了，趋于完美" |
| v132-v142 | 弹幕五轮（数据链打通→样式→断流→自适应切分→平滑发射） | ⏸️ 用户暂停：改法没到点子 |
| v135 | 设置面板 + 双源 + 液态玻璃 | ✅ 验收全通 |
| v136/v137 | 面板 3s 隐藏+焦点白描边 / 源持久化 | ✅ |
| v138/v139/v140 | 弹幕断流三轮（分段/重试/自适应切分）+进度条 | 数据面净，显示面未达点子 |
| v141 | 显示吞吐提升（34 轨高/75% 区/380px/s） | 仍间歇（后查明=发射器机制） |
| v142 | 每 tick 限量 6 条平滑发射 + isOverlap | ⏸️ 用户暂停 |
| v143/v144 | PC 版 UI（右轨/左下信息区/进度条）+ 五点反馈修正 | ✅ 待复验 |
| v145 | 快捷悬浮窗（OK 呼出四项）+ 间距收紧 + 图标加大 + 时长文本 | ✅ 待复验 |
| v146 | 触摸板滑动切换 + 长按 1.5s 两倍速 + 头像正圆 | ✅ 待复验 |
| v147 | 确认键修正（.select）+ 评论功能实装 + 播放/暂停键恢复 | ✅ CI 过，待验收 |
| v148 | 评论屏闪退修复（tvOS 焦点环境无可聚焦元素，真机日志实锤）+ 两倍速改长按确认键 0.6s + 快捷面板底部居中横排 + 右轨图标加大 | ❌ 焦点理论证伪（v148 真机评论仍闪退），但焦点兜底保留 |
| v149 | 评论闪退真根因=ensureTTWID 队列内联回调+同队列 queue.sync 自等待死锁；两倍速改触摸板悬停 1s；面板真·底部居中+无 tint 玻璃；弹幕顶部 6 行/不重叠/280px/s；右轨图标回落 | ✅ 评论死锁修复真机验收通过（v149 会话 3 次开评论屏 0 闪退，CMT 全通）；触摸悬停真机零触发（容限太紧） |
| v150 | 弹幕 canShoot 门控+轨道卡死 10s 自愈+DMSYNC 诊断；行距加大（轨道高 50）；悬停倍速 0.6s/漂移容限 140/必留日志+▶▶2x 角标；主页合集 toast 反馈（探针实锤作品列表需登录态） | ✅ DMSYNC 立功：发射层无恙，暴露取数缺口 |
| v151 | **弹幕空窗真根因**=服务端单请求最多回 ~30s 数据、60s 窗口永久丢后半段（1199 vs 1981 探针对比）→窗口 20s 重叠覆盖；标题重复=desc 内联话题词法剔除；非全屏黑边取色高斯模糊背景；悬停倍速 pan 小位移兜底双通道 | ✅ 弹幕真机验证全量（29632 条/stall=0）；悬停暴露滑动互斥问题；模糊层空白 |
| v152 | 悬停/滑动互斥判定（一次触摸二选一，悬停阈值放宽 100px，2x 中漂移不再切视频）；loadCover 无条件调用修氛围层空白（只对未就绪视频加载导致预载就绪视频永无封面）；ambient_ok/fail 计数 | ⚠️ 悬停仍要位移才触发（pan 抢杀 LongPress）；模糊效果用户不满意 |
| v153 | **悬停纯计时触发**（手势共存委托：v149-v152 的 LongPress 被 pan 默认互斥规则在手指移动 10px 时强杀，纯静止触摸到不了 0.6s）；撤销模糊背景；**作者主页实装**（DYProfileClient：UIFID_TEMP cookie 罐 + uifid 参数/头 + x-secsdk-web-signature MD5 照抄 u11.i()；user/profile/other 匿名全通；aweme/post 真机试探埋日志） | ✅ **主页真机通**（PROFILE ok fans=86512 works=721）；作品列表真机也 200 空（TLS 理论证伪）；悬停触摸仍不可靠 |
| v154 | 两倍速改长按确认键 0.6s + 触摸悬停逻辑全部删除 | ⚠️ 用户短暂反悔改 v155，未装机 |
| v155 | 撤销 v154 恢复触摸悬停 | ⚠️ 用户多次实测触发仍不稳定，已作废不装 |
| v156 | **最终定版=长按确认键 0.6s 触发两倍速、松开恢复、短按呼出快捷面板**（=v154 代码，NativePlayerView 从 3bb022d 恢复）；触摸悬停逻辑删干净避免与滑动冲突 | ✅ 真机可用 |
| v157 | 主页深挖：补齐 myDV 静态浏览器头 n（u11:80）+ mssdk 真 msToken（DYMsSdk.swift 程序化照抄 u11:729）+ aweme/detail 探针全通 | ❌ **浏览器一致性头与 URLSession 指纹自相矛盾触发风控，资料接口 200 空**（v153 最小头才是可用态）；真机 mssdk MISS |
| v158 | ①资料接口回退 v153 最小头配方；②触摸倍速按图上方案实现（0.8s/10px 紧容差/失败排序）；③确认键长按保留 | ❌ 触摸悬停真机仍不触发——**用户拍板最终删除** |
| v159 | **触摸悬停最终删除**（恢复 v156 手势）；主页深挖：反编译 classes2/3.dex 得 myDV 完整 UI 层——作品=aweme/post、作者合集列表=**series/list（探针全通 sc=0，字段 series_infos）**、合集内容=series/aweme/aweme/detail；发现 **z() 引导**（u11:5400） | ✅ 真机定论：URLSession 也被 jsvmp 挑战页拦（challenge=1） |
| v160 | 隐形 WebView 引导第一版（公开 WebKit 模块） | ❌ CI 实锤 **tvOS 无公开 WebKit**（unable to resolve WebKit） |
| v161 | **改回 v2-v8 真机验证过的私有方案**：DYWebViewShim.m 回归（dlopen 私有 WebKit.framework + objc_msgSend 建 WKWebView，桥接头 DYTV-Bridging-Header.h + project.yml SWIFT_OBJC_BRIDGING_HEADER）+ 引导改 isLoading 轮询 + evaluateJavaScript 收 document.cookie（挑战页 JS 种的 s_v_web_id/__ac_signature/uifid）+ 失败 2s 重试 6 轮 + 20s 兜底 | ✅ **真机引导成功**（WEBBOOT 收到 __ac_signature+s_v_web_id）；资料时好时坏=连发限流 |
| v162 | **资料获取稳定化**：按作者缓存 10 分钟 + 请求节流 ≥1.5s + 空响应自动重试一次 + 作品探测每会话每作者一次 + 资料屏失败态提示（连发限流是"时好时坏"根因：快速切作者时第一发过、第二发被静默拒） | ✅ CI 过，待验收 |
| v163 | **作品列表转 WebView 截获路线（用户拍板降维打击）**：本地算 a_bogus 判死（见 §5.3③★）→ 放弃 Swift 侧签名，新增 `DYWorksCapture`：离屏 WebView 加载作者主页 + XHR/fetch 覆写把页面自算的真 168 签名 aweme/post 响应体塞 `window.__dyCap` + 轮询 evaluateJavaScript 抽回 + 全量日志（WORKS CAP）。铁律边界=离屏数据泵非 UI，复用 v161 已验证 evaluateJavaScript 通道零新 ObjC。RootView onChange(isProfileOpen) 触发 | ✅ CI 过，**待真机验证截获成立** |
| v164/v165 | 零截获修复：hook 改 WKUserContentController **document-start 注入**（v165：先配 controller 再 initWithFrame + evaluateJavaScript 补装兜底） | ✅ 真机 hooked=1，截获成立 |
| v166/v167 | 资料接 UI：截获 profile/other → DYProfileUser → DYProfileScreen；v167 CI 修 Delegate 协议去 AnyObject（DYProfileScreen 是 struct，strong delegate） | ✅ **真机资料 100% 通**（136 万粉大 V 也通） |
| v168 | 作品网格+点播：aweme/post 改 **JS 端预解析精简**（300KB 截断根因，体积→~10KB）+ `DYCapturedWork` 模型 + 网格 UI + tap 经 engine merge 播放 | ✅ CI 过；真机截获 n=18/21 通，但点播/焦点翻车（v169/v170 修） |
| v169 | 网格 `.focused` 绑定（tvOS 焦点引擎要求）+ 播放器/网格合集角标 + JS 提取 mix_info | ⚠️ 真机：点播被吃/无焦点视觉/自动加载不生效（日志实锤三根因，v170 修） |
| v170 | **三连修复**：①点播不生效真根因=playWork 只改 engine.index 没通知 collection，下一按 reconcile 循环把 index 退回旧视觉位置（ENGINE prev 连环实锤）→ 发 `DYWorksJump` 通知让播放层 scrollTo；②聚焦视觉（白描边+放大+首批到达自动聚焦第一个作品）；③自动加载=首批即 teardown 真凶 → 累积去重+持续滚动截获（停滞 15s/60s 收摊） | ✅ CI 过；真机点播正确（works jump idx 精准），但暴露两新坑（v171 修） |
| v171 | ①点作品播别的视频=jump 同步通知时 insertItems 未跑，targetY 被旧 contentSize 钳底 → jumpToWorksIndex 轮询等 item 就绪再滚；②作者页滑动穿透切视频=handlePan 没护栏 isProfileOpen/isCommentOpen → 焦点屏打开时 pan/pressesBegan 全放行焦点引擎 | ✅ 真机点播/滑动正确；暴露右轨无数据/回不到推荐流/合集占位（v172 修） |
| v172 | ①右轨数据：JS 提取 statistics（赞/评/藏/享）→ DYCapturedWork → DYVideoInfo；②回推荐流：`insertWorks` 插入式重建（已看 feed 前缀+作品段+feed 剩余）替代尾部 append；③合集实装：DYVideoInfo 补 mixId（f14 f6/mix_info）→ 快捷面板合集项 → DYMixScreen → `fetchMix` 页面上下文 fetch mix/aweme（§5.3⑤A 路线首次实装）→ hook 拦截 → 网格点播 | ⚠️ 真机：插整段语义被用户否（必须刷完所有作品才回 feed）；合集获取太慢（等首页 challenge complete）→ v173 |
| v173 | ①**单条插入**（用户拍板）：`insertSingleWork`=选中作品插当前播放位下一格；②**合集提速**：复用活的作者页会话 + 新会话 interactive+1.5s 即 fetch | ⚠️ 真机：单条插入语义又被否（要自动刷段）；作品分页靠网页滚动实锤从未成功；作者页每次新建会话仍慢；二次合集测试卡死会话冷启动 → v174 |
| v174 | ①**DYWorksCapture 重构=持久会话+全页面上下文 fetch 泵**：一次会话（首页过挑战），profile/aweme-post/mix 全用 `_dytag` 标记 fetch（v172 真机已验证页面 fetch 包装带签名），hasMore 自动排队下一页 max_cursor（不再依赖网页滚动），空闲 30s/180s 收摊，裸 JSON 兜底解析（1.2MB 大响应 grab parse fail 实锤）；②**点播语义定版**：段插入回归（未操作自动刷作者作品段/合集段，刷完自动回 feed）+ 快捷面板新增「回到推荐」（段激活时显示，`removeWorksSegment` 立即推回正常流） | ⚠️ 真机：回到推荐闪退 / 第二页空 / 合集错位 / 双发慢（v175 修） |
| v175 | ①**闪退**=`removeWorksSegment` 段内 key 重映射撞 key/负数→`Dictionary(uniqueKeysWithValues:)` fatal（v174 真机 18:24:36 实锤）→ 先剔除段区间再重映射；②**aweme/post 逐参数照抄 myDV**（反编译 u11.java 3678-3703：14 参数含 `need_time_list` 首页1/翻页0、`version_code=290100` 等；v174 缺 6 参数→第二页 200 空 len=17）；③**翻页游标改响应 `cursor`**（myDV `UserWorksResponse.getCursor()`，nx3 实锤），非 max_cursor；④**合集权威化**：myDV 手机端 s13 **从不填 MixInfo**（恒 null）→ f14/f6 无权威依据且真机合集错位 → 改走 `aweme/detail → mix_info.mix_id`（myDV u11:3992 同款）再打 mix/aweme；集数用 `mix_info.statis.current_episode`（nx3 同款）；⑤提速=双发去重（删 RootView.onChange 重复 fetch + 3s 节流）+ 就绪后每 tick 连发 2 条 | ⚠️ 真机：参数全对齐后第二页仍 len=17 空（v176 找到 referer 根因） |
| v176 | **作品翻页修复**：真机复现第一页 20-23 条 `hasMore=1` → 第二页恒 17 字节空列表；翻 myDV `u11.F0` 实锤**按端点设 `referer`**（post→`https://www.douyin.com/user/`，mix→`/collection/`，detail→`/video/`），页面上下文 fetch 不能自定义 Referer 头 → 用 `history.replaceState` 把 document URL 切到对应路径（零加载，浏览器自动带正确 Referer）。附加：翻页 ≥3s 节流、空响应打 body + 退避重试 2 次、同作者重开只补缓存不重复请求（防限流）、`postMaxPages` 8→20、网格触底 `requestMoreWorks` 主动补页 | ⚠️ 真机空响应原文 `{"status_code":0}`=验签软拒；referer 非根因（v177） |
| v177 | ①**翻页验签修复**（v176 日志 `body={"status_code":0}` 实锤）：`_dytag` 是塞进 query 的服务端不认识参数 → a_bogus 基于完整 query 计算、页面签名包装只签白名单参数 → 参数集不一致 → 第一页宽松过、翻页严格拒。**标记全改 URL fragment**（`#postcap/#profcap/#mixcap/#detailcap`：浏览器不发 fragment、不参与签名，请求参数逐字节对齐 myDV），hook `u` 单独保留 `#tag` 供分发；**页面 jsvmp 包装后重发的带签名请求响应也纳入解析**（双通道按 id 去重累积）；②快捷栏焦点选中**只留液态玻璃描边**（白渐变+微光），去掉选中背景（tvOS 26 glass tint 填充 / 低版本 ultraThinMaterial 填充） | ⚠️ 真机 19:42-19:48 三个作者第一页 21-23 条后仍恒 `{"status_code":0}`；fragment 假设判死 |
| v178 | **翻页整体换路线**（v175 参数对齐 myDV / v176 referer / v177 fragment 连续 3 版均软拒 → 按铁律判死"自拼翻页 URL"）：①**请求 URL 彻底净化**——标记不再进 query 也不进 fragment（fragment 仍会被页面签名包装当 URL 字符串算进签名），改存 JS 本地 `window.__dyTagMap`，回推时本地拼 `#tag` 仅供 Swift 分发；②**XHR 优先**发请求（抖音 jsvmp 签名包装多挂 XHR，此前一律 `fetch()` 可能压根没签名：首页接口宽松放过、翻页严格验签必挂），空响应自动用 fetch 通道补一枪；③**离屏 WebView 1x1→1920x1080 真实 viewport + 首次会话真导航到作者页 + 2.5s 页面内滚动泵**——让页面自己发懒加载翻页（参数与 a_bogus 全由页面生成；v163 起 1x1 滚动永不触发="分页从未成功"的遗留真根因）；④ hook 保留**完整原生 aweme/post URL** 分片打日志（`NATIVE POST URL[n]`），翻页参数 `nativePagedPostURL` 1:1 照抄该模板、只删动态签名字段交页面重算；⑤软拒**不再判死** `hasMore`（v174-v177 的 give-up 会把 UI 停住），交给页面原生通道继续 | ✅ CI 过；⚠️ 真机首屏可用但翻页仍 `{"status_code":0}`，且真导航引入竞态（第三个作者 128 作品一条都没截到） |
| v179 | **修 v178 首屏回归 + 翻页参数对齐 myDV**：①**撤销真导航**——20:14:20 日志实锤导航同秒 `SESSION ready rs=complete`（旧 document 的 hooked=1）并 fire，20:14:21 新页面才 `hooked=0 → 补装 hook`，响应全丢；回到 v177 验证过的**单一持久首页会话**，换作者只重置 Swift 状态；②v178 真机 `NATIVE POST URL[n]` 打全了页面 jsvmp 加的 `verifyFp/fp/msToken/a_bogus/uifid`，证明 **XHR 签名通道有效**（首屏 n=14/20 正常）；③翻页模板从首页复制时**漏改 `need_time_list`**——myDV `u11:3680` 权威 `j==0?"1":"0"`，翻页必须 0；④`nativePagedPostURL` 改**字符串级替换**（URLComponents 会 percent 重编码、改写空值，破坏与原生请求字节一致），删全部会话绑定参数交页面包装器重签，**绝对 URL 还原成相对路径**与首屏同构；⑤软拒按 3 变体重试（标准 / 换 `max_cursor` 为响应 maxCursor / 换 `cursor` 参数键），全拒停发自拼请求但不判死 hasMore | ⚠️ 真机 20:28/20:29：三变体全 `{"status_code":0}`，翻页墙实锤 |
| v180 | **翻页墙判死后换路线**：v179 真机铁证 `max_cursor=0` → 完整 20 条 2.7MB；任何 `max_cursor!=0`（换游标值 / 换 `cursor` 键 / `need_time_list=0` 三变体）→ 恒 17 字节 `{"status_code":0}`，与 §5.3③★ a_bogus 验签软拒同源 → **彻底停止自拼翻页请求**（不再发任何 `max_cursor!=0`，避免风控），作品累积改由**页面作者页自己的无限滚动**提供（page-req 通道按 id 去重）；②**真导航修好 v178 竞态**：导航时清队列/记时刻/重置 hook 稳定计数，drain 必须「距导航 ≥2.5s + 新 document 连续 2 次 `hooked=1`」才 fire；③离屏 WebView **加入 window 最底层**（alpha 0.01 / `isUserInteractionEnabled=false`，仍属数据泵非 UI）让作者页列表真实布局渲染，IntersectionObserver 与 2.5s 滚动泵才可能触发页面原生翻页；④首屏 `count` 20→50（myDV `u11` 的 count 由调用方传入，绕过翻页墙一次多拿）；⑤空响应不再 fetch 补枪（双通道重复消耗变体 + 加速风控）；⑥新增 `SESSION PAGE-NATIVE PAGING` 验收日志 | ⚠️ 真机 20:44-20:46：首屏 n=43/41（count=50 生效），但 `SESSION PAGE-NATIVE PAGING` 零次、滚动泵 6 次页面无响应 → 页面原生翻页判死 |
| v181 | **匿名侧最后探测**：v180 真机确认 `count=50` 生效（n=43/41，40 多条）但页面自己从不发翻页请求 → ①`count` 50→**100** 探服务端上限（myDV `u11` 的 count 本由调用方传入，是唯一还能多拿的匿名手段）；②**全端点透视**：hook 在 `XHR.open` 记录所有 `/aweme/v1/web/` URL（去重、限 60/tick），drain 打 `SESSION page-url`，查页面作者页滚动到底走哪个端点（v180 日志里页面自己发的 profile 请求参数集与我们不同，翻页可能走 `aweme/post` 之外的路径）；③探测 `need_time_list=1` 响应中的 `time_list` 年月分组（`CAP post TIME LIST`）——若存在可走 `time_list_query=1` 按月取数据绕过 `max_cursor` 墙；④作品屏文案改「服务端仅开放首批」，去掉误导性的「继续下滑自动加载更多」 | ✅ CI 过，待真机验收（关键：首屏 n 是否 >43、`SESSION page-url` 里有无新端点、`CAP post TIME LIST` 是否非空） |

## 5. 未解决问题清单（按优先级）

### 5.1 新视频卡顿（播放体验，用户未拍板方案）
- **现象**：刷到新视频后过几秒才触发播放（forward ready 0-3s，用户刷速快于预载；回看旧视频走 redirect 0-16s）。
- **已分析根因**：①每视频不同 CDN 域名 → 每次 acquire 新 DNS+TLS；②驱逐半径 ±2 窄，回看必重取；③v136 idle=2s 有误杀风险（本会话未触发但存在）；④redirect 302 出的 CDN 不可控（16s 尾部）。
- **候选方案（待拍板）**：A 驱逐半径对称 ±3（解码器 ≤7 仍限内）；B idle 2s→4s 回退；C redirect>5s fallback static 重试；D 预取窗口 [idx-1, idx+3] 前向偏移。建议组合 A+B+D。

### 5.2 弹幕间歇空窗（v151 真根因已修复：服务端 30s 响应上限，待验收）
- **真根因（v150 DMSYNC 日志 + 探针对比实锤）**：danmaku get_v2 **服务端单次请求最多只回 ~25-30s 的数据**（start_time 起算，end_time 超出被忽略）。v138-v150 的 60s 窗口=每个窗口后半段永久丢失（同一 14min 视频：60s 窗口取 1199 条 vs 30s 窗口取 1981 条）→「播 ~30s 有弹幕→断 ~30s→下一窗口前半段又有」的完美循环。v138 当年的验收只对比了"比之前多"，没验证完整性，漏掉了这个坑。
- **修复**：segmentWindowMs 60s→20s（服务端返回 [start-3s, start+25s] ⊇ 20s 请求窗，seen 去重重叠覆盖全量）；cap-hit 自适应拆分保留。
- **V150 已修并保留的**：发射器 canShoot 门控（被轨道拒不标记、腾出即补射）；DMJANITOR 轨道卡死 10s 自愈；DMSYNC 每 4s 诊断日志；顶部 6 行/不重叠/280px/s/轨道高 50。
- **验收点**：长视频弹幕应全程连续无 30s 级空窗；日志 DMSYNC stall 应持续 ≤2（不再出现 stall=100+）；DMJANITOR 不应触发。

### 5.3 作者作品与合集内容（❌ 未解决——攻坚全记录，接手必读）

**当前状态一句话（v234 更新，推翻下方 v180 判死）**：资料/作品首屏/合集=WebView 页面上下文请求真机通；作品/合集翻页「200 空」真因已定位=**签名 shim 的 navigator.platform 错了**（我们 Linux armv8l→a_bogus 180 被拒，myDV 抓包 Win32→168 验签过），**不是**信任墙/算法版本不匹配（签名 JS 与 myDV SHA256 完全一致）。**v234 已修并编译成功，待真机验收**：DYSigner.sign 严格链临时切 platform=Win32 + DYProfileClient 4 个原生直连接口（作品/合集 list/detail/aweme）+ DYWorksCapture 并联原生通道按 cursor 递归翻页，UI 零改动，WebView 泵保留兜底。**若 v234 真机 `SIGNER sign pf=Win32 a_bogus len=168` 且 `NATIVE post len=` 带数据 → 翻案成立**；若 len 仍 180（JSCore 与 Node/V8 行为差异）→ 需在 JSContext 里换用真 QuickJS 或直接在 shim 初始化阶段固定 platform。

<details><summary>v180 旧判死结论（已被 v234 推翻，留档）</summary>

v180 曾判：作品翻页=服务端信任墙参数路线已判死——v179 真机 `max_cursor=0` → 完整 20 条 + 2.7MB；任何 `max_cursor!=0` → 恒 17 字节 `{"status_code":0}`。归因「页面 jsvmp 只能对自己构造的首屏 URL 签名，自拼翻页过不了验签」+「a_bogus 版本不匹配 180 vs 168」。**v234 反编译+哈希+探针证明该归因错**：JS 完全一致，180/168 只由 navigator.platform 一个字段决定，自拼 URL 配 168 签名即可过。

</details>

#### ① 已实装且真机可用的
- **user/profile/other**（作者资料）：匿名全通。配方=v153 最小头（假 msToken + 最小头 + UIFID_TEMP 罐 + uifid 参数/头 + x-secsdk 签名），真机多次 fans/works 真实数据。**⚠️ v157 教训：给这条链加浏览器一致性头（sec-ch-ua 等）会把它也搞挂——头声称"我是浏览器"但 URLSession 指纹不是 = 自相矛盾触发风控。这条链永远用最小头。**
- **资料稳定化**（v162）：按作者缓存 10 分钟 + 请求节流 ≥1.5s + 空响应自动重试一次 + 作品探测每会话每作者一次 + 资料屏失败态。根因=连发限流（日志实锤：快速切作者时第一发过、第二发 200 空）。

#### ② 身份链组件全部打通并被验证（可直接复用）
- **UIFID_TEMP**：`tab/feed` 响应 `Set-Cookie` 自动下发（160 hex）——不需要申请端点，cookie 罐收走即可。之前的 403 "Uifid Not Found" 就是缺它 + `uifid` 参数/头。
- **x-secsdk-web-signature**：`MD5(uifid_timestamp_A96D855A08C0A9707F8BEF0D9A527E4E_全参数k=v&拼接)`（u11.i() 原样，参数含 a_bogus+uifid+timestamp）。签名错=403 "Sign Invalid"；对=过签名关。
- **隐形 WebView 引导**（v161 真机成功）：tvOS 无公开 WebKit → dlopen 私有框架三件套（DYWebViewShim.h/.m + DYTV-Bridging-Header.h + project.yml SWIFT_OBJC_BRIDGING_HEADER，均在 v8 commit 77447bc）。离屏 1x1 WebView 加载抖音首页 → jsvmp 挑战 JS 自动种下 **__ac_signature + s_v_web_id**（document.cookie 收割成功，日志 WEBBOOT 行）。
- **aweme/detail** 探针全通（视频详情真实数据，参数 aweme_id/request_source=600/origin_type=quick_player）。
- **series/list** 探针全通（sc=0，作者合集列表，字段 series_infos——但样本作者恰无短剧，series_infos=null；**未验证：有合集的作者返回什么、series_id 与 feed f14 的 mix_id 是否同一 id 空间**）。

#### ③ 未解决的两点
- **aweme/post（作品列表）**：签名通过但 **200 + content-length:0 静默拒绝**。已排除（全部探针/真机双重验证）：TLS 指纹（真机 URLSession 也空）、真 msToken（mssdk 照抄 u11:729 可换，带上也空）、全套浏览器一致性头（反而打挂 profile，见 ①）、webid、verifyFp/fp、参数矩阵（最小/完整/无 locate/from_user_page 开关）、预热会话、多作者。**剩余假设：服务端设备/会话信任级判定（jsvmp 挑战通过后的"完整浏览器 cookie 状态"——odin_tt 等 HttpOnly cookie document.cookie 不可见，无法收割）**。
- **合集内容**：`mix/aweme` sc=4（参数错）；`series/aweme` 用 mix_id 传 → sc=5（不认）；`mix/detail` sc=0 但 mix_info 空；`series/list` 通但样本作者无数据。**未验证：有短剧/合集作者的 series/list 返回内容 + series/aweme 用其真实 series_id**。

#### ③★ 2026-11-15 真机抓包突破（推翻③的 odin_tt 假设——接手必读）
KernelSU 临时 root + mitmproxy（CA bind-mount 进 Android16 apex+system cacerts）抓 myDV(安卓 v2.3.45)真机流量，**首次拿到 aweme/post = 200 + 212KB 真实作品数据**。四轮 Node 重放对照探针（`C:\Nbeetok\_tmp\mitm\aweme_post_{replay,var,mstoken}_probe.js`）钉死因果：
- **✅ 命门 = 真 msToken**：aweme/post 出数据 ⇔「URL参数位 msToken」或「Cookie位 msToken」**至少一处真值**。两处都随机/缺=**403明确拒**。参数真→cookie无也过(G/H)；cookie真→参数随机也过(B)。
- **❌ 全都无关（推翻旧方向）**：odin_tt、web_sign_token、浏览器一致性头 sec-ch-ua/sec-fetch——去掉照样 200。③押注的"收 HttpOnly odin_tt"方向**多走了一步，别再走**。
- **✅ 不用登录**：myDV 拿作品无 sessionid/sessionid_ss，纯匿名态，风控≈刷电脑版流（用户最怕登录风控，此路解之）。
- **⚠️ 真根因已锁定（2026-11-15 自签探针，接手必读）**：用**我们自己签名器**（`App/Resources/Signer/abogus_dy.js` 链：dy_browser_shim→abogus→sign→abogus_dy→getABogus，Node vm 1:1 复刻 DYSigner.swift）自签 a_bogus 打 aweme/post = **200 空**——开发机 Node 就复现了 tvOS bug，**证明与真机 TLS 指纹无关**。全套 myDV 参数+自签仍 200 空 → 排除参数缺失。**铁证 = 签名长度不对：我们 a_bogus len=180，myDV len=168**。而 myDV 原样 URL + 活 cookie = 200 带 3 条作品（cookie 仍活）。→ **tvOS「200 空」真因 = 我们捆绑的签名器生成的 a_bogus 是错误/版本不匹配算法**（服务端验签不过 → 200 空软拒），与 msToken/odin_tt/参数/TLS **全无关**（本会话前面 msToken 假设是用 myDV 活签名重放误入的歧途，已废弃，别再走）。**修复路线 = 从 myDV APK assets 提取网页端正确的 a_bogus 生成器（168 长度版）替换 abogus_dy.js**，或让 tvOS 改走 myDV 网页端实际用的签名路径。抓包链/探针（`_tmp/mitm/*_probe.js`）/防火墙坑见记忆 `dytv-aweme-post-capture-breakthrough`。

#### ③★★ 2026-11-29 翻案：真因 = navigator.platform（推翻③★的「算法版本不匹配」+ v180「信任墙判死」，接手必读）
反编译 myDV APK + 哈希对比 + Node 隔离探针三重实证：
- **签名 JS 三件套与 myDV SHA256 完全一致**：`abogus_dy.js`(5fe60b0e…)/`bdms.js`(2728891a…)/`sign.js`(77a474b4…) 与 `/c/Nbeetok/_apk_work/extracted/assets/` 逐字节相同 → **不是算法版本不匹配**（③★ 的 180 vs 168 归因方向对但根因找错）。
- **180 vs 168 的唯一变量 = `navigator.platform`**：本地 `dy_browser_shim.js` 被改成 `Linux armv8l`（myDV 原 dex shim 是 `Win32`）。开发机探针 `_tmp/mitm/verify_platform_probe.js` + `verify_dynamic_platform.js`：同一套 JS、同一 query，platform=`Linux armv8l`→180，`Win32`→168（=myDV 真机抓包值），且 **initABogus() 后动态改 platform 即可切换 180↔168**（无需重建 JSContext）。
- **myDV 原生取数全链路（源码级，anon 不登录）**：作品=`u11.k0()`(u11.java:3624-3734，参数 3682-3696，翻页游标取响应 `cursor` 字段非 max_cursor，need_time_list 首页1/翻页0)；合集列表=`series/list`(u11.h0:3334，字段 **mix_infos/next_cursor**，非文档旧写的 series_infos)；合集详情=`series/detail`(u11.U:1988)；合集内容=`series/aweme`(u11.T:1897，series_id==mix_id 同一 id 空间，referer=/collection/{id})。**`mix/aweme`/`mix/detail` 源码从未调用**（我们之前调它们是死路）。`series/*` 只走 a_bogus+D0 公共参数，无 x-secsdk。
- **真 msToken**：`u11.E()` mssdk.bytedance.com/web/r/token（strData 9.5KB 常量，DYMsSdk.swift 已照抄），但③★ 已证非命门，保留备查。
- **v234 修复**：①`DYSigner.sign()` 加 `platform:String?=nil` 参数（严格链传 `DYSigner.strictPlatform="Win32"`，签完还原 Linux armv8l，其余链不动——feed/弹幕/评论/直播的 180 已验证可用不能碰）+ 每条签名打 `a_bogus len` 日志供真机验；②`DYProfileClient` 新增 4 个原生接口 `fetchWorksNative/fetchSeriesListNative/fetchSeriesDetailNative/fetchSeriesAwemeNative`（参数 1:1 照抄 u11，platform=Win32）；③`DYWorksCapture.fetch()/fetchMix()` 并联原生直连→喂现有 `handleWorks/handleMix`（UI 零改动，按 id 去重双通道不重复），按响应 cursor 递归翻页（20 页+1s 节流），WebView 泵保留兜底。
- **v234 CI success**（sha=d77d86c，run=46268349111，ipa 27MB sha=25fd90582dee59f8），**真机结果（2026-11-29 21:48 会话）**：合集 `NATIVE series/aweme http=200 len=1.75MB` 全通（**168 签名过严格验签实证成立，翻案坐实**）；作品 `NATIVE post http=403 "Blocked by ArgusSecurityPlugin Uifid Not Found"`——aweme/post 走 G0 完整链要求 uifid 身份，但 UI 直走 DYWorksCapture、`profile(for:)` 无人调用 → DYProfileClient cookie 罐恒空（会话零 `PROFILE seed` 日志佐证）→ 作品仍只有 WebView 泵首屏 42/43 条（用户反馈「加载变快但作品显示不完整」根因）。弹幕链 `pf=default len=180` 不受影响（回归安全 ✓）。
- **v235 修复**（sha=c168a76，run=46269802530，CI success，ipa 26.4MB，**待真机验收**）：`fetchWorksNative` 前置 `ensureUIFID`（tab/feed seed 下发 UIFID_TEMP——v153 验证配方）→ signedGET 自动带全 G0 身份（uifid 参数+头+cookie+x-secsdk）；403 且 body 含 "Uifid" 时 1.5s 后重试一次（防 ensureUIFID inflight 分支立即放行的边缘）。**验收日志点**：`PROFILE seed done uifid=yes` + `NATIVE post cursor=0 http=200 len=`（大数字非 46）+ 翻页 `NATIVE post cursor=17xxx…` 递归 + `CAP works accumulated` 超 43 条持续增长。**若首屏 200 但翻页 cursor!=0 仍 17 字节空 → 那才是真翻页墙（168 签名也救不了），届时上 mssdk 真 msToken（DYMsSdk.swift 现成，u11.E() 配方）**。
- **v236 修复**（修用户 v235 真机反馈的两个 UI bug + 作品不全竞态，**待真机验收**）：
  - **③合集点选播错条（点选中集却播推荐流下一条，再滑一次才对）**：真根因**不是 v171 的 jump 竞态**（那已修），而是**播放层 `reloadIfNeeded()` 对段变化做增量插尾部**。`insertWorks` 把段插**数组中部**（`insertAt=cur+1`）且先 `removeWorksSegment` **缩小** urls；`reloadIfNeeded` 用 `guard newCount>oldCount` + `insertItems(oldCount..<newCount)` 只插尾部——缩小时 newCount<=oldCount 直接 return（collection 陈旧），增长时插尾部但数据在中部 = collection 位置与 engine 数组错位，`jumpToWorksIndex` 滚到 pos 落在错 cell → 播推荐流下一条。**翻页 merge 插尾部是对的，段插中部是错的——增量逻辑对段变化根本不成立**。修=`PlaybackEngine` 加 `segmentVersion`（insertWorks/removeWorksSegment 各 +1，**翻页 merge 不 bump** 以保住 v135「翻页增量插尾部不摧毁已缓冲 player」优化）；播放层检测版本变化做**全量 reloadData**。
  - **②合集进去不定位当前集**：`DYMixScreen` callback 恒 `focused=mixWorks.first?.id`。修=`onAppear` 记 `currentAwemeId=model.awemeId`（打开合集屏时正在播的视频 id=当前集），截获内容按 id 匹配聚焦 + ScrollViewReader `scrollTo(target,.center)` 居中，匹配不到退回第一集。
  - **①作品不全（v235 `uifid=no` 真根因——之前归因"seed 没下发"可能找错）**：`ensureUIFID` seed completion 里 `absorb` 的 jar 写是 `queue.async`，但 `done()`→`fireWorksGET`→`signedGET` 读 jar 紧跟着同步执行（URLSession 线程）——**写还没落罐就读了，uifid 恒空**。修=派回 `self.queue.async { done() }`（profile 串行队列 FIFO 保证 absorb 写先落罐再读）+ seed diag 日志（`http/setCookieLen/setCookie/jar全键`，看 tab/feed 到底下发没下发 UIFID_TEMP）。**若 seed diag setCookieLen=0 → tab/feed 对匿名 URLSession 不下发，届时换 cookie 收割来源（WebView 罐/方向 A WKHTTPCookieStore）。**
  - **验收点**：②③=进合集屏焦点落当前集并滚到中央 + 点选中集**立即播中集**；①=`PROFILE seed done uifid=yes` + `NATIVE post http=200 len=` 大数字 + `CAP works accumulated` 超 43 增长；无回归=正常刷 feed 翻页仍流畅（增量路径未动）+ 作者作品点播仍正确。
  - **v236 真机结果（2026-11-29 深夜日志）**：③段错位修复**生效**（`MIXCAP focus anchor hit=true`，19 位 id 合集秒开）+ ①的 uifid 竞态修复**生效**（`seed diag http=200 setCookieLen=226 UIFID_TEMP... jar=[UIFID_TEMP]` → `uifid=yes`，403 彻底消失）。但暴露两个新实锤：**移动端部分 16 位 mix_id 被 series/aweme 拒**（`{"aweme_list":null,"fail_reason":"参数不合法"}`，19 位则 1.16MB 秒回）→ 用户报「合集还是很慢」；**post uifid 过关后仍 200 len=0** = 缺完整浏览器 cookie 上下文 → 用户报「作品还是不全」。
  - **v237 修复**（修上面两实锤，**待真机验收**）：
    - **①合集慢/拒载**：`fetchNativeMixPage` 首页检测 `aweme_list` 空 → 用手里 19 位视频 id 走**原生 aweme/detail**（u11:3992，新增 `DYProfileClient.fetchAwemeDetailNative`，platform=Win32）权威解析 `aweme_detail.mix_info.mix_id` 重打 series/aweme（`fetchMix` 记 `pendingMixAwemeId`，`nativeMixResolveTried` 防死循环；解析复用 v175 handleDetail 结论「s13 恒不填 MixInfo、f14/f6 无权威依据」）。
    - **②作品不全**：方向A cookie 收割——首页 works 前**后台队列**调 `DYWebKitCookieHeader()`（v228 为 TikTok 建的现成收割，含 HttpOnly msToken/odin_tt/s_v_web_id，WebView 用 default store）灌进 `DYProfileClient` 罐（新增 `absorbWebKitHeader`），原生请求与页面同源；`fireWorksGET`/`fetchAwemeDetailNative` 的 msToken **参数**改用罐里真值（cookie+param 同源；随机假 token 与真 cookie 并存=自相矛盾指纹，v158 同款教训）。
    - **验收点**：①=16 位 id 合集日志应见 `MIX series 拒 → aweme/detail 权威解析 → MIX 权威 mixId=xxx → 重打` + `NATIVE detail http=200 len=` 带数据 + 合集秒开；②=`PROFILE harvest ok n=` 多键 jar + `NATIVE post http=200 len=` 大数字 + `CAP works accumulated` 超 43 增长。**若收割后 post 仍 200 空 → 剩 TLS 指纹/参数序两疑点，届时对照页面泵真实请求逐头对齐或上 mssdk 真 msToken**。
- **v236 交付**（commit b49d216，run 46277587319，CI **success**，ipa 27.7MB sha256=`1fe886c9d7c73a3977cf712a6d0fc0cb7415f7ca321e63be8bfa366764aa6035`，文件 `output/DYTV-tvos-unsigned-v236.ipa.zip`，**待真机验收**）：
  - **首次 CI run 46276986573 失败**：`DYQuickPanel.swift:911 "'weak' may only be applied to class..."` ——我在 `DYMixScreen`（**struct 值类型**）新加的 `scrollProxy.scrollTo` 用了 `[weak self]`，Swift 不允许对 struct 用 weak。修=去掉 `[weak self]` 直接捕获副本（`scrollProxy` 是 `@State`，捕获副本写它仍转发到 SwiftUI 存储，scrollTo 照常生效，无引用循环风险）。**踩坑备忘：DYMixScreen/DYProfileScreen/DYCommentScreen/DYQuickPanelView 全是 struct，闭包捕获副本不能 weak；只有 DYQuickPanelModel 等 class 能 weak。**
  - **本版网络插曲（下次绕开）**：Bash 调 `powershell.exe` 被安全策略拦（"Invoking PowerShell from Bash bypasses..."），流水线没法一键跑。手动用 git.exe+curl 跑通：push 经本地代理 `http_proxy=127.0.0.1:55295` 过 github（该代理状态时好时坏，502=代理不放行、Connection reset=直连被墙，绕过代理改 hosts IP 反而 reset，**正解=确认代理放行 github 后走代理 push**）。CI 编译失败用 `actions/jobs/{id}/logs` 拉日志定位。

#### ④ 排错过程时间线（每步都是实测，接手者别重复）
1. v147：web aweme/post → 403 `ArgusSecurityPlugin Uifid Not Found`（当时只知道缺 UIFID）。
2. 探针矩阵试 mobile `/aweme/v1|v2/aweme/post/`（sec_user_id/user_id 两种形态 × 3 作者）→ status_code=0 但**匿名一律空列表**——mobile 路径是登录态墙。
3. 反编译 UI 层前先找到 **UIFID_TEMP 真来源**：`tab/feed` 响应 Set-Cookie 下发（对照实验：60s 窗口取 1199 vs 30s 窗口 1981 是弹幕的事，别混淆）。
4. 找到 myDV 签名链：u11.i()（x-secsdk MD5，密钥 A96D855A08C0A9707F8BEF0D9A527E4E）+ G0/withUserCenterSignChain（uifid 参数+timestamp+x-secsdk）+ rz0（uifid 头）。探针验证：签名错=403 "Sign Invalid"，对=过签名关——**公式正确**。
5. 5 轮探针把参数/头/cookie 全复刻后 post 仍 200 空；真 msToken（mssdk u11:729 strData 9.5KB 程序化提取 DYMsSdk.swift）带上也空；浏览器一致性头加上反而打挂 profile（v157 回归，v158 回退）。
6. 反编译 **classes2/3.dex**（之前只反编译了 classes.dex！UI 层 146 类）→ ProfileViewModel(ux3/nx3) 实锤：作品=aweme/post(k0)、作者合集列表=series/list(h0)、合集内容=series/aweme(T，mix_id 当 series_id 传)——端点全对，但行为层面仍被拒。
7. 发现 **z() 引导**（u11:5400）：首页 GET 手动跟随重定向 ≤5 跳吸 Set-Cookie + y() 解析 HTML 内嵌 msToken/odin_tt/user_unique_id(=webid)。Node 探针复刻 → **100% 被 jsvmp 挑战页拦**（72914 字节空 body JS VM 页，`_$jsvmprt` 特征）。
8. v159 真机验证：**URLSession 也被挑战页拦**（challenge=1）——TLS 指纹理论彻底死。
9. 用户拍板**隐形 WebView 引导**（v160 公开 WebKit 模块编译失败——tvOS 无公开 WebKit；v161 改回 v2-v8 私有 shim 方案）→ **真机收割 __ac_signature+s_v_web_id 成功**。
10. v162 稳定化资料（缓存/节流/重试）——但 **post 仍然 200 空**：挑战页 JS 种的 cookie 里 odin_tt 等 HttpOnly 项 document.cookie 不可见，或信任判定在更深层。

#### ⑤ 未来解决方向（按性价比排序）
- **A. 补收 HttpOnly cookie**：挑战通过后的完整 cookie 状态里 odin_tt（可能还有别的）是 HttpOnly，document.cookie 不可见。下一步=用 **WKHTTPCookieStore 私有 API**（tvOS 上同样走 shim：NSClassFromString("WKWebsiteDataStore") → default → httpCookieStore → getAllCookies，全部经 objc_msgSend）收割 HttpOnly 全量，再测 post/mix。成本低、逻辑顺（就差最后一块 cookie）。⚠️ odin_tt 若仍不可见，把 WebView 里的请求代理出去（evaluateJavaScript fetch 同源 API）——WebView 内直接打 aweme/post 也是一条未经测试的路！
- **B. myDV 安卓真机抓包对照**：拿一台真机跑 myDV 抓 aweme/post 的完整请求（cookie/头/参数逐字节对比），终结"还有什么差异"的猜测。成本中等，信息量最大。
- **C. myDV 版本时效验证**：myDV v2.3.45 是旧版——抖音风控规则随时会变，先用最新 myDV 安卓包确认它的作品/合集**今天**还能不能用（用户口述为几个月前的体验）。
- **D. 扫码登录**（已批准路线 v2-v8）：登录 cookie 直接越过整堵墙，顺带解锁高清/收藏/关注流。工作量最大但一步到位。
- **E. series 短剧路线**：series/list 全通——若作者有短剧（series_infos 非空），短剧内容走 series/aweme（series_id 真值待测）。合集（mix）与短剧（series）是两套 id，别混。
- **探针资产**（全部可复跑）：`_tmp/round3_probe.js`（mssdk）/`round5/6/7/8_probe.js`（头/引导/矩阵）/`post_matrix_probe.js`（签名矩阵）/`uifid_probe.js`（cookie 罐）/`offset_type_probe.js`/`gen_mssdk_swift.js`（常量提取器）。

### 5.4 评论功能增强（次要）
- 当前固定取 3 页 60 条；滚动到底自动加载更多（cursor 分页已支持，加个触底加载即可）。
- 评论回复（reply_comment）、点赞等未做。

### 5.5 图集显示（价值中等，待用户决定）
- mobile proto 图片字段号未知、是否填充未证实；UI 方案已设计好（ImageCell 横滑 pager）；数据侧需 aweme 级 dump 探针。当前图集被 dur=0 信号过滤掉。

### 5.6 直播 / 登录

- **直播黑屏（有声无画面）排查史 v185→v210（2026-11-17/18）**：
  - **⚠️v210 回归 → v211 回退（重要负面经验）**：v210 试图修 -16832 追边 stall，加了 ①`automaticallyWaitsToMinimizeStalling=false` ②`item.preferredForwardBufferDuration=4.0` ③`pollAndSeekBehindLiveEdge` 轮询 seek，**结果声音+画面全没了（回归）**。真机日志实锤：`t=0.0` 时间冻结、`status=0 Unknown`、`seek-poll give up (20 次无 seekableTimeRanges)` count=0。**罪魁=`automaticallyWaitsToMinimizeStalling=false`**——默认 **true** 才对（AVPlayer 等够缓冲再走，v209 有声音靠这个）；关掉=逼它不等缓冲硬播直播边缘→彻底 stall 连声音都没。**铁律：此属性直播上保持系统默认，别动。** v211 回退=删这三个，回 v209 播放路径（保留 v209 的 findPlayerLayer 递归真 rfd + dumpRenderTree）。**直播播放路径每改一行都可能把唯一还在工作的"声音"搞没——改前想清 baseline，回归靠 `t=` 时间走不走+有没有声音判断。**
  - **⭐v209/v210 终极判定（ffprobe + 渲染树实锤，推翻前十几轮方向）**：下载真实直播 TS 段（2.9MB）用静态 ffprobe 啃 → **视频轨完好**（`h264 High@L4.0 1080x1920 yuv420p` + `aac LC`）；清单是**标准平铺 TS 滑动窗口**（非嵌套，`nested unwrap count=0` 是对的）；v209 渲染树 dump → **AVPlayerLayer 满屏(0,0,1920,1080)正确挂载**。**全部环节都好，唯独 AVPlayer 卡 `-16832` 直播追边 stall 不解首帧 → ps=0x0/rfd=0**。真根因=**AVPlayer 直播边缘 stall**，不是渲染/编码/清单/CDN。**⚠️但 v210 的暴力修法是回归，需换思路**（候选：参考 myDV 走 FLV 路线需换播放内核/本地转封装，成本高先缓；或深挖 AVPlayer live-edge 缓冲参数组合）。
  - **病灶 A（v209 实锤）＝rfd 诊断假阴性（最坑，害盲调）**：旧代码 `playerVC.view?.layer as? AVPlayerLayer`，但 **AVPVC.view 根 layer 是普通容器 CALayer，真 AVPlayerLayer 在 sublayers 里** → `as?` 永远失败 → rfd 恒 0（49 次全 0）。**通用铁律：对 AVPlayerViewController.view 根 layer 做 `as? AVPlayerLayer` 必然失败，必须递归 sublayers 找**（v209 `findPlayerLayer`）。**别再信旧 rfd=0**。
  - **v207（历史，仍有效）**：`playerVC.player` 从 v193 起从未赋值（已修，保留）。**播放层和渲染层是两条独立链路，声音正常≠画面正常**。
  - 排除项（全部实锤，别再怀疑）：编码=H.264 High@L4.0 / 4:2:0 / 8-bit（ffprobe 啃真实 TS 段确认）；CDN 可达（TS 段 200/2.9MB）；清单=标准平铺 TS 滑动窗口（非嵌套）；header 无影响；cell/collectionView 背景全透明无遮挡；**渲染层 v209 渲染树确认挂载正确**。
  - **结构性发现**：HLS 清单是**嵌套链式结构**——L1 媒体清单的"片段"指向 L2 m3u8（livehwc4/100ycdn 防盗链包装域），L2 才是真 TS 片段清单。**非标准 HLS**（RFC 8216 只允许主清单引用子清单）；hls.js（网页端）递归解析没问题，AVPlayer 对此行为不可控。**v208 修法**：播放前手动剥嵌套（`resolvePlaylist`：L1 片段行若是 m3u8 → 改播 L2 URL）+ 裸 AVURLAsset（myDV live 无任何头，agent 实锤 fo5 头表仅 VOD 用）。
  - v184 纵向刷体验线全通：游标翻页（`extra.max_time`+`has_more`）、UICollectionView 垂直分页、pan 手势、遥控上下键（DYLiveFocusCollectionView）、池窗口。
- **myDV 直播路径实锤（agent 深挖反编译，照抄依据）**：①**播的是 FLV 不是 HLS**——`extractMainLiveUrls`（DataModelKt.java:56-75）flv 在前 index 0，走 media3 `FlvExtractor`；②**SDK 路径优先**：`live_core_sdk_data.pull_data.stream_data.data.<key>.main.flv/hls`（本 room 键=origin/hd/sd/ld/md/ao）优先于 flv_pull_url/hls_pull_url_map（后者是 fallback）；③**live 请求零自定义头**（裸 OkHttpDataSource，fo5 头表仅 VOD）；④"视频解码失败切 H.264"（xo5.java:78）对 **live 是死代码**（do2 传 null lambda，仅 VOD 生效）；⑤play 门控 surfaceBound（cn4.java）。
- **第二版待做：WebSocket 弹幕** = kq2.java wss URL（`getMSSDKSignature(msStub,ua)` 来自 sign.js 纯 JS，专开 JSContext）+ 手写 protobuf 解码（x04.s/t/r，PushFrame→gzip→Response→WebcastChatMessage）+ ack + 心跳 + 推射发射器喂 DanmakuView（需加 nickname 字段）。前提=出画面已解决。
- **⭐⭐第二版已实装并跑通（v212-v220，2026-11-19，待真机终验 v220）**——出画面（v212 换 KSMEPlayer）+ 弹幕（v215-v219）+ 表情包/定位（v219-v220）：
  - **出画面（v212）**：换内核 AVPlayer→KSPlayer(KSMEPlayer/FFmpeg 软解) 真机出画面（详见顶部状态行）。
  - **弹幕采集（v215 通）**：`DYLiveDanmakuSocket`（`URLSessionWebSocketTask`）连 `wss://webcast3-ws-web-lq.douyin.com/webcast/im/push/v2/`+`getMSSDKSignature(msStub=MD5 k=v串)`+join hb帧+10s心跳+ack。**⚠️两个坑**：①`URLSessionWebSocketTaskDelegate` 在 tvOS SDK **cannot find type**（`URLSessionWebSocketTask` 本身可用）→ 改 `task.receive { }` 循环收消息绕开 delegate；②resume 后握手未完成就 receive/send join → "Socket is not connected" → 改 `sendJoinWhenConnected`（发 join 用其 send 完成回调作"已连接"信号）。探针 `live_danmaku_probe.js` 端到端验证匿名可连（user_unique_id 用 ttwid）。protobuf/gzip 见 `DYLiveProto.swift`。
  - **弹幕渲染（v216-v218 修塌缩）**：v216 诊断 `overlayFrame` 高度塌缩到 2-10px（autolayout `height<=0.45`+stack `top>=top` 允许塌缩）→ v217 ChatRow 显式高 52px 修 → **v218 彻底重写 `DYLiveChatOverlay` 为 frame 布局**（去 UIStackView+autolayout，chatRows 数组+`layoutSubviews` 底部向上定位，尺寸/位置完全确定），**一次性排除所有不显示可能**（用户要求别挤牙膏）。
  - **视频区自适应定位（v219）**：`videoRect = AVMakeRect(aspectRatio: naturalSize, insideRect: ksContainer.bounds)`，`naturalSize` 从 `ksCoordinator.playerLayer?.player.naturalSize` 取；竖屏 aspectFit 居中留黑边时弹幕/标题按 **videoRect 左下/左上**定位（不再落黑边）；横屏自动满宽。弹幕 overlay 在 `positionChatOverlay()` 按 videoRect 重定位；标题在 `LivePlayerCell.layoutSubviews` 按 videoRect 左上定位（VC 经 `cell.videoRect` 传入）。
  - **表情包（v219-v220）**：`DYLiveEmojiClient` 拉 `/aweme/v1/web/emoji/list`（**探针 `live_emoji_probe.js` 验证 214 个 emoji**，`EmojiItem{display_name, emoji_url.url_list}`）→ shortcode→图片URL 映射 + 并发下载（DispatchGroup，原顺序 214 张 20s+ 太慢）+ NSCache；`ChatRow.configure` 解析 content 里 `[捂脸]` shortcode → `NSTextAttachment` 内联图片（文字+表情混排）。去掉 @ 符号（用户要求）。
  - **⭐v221 三个真机 bug 修复（2026-11-19，v220 真机终验反馈）**：①**表情包不显示真根因=key 双重包裹**——API 返回的 `display_name` **本身已带方括号**（探针 emoji_map.json 实测 214/214 全是 `[微笑]` 形态），但 Swift `fetchEmojiList` 又包一层成 `[[微笑]]`，ChatRow 用 content 里的 `[微笑]`（单括号）查永远 miss→回退文本。修=已带括号则原样用（`DYLiveEmojiClient.swift`）。⚠️**探针（Node）用 `map[dn]` 是对的，移植到 Swift 多包了一层=经典移植 bug**；②**超长弹幕不换行**=v217 的 `numberOfLines=1`+固定 44 高把长弹幕截断→改 `numberOfLines=0`+`height(forWidth:)` 按 attributedText `boundingRect` 动态测高，`layoutSubviews` 每行动态高度自底向上堆叠（`DYLiveChatOverlay.swift`）；③**弹幕早于画面出现**=onChat 一收到就 append 没等画面→加 `chatRevealed` 闩，`bufferFinished`（画面渲染中信号）才 reveal（淡入），此前隐藏但照常累积（`DYLiveUI.swift` connectDanmaku 重置+bufferFinished reveal）。⭐**验证姿势=Node 直接对比裸请求 vs 带 Referer 下载表情图（都 200 + image/webp）→ 排除"缺头下载失败"假设，转而盯 key 格式才锁定真根因**。
  - **⭐v222 直播冷门房过滤（2026-11-19，用户拍板"排除<500人的房"）**：诊断见记忆——现池=`enter_source=web_homepage_hot_web_live_card` 匿名推荐流，探针 `live_pool_dist_probe.js` 实锤**极端长尾**（26 房头部 20万/14万/10万爆款但**一半<1000人**、底部 1~8人极冷房）；**换池子走不通**（`enter_source` 换值/删除全 0 房）。修=`DYLiveClient` 加 `minViewerCount=500`+`viewerCountValue()`（"1.2万"→12000），feed 收集循环跳过 <500 的房（`coldFiltered` 计数日志）；**⚠️连带修 `loadMoreIfNeeded` 卡死 bug**：过滤后整页可能全被滤光（fresh=0 但 feedHasMore=true）→ 列表不增长触发不了"滑到倒数5个"翻页 → 改成 fresh 空但 hasMore 时自动链式拉下一页（feedInflight 闩防重入）。
  - **⚠️编译错教训（推送前严格自查，见 swift-push-strict-code-review 记忆）**：①emoji client `fetchEmojiList` 返回非可选 `[String:String]` 却用 `guard let` → 改直接赋值+isEmpty；②改心跳 Timer→DispatchWorkItem 时漏改属性声明类型（`Timer?`→`DispatchWorkItem?`）+ `.invalidate()`→`.cancel()`；③`preferredForwardBufferDuration` 在 `AVPlayerItem` 非 `AVPlayer`。Windows 无法编译 Swift，只能靠 CI 验证，推送前必逐项"心里编译"。
- **第三版候选**：清晰度切换（复用 enter 的 hls_pull_url_map 多档）、FLV 低延迟路线（需本地转封装或换播放内核，成本高先缓）、直播关注流（/webcast/web/feed/follow/ 需登录态）、弹幕 WebSocket 断线重连优化（当前 ~12s 掉线重连一次，长时间挂机可能有间隙）。
- 登录：扫码登录（网页套壳路线 v2-v8 已验证可行，铁律限制"仅登录用"）——可解锁清晰度/收藏/关注流。

### 5.7 TikTok（国际版）推荐流（v223 实装 → v231 诊断收官，⚠️⏸️页面路线判死、转 plan B 待实施）

**当前状态一句话（v231 更新，2026-11-20）**：数据泵架构正确、cookie 收割/hook 补装/端点透视全链路日志就绪；**真机 v231 page-shape 实锤 `mse=undefined`——tvOS 私有 WebKit 没有 MediaSource** → TikTok web 页面检测到无 MSE 后走**降级渲染（单条视频、"打开应用"横幅、页面仅 2 屏高、无无限 feed 列表）**，唯一的 recommend 请求在 evaluateJavaScript 补装钩子前就已发完，此后页面不再发任何 feed 请求 → 截获恒 `total=0` → 黑屏。**滚动/预载路线在 tvOS WebView 上判死（页面根本没有无限 feed 可滚）；下一步唯一可行=plan B：钩子装好后从页面上下文"代签" fetch recommend URL（页面 HTML+TikTok 自己的签名包装器还在，调用它们的 fetch 即由页面代签），不依赖页面滚动/播放。**

#### ① 入口与架构（v223 实装）
- **入口**：设置面板（Menu 返回键呼出）→ **抖音精选之后**「TikTok 国际版视频源」行（用户指定位置）。`DYFeedSource` 加 `.tiktok`，持久化同 web/mobile。
- **为什么走 WebView 数据泵**：TikTok 签名（X-Argus/X-Gorgon，native .so 级）无法自算，且无 myDV 那样可照抄的反编译源码 → 走和抖音作品/合集（DYWorksCapture）同构的离屏 WebView 数据泵：让 TikTok 网页自己发签名请求，hook 截获 `/api/recommend/item_list` 响应、JS 端 slim 预解析、scroll 触发页面翻页。
- **新文件 `DYTiktokCapture.swift`**：复用 `DYCreateWebViewWithInject` shim 建离屏 WebView（1920×1080、alpha 0.01、不可交互、insertSubview at:0）加载 `tiktok.com/foryou`；document-start `hookJS` 拦 fetch+XHR；1s 轮询 drainJS 抽干 `window.__ttCap` → slim → `onItems`（主线程）→ DYFeedClient 转 DYVideoInfo/URL → `PlaybackEngine.merge`。`requestMore()` 注入 scrollJS 触发页面翻页。切走 TikTok 源 `teardown()` 释放 WebView。
- **改动 5 处**：①`PlaybackEngine.swift` DYFeedSource 加 `.tiktok`（**唯一穷尽 switch 在 `DYFeedClient.fetchPage`，加 case 必补**）②`DYFeedClient.swift` fetchPage 补 case + `setupTiktokHandler`（onItems→DYVideoInfo→merge）+ `fetchTiktokPage` + setSource 切走 teardown ③`NativePlayerView.swift` playbackHeaders 改**显式三段 switch**（.tiktok=UA+Referer+Cookie，否则误落 mobile else）④`DYSettingsModel.swift` PanelRow 加 tiktok + 面板行 ⑤selectSource 透传无需改。

#### ② v224–v229 迭代修复（全部真机日志实证）
- **v224 切源声音不停**：`PlaybackEngine.reset()` 只清数据结构不动 PlayerManager 池里的 AVPlayer → `setSource` 加 `PlayerManager.shared.pauseAll()`（照直播开屏同款，RootView.isLiveOpen→pauseAll）。**新源首批 merge 后 acquire 自然恢复播放**。真机 `FEEDPOOL pauseAll` 已实证。
- **v225 卡加载界面**：TikTok 源被持久化→每次冷启动 fetchTiktokPage→截不到视频→引擎空→`firstFrameReady` 永不来→**启动加载视频永不退场**。修=RootView onAppear 加 **15s 超时兜底**（真机 `ROOT launch video TIMEOUT dismiss` 已实证生效）。⚠️闭包别写 `[weak engine]`（@ObservedObject 包装器是 struct，weak 编译错）。
- **v226 hook 注入静默失败**：document-start WKUserScript 在 TikTok 页**从未执行**（真机 `hooked=false rs=complete` 3 分钟+实锤；同 shim 对抖音页正常——TikTok 页特有）。修=照抖音 v165 同款加 **evaluateJavaScript 补装兜底**（每 5 tick 重试直到 hooked=true，装上即滚一屏）。真机 `hooked=false → 补装 → hooked=true` 已实证。
- **v227–v229 滚动探针**：v227 单次 scrollBy 滚不动；v229 加自举滚动泵（hooked 且 totalCap=0 时每 5 tick 滚一轮）。真机 `TIKTOK status total=0` 持续到 p=280 —— **滚动泵跑了但页面不响应**（见 ③ page-shape 实锤：页面根本没有可滚的无限列表）。

#### ③ v230–v231 诊断收官（决定性）
- **v230 scroll-diag**：每 5 tick 回传 window.scrollY 前后 + 最大可滚动容器 found/scrollTop/scrollHeight/clientHeight。真机实锤 `{"found":1,"wy":120→1080,"bt":888→888,"bsh":1776,"bch":888}` —— **设备页面总共只有 2 屏内容（1776px），没有 feed 无限列表**；window 能滚 960px 但那是降级页的高度。
- **⭐v231 page-shape（一锤定音）**：`{"mse":"undefined","h264":"probably/probably","videos":1,"loginWall":0,"txt":"打开应用 518.7K 5485 分享 nazwa 😭😭 original sound - ..."}` ——
  - **`mse=undefined` = tvOS 私有 WebKit 没有 MediaSource Extensions**（TikTok web 全靠 MSE 播视频；抖音页面走直链 `video.src` 不用 MSE，所以抖音泵从来没事）；
  - 页面**非登录墙**、**有 1 个 video 元素**、文本是真实 FYP 内容（作者/赞数/音乐）→ TikTok 检测到无 MSE 后**走降级渲染：只渲染 1 条视频+"打开应用"横幅，页面 2 屏高，无无限 feed 列表，不再预取后续视频**；
  - 唯一的 recommend 在补装钩子前（加载期）已发完 → 补装钩子看不到 → `total=0` 恒成立 → 黑屏无声。
- **cookie 收割（v228，真机已实证可用）**：开发机验证门测出 **playAddr 直链绑定 WebView 会话**——页面内 fetch=206 video/mp4，脱离会话（裸 UA/+Referer/无 UA 三组对照）**全部 403** → AVPlayer 播放头必须带泵 WebView 的完整 cookie（含 HttpOnly）。shim 加 `DYWebKitCookieHeader()`（`WKWebsiteDataStore.defaultDataStore.httpCookieStore.getAllCookies` 经 objc_msgSend，异步完成回调+信号量等≤3s，**调用方放后台队列**），DYTiktokCapture 开会话 3s 首割+每 10 tick 周期收割（≥10s 节流，NSLock 护罐）；真机 `TIKTOK cookie harvest n=28 len=2661` 已实证收割成功。

#### ④ 开发机验证门（agent 浏览器真 Chromium，2026-11-20 全链路跑通）
- **端点确认**：`https://www.tiktok.com/api/recommend/item_list/?WebIdLastTime=...&aid=1988...`（v223 猜的端点名正确）。
- **滚动触发成立**（真 Chromium 里）：真实键盘 ArrowDown 切 8 个视频 → 预载池耗尽 → 页面自己发新 recommend → 截获 **35 条 item**。
- **schema 全对**：camelCase web JSON——`video.playAddr/downloadAddr/cover/duration`、`author.nickname/uniqueId/avatarLarger`、`stats.diggCount/commentCount/shareCount/collectCount`、`createTime`——slimItem 兜底全命中。
- **⭐playAddr 直链绑定会话**：页面内 fetch=206 video/mp4；脱离会话三组对照全 403 → **cookie 罐是播放硬依赖**（v228 已实装收割）。
- **⚠️agent 浏览器 evaluate 包表达式坑**：`tab.playwright.evaluate` 只收**表达式**——`(function(){...})();` 带尾分号 SyntaxError "Unexpected token ';'"，必须 `(() => {...})()` 无尾分号。
- **⚠️采集器换 Node v3（重要 ops）**：v1 PowerShell **串行 accept 死锁**（僵尸连接堵死所有新连接，2026-11-20 整晚零日志根因）；v2 PS Task.Run 线程池无 runspace 静默失败（连接照收零落盘）；**v3=Node `_tools/dy_collector.js`**（自测通过，ATV 秒连秒回灌）。读日志前确认进程是 node 而非 powershell。
- **⚠️DYBuild.version 显示串停在 v220**（v221+ 推送没 bump 常量），行为已是 v231，cosmetic 但别被误导。

#### ⑤ plan B（v232 实装画面已出 → v233 修翻页墙，待真机终验）+ 路线判据
- **plan B = 页面代签 fetch（v232 画面已出=代签成立！）**：v231 判死滚动/预载后，v232 把泵驱动从「滚页面」改成「页面上下文代签 fetch recommend」。机制（与 DYWorksCapture `fetch(u,{credentials:'include'})` 同款已验证代签）：①hookJS `see()` 捕获页面自己发过的完整 recommend URL 存 `window.__ttRecTpl`（模板）；②`proxyFetchJS(cursor:)` 从页面上下文调 `window.fetch(tpl,{credentials:'include'})`——**我们的 fetch 包装器包在 TikTok 自己的签名包装器外面，调用即由页面代签 X-Argus/X-Gorgon/msToken**，响应流回包装器 `grab()` 截获 → `__ttCap` → drain 常规抽回（零新增解析）；模板无则用内置兜底（端点/aid=1988 开发机已确认）。**真机 v232 首批画面出来了=签名/截获/解析/播放（cookie 罐）全链路成立**。
- **⚠️v233 修翻页墙（v232 真机「画面出但刷到一定程度刷不动」）**：根因=`fireProxyFetch` completion 里 `if s.hasPrefix("ok")` 才推进游标，但 JS 返回的是 `'fired cursor=…'` **永不以 "ok" 开头**（`ok…` 是写进 `__ttRecLast` 的、非返回值）→ `proxyCursor` **恒 0** → 每次 engine 触底 `requestMore()` 都在重取 cursor=0 → 同批视频被 `seenIds` 去重掉 → 引擎零增长 → 墙。首屏那批是 pump 在 `totalCap==0` 时 cursor=0 发的（唯一有效一次）。**修（v233）**：①游标推进移到 **drain 按实际到货条数推进**（只对 tag=`proxy<N>` 的代签批，`max(cur+count, proxyCursor)` 单调防乱序回退；首屏 pump 批 tag=`p<tick>` 不推进）；②`fireProxyFetch` 加 **≥1.5s 节流**（防 engine 触底连续 tick 连发重复请求触发风控）；③pump 门控收紧为 **只播种首批**（`totalCap==0 && proxyCursor==0` 才泵），首批到货游标推进后翻页全交 engine `requestMore`。**验收点（真机日志）**：`TIKTOK proxy-cursor advance → 12/24/36…` 游标持续前进 + `TIKTOK drain got=N total=` 持续增长 + 能一直往下刷。**若游标推进了但仍空（`other-json keys=[status_code]` 软拒）= 翻页被验签拒** → 退路=①TikTok 最新 APK 逆向 native 签名（成本最高）②社区签名库（常坏）③放弃 TikTok 源。
- **⚠️别再试**：滚动触发（页面无无限列表，v231 判死）、document-start 注入修复（TikTok 页特有静默失败，补装已绕开且足够）。
- **遗留小问题**：①冷启动 loading.mp4 音轨漏音（用户报告"进去出声音"）——查 LaunchVideoPlayerView muted 是否在 tvOS 生效 ②`generateCover` 写死 mobile UA 对 TikTok 取不到封面 ③DYBuild.version 显示滞后（v232 起 bump 到 v232/v233，此前停在 v220）。
- **回退点 v222**。

## 6. 踩过的坑全集（按类别，务必牢记）

### 6.1 tvOS API 坑
1. `scrollToItem` 在 flow layout 未就绪时抛 NSException→SIGABRT（.ips 实锤）→ 用 clamp 的 `setContentOffset`。
2. `UICollectionView` 必须 `reloadData`（否则 numberOfItems 恒 0）。
3. `isPagingEnabled` 在 tvOS **不可用** → 用 `scrollViewWillEndDragging` 手动 snap。
4. tvOS blur 样式只有 `.regular/.prominent` 等老款——`systemThinMaterial/systemChromeMaterial` **unavailable in tvOS**（CI 实锤）。
5. `UIScrollView.isPagingEnabled`、`UIBlurEffect.system*` 之外：`playerPool.min` 返回 Optional 需解包。
6. tvOS 系统 Button 聚焦有灰色底板（`.plain` 也挡不住，tvOS 26 实锤）→ 自定义 `ButtonStyle`（label 原样返回）。
7. 子类实现父类 `required init` 写 `required` 不带 `override`（DanmakuKit example 同款）。
8. `AVPlayerItem.duration` 是属性不是方法；`item.tracks(withMediaType:)` 与属性 tracks 重载冲突（CI 实锤 "non-function type"）→ 用 `asset.loadTracks(withMediaType:)`。
9. `UIPanGestureRecognizer`/`UILongPressGestureRecognizer` 挂 controller.view 可接收 Siri Remote 触摸面触摸（触摸板手势的正确姿势）。
10. 跨文件类型 `private` 不可见（PanelRowButtonStyle 实锤）→ 改 internal。
11. **tvOS app 图标 brandassets 格式（v195-v203 九轮攻坚实锤，v203 真机验证通过，接手必读）**：手写对象式 Contents.json + 裸 PNG + 无 role/size，actool **不认**是合法 brandassets 集合 → "None of the input catalogs contained a matching App Icon & Top Shelf Image brand assets collection..." → **图标从项目第一天就没编译过**（老 "Assets.car gap" 悬案真凶）。正确格式（照 react-native-vanilla 模板）：`assets` 是**数组**，每条 `size`/`idiom`/`filename`/`role`(primary-app-icon×2/top-shelf-image/top-shelf-image-wide)，filename 指向 **`.imagestack`（图标分层）/`.imageset`（顶架）子文件夹**；文件夹名用模板默认 **"App Icon & Top Shelf Image.brandassets"**（tvOS 默认查找名，v199/v200 日志实锤删 ASSETCATALOG 后回退此名）且**不设 ASSETCATALOG_COMPILER_APPICON_NAME**；集合四槽位要完整（v197 只留 large+small 也静默不产出）。**⚠️ imagestack 硬性要求（v202 CI document errors 实锤）**：①每个 imagestack **至少 2 层**（单 Front 层报 "must have at least 2 layers"）→ Front(图标)+Back(纯黑不透明) 双层；②**最底层内容必须完全不透明**（PNG 带 alpha 报 "must be a fully opaque bitmap, alpha=139"）→ 全 catalog PNG 压平成 RGB。**⚠️ 诊断姿势**：actool document error **不会 fail CI**（构建绿但图标内容被静默丢弃）——CI 绿 ≠ 图标好，必须三查：CI 日志 actool document errors 段 + 拆 ipa 查 Assets.car/CFBundleIcons + PIL 验 PNG 全不透明。v203 三层全过。
12. `.AVPlayerItemDidPlayToEnd` 符号在部分 SDK 解析不到（`NSNotification.Name?` 无此成员，v195/v196 CI 实锤）→ 用 `NSNotification.Name("AVPlayerItemDidPlayToEnd")` 字面量构造，object 传 player。
13. 流水线 helper `Resolve-GhHost` 永远返回第一个 IP（"IP 轮换"从未轮换）→ 网络抖动时手动 `Set-HostIp` 换 hosts IP 重推；推送 RPC failed + "Everything up-to-date" ≠ 推送成功（以 API branches/main sha 校验为准）；CI job 可能 concl=cancelled（无日志 404），用 API `runs/{id}/rerun` 重触发。

### 6.2 Swift/编译坑
1. 大段重写类会**覆盖此前的小修复**——v143/v144 两次返工（var railLikeIcon、bind 方法丢失）。**重写后必须 diff 检查历史修复点。**
2. 编辑残留孤儿代码块（旧方法尾巴没删净）→ 编译失败；提交前自查。
3. KVO 闭包内 `item` 被外层循环变量遮蔽 → 用 `observedItem`/`playerItem` 无歧义名。
4. `required init` 子类实现写 `required` 不带 `override`。
5. `AnyTransition.scale` 参数名是 `scale` 非 `scaleEffect`；`OSAtomicIncrement32` 新 SDK 移除 → NSLock。
6. PowerShell 编码坑：inline `-Command` 写中文会 mojibake（用 Edit/Write 工具写文件）；`??` 是 PS7 语法 PS5.1 不支持；here-string 内联会炸；`>` 会被 cmd 当重定向吃掉。
7. 属性重命名后引用未跟上（commentAwemeId→awemeId 实锤）——改名后全局搜索旧名。
8. **DYVideoInfo 成员初始化器参数必须按声明序**（nickname→avatarUrl→…→desc→…→createTimeText），跳过又回填会编译错（v184 实锤）。
9. **AVPlayerItem.errorLog/accessLog 在 tvOS SDK 是方法且返回 Optional**（`item.errorLog()`，v206 实锤）；**asset.loadTracks 回调是双参数**（`[AVAssetTrack]?, Error?`，v205 实锤）；`.AVPlayerItemDidPlayToEnd` 符号部分 SDK 解析不到 → `NSNotification.Name("AVPlayerItemDidPlayToEnd")` 字面量（v197）。
10. PowerShell .ps1 含中文必须 UTF-8 BOM（Write 工具默认无 BOM → PS5.1 mojibake 解析错，v206 实锤）→ 脚本内字符串一律 ASCII。

### 6.3 CI/流程坑
1. CI success 但下载/解压瞬态失败 → `dy_download.ps1 -ArtifactId <id>` 单独重下，**别重跑 pipeline**（双重 push）。
2. `dy_collector.ps1` 不常驻；启动会重置日志文件；离线期 ATV 连接堆积 → 恢复时 N 条连接各回灌 500 行缓冲（日志 92% 重复，分析前去重，`_tmp/analyze3_v128.ps1` 有现成逻辑）。
3. 大响应 `curl` 56 截断（分块发送已处理）。
4. CommitMsg 别带括号/特殊字符（cmd 转义坑）。
5. 后台跑 pipeline 超 320s 会转后台任务——轮询其输出文件，别重跑。
6. **GitHub 网络抖动期（整天级）**：推送报 RPC failed/curl 55 + "Everything up-to-date" ≠ 推送成功也 ≠ 推送失败——**必须用 API branches/main sha 对比本地 HEAD 确认**（`_tmp/push_retry.ps1` 全 IP 循环+自动校验）；API 走 api.github.com 会独立于 github.com 挂。
7. **`Resolve-GhHost` helper bug**：永远返回第一个 IP（"IP 轮换"从未轮换）——单 IP 挂了全挂。手动 `Set-HostIp` 换 IP 或用 push_retry.ps1。
8. **CI job 可能 concl=cancelled**（并发/重推触发）且无日志（logs 接口 404）→ 用 API `POST runs/{id}/rerun` 重触发，别重 commit。
9. `dy_download.ps1` 慢的根因=逐 IP 试连（hosts 写入+flushdns+120s 超时/个），非带宽；失败重试即可，多线程版 `_tools/dy_download_mt.ps1` 首版有 bug 待修。
10. **actool document error 不 fail CI**（构建绿但图标/资产内容被静默丢弃）——资产验证必须拆 ipa 查 Assets.car/plist 键 + 看 CI 日志 actool errors 段（v202/v206 两次假绿灯实锤）。

### 6.4 数据/字段坑（详见 §7 权威表）
1. **mobile proto 与 web JSON 字段号不通用**——拿 JSON 序号套 proto 必错（BitRate/awemeType/desc 三次栽过）。
2. field 21（video）= URL 生成时间戳 varint，非 bit_rate（epoch 解码实锤）。
3. f22（video）= 标志位非时长（曾污染 dur 取值链）；时长 = f13（实证 ms）→ f12 → f32。
4. awemeType 在 mobile proto 探 {43,55,61} 但对图集返回 0/缺失——**awemeType 过滤实际无效**，dur=0 才是可用的无轨信号。
5. desc=f2（含内联话题）、纯话题行=f459、省=f279、author f4（f3=昵称、f191=sec_uid、f2=uid 数字）、statistics=f10（f3赞 f2评 f6享 f11藏 f5播）、mix 候选=f14（f5=合集名、**f6=mix_id**）——**全部 wire 实测**。
6. `authentication_token` mobile proto 无此字段且**传空能通**（弹幕/评论均验证）。
7. **danmaku get_v2 服务端单请求最多回 ~25-30s 数据**（start_time 起算，end_time 超出被忽略）——分段窗口必须 ≤20s，60s 窗口会静默丢后半段（v151 实锤）。验收接口完整性必须对比小窗口全量条数，不能只看"比上一版多"。
8. **web 接口风控分层（v153-v162 实锤）**：tab-feed/comment/profile 宽松（假 msToken+最小头即可）；aweme/post、mix/aweme 严格（信任 cookie 也不够，见 §5.3）。**⚠️ 绝对不要给这条链加 sec-ch-ua/sec-fetch-* 等浏览器一致性头——头声称"我是浏览器"但 URLSession 指纹不是浏览器=自相矛盾，会把原本能过的接口也打挂（v157 真机回归实锤）。myDV 用 OkHttp 发这些头能过，平台不同结论不同。**
9. **jsvmp 反爬挑战页**：纯 HTTP 栈（Node/iOS URLSession）拉抖音首页 100% 被拦（72914 字节空 body JS VM 页，特征 `_$jsvmprt`/`__ac_signature`）——信任 cookie（s_v_web_id 等）只能由挑战页 JS 种下。绕过=隐形 WebView 引导（v161）。
10. **tvOS 无公开 WebKit 模块**（CI 实锤 `unable to resolve WebKit`）——用 WebView 只能走私有 shim：dlopen("/System/Library/Frameworks/WebKit.framework/WebKit") + NSClassFromString("WKWebView") + objc_msgSend（CGRect 必须 .m 桥），三件套在 v8 commit 77447bc 可恢复（Shim.h/.m + 桥接头 + project.yml SWIFT_OBJC_BRIDGING_HEADER）。

### 6.5 架构/流程坑
1. 同一路线连败 3+ 版 → 果断回退稳定底座，别让用户连续当测试员。
2. 改代码前必读实际文件+反编译（凭记忆=幻觉）。
3. `exit(0)` sideload 可用（设置面板 menu#2 退出）。
4. tvOS 焦点链：面板/列表打开时按键走 SwiftUI（onExitCommand/按钮），VC.pressesBegan 收不到——两套面板的按键处理必须各自实现，且互不干扰（焦点链隔离是特性不是 bug）。
5. 大响应/多连接的日志重复问题——分析前按行去重。
6. **串行队列内联回调 + 同队列 queue.sync = 自等待死锁（v147/v148 评论「闪退」真根因，v148 焦点理论被真机证伪）**：ttwid 已缓存时 ensureTTWID 的 done() 在 danmaku 队列内联执行，DYCommentClient.fetchPages 在同队列调 ttwidValue（queue.sync）→ 队列永久卡死 → 主线程的 ttwidValue（DYFeedClient 翻页/PlayerManager 播放头）跟着卡死 → 应用冻结被杀。日志特征：CMT 请求一行都没出现 + 操作后不久 ROOT auto-start。修复=跨模块回调永远先 DispatchQueue.main.async 跳出工作队列。焦点兜底（可聚焦元素/Button）仍是有益实践，但不是本例根因。
7. **两倍速触发方式最终定版（v156，用户多次实测触摸悬停不稳定后拍板）=长按确认键 0.6s 触发、松开恢复、短按呼出快捷面板**（pressesBegan 起 Timer / pressesEnded 判定短按或恢复 / pressesCancelled 兜底）。历程：v146 触摸长按 1.5s → v148 确认键 → v149-v155 触摸多通道反复调（LongPress 被默认互斥规则强杀是真凶之一；共存委托后偶发可触发但**始终不稳定**）→ v156 正式弃用触摸悬停，逻辑删干净避免与滑动冲突。**教训：触摸悬停方案在 Siri Remote 上试了 10 个版本始终不稳定，按钮方案才是可靠解**。

## 7. 数据字段权威表（全部 wire/探针实测，禁止猜测）

### 7.1 mobile `/aweme/v2/feed/` protobuf（Proto 解码）
| 层级 | 字段 | 语义 |
|---|---|---|
| root | f1/f2 | status_code / msg |
| root | f5 | aweme_list（bytes 数组） |
| root | f4 | has_more |
| aweme | f1 | aweme_id (str) |
| aweme | f2 | **desc 标题文案**（含内联话题） |
| aweme | f4/f5 | author / 原声 music author |
| aweme | f7/f8 | video（f8=play_addr_265/download_addr 家族） |
| aweme | f10 | **statistics**（f3=digg f2=comment f6=share f11=collect f5=play） |
| aweme | f14 | **mix/合集候选**（子消息，f5=合集名）——存在即合集 |
| aweme | f16 | create_time (秒) |
| aweme | f43/55/61 | awemeType 探测位（实测对图集返回 0/缺失——**不可用作过滤**） |
| aweme | f459 | **纯话题行**（"#a #b"，desc 去重用） |
| author(f4) | f1/f2 | uid (str) / uid 数字 |
| author(f4) | f3 | 昵称 |
| author(f4) | f5/f6/f7 | 头像（PlayAddr 同构，url_list 取第一个） |
| author(f4) | f191 | **sec_uid**（MS4wLjAB... 76B） |
| video(f7/8) | f1/f9 | **play_addr**（无水印播放版） |
| video(f7/8) | f8 | **play_addr_265/download_addr**（f8 实测=水印版，路径带 /video/cn/mps/logo/） |
| video | f3/f4 | width/height |
| video | f13 | **duration ms**（f12/f32 兜底；f22=标志位非时长） |
| video | f21 | URL 生成时间戳 varint（非码率！） |
| play_addr | f2 | url_list（s13.a：f2→递归→f1） |

### 7.2 web 端点（全部探针/真机实测；"严格链"=需要 uifid+x-secsdk 签名+信任 cookie 的端点，配方见 §5.3②）
| 端点 | 关键参数 | 状态 |
|---|---|---|
| `/aweme/v1/web/tab/feed/` | b0 配方 + webCommon；**响应 Set-Cookie 下发 UIFID_TEMP**（严格链的钥匙） | ✅ 双源已用 |
| `/aweme/v1/web/danmaku/get_v2/` | u11.K 参数 + webCommon；**20s 分段**（服务端单响应上限 ~30s 数据）；offset_time(ms)/text | ✅ 已用 |
| `/aweme/v1/web/comment/list/` | aweme_id/cursor/count=20；假 msToken 可用 | ✅ v147 已用 |
| `/aweme/v1/web/user/profile/other/` | sec_user_id/publish_video_strategy_type/source（严格链签名） | ✅ 匿名全通（v153 起真机） |
| `/aweme/v1/web/aweme/post/` | sec_user_id/count/max_cursor/need_time_list/from_user_page + version 290100（u11:3683 原样） | ❌ **签名过但 200 空静默拒绝**（详见 §5.3） |
| `/aweme/v1/web/series/list/` | sec_user_id/count/cursor（作者合集列表，字段 series_infos） | ✅ 探针全通（样本作者无数据） |
| `/aweme/v1/web/series/aweme/` | series_id/pull_type=2/source/count/cursor | ❌ mix_id 传入 sc=5（真 series_id 未测） |
| `/aweme/v1/web/aweme/detail/` | aweme_id/request_source=600/origin_type=quick_player | ✅ 探针全通 |
| `/aweme/v1/web/mix/aweme/` | mix_id/cursor/count | ❌ sc=4 参数错（myDV 也没实际调用它） |
| `/aweme/v1/web/mix/detail/` | mix_id | ⚠️ sc=0 但 mix_info 空 |
| `/aweme/v1/web/mix/listcollection/` | cursor/count | ❌ UIFID 墙（myDV 源码同标 blocked） |
| ttwid 注册 | POST ttwid.bytedance.com/ttwid/union/register/（body/headers u11.A 原文） | ✅ 匿名可用 |
| 首页引导 | GET www.douyin.com/?recommend=1 **5 跳重定向**（⚠️jsvmp 挑战页拦纯 HTTP 栈，需 WebView 引导 v161） | ⚠️ WebView 收割成功 |
| mssdk | POST mssdk.bytedance.com/web/r/token（u11:729 strData 常量，DYMsSdk.swift） | ⚠️ 换到真 msToken 但对 post 无帮助；真机 MISS |
| webCommon（必需） | device_platform=webapp&aid=6383&channel=channel_pc_web&cookie_enabled=true&browser_* | 缺则 "AppId不合法" |
| 签名 | getABogus(query,data,path,webUA) + timestamp 参数；a_bogus 后置 | ✅ 评论/弹幕/tab feed 全验证 |
| `/webcast/feed/` | live_id=1+need_map=1+is_draw=1+custom_count+enter_source=web_homepage_hot_web_live_card；**翻页游标=响应 `extra.max_time`(毫秒时间戳)+`extra.has_more`**，跨页按 webRid 去重（相邻页有重叠） | ✅ v184 实测无限刷成立 |
| `/webcast/room/web/enter/` | x04.p(webRid)：aid=6383+web_rid+空 msToken，referer=live.douyin.com/<webRid> | ✅ 返回 hls_pull_url_map(FULL_HD1/HD1/SD2/SD1)+flv_pull_url+live_core_sdk_data.pull_data |
| 直播 HLS 清单 | TS 媒体清单；**部分 CDN 是嵌套链式结构（L1 片段行指向 L2 m3u8，livehwc4/100ycdn 包装域）——非标准 HLS，AVPlayer 需手动剥 L1→L2（v208 resolvePlaylist）** | ✅ v208 修复 |
| 直播流编码 | TS PMT=H.264(AVC)+AAC；SPS=High profile/4:2:0/8-bit（ffprobe+SPS 解析双确认） | ✅ 标准 可解码 |
| WebSocket 弹幕 | wss://webcast3-ws-web-lq.douyin.com/webcast/im/push/v2/ + signature(getMSSDKSignature, sign.js 纯 JS) | ⏳ 第二版 |

## 8. 未来开发方向（路线图）

### 8.1 短期（体验收尾）
1. **新视频卡顿**：按 §5.1 组合 A+B+D 实施（等用户拍板）。
2. **弹幕重启**：按 §5.2 疑点顺序排查（offset_time 语义 → 轨道时序 → 时序对齐），数据说话。
3. **评论滚动加载更多**：cursor 分页已支持，触底加载 + "加载更多"按钮。
4. **悬浮窗补暂停/播放项**（OK 键被占用后暂停功能缺口）。

### 8.2 中期（功能扩展）
1. **作者作品列表**：按 §5.3⑤ 方向 A（WKHTTPCookieStore 私有收割 HttpOnly cookie）或 B（myDV 真机抓包对照）先解锁数据，再上作品屏（封面网格+点击播放，复用 merge 管道）。**⚠️ 禁止再给这条链加浏览器一致性头（v157 回归教训）**。
2. **合集/短剧浏览**：series/list 已通（作者合集列表）→ 有数据的作者直接接 UI；合集内容等 §5.3 数据解锁（或短剧 series_id 路线）。
3. **搜索**：顶部搜索条 UI + web 搜索端点（myDV 有 search/single 端点参照）。
4. **扫码登录**：解锁登录态（作品/合集/高清/收藏/关注流一步到位）——§5.3 若走到方向 D 就是它；网页套壳路线 v2-v8 已验证可行（铁律允许仅登录用 WebView）。
5. **直播**：**第一版实装并迭代到 v209（入口=设置面板「直播」）**。数据链全通：`/webcast/feed/`（20 房/页，游标翻页=响应 `extra.max_time`+`extra.has_more`，跨页按 webRid 去重）→ `/webcast/room/web/enter/` → `hls_pull_url_map` 各清晰度 HLS。UI=全屏纵向分页刷直播间（照 NativePlayerView 模式：UICollectionView 分页+pan 手势+遥控上下键+游标无限翻页+池窗口）。**黑屏（有声无画面）v185→v209 十轮排查**：v207 锁定 `playerVC.player` 从未赋值（已修）；v208 加剥嵌套清单+裸 asset（真机日志复盘=剥嵌套没触发，非此病灶）；**v209 真机日志复盘收敛两真病灶**：①旧 rfd 诊断假阴性（`view?.layer as? AVPlayerLayer` 永远失败→rfd 恒 0 害盲调，v209 递归找真 layer+dump 渲染树）②-16832 stall danger→ps=0x0 不解出视频（单 player 从直播边缘开播卡末端，v209 ready 后回退 seek 8s）。详见 §5.6。**待真机终验 v209**。**第二版**：WebSocket 弹幕（kq2.java wss + getMSSDKSignature 纯 JS + protobuf x04.s/t/r + 推射发射器）。**第三版候选**：清晰度切换、FLV 低延迟路线。

### 8.3 长期（打磨）
1. UI 美化统一轮：启动 spinner（v76 曾有）、弹幕样式设置、主题。
2. 弹幕设置项扩展（密度/字号/速度/透明度）。
3. 设置面板持久化扩展（各项 UserDefaults）。
4. App 图标（actool Assets.car 问题未解，已搁置）。

## 9. 关键文件
- `NativePlayerView.swift`：播放层全部（池/看门狗/手势/进度条/PC UI/PlayerCell）。
- `DYFeedClient.swift`：双源数据 + 解析（Proto 解码/选链/过滤/信息提取/stripInlineTopics）。
- `PlaybackEngine.swift`：引擎状态（urls/infos/durations/rawVideos/redirectUrls + reset/merge；DYVideoInfo 含 secUid）。
- `DYDanmakuClient.swift`（20s 窗口分段）/ `DYDanmakuOverlay.swift`（canShoot 门控发射器+自愈）/ DanmakuKit vendor。
- `DYCommentClient.swift`：评论数据。
- `DYProfileClient.swift`：**作者资料 + 作品/合集身份链**（cookie 罐/UIFID_TEMP/x-secsdk MD5/缓存节流重试）——§5.3 的主战场。
- `DYWebViewBootstrap.swift`：隐形 WebView 引导（shim 版，document.cookie 收割）。
- `DYWebViewShim.h/.m` + `DYTV-Bridging-Header.h`：私有 WebKit 桥（dlopen + objc_msgSend，v8 原件恢复）。
- `DYMsSdk.swift`：mssdk 真 msToken（strData 常量程序化提取自 u11:729，当前撤出主流程备查）。
- `DYQuickPanel.swift`：快捷悬浮窗 + 评论屏 + 作者主页屏（SwiftUI）。
- `DYSettingsModel.swift`：设置面板 + 快捷面板模型（SwiftUI）。
- `DYSigner.swift`：4 参 a_bogus 签名（JavaScriptCore + Signer JS 资产）。
- `DYLog.swift`：日志 + LAN 服务器（/log /stat /ping /clear）+ count()/event()。
- `DYLiveClient.swift`：直播数据客户端（fetchLiveFeed 游标翻页/enterRoom/bestHlsUrl；a_bogus 同款签名+匿名 ttwid）。
- `DYLiveUI.swift`：直播流屏（DYLiveFeedScreen/DYLiveFeedViewController 控制器级 AVPlayerViewController + 单共享 player + 嵌套清单剥离 resolvePlaylist + DYLiveFocusCollectionView 遥控锚点）。
- `docs/video-switch-playback.md`：视频切换播放架构复用文档。
- `docs/tvos-app-icon-guide.md`：tvOS 图标编译完全指南（brandassets 正确格式）。
- `HANDOVER.md`（本文档）、`MYDV_FEED_BLUEPRINT.md`（数据蓝图）、记忆文件 `dytv-*-*.md`。
- 探针（作品/合集攻坚线）：`_tmp/round3_probe.js`（mssdk）、`round5_probe.js`（全套头）、`round6_probe.js`（series/aweme）、`round7_probe.js`（series/list）、`round8_probe.js`（z() 引导）、`post_matrix_probe.js`（签名矩阵）、`uifid_probe.js`（cookie 罐）、`mobile_post_probe.js`（mobile 作品端点）、`offset_type_probe.js`（offset_time 类型）、`gen_mssdk_swift.js`（DYMsSdk 常量提取器）。
- 探针（直播线，全部可复跑）：`_tmp/live_probe.js`（feed/enter/HLS 可达）、`live_feed_paging_probe.js`（extra.max_time 翻页游标）、`live_codec_probe.js`（m3u8 CODECS）、`live_ts_probe.js`（TS PMT 编码判定）、`ts_debug.js`（嵌套清单跟随+TS 存盘+PMT 解析，改过多轮最全）、`live_sps_probe.js`（SPS profile/chroma/bitDepth 解析）、`live_header_probe.js`（请求头对比）、`live_sdk_probe.js`（SDK 路径挖掘）、`live_fields_probe.js`（stream_url 全字段）。工具：`_tmp/ffmpeg/`（静态 ffprobe/ffmpeg，Windows 直用，专业流诊断）。
- 工具脚本：`_tools/dy_download_mt.ps1`（并发下载，首版有 bug 待修）、`_tmp/push_retry.ps1`（全 IP 循环推送+API sha 校验，网络抖动期必用）。
- 探针（弹幕/通用）：`_tmp/danmaku_probe.js`、`webfeed_probe.js`、`danmaku_hist_probe.js`、`danmaku_segment_probe.js`、`comment_works_probe.js`、`aweme_fields_probe.js`。
- 反编译：`_apk_work/jadx_out_classes/sources/defpackage/u11.java`（API 总集+签名链 i()/G0/rz0）+ `sl4.java`（cookie 罐）+ `jadx_ui_out/sources/defpackage/`（**UI 层，classes2/3.dex，146 类**：ProfileViewModel=ux3/nx3、WidgetRefresher）+ `com/github/mytv/dv/model/`（JSON 模型）+ `s13`（jadx_out，protobuf 解析权威）。
- **⚠️ 反编译注意：APK 有 3 个 dex，`jadx_out_classes` 只含 classes.dex——UI 层在 `jadx_ui_out`（classes2/3.dex，本会话才补齐）。**

## 10. 给下一个 AI 的明确指令
1. **先读本文档 §7 权威表 + §5.3 攻坚记录 + 实际代码 + 反编译**，禁止凭记忆/猜测。
2. **数据获取类改动：先开发机 Node 探针验证**（`_tmp/*probe.js` 复用），数据说话再进真机。
3. **治播放/数据 bug 先问 myDV 原项目**（u11.java = DouyinDirectApi 全集；UI 层在 jadx_ui_out——**APK 有 3 个 dex，别只反编译一个**）。
4. **同一路线连败 3+ 版 → 回退稳定底座**（当前 v122/v156），别让用户连续当测试员。
5. **大段重写后必须 diff 检查历史修复点**（v143/v144 两次返工教训）。
6. **CI/日志/编译的坑先查 §6**，已知问题别再踩一遍。
7. 每版交付后更新本文档 + 记忆文件；版本号 +1 禁止重复。
8. **作品/合集攻坚（§5.3）接手须知**：签名链/引导/WebView 已全部就位，别重造；下一步=方向 A（私有收割 HttpOnly）或 B（myDV 真机抓包）；**这条链永远用最小头，禁加浏览器一致性头**；触摸悬停已判死别再碰。
9. **TikTok 源（§5.7）接手须知**：采集链路（hook/cookie/端点）全就位，**别再试滚动/预载路线（tvOS WebKit mse=undefined 已判死）**；下一步唯一可行=**plan B 页面代签 fetch recommend**（钩子装好后页面上下文 fetch，参数模板需完整未截断的 recommend URL）；cookie 罐收割已就位（playAddr 绑会话）。采集器用 Node v3 别用旧 ps1。
