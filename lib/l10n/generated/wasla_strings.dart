import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'wasla_strings_ar.dart';
import 'wasla_strings_en.dart';
import 'wasla_strings_es.dart';
import 'wasla_strings_fr.dart';
import 'wasla_strings_zh.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of WaslaStrings
/// returned by `WaslaStrings.of(context)`.
///
/// Applications need to include `WaslaStrings.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'generated/wasla_strings.dart';
///
/// return MaterialApp(
///   localizationsDelegates: WaslaStrings.localizationsDelegates,
///   supportedLocales: WaslaStrings.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the WaslaStrings.supportedLocales
/// property.
abstract class WaslaStrings {
  WaslaStrings(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static WaslaStrings of(BuildContext context) {
    return Localizations.of<WaslaStrings>(context, WaslaStrings)!;
  }

  static const LocalizationsDelegate<WaslaStrings> delegate =
      _WaslaStringsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('ar'),
    Locale('en'),
    Locale('es'),
    Locale('fr'),
    Locale('zh'),
  ];

  /// No description provided for @brand.
  ///
  /// In en, this message translates to:
  /// **'Wasla'**
  String get brand;

  /// No description provided for @devices.
  ///
  /// In en, this message translates to:
  /// **'Devices'**
  String get devices;

  /// No description provided for @files.
  ///
  /// In en, this message translates to:
  /// **'Files'**
  String get files;

  /// No description provided for @connected.
  ///
  /// In en, this message translates to:
  /// **'Connected'**
  String get connected;

  /// No description provided for @offline.
  ///
  /// In en, this message translates to:
  /// **'Offline'**
  String get offline;

  /// No description provided for @unpaired.
  ///
  /// In en, this message translates to:
  /// **'Not paired'**
  String get unpaired;

  /// No description provided for @needPhone.
  ///
  /// In en, this message translates to:
  /// **'Connect your phone to browse files.'**
  String get needPhone;

  /// No description provided for @openDevices.
  ///
  /// In en, this message translates to:
  /// **'Open devices'**
  String get openDevices;

  /// No description provided for @sharedFolders.
  ///
  /// In en, this message translates to:
  /// **'Shared folders'**
  String get sharedFolders;

  /// No description provided for @shareHint.
  ///
  /// In en, this message translates to:
  /// **'Choose which folders your computer can browse and copy to.'**
  String get shareHint;

  /// No description provided for @unshare.
  ///
  /// In en, this message translates to:
  /// **'Stop sharing'**
  String get unshare;

  /// No description provided for @chooseFolder.
  ///
  /// In en, this message translates to:
  /// **'Choose a folder'**
  String get chooseFolder;

  /// No description provided for @fileTransfers.
  ///
  /// In en, this message translates to:
  /// **'File transfers'**
  String get fileTransfers;

  /// No description provided for @background.
  ///
  /// In en, this message translates to:
  /// **'Keep transfers running in the background'**
  String get background;

  /// No description provided for @backgroundHint.
  ///
  /// In en, this message translates to:
  /// **'Wasla keeps transferring when you switch apps and reconnects when your computer returns to the network.'**
  String get backgroundHint;

  /// No description provided for @notices.
  ///
  /// In en, this message translates to:
  /// **'Transfer notifications'**
  String get notices;

  /// No description provided for @noticesOn.
  ///
  /// In en, this message translates to:
  /// **'On for this phone'**
  String get noticesOn;

  /// No description provided for @noticesOff.
  ///
  /// In en, this message translates to:
  /// **'Off for this phone'**
  String get noticesOff;

  /// No description provided for @pairQr.
  ///
  /// In en, this message translates to:
  /// **'Wasla pairing QR code'**
  String get pairQr;

  /// No description provided for @onlineNow.
  ///
  /// In en, this message translates to:
  /// **'Connected now'**
  String get onlineNow;

  /// No description provided for @waiting.
  ///
  /// In en, this message translates to:
  /// **'Waiting for paired device'**
  String get waiting;

  /// No description provided for @newDevice.
  ///
  /// In en, this message translates to:
  /// **'Pair a new device'**
  String get newDevice;

  /// No description provided for @pairPhone.
  ///
  /// In en, this message translates to:
  /// **'Pair your phone and computer'**
  String get pairPhone;

  /// No description provided for @encryptedLocal.
  ///
  /// In en, this message translates to:
  /// **'Your connection is encrypted on your local network.'**
  String get encryptedLocal;

  /// No description provided for @openPeer.
  ///
  /// In en, this message translates to:
  /// **'Open Wasla on the other device and join the same network.'**
  String get openPeer;

  /// No description provided for @scanFromPhone.
  ///
  /// In en, this message translates to:
  /// **'Open Wasla on your phone and scan this code on the same network.'**
  String get scanFromPhone;

  /// No description provided for @scanFromPc.
  ///
  /// In en, this message translates to:
  /// **'Open Wasla on Windows, then scan its pairing code.'**
  String get scanFromPc;

  /// No description provided for @unpair.
  ///
  /// In en, this message translates to:
  /// **'Unpair'**
  String get unpair;

  /// No description provided for @unpairAsk.
  ///
  /// In en, this message translates to:
  /// **'Unpair this device?'**
  String get unpairAsk;

  /// No description provided for @unpairHint.
  ///
  /// In en, this message translates to:
  /// **'You’ll need a new pairing code to reconnect.'**
  String get unpairHint;

  /// No description provided for @pairing.
  ///
  /// In en, this message translates to:
  /// **'Pairing…'**
  String get pairing;

  /// No description provided for @scanQr.
  ///
  /// In en, this message translates to:
  /// **'Scan pairing code'**
  String get scanQr;

  /// No description provided for @renewQr.
  ///
  /// In en, this message translates to:
  /// **'Refresh code'**
  String get renewQr;

  /// No description provided for @scanPc.
  ///
  /// In en, this message translates to:
  /// **'Scan the computer’s code'**
  String get scanPc;

  /// No description provided for @phone.
  ///
  /// In en, this message translates to:
  /// **'Phone'**
  String get phone;

  /// No description provided for @computer.
  ///
  /// In en, this message translates to:
  /// **'Computer'**
  String get computer;

  /// No description provided for @fromPhone.
  ///
  /// In en, this message translates to:
  /// **'Phone to computer'**
  String get fromPhone;

  /// No description provided for @fromComputer.
  ///
  /// In en, this message translates to:
  /// **'Computer to phone'**
  String get fromComputer;

  /// No description provided for @receivedPhone.
  ///
  /// In en, this message translates to:
  /// **'Received from phone'**
  String get receivedPhone;

  /// No description provided for @sentPhone.
  ///
  /// In en, this message translates to:
  /// **'Sent to phone'**
  String get sentPhone;

  /// No description provided for @pickWithinDrive.
  ///
  /// In en, this message translates to:
  /// **'Choose a folder inside the drive to send.'**
  String get pickWithinDrive;

  /// No description provided for @nameUsed.
  ///
  /// In en, this message translates to:
  /// **'Name already in use'**
  String get nameUsed;

  /// No description provided for @keepBothHint.
  ///
  /// In en, this message translates to:
  /// **'Keep both copies by adding a number to the new name.'**
  String get keepBothHint;

  /// No description provided for @keepBoth.
  ///
  /// In en, this message translates to:
  /// **'Keep both'**
  String get keepBoth;

  /// No description provided for @chooseComputerFolder.
  ///
  /// In en, this message translates to:
  /// **'Choose computer folder'**
  String get chooseComputerFolder;

  /// No description provided for @refresh.
  ///
  /// In en, this message translates to:
  /// **'Refresh'**
  String get refresh;

  /// No description provided for @parentFolder.
  ///
  /// In en, this message translates to:
  /// **'Parent folder'**
  String get parentFolder;

  /// No description provided for @choosePcDestination.
  ///
  /// In en, this message translates to:
  /// **'Choose a computer destination'**
  String get choosePcDestination;

  /// No description provided for @shareRefresh.
  ///
  /// In en, this message translates to:
  /// **'Share a folder from your phone, then refresh.'**
  String get shareRefresh;

  /// No description provided for @emptyFolder.
  ///
  /// In en, this message translates to:
  /// **'This folder is empty'**
  String get emptyFolder;

  /// No description provided for @toComputer.
  ///
  /// In en, this message translates to:
  /// **'To computer'**
  String get toComputer;

  /// No description provided for @toPhone.
  ///
  /// In en, this message translates to:
  /// **'To phone'**
  String get toPhone;

  /// No description provided for @copyToComputer.
  ///
  /// In en, this message translates to:
  /// **'Copy to computer'**
  String get copyToComputer;

  /// No description provided for @copyToPhone.
  ///
  /// In en, this message translates to:
  /// **'Copy to phone'**
  String get copyToPhone;

  /// No description provided for @sendFolder.
  ///
  /// In en, this message translates to:
  /// **'Send a computer folder'**
  String get sendFolder;

  /// No description provided for @sendOpenFolder.
  ///
  /// In en, this message translates to:
  /// **'Send open folder to phone'**
  String get sendOpenFolder;

  /// No description provided for @cancelTransfer.
  ///
  /// In en, this message translates to:
  /// **'Cancel transfer'**
  String get cancelTransfer;

  /// No description provided for @hideResult.
  ///
  /// In en, this message translates to:
  /// **'Dismiss result'**
  String get hideResult;

  /// No description provided for @nameValid.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid folder name.'**
  String get nameValid;

  /// No description provided for @createOnPhone.
  ///
  /// In en, this message translates to:
  /// **'Create folder on phone'**
  String get createOnPhone;

  /// No description provided for @folderName.
  ///
  /// In en, this message translates to:
  /// **'Folder name'**
  String get folderName;

  /// No description provided for @back.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get back;

  /// No description provided for @creating.
  ///
  /// In en, this message translates to:
  /// **'Creating…'**
  String get creating;

  /// No description provided for @create.
  ///
  /// In en, this message translates to:
  /// **'Create'**
  String get create;

  /// No description provided for @copyWhere.
  ///
  /// In en, this message translates to:
  /// **'Where on your phone?'**
  String get copyWhere;

  /// No description provided for @createHere.
  ///
  /// In en, this message translates to:
  /// **'Create folder here'**
  String get createHere;

  /// No description provided for @refreshFolders.
  ///
  /// In en, this message translates to:
  /// **'Refresh folders'**
  String get refreshFolders;

  /// No description provided for @shareFirst.
  ///
  /// In en, this message translates to:
  /// **'Choose a folder to share in Wasla on your phone, then refresh.'**
  String get shareFirst;

  /// No description provided for @noSubfolders.
  ///
  /// In en, this message translates to:
  /// **'No subfolders here.'**
  String get noSubfolders;

  /// No description provided for @shareAnother.
  ///
  /// In en, this message translates to:
  /// **'To add a location, share it in Wasla on your phone and refresh this list.'**
  String get shareAnother;

  /// No description provided for @readOnly.
  ///
  /// In en, this message translates to:
  /// **'This location is read-only. Choose a writable folder.'**
  String get readOnly;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @copyHere.
  ///
  /// In en, this message translates to:
  /// **'Copy here'**
  String get copyHere;

  /// No description provided for @connectionLost.
  ///
  /// In en, this message translates to:
  /// **'Connection lost'**
  String get connectionLost;

  /// No description provided for @largeMessage.
  ///
  /// In en, this message translates to:
  /// **'Message too large'**
  String get largeMessage;

  /// No description provided for @listFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not refresh folder'**
  String get listFailed;

  /// No description provided for @cancelled.
  ///
  /// In en, this message translates to:
  /// **'Transfer cancelled'**
  String get cancelled;

  /// No description provided for @folderDepth.
  ///
  /// In en, this message translates to:
  /// **'Too many nested folders'**
  String get folderDepth;

  /// No description provided for @sizeChanged.
  ///
  /// In en, this message translates to:
  /// **'File size changed during transfer'**
  String get sizeChanged;

  /// No description provided for @saveFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not save the copy in this folder'**
  String get saveFailed;

  /// No description provided for @file.
  ///
  /// In en, this message translates to:
  /// **'File'**
  String get file;

  /// No description provided for @discoveryUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Network discovery is temporarily unavailable.'**
  String get discoveryUnavailable;

  /// No description provided for @unavailableRequest.
  ///
  /// In en, this message translates to:
  /// **'Request unavailable'**
  String get unavailableRequest;

  /// No description provided for @pairFailed.
  ///
  /// In en, this message translates to:
  /// **'Pairing failed'**
  String get pairFailed;

  /// No description provided for @expired.
  ///
  /// In en, this message translates to:
  /// **'Pairing code expired'**
  String get expired;

  /// No description provided for @notPaired.
  ///
  /// In en, this message translates to:
  /// **'Device is not paired'**
  String get notPaired;

  /// No description provided for @scanWasla.
  ///
  /// In en, this message translates to:
  /// **'Scan the code from Wasla on your computer'**
  String get scanWasla;

  /// No description provided for @incompletePair.
  ///
  /// In en, this message translates to:
  /// **'Pairing is incomplete'**
  String get incompletePair;

  /// No description provided for @unreachable.
  ///
  /// In en, this message translates to:
  /// **'Could not reach the computer on the local network'**
  String get unreachable;

  /// No description provided for @cameraError.
  ///
  /// In en, this message translates to:
  /// **'Could not open the camera. {detail}'**
  String cameraError(String detail);

  /// No description provided for @setupError.
  ///
  /// In en, this message translates to:
  /// **'Could not set up the connection. {detail}'**
  String setupError(String detail);

  /// No description provided for @createError.
  ///
  /// In en, this message translates to:
  /// **'Could not create folder. {detail}'**
  String createError(String detail);

  /// No description provided for @openError.
  ///
  /// In en, this message translates to:
  /// **'Could not open folder. {detail}'**
  String openError(String detail);

  /// No description provided for @copyItem.
  ///
  /// In en, this message translates to:
  /// **'Copy {name}'**
  String copyItem(String name);

  /// No description provided for @completedTo.
  ///
  /// In en, this message translates to:
  /// **'Copied to {path} · {name}'**
  String completedTo(String path, String name);

  /// No description provided for @completedPhone.
  ///
  /// In en, this message translates to:
  /// **'Copied to phone · {path} / {name}'**
  String completedPhone(String path, String name);

  /// No description provided for @cancelledItem.
  ///
  /// In en, this message translates to:
  /// **'Transfer cancelled · {name}'**
  String cancelledItem(String name);

  /// No description provided for @failedItem.
  ///
  /// In en, this message translates to:
  /// **'Could not transfer {name} · {detail}'**
  String failedItem(String name, String detail);

  /// No description provided for @language.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get language;

  /// No description provided for @guide.
  ///
  /// In en, this message translates to:
  /// **'User guide'**
  String get guide;

  /// No description provided for @next.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get next;

  /// No description provided for @done.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get done;

  /// No description provided for @restart.
  ///
  /// In en, this message translates to:
  /// **'Start again'**
  String get restart;

  /// No description provided for @stepCount.
  ///
  /// In en, this message translates to:
  /// **'Step {step} of {total}'**
  String stepCount(String step, String total);

  /// No description provided for @demo.
  ///
  /// In en, this message translates to:
  /// **'Practice with sample files'**
  String get demo;

  /// No description provided for @guidePair.
  ///
  /// In en, this message translates to:
  /// **'Pair your devices'**
  String get guidePair;

  /// No description provided for @guidePairHint.
  ///
  /// In en, this message translates to:
  /// **'Join the same Wi-Fi network on both devices. Open Wasla on Windows and scan its code with Wasla on your phone. Files travel over an encrypted local connection.'**
  String get guidePairHint;

  /// No description provided for @guideGrant.
  ///
  /// In en, this message translates to:
  /// **'Share a phone folder'**
  String get guideGrant;

  /// No description provided for @guideGrantHint.
  ///
  /// In en, this message translates to:
  /// **'On your phone, choose a folder and allow Wasla to use it. Pick a sample folder below to practise.'**
  String get guideGrantHint;

  /// No description provided for @guideCopy.
  ///
  /// In en, this message translates to:
  /// **'Copy a computer folder'**
  String get guideCopy;

  /// No description provided for @guideCopyHint.
  ///
  /// In en, this message translates to:
  /// **'On Windows, choose “Send a computer folder” and select the source. Open the shared phone destination and choose “Copy here”. Try the button below.'**
  String get guideCopyHint;

  /// No description provided for @guideBack.
  ///
  /// In en, this message translates to:
  /// **'Receive files and keep transferring'**
  String get guideBack;

  /// No description provided for @guideBackHint.
  ///
  /// In en, this message translates to:
  /// **'To copy the other way, open the shared folder in the Windows phone pane and choose “To computer”. Enable completion notifications on your phone. Background mode keeps transfers running when you switch apps.'**
  String get guideBackHint;

  /// No description provided for @sampleSaved.
  ///
  /// In en, this message translates to:
  /// **'Sample copied to {path}'**
  String sampleSaved(String path);

  /// No description provided for @trayOpen.
  ///
  /// In en, this message translates to:
  /// **'Open Wasla'**
  String get trayOpen;

  /// No description provided for @trayExit.
  ///
  /// In en, this message translates to:
  /// **'Quit Wasla'**
  String get trayExit;

  /// No description provided for @bgTitle.
  ///
  /// In en, this message translates to:
  /// **'Wasla is running in the background'**
  String get bgTitle;

  /// No description provided for @trayHint.
  ///
  /// In en, this message translates to:
  /// **'Open Wasla from the taskbar tray, or choose Quit to exit.'**
  String get trayHint;

  /// No description provided for @transferChannel.
  ///
  /// In en, this message translates to:
  /// **'Completed transfers'**
  String get transferChannel;

  /// No description provided for @connChannel.
  ///
  /// In en, this message translates to:
  /// **'Background connection'**
  String get connChannel;

  /// No description provided for @fromPcNotice.
  ///
  /// In en, this message translates to:
  /// **'Received from computer'**
  String get fromPcNotice;

  /// No description provided for @toPcNotice.
  ///
  /// In en, this message translates to:
  /// **'Sent to computer'**
  String get toPcNotice;

  /// No description provided for @bgHint.
  ///
  /// In en, this message translates to:
  /// **'Ready to connect to your paired computer and transfer files'**
  String get bgHint;

  /// No description provided for @bgStop.
  ///
  /// In en, this message translates to:
  /// **'Stop background mode'**
  String get bgStop;

  /// No description provided for @grantGone.
  ///
  /// In en, this message translates to:
  /// **'This folder is no longer shared'**
  String get grantGone;

  /// No description provided for @missingFolder.
  ///
  /// In en, this message translates to:
  /// **'Folder unavailable'**
  String get missingFolder;

  /// No description provided for @invalidName.
  ///
  /// In en, this message translates to:
  /// **'Invalid name'**
  String get invalidName;

  /// No description provided for @partial.
  ///
  /// In en, this message translates to:
  /// **'File incomplete'**
  String get partial;

  /// No description provided for @commitError.
  ///
  /// In en, this message translates to:
  /// **'Could not save file'**
  String get commitError;

  /// No description provided for @folder.
  ///
  /// In en, this message translates to:
  /// **'Folder'**
  String get folder;

  /// No description provided for @openPhone.
  ///
  /// In en, this message translates to:
  /// **'Open Wasla on your phone'**
  String get openPhone;

  /// No description provided for @fileAccess.
  ///
  /// In en, this message translates to:
  /// **'Could not access file'**
  String get fileAccess;

  /// No description provided for @favorites.
  ///
  /// In en, this message translates to:
  /// **'Favorite destinations'**
  String get favorites;

  /// No description provided for @pinFolder.
  ///
  /// In en, this message translates to:
  /// **'Save as favorite'**
  String get pinFolder;

  /// No description provided for @unpinFolder.
  ///
  /// In en, this message translates to:
  /// **'Remove favorite'**
  String get unpinFolder;

  /// No description provided for @openFolder.
  ///
  /// In en, this message translates to:
  /// **'Open folder'**
  String get openFolder;

  /// No description provided for @resumeCopy.
  ///
  /// In en, this message translates to:
  /// **'Resume transfer'**
  String get resumeCopy;

  /// No description provided for @pendingCopy.
  ///
  /// In en, this message translates to:
  /// **'Unfinished transfer'**
  String get pendingCopy;

  /// No description provided for @discardJob.
  ///
  /// In en, this message translates to:
  /// **'Discard this transfer'**
  String get discardJob;

  /// No description provided for @discardHint.
  ///
  /// In en, this message translates to:
  /// **'Files already copied will stay in the destination.'**
  String get discardHint;

  /// No description provided for @photoImport.
  ///
  /// In en, this message translates to:
  /// **'Import new photos only'**
  String get photoImport;

  /// No description provided for @photoSource.
  ///
  /// In en, this message translates to:
  /// **'Choose the phone photo folder'**
  String get photoSource;

  /// No description provided for @useFolder.
  ///
  /// In en, this message translates to:
  /// **'Use this folder'**
  String get useFolder;

  /// No description provided for @checkPhotos.
  ///
  /// In en, this message translates to:
  /// **'Check for new photos'**
  String get checkPhotos;

  /// No description provided for @checkingPhotos.
  ///
  /// In en, this message translates to:
  /// **'Comparing photos…'**
  String get checkingPhotos;

  /// No description provided for @photosReady.
  ///
  /// In en, this message translates to:
  /// **'New photos: {count}'**
  String photosReady(String count);

  /// No description provided for @copyNow.
  ///
  /// In en, this message translates to:
  /// **'Copy now'**
  String get copyNow;

  /// No description provided for @changeFolders.
  ///
  /// In en, this message translates to:
  /// **'Change folders'**
  String get changeFolders;

  /// No description provided for @stopPhotoPair.
  ///
  /// In en, this message translates to:
  /// **'Unlink photo folders'**
  String get stopPhotoPair;

  /// No description provided for @shareFromApps.
  ///
  /// In en, this message translates to:
  /// **'Share from another app'**
  String get shareFromApps;

  /// No description provided for @sendToPc.
  ///
  /// In en, this message translates to:
  /// **'Send to paired computer'**
  String get sendToPc;

  /// No description provided for @shareCount.
  ///
  /// In en, this message translates to:
  /// **'Selected items: {count}'**
  String shareCount(String count);

  /// No description provided for @shareQueued.
  ///
  /// In en, this message translates to:
  /// **'Waiting for the computer to receive'**
  String get shareQueued;

  /// No description provided for @receiveShare.
  ///
  /// In en, this message translates to:
  /// **'Receive shared files'**
  String get receiveShare;

  /// No description provided for @explorerShare.
  ///
  /// In en, this message translates to:
  /// **'Send selected item to phone'**
  String get explorerShare;

  /// No description provided for @fileTools.
  ///
  /// In en, this message translates to:
  /// **'Transfer tools'**
  String get fileTools;

  /// No description provided for @selectLocation.
  ///
  /// In en, this message translates to:
  /// **'Choose a save folder on your computer'**
  String get selectLocation;

  /// No description provided for @photosDone.
  ///
  /// In en, this message translates to:
  /// **'New photos copied: {count}'**
  String photosDone(String count);

  /// No description provided for @confirmFavorites.
  ///
  /// In en, this message translates to:
  /// **'Choose a favorite or browse phone folders.'**
  String get confirmFavorites;

  /// No description provided for @sendWithWasla.
  ///
  /// In en, this message translates to:
  /// **'Send with Wasla'**
  String get sendWithWasla;
}

class _WaslaStringsDelegate extends LocalizationsDelegate<WaslaStrings> {
  const _WaslaStringsDelegate();

  @override
  Future<WaslaStrings> load(Locale locale) {
    return SynchronousFuture<WaslaStrings>(lookupWaslaStrings(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['ar', 'en', 'es', 'fr', 'zh'].contains(locale.languageCode);

  @override
  bool shouldReload(_WaslaStringsDelegate old) => false;
}

WaslaStrings lookupWaslaStrings(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'ar':
      return WaslaStringsAr();
    case 'en':
      return WaslaStringsEn();
    case 'es':
      return WaslaStringsEs();
    case 'fr':
      return WaslaStringsFr();
    case 'zh':
      return WaslaStringsZh();
  }

  throw FlutterError(
    'WaslaStrings.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
