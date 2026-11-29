import Foundation

/// 版本号唯一来源 —— 复用飞牛流水线约定。
/// 每次交付 version 必须 +1，禁止重复版本号（一个版本号 = 一个唯一构建产物）。
/// 用户可在设置面板核对当前版本。
enum DYBuild {
    static let version = "v236"
    static let changes = "v236: 修两个真机UI bug。①合集点选播错条(点选中集却播推荐流下一条,再滑一次才对)=v171只修了jump等insertItems,没修reloadIfNeeded对段变化做增量插尾部的根因——insertWorks把段插数组中部(insertAt=cur+1)且先removeWorksSegment缩小urls,增量insertItems只插尾部=缩小时newCount<=oldCount直接return(collection陈旧)/增长时插尾部但数据在中部=collection位置与engine数组错位,jumpToWorksIndex滚到pos落在错cell。修=PlaybackEngine加segmentVersion(insertWorks/removeWorksSegment各+1,翻页merge不bump),播放层reloadIfNeeded检测到版本变化做全量reloadData不再增量插尾部。②合集进去不定位当前集=callback恒focused=first。修=onAppear记currentAwemeId(=model.awemeId打开时正在播视频id),截获内容按id匹配聚焦+ScrollViewReader.scrollTo居中,匹配不到退回第一集。③作品不全(v235 uifid=no真根因)修竞态=ensureUIFID的seed completion里absorb的jar写是queue.async但done()→fireWorksGET→signedGET读jar紧跟着同步执行(写没落罐就读了uifid恒空),派回profile串行队列FIFO保证absorb写先落罐再读+seed diag日志(http/setCookieLen/jar全键看tab/feed到底下发没下发UIFID_TEMP)"
}
