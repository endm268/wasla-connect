// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'wasla_strings.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class WaslaStringsEn extends WaslaStrings {
  WaslaStringsEn([String locale = 'en']) : super(locale);

  @override
  String get brand => 'Wasla';

  @override
  String get devices => 'Devices';

  @override
  String get files => 'Files';

  @override
  String get connected => 'Connected';

  @override
  String get offline => 'Offline';

  @override
  String get unpaired => 'Not paired';

  @override
  String get needPhone => 'Connect your phone to browse files.';

  @override
  String get openDevices => 'Open devices';

  @override
  String get sharedFolders => 'Shared folders';

  @override
  String get shareHint =>
      'Choose which folders your computer can browse and copy to.';

  @override
  String get unshare => 'Stop sharing';

  @override
  String get chooseFolder => 'Choose a folder';

  @override
  String get fileTransfers => 'File transfers';

  @override
  String get background => 'Keep transfers running in the background';

  @override
  String get backgroundHint =>
      'Wasla keeps transferring when you switch apps and reconnects when your computer returns to the network.';

  @override
  String get notices => 'Transfer notifications';

  @override
  String get noticesOn => 'On for this phone';

  @override
  String get noticesOff => 'Off for this phone';

  @override
  String get pairQr => 'Wasla pairing QR code';

  @override
  String get onlineNow => 'Connected now';

  @override
  String get waiting => 'Waiting for paired device';

  @override
  String get newDevice => 'Pair a new device';

  @override
  String get pairPhone => 'Pair your phone and computer';

  @override
  String get encryptedLocal =>
      'Your connection is encrypted on your local network.';

  @override
  String get openPeer =>
      'Open Wasla on the other device and join the same network.';

  @override
  String get scanFromPhone =>
      'Open Wasla on your phone and scan this code on the same network.';

  @override
  String get scanFromPc => 'Open Wasla on Windows, then scan its pairing code.';

  @override
  String get unpair => 'Unpair';

  @override
  String get unpairAsk => 'Unpair this device?';

  @override
  String get unpairHint => 'You’ll need a new pairing code to reconnect.';

  @override
  String get pairing => 'Pairing…';

  @override
  String get scanQr => 'Scan pairing code';

  @override
  String get renewQr => 'Refresh code';

  @override
  String get scanPc => 'Scan the computer’s code';

  @override
  String get phone => 'Phone';

  @override
  String get computer => 'Computer';

  @override
  String get fromPhone => 'Phone to computer';

  @override
  String get fromComputer => 'Computer to phone';

  @override
  String get receivedPhone => 'Received from phone';

  @override
  String get sentPhone => 'Sent to phone';

  @override
  String get pickWithinDrive => 'Choose a folder inside the drive to send.';

  @override
  String get nameUsed => 'Name already in use';

  @override
  String get keepBothHint =>
      'Keep both copies by adding a number to the new name.';

  @override
  String get keepBoth => 'Keep both';

  @override
  String get chooseComputerFolder => 'Choose computer folder';

  @override
  String get refresh => 'Refresh';

  @override
  String get parentFolder => 'Parent folder';

  @override
  String get choosePcDestination => 'Choose a computer destination';

  @override
  String get shareRefresh => 'Share a folder from your phone, then refresh.';

  @override
  String get emptyFolder => 'This folder is empty';

  @override
  String get toComputer => 'To computer';

  @override
  String get toPhone => 'To phone';

  @override
  String get copyToComputer => 'Copy to computer';

  @override
  String get copyToPhone => 'Copy to phone';

  @override
  String get sendFolder => 'Send a computer folder';

  @override
  String get sendOpenFolder => 'Send open folder to phone';

  @override
  String get cancelTransfer => 'Cancel transfer';

  @override
  String get hideResult => 'Dismiss result';

  @override
  String get nameValid => 'Enter a valid folder name.';

  @override
  String get createOnPhone => 'Create folder on phone';

  @override
  String get folderName => 'Folder name';

  @override
  String get back => 'Back';

  @override
  String get creating => 'Creating…';

  @override
  String get create => 'Create';

  @override
  String get copyWhere => 'Where on your phone?';

  @override
  String get createHere => 'Create folder here';

  @override
  String get refreshFolders => 'Refresh folders';

  @override
  String get shareFirst =>
      'Choose a folder to share in Wasla on your phone, then refresh.';

  @override
  String get noSubfolders => 'No subfolders here.';

  @override
  String get shareAnother =>
      'To add a location, share it in Wasla on your phone and refresh this list.';

  @override
  String get readOnly =>
      'This location is read-only. Choose a writable folder.';

  @override
  String get cancel => 'Cancel';

  @override
  String get copyHere => 'Copy here';

  @override
  String get connectionLost => 'Connection lost';

  @override
  String get largeMessage => 'Message too large';

  @override
  String get listFailed => 'Could not refresh folder';

  @override
  String get cancelled => 'Transfer cancelled';

  @override
  String get folderDepth => 'Too many nested folders';

  @override
  String get sizeChanged => 'File size changed during transfer';

  @override
  String get saveFailed => 'Could not save the copy in this folder';

  @override
  String get file => 'File';

  @override
  String get discoveryUnavailable =>
      'Network discovery is temporarily unavailable.';

  @override
  String get unavailableRequest => 'Request unavailable';

  @override
  String get pairFailed => 'Pairing failed';

  @override
  String get expired => 'Pairing code expired';

  @override
  String get notPaired => 'Device is not paired';

  @override
  String get scanWasla => 'Scan the code from Wasla on your computer';

  @override
  String get incompletePair => 'Pairing is incomplete';

  @override
  String get unreachable => 'Could not reach the computer on the local network';

  @override
  String cameraError(String detail) {
    return 'Could not open the camera. $detail';
  }

  @override
  String setupError(String detail) {
    return 'Could not set up the connection. $detail';
  }

  @override
  String createError(String detail) {
    return 'Could not create folder. $detail';
  }

  @override
  String openError(String detail) {
    return 'Could not open folder. $detail';
  }

  @override
  String copyItem(String name) {
    return 'Copy $name';
  }

  @override
  String completedTo(String path, String name) {
    return 'Copied to $path · $name';
  }

  @override
  String completedPhone(String path, String name) {
    return 'Copied to phone · $path / $name';
  }

  @override
  String cancelledItem(String name) {
    return 'Transfer cancelled · $name';
  }

  @override
  String failedItem(String name, String detail) {
    return 'Could not transfer $name · $detail';
  }

  @override
  String get language => 'Language';

  @override
  String get guide => 'User guide';

  @override
  String get next => 'Next';

  @override
  String get done => 'Done';

  @override
  String get restart => 'Start again';

  @override
  String stepCount(String step, String total) {
    return 'Step $step of $total';
  }

  @override
  String get demo => 'Practice with sample files';

  @override
  String get guidePair => 'Pair your devices';

  @override
  String get guidePairHint =>
      'Join the same Wi-Fi network on both devices. Open Wasla on Windows and scan its code with Wasla on your phone. Files travel over an encrypted local connection.';

  @override
  String get guideGrant => 'Share a phone folder';

  @override
  String get guideGrantHint =>
      'On your phone, choose a folder and allow Wasla to use it. Pick a sample folder below to practise.';

  @override
  String get guideCopy => 'Copy a computer folder';

  @override
  String get guideCopyHint =>
      'On Windows, choose “Send a computer folder” and select the source. Open the shared phone destination and choose “Copy here”. Try the button below.';

  @override
  String get guideBack => 'Receive files and keep transferring';

  @override
  String get guideBackHint =>
      'To copy the other way, open the shared folder in the Windows phone pane and choose “To computer”. Enable completion notifications on your phone. Background mode keeps transfers running when you switch apps.';

  @override
  String sampleSaved(String path) {
    return 'Sample copied to $path';
  }

  @override
  String get trayOpen => 'Open Wasla';

  @override
  String get trayExit => 'Quit Wasla';

  @override
  String get bgTitle => 'Wasla is running in the background';

  @override
  String get trayHint =>
      'Open Wasla from the taskbar tray, or choose Quit to exit.';

  @override
  String get transferChannel => 'Completed transfers';

  @override
  String get connChannel => 'Background connection';

  @override
  String get fromPcNotice => 'Received from computer';

  @override
  String get toPcNotice => 'Sent to computer';

  @override
  String get bgHint =>
      'Ready to connect to your paired computer and transfer files';

  @override
  String get bgStop => 'Stop background mode';

  @override
  String get grantGone => 'This folder is no longer shared';

  @override
  String get missingFolder => 'Folder unavailable';

  @override
  String get invalidName => 'Invalid name';

  @override
  String get partial => 'File incomplete';

  @override
  String get commitError => 'Could not save file';

  @override
  String get folder => 'Folder';

  @override
  String get openPhone => 'Open Wasla on your phone';

  @override
  String get fileAccess => 'Could not access file';

  @override
  String get favorites => 'Favorite destinations';

  @override
  String get pinFolder => 'Save as favorite';

  @override
  String get unpinFolder => 'Remove favorite';

  @override
  String get openFolder => 'Open folder';

  @override
  String get resumeCopy => 'Resume transfer';

  @override
  String get pendingCopy => 'Unfinished transfer';

  @override
  String get discardJob => 'Discard this transfer';

  @override
  String get discardHint =>
      'Files already copied will stay in the destination.';

  @override
  String get photoImport => 'Import new photos only';

  @override
  String get photoSource => 'Choose the phone photo folder';

  @override
  String get useFolder => 'Use this folder';

  @override
  String get checkPhotos => 'Check for new photos';

  @override
  String get checkingPhotos => 'Comparing photos…';

  @override
  String photosReady(String count) {
    return 'New photos: $count';
  }

  @override
  String get copyNow => 'Copy now';

  @override
  String get changeFolders => 'Change folders';

  @override
  String get stopPhotoPair => 'Unlink photo folders';

  @override
  String get shareFromApps => 'Share from another app';

  @override
  String get sendToPc => 'Send to paired computer';

  @override
  String shareCount(String count) {
    return 'Selected items: $count';
  }

  @override
  String get shareQueued => 'Waiting for the computer to receive';

  @override
  String get receiveShare => 'Receive shared files';

  @override
  String get explorerShare => 'Send selected item to phone';

  @override
  String get fileTools => 'Transfer tools';

  @override
  String get selectLocation => 'Choose a save folder on your computer';

  @override
  String photosDone(String count) {
    return 'New photos copied: $count';
  }

  @override
  String get confirmFavorites => 'Choose a favorite or browse phone folders.';

  @override
  String get sendWithWasla => 'Send with Wasla';
}
