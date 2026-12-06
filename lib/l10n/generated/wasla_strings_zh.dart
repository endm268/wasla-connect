// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'wasla_strings.dart';

// ignore_for_file: type=lint

/// The translations for Chinese (`zh`).
class WaslaStringsZh extends WaslaStrings {
  WaslaStringsZh([String locale = 'zh']) : super(locale);

  @override
  String get brand => 'Wasla';

  @override
  String get devices => '设备';

  @override
  String get files => '文件';

  @override
  String get connected => '已连接';

  @override
  String get offline => '未连接';

  @override
  String get unpaired => '未配对';

  @override
  String get needPhone => '连接手机即可浏览文件。';

  @override
  String get openDevices => '打开设备';

  @override
  String get sharedFolders => '共享文件夹';

  @override
  String get shareHint => '选择允许电脑浏览和写入的文件夹。';

  @override
  String get unshare => '停止共享';

  @override
  String get chooseFolder => '选择文件夹';

  @override
  String get fileTransfers => '文件传输';

  @override
  String get background => '在后台继续传输';

  @override
  String get backgroundHint => '切换应用后 Wasla 会继续传输，电脑重新加入网络时会自动重连。';

  @override
  String get notices => '传输完成通知';

  @override
  String get noticesOn => '此手机已启用';

  @override
  String get noticesOff => '此手机未启用';

  @override
  String get pairQr => 'Wasla 配对二维码';

  @override
  String get onlineNow => '已连接';

  @override
  String get waiting => '正在等待已配对的设备';

  @override
  String get newDevice => '配对新设备';

  @override
  String get pairPhone => '配对手机和电脑';

  @override
  String get encryptedLocal => '在局域网内通过加密连接传输。';

  @override
  String get openPeer => '在另一台设备上打开 Wasla 并加入同一网络。';

  @override
  String get scanFromPhone => '在同一网络的手机上打开 Wasla 并扫描此码。';

  @override
  String get scanFromPc => '在 Windows 上打开 Wasla，然后扫描配对码。';

  @override
  String get unpair => '取消配对';

  @override
  String get unpairAsk => '取消与此设备配对？';

  @override
  String get unpairHint => '重新连接时需要新的配对码。';

  @override
  String get pairing => '正在配对…';

  @override
  String get scanQr => '扫描配对码';

  @override
  String get renewQr => '刷新配对码';

  @override
  String get scanPc => '扫描电脑上的配对码';

  @override
  String get phone => '手机';

  @override
  String get computer => '电脑';

  @override
  String get fromPhone => '手机到电脑';

  @override
  String get fromComputer => '电脑到手机';

  @override
  String get receivedPhone => '已从手机接收';

  @override
  String get sentPhone => '已发送到手机';

  @override
  String get pickWithinDrive => '请选择驱动器内要发送的文件夹。';

  @override
  String get nameUsed => '名称已被使用';

  @override
  String get keepBothHint => '在新副本的名称后添加数字，以保留两份文件。';

  @override
  String get keepBoth => '保留两份';

  @override
  String get chooseComputerFolder => '选择电脑文件夹';

  @override
  String get refresh => '刷新';

  @override
  String get parentFolder => '上级文件夹';

  @override
  String get choosePcDestination => '选择电脑上的目标位置';

  @override
  String get shareRefresh => '在手机上共享文件夹，然后点击刷新。';

  @override
  String get emptyFolder => '此文件夹为空';

  @override
  String get toComputer => '到电脑';

  @override
  String get toPhone => '到手机';

  @override
  String get copyToComputer => '复制到电脑';

  @override
  String get copyToPhone => '复制到手机';

  @override
  String get sendFolder => '发送电脑上的文件夹';

  @override
  String get sendOpenFolder => '将当前文件夹发送到手机';

  @override
  String get cancelTransfer => '取消传输';

  @override
  String get hideResult => '关闭结果';

  @override
  String get nameValid => '请输入有效的文件夹名称。';

  @override
  String get createOnPhone => '在手机上创建文件夹';

  @override
  String get folderName => '文件夹名称';

  @override
  String get back => '返回';

  @override
  String get creating => '正在创建…';

  @override
  String get create => '创建';

  @override
  String get copyWhere => '要复制到手机的哪个位置？';

  @override
  String get createHere => '在此新建文件夹';

  @override
  String get refreshFolders => '刷新文件夹';

  @override
  String get shareFirst => '在手机的 Wasla 中选择要共享的文件夹，然后刷新。';

  @override
  String get noSubfolders => '这里没有子文件夹。';

  @override
  String get shareAnother => '要添加位置，请在手机的 Wasla 中共享该文件夹，然后刷新列表。';

  @override
  String get readOnly => '此位置只读。请选择可写入的文件夹。';

  @override
  String get cancel => '取消';

  @override
  String get copyHere => '复制到此处';

  @override
  String get connectionLost => '连接已断开';

  @override
  String get largeMessage => '消息过大';

  @override
  String get listFailed => '无法刷新文件夹';

  @override
  String get cancelled => '传输已取消';

  @override
  String get folderDepth => '文件夹嵌套层数过多';

  @override
  String get sizeChanged => '传输期间文件大小发生变化';

  @override
  String get saveFailed => '无法在此文件夹保存副本';

  @override
  String get file => '文件';

  @override
  String get discoveryUnavailable => '暂时无法发现网络设备。';

  @override
  String get unavailableRequest => '无法执行该请求';

  @override
  String get pairFailed => '配对失败';

  @override
  String get expired => '配对码已过期';

  @override
  String get notPaired => '此设备未配对';

  @override
  String get scanWasla => '请扫描电脑上 Wasla 的配对码';

  @override
  String get incompletePair => '配对尚未完成';

  @override
  String get unreachable => '无法通过局域网连接电脑';

  @override
  String cameraError(String detail) {
    return '无法打开相机。$detail';
  }

  @override
  String setupError(String detail) {
    return '无法建立连接。$detail';
  }

  @override
  String createError(String detail) {
    return '无法创建文件夹。$detail';
  }

  @override
  String openError(String detail) {
    return '无法打开文件夹。$detail';
  }

  @override
  String copyItem(String name) {
    return '复制 $name';
  }

  @override
  String completedTo(String path, String name) {
    return '已复制到 $path · $name';
  }

  @override
  String completedPhone(String path, String name) {
    return '已复制到手机 · $path / $name';
  }

  @override
  String cancelledItem(String name) {
    return '传输已取消 · $name';
  }

  @override
  String failedItem(String name, String detail) {
    return '无法传输 $name · $detail';
  }

  @override
  String get language => '语言';

  @override
  String get guide => '使用指南';

  @override
  String get next => '下一步';

  @override
  String get done => '完成';

  @override
  String get restart => '重新开始';

  @override
  String stepCount(String step, String total) {
    return '第 $step 步，共 $total 步';
  }

  @override
  String get demo => '使用示例文件练习';

  @override
  String get guidePair => '配对设备';

  @override
  String get guidePairHint =>
      '将两台设备连接到同一 Wi-Fi。在 Windows 上打开 Wasla，用手机上的 Wasla 扫描配对码。文件通过加密的局域网连接传输。';

  @override
  String get guideGrant => '共享手机文件夹';

  @override
  String get guideGrantHint => '在手机上选择文件夹并允许 Wasla 使用它。请在下方选择一个示例文件夹进行练习。';

  @override
  String get guideCopy => '复制电脑文件夹';

  @override
  String get guideCopyHint =>
      '在 Windows 选择“发送电脑上的文件夹”，然后选择源文件夹。打开手机上共享的目标文件夹，点击“复制到此处”。请试试下方按钮。';

  @override
  String get guideBack => '接收文件与后台传输';

  @override
  String get guideBackHint =>
      '要反向复制，请在 Windows 的手机面板中打开共享文件夹，然后选择“到电脑”。可在手机上启用完成通知。后台模式可在切换应用后继续传输。';

  @override
  String sampleSaved(String path) {
    return '示例已复制到 $path';
  }

  @override
  String get trayOpen => '打开 Wasla';

  @override
  String get trayExit => '退出 Wasla';

  @override
  String get bgTitle => 'Wasla 正在后台运行';

  @override
  String get trayHint => '可从系统托盘中打开 Wasla，或选择退出。';

  @override
  String get transferChannel => '已完成的传输';

  @override
  String get connChannel => '后台连接';

  @override
  String get fromPcNotice => '已从电脑接收';

  @override
  String get toPcNotice => '已发送到电脑';

  @override
  String get bgHint => '已准备好连接配对的电脑并传输文件';

  @override
  String get bgStop => '停止后台模式';

  @override
  String get grantGone => '此文件夹已停止共享';

  @override
  String get missingFolder => '文件夹不可用';

  @override
  String get invalidName => '名称无效';

  @override
  String get partial => '文件不完整';

  @override
  String get commitError => '无法保存文件';

  @override
  String get folder => '文件夹';

  @override
  String get openPhone => '在手机上打开 Wasla';

  @override
  String get fileAccess => '无法访问文件';

  @override
  String get favorites => '收藏的目标位置';

  @override
  String get pinFolder => '收藏此文件夹';

  @override
  String get unpinFolder => '取消收藏';

  @override
  String get openFolder => '打开文件夹';

  @override
  String get resumeCopy => '继续传输';

  @override
  String get pendingCopy => '有未完成的传输';

  @override
  String get discardJob => '放弃本次传输';

  @override
  String get discardHint => '已复制的文件将保留在目标位置。';

  @override
  String get photoImport => '仅导入新照片';

  @override
  String get photoSource => '选择手机照片文件夹';

  @override
  String get useFolder => '使用此文件夹';

  @override
  String get checkPhotos => '检查新照片';

  @override
  String get checkingPhotos => '正在比对照片…';

  @override
  String photosReady(String count) {
    return '新照片：$count';
  }

  @override
  String get copyNow => '立即复制';

  @override
  String get changeFolders => '更改文件夹';

  @override
  String get stopPhotoPair => '取消照片文件夹关联';

  @override
  String get shareFromApps => '来自其他应用的分享';

  @override
  String get sendToPc => '发送到已配对的电脑';

  @override
  String shareCount(String count) {
    return '已选择：$count';
  }

  @override
  String get shareQueued => '正在等待电脑接收';

  @override
  String get receiveShare => '接收分享的文件';

  @override
  String get explorerShare => '将选中项目发送到手机';

  @override
  String get fileTools => '传输工具';

  @override
  String get selectLocation => '选择电脑上的保存位置';

  @override
  String photosDone(String count) {
    return '已复制新照片：$count';
  }

  @override
  String get confirmFavorites => '选择收藏的目标或浏览手机文件夹。';

  @override
  String get sendWithWasla => '通过 Wasla 发送';
}
