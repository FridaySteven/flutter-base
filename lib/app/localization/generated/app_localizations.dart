import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_id.dart';
import 'app_localizations_zh.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'generated/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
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
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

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
    Locale('en'),
    Locale('id'),
    Locale('zh'),
  ];

  /// No description provided for @mediaImageUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Image unavailable'**
  String get mediaImageUnavailable;

  /// No description provided for @mediaRetryImage.
  ///
  /// In en, this message translates to:
  /// **'Retry image'**
  String get mediaRetryImage;

  /// No description provided for @mediaEditAvatar.
  ///
  /// In en, this message translates to:
  /// **'Change profile photo'**
  String get mediaEditAvatar;

  /// No description provided for @mediaImagePosition.
  ///
  /// In en, this message translates to:
  /// **'Image {current} of {total}'**
  String mediaImagePosition(int current, int total);

  /// No description provided for @mediaPreviousImage.
  ///
  /// In en, this message translates to:
  /// **'Previous image'**
  String get mediaPreviousImage;

  /// No description provided for @mediaNextImage.
  ///
  /// In en, this message translates to:
  /// **'Next image'**
  String get mediaNextImage;

  /// No description provided for @mediaChooseSource.
  ///
  /// In en, this message translates to:
  /// **'Choose a source'**
  String get mediaChooseSource;

  /// No description provided for @mediaNothingToRecover.
  ///
  /// In en, this message translates to:
  /// **'There is no interrupted selection to recover.'**
  String get mediaNothingToRecover;

  /// No description provided for @mediaPickerUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Media selection is not available in this app or on this platform.'**
  String get mediaPickerUnavailable;

  /// No description provided for @mediaPermissionDenied.
  ///
  /// In en, this message translates to:
  /// **'Access was denied. Allow camera or photo access in your device settings, then try again.'**
  String get mediaPermissionDenied;

  /// No description provided for @mediaPickerBusy.
  ///
  /// In en, this message translates to:
  /// **'Another selection is already open. Finish it before trying again.'**
  String get mediaPickerBusy;

  /// No description provided for @mediaReadFailed.
  ///
  /// In en, this message translates to:
  /// **'We could not read this file or verify its media details. Choose another file.'**
  String get mediaReadFailed;

  /// No description provided for @mediaPreviewImage.
  ///
  /// In en, this message translates to:
  /// **'Preview image'**
  String get mediaPreviewImage;

  /// No description provided for @mediaRemoveFile.
  ///
  /// In en, this message translates to:
  /// **'Remove file'**
  String get mediaRemoveFile;

  /// No description provided for @mediaChooseFiles.
  ///
  /// In en, this message translates to:
  /// **'Choose files'**
  String get mediaChooseFiles;

  /// No description provided for @mediaReplaceSelection.
  ///
  /// In en, this message translates to:
  /// **'Replace selection'**
  String get mediaReplaceSelection;

  /// No description provided for @mediaRecoverSelection.
  ///
  /// In en, this message translates to:
  /// **'Recover interrupted selection'**
  String get mediaRecoverSelection;

  /// No description provided for @mediaTooManyFiles.
  ///
  /// In en, this message translates to:
  /// **'Choose no more than {count} files.'**
  String mediaTooManyFiles(int count);

  /// No description provided for @mediaInvalidType.
  ///
  /// In en, this message translates to:
  /// **'This file type is not allowed. Choose one of the supported formats.'**
  String get mediaInvalidType;

  /// No description provided for @mediaFileTooLarge.
  ///
  /// In en, this message translates to:
  /// **'Each file must be {size} or smaller.'**
  String mediaFileTooLarge(String size);

  /// No description provided for @mediaInvalidDimensions.
  ///
  /// In en, this message translates to:
  /// **'The image dimensions do not meet this field’s requirements.'**
  String get mediaInvalidDimensions;

  /// No description provided for @mediaInvalidAspectRatio.
  ///
  /// In en, this message translates to:
  /// **'Choose an image with a width-to-height ratio of {ratio}.'**
  String mediaInvalidAspectRatio(String ratio);

  /// No description provided for @mediaVideoTooLong.
  ///
  /// In en, this message translates to:
  /// **'Choose a video no longer than {seconds} seconds.'**
  String mediaVideoTooLong(int seconds);

  /// No description provided for @mediaTakePhoto.
  ///
  /// In en, this message translates to:
  /// **'Take a photo'**
  String get mediaTakePhoto;

  /// No description provided for @mediaRecordVideo.
  ///
  /// In en, this message translates to:
  /// **'Record a video'**
  String get mediaRecordVideo;

  /// No description provided for @mediaGalleryImages.
  ///
  /// In en, this message translates to:
  /// **'Choose images from gallery'**
  String get mediaGalleryImages;

  /// No description provided for @mediaGalleryVideos.
  ///
  /// In en, this message translates to:
  /// **'Choose videos from gallery'**
  String get mediaGalleryVideos;

  /// No description provided for @mediaGalleryMixed.
  ///
  /// In en, this message translates to:
  /// **'Choose images and videos'**
  String get mediaGalleryMixed;

  /// No description provided for @mediaBrowseFiles.
  ///
  /// In en, this message translates to:
  /// **'Browse files'**
  String get mediaBrowseFiles;

  /// No description provided for @appSelectionSearch.
  ///
  /// In en, this message translates to:
  /// **'Search options'**
  String get appSelectionSearch;

  /// No description provided for @appSelectionNoResults.
  ///
  /// In en, this message translates to:
  /// **'No matching options.'**
  String get appSelectionNoResults;

  /// No description provided for @appSelectionDone.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get appSelectionDone;

  /// No description provided for @appDiscardChangesTitle.
  ///
  /// In en, this message translates to:
  /// **'Discard changes?'**
  String get appDiscardChangesTitle;

  /// No description provided for @appDiscardChangesMessage.
  ///
  /// In en, this message translates to:
  /// **'Your unsaved changes will be lost.'**
  String get appDiscardChangesMessage;

  /// No description provided for @appDiscardChangesConfirm.
  ///
  /// In en, this message translates to:
  /// **'Discard changes'**
  String get appDiscardChangesConfirm;

  /// No description provided for @appDiscardChangesKeepEditing.
  ///
  /// In en, this message translates to:
  /// **'Keep editing'**
  String get appDiscardChangesKeepEditing;

  /// No description provided for @appSkeletonLoading.
  ///
  /// In en, this message translates to:
  /// **'Loading content'**
  String get appSkeletonLoading;

  /// No description provided for @appCountBadge.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 item} other{{count} items}}'**
  String appCountBadge(int count);

  /// No description provided for @galleryForms.
  ///
  /// In en, this message translates to:
  /// **'Forms'**
  String get galleryForms;

  /// No description provided for @galleryMedia.
  ///
  /// In en, this message translates to:
  /// **'Media'**
  String get galleryMedia;

  /// No description provided for @galleryDisplay.
  ///
  /// In en, this message translates to:
  /// **'Display'**
  String get galleryDisplay;

  /// No description provided for @galleryExamples.
  ///
  /// In en, this message translates to:
  /// **'Example flows'**
  String get galleryExamples;

  /// No description provided for @galleryPreviewControls.
  ///
  /// In en, this message translates to:
  /// **'Preview controls'**
  String get galleryPreviewControls;

  /// No description provided for @galleryPreviewLanguage.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get galleryPreviewLanguage;

  /// No description provided for @galleryPreviewDevice.
  ///
  /// In en, this message translates to:
  /// **'Device default'**
  String get galleryPreviewDevice;

  /// No description provided for @galleryPreviewTextSize.
  ///
  /// In en, this message translates to:
  /// **'Text size'**
  String get galleryPreviewTextSize;

  /// No description provided for @galleryPreviewWidth.
  ///
  /// In en, this message translates to:
  /// **'Width'**
  String get galleryPreviewWidth;

  /// No description provided for @galleryPreviewReduceMotion.
  ///
  /// In en, this message translates to:
  /// **'Reduce motion in previews'**
  String get galleryPreviewReduceMotion;

  /// No description provided for @galleryFormsDescription.
  ///
  /// In en, this message translates to:
  /// **'Try validation, keyboard actions, formatting, and editable states. Selection fields participate in the same form.'**
  String get galleryFormsDescription;

  /// No description provided for @demoName.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get demoName;

  /// No description provided for @demoEmail.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get demoEmail;

  /// No description provided for @demoRequired.
  ///
  /// In en, this message translates to:
  /// **'This field is required.'**
  String get demoRequired;

  /// No description provided for @demoQuantity.
  ///
  /// In en, this message translates to:
  /// **'Quantity'**
  String get demoQuantity;

  /// No description provided for @demoDigitsHint.
  ///
  /// In en, this message translates to:
  /// **'Digits only, up to 4 characters.'**
  String get demoDigitsHint;

  /// No description provided for @demoAbout.
  ///
  /// In en, this message translates to:
  /// **'About you'**
  String get demoAbout;

  /// No description provided for @demoReadOnly.
  ///
  /// In en, this message translates to:
  /// **'Read only'**
  String get demoReadOnly;

  /// No description provided for @demoSelection.
  ///
  /// In en, this message translates to:
  /// **'Selection & date fields'**
  String get demoSelection;

  /// No description provided for @demoCountry.
  ///
  /// In en, this message translates to:
  /// **'Country'**
  String get demoCountry;

  /// No description provided for @demoInterests.
  ///
  /// In en, this message translates to:
  /// **'Interests'**
  String get demoInterests;

  /// No description provided for @demoDate.
  ///
  /// In en, this message translates to:
  /// **'Date'**
  String get demoDate;

  /// No description provided for @demoTime.
  ///
  /// In en, this message translates to:
  /// **'Time'**
  String get demoTime;

  /// No description provided for @demoSegmented.
  ///
  /// In en, this message translates to:
  /// **'Segmented selection'**
  String get demoSegmented;

  /// No description provided for @demoCompact.
  ///
  /// In en, this message translates to:
  /// **'Compact'**
  String get demoCompact;

  /// No description provided for @demoComfortable.
  ///
  /// In en, this message translates to:
  /// **'Comfortable'**
  String get demoComfortable;

  /// No description provided for @demoValidate.
  ///
  /// In en, this message translates to:
  /// **'Validate form'**
  String get demoValidate;

  /// No description provided for @demoReset.
  ///
  /// In en, this message translates to:
  /// **'Reset'**
  String get demoReset;

  /// No description provided for @demoFormValid.
  ///
  /// In en, this message translates to:
  /// **'The form is valid.'**
  String get demoFormValid;

  /// No description provided for @demoMalaysia.
  ///
  /// In en, this message translates to:
  /// **'Malaysia'**
  String get demoMalaysia;

  /// No description provided for @demoIndonesia.
  ///
  /// In en, this message translates to:
  /// **'Indonesia'**
  String get demoIndonesia;

  /// No description provided for @demoSingapore.
  ///
  /// In en, this message translates to:
  /// **'Singapore'**
  String get demoSingapore;

  /// No description provided for @demoDesign.
  ///
  /// In en, this message translates to:
  /// **'Design'**
  String get demoDesign;

  /// No description provided for @demoTechnology.
  ///
  /// In en, this message translates to:
  /// **'Technology'**
  String get demoTechnology;

  /// No description provided for @demoTravel.
  ///
  /// In en, this message translates to:
  /// **'Travel'**
  String get demoTravel;

  /// No description provided for @demoDisplayComponents.
  ///
  /// In en, this message translates to:
  /// **'Rows, labels & badges'**
  String get demoDisplayComponents;

  /// No description provided for @demoAccount.
  ///
  /// In en, this message translates to:
  /// **'Account'**
  String get demoAccount;

  /// No description provided for @demoAccountHint.
  ///
  /// In en, this message translates to:
  /// **'Reusable display components'**
  String get demoAccountHint;

  /// No description provided for @demoNotifications.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get demoNotifications;

  /// No description provided for @demoNotificationHint.
  ///
  /// In en, this message translates to:
  /// **'A count badge with an accessible label'**
  String get demoNotificationHint;

  /// No description provided for @demoDraft.
  ///
  /// In en, this message translates to:
  /// **'Draft'**
  String get demoDraft;

  /// No description provided for @demoActive.
  ///
  /// In en, this message translates to:
  /// **'Active'**
  String get demoActive;

  /// No description provided for @demoPending.
  ///
  /// In en, this message translates to:
  /// **'Pending'**
  String get demoPending;

  /// No description provided for @demoFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed'**
  String get demoFailed;

  /// No description provided for @demoInitialLoading.
  ///
  /// In en, this message translates to:
  /// **'Initial loading'**
  String get demoInitialLoading;

  /// No description provided for @demoInitialLoadingHint.
  ///
  /// In en, this message translates to:
  /// **'Static placeholders for profile, list, and card content. Existing list states handle empty, offline, and retry cases.'**
  String get demoInitialLoadingHint;

  /// No description provided for @demoConfirmations.
  ///
  /// In en, this message translates to:
  /// **'Confirmation dialogs'**
  String get demoConfirmations;

  /// No description provided for @demoDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get demoDelete;

  /// No description provided for @demoDeleteTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete this item?'**
  String get demoDeleteTitle;

  /// No description provided for @demoDeleteMessage.
  ///
  /// In en, this message translates to:
  /// **'This example only previews the confirmation. It does not delete any data.'**
  String get demoDeleteMessage;

  /// No description provided for @demoDeleteConfirmed.
  ///
  /// In en, this message translates to:
  /// **'Delete action confirmed in the demo.'**
  String get demoDeleteConfirmed;

  /// No description provided for @demoUnsavedChanges.
  ///
  /// In en, this message translates to:
  /// **'Unsaved changes'**
  String get demoUnsavedChanges;

  /// No description provided for @demoDiscardConfirmed.
  ///
  /// In en, this message translates to:
  /// **'Discard action confirmed in the demo.'**
  String get demoDiscardConfirmed;

  /// No description provided for @demoEditProfile.
  ///
  /// In en, this message translates to:
  /// **'Edit profile'**
  String get demoEditProfile;

  /// No description provided for @demoProfileDescription.
  ///
  /// In en, this message translates to:
  /// **'A complete form with avatar selection, validation, save states, retry, and an unsaved-change confirmation.'**
  String get demoProfileDescription;

  /// No description provided for @demoProfileLocalOnly.
  ///
  /// In en, this message translates to:
  /// **'Demo only. Changes stay on this screen; no files are uploaded and nothing is saved to an account.'**
  String get demoProfileLocalOnly;

  /// No description provided for @demoOpenProfile.
  ///
  /// In en, this message translates to:
  /// **'Open profile demo'**
  String get demoOpenProfile;

  /// No description provided for @demoChangeAvatar.
  ///
  /// In en, this message translates to:
  /// **'Change avatar'**
  String get demoChangeAvatar;

  /// No description provided for @demoAvatar.
  ///
  /// In en, this message translates to:
  /// **'Avatar'**
  String get demoAvatar;

  /// No description provided for @demoAvatarHint.
  ///
  /// In en, this message translates to:
  /// **'One image, up to 5 MiB. The circular preview does not crop the original file.'**
  String get demoAvatarHint;

  /// No description provided for @demoEmailInUse.
  ///
  /// In en, this message translates to:
  /// **'This email is already used. Try a different email.'**
  String get demoEmailInUse;

  /// No description provided for @demoNextSave.
  ///
  /// In en, this message translates to:
  /// **'Next save response'**
  String get demoNextSave;

  /// No description provided for @demoNextSaveHint.
  ///
  /// In en, this message translates to:
  /// **'Choose a simulated response. After one attempt it returns to success, so you can retry.'**
  String get demoNextSaveHint;

  /// No description provided for @demoSaveSuccess.
  ///
  /// In en, this message translates to:
  /// **'Success'**
  String get demoSaveSuccess;

  /// No description provided for @demoSaveFailure.
  ///
  /// In en, this message translates to:
  /// **'Server error'**
  String get demoSaveFailure;

  /// No description provided for @demoSaveEmailError.
  ///
  /// In en, this message translates to:
  /// **'Email field error'**
  String get demoSaveEmailError;

  /// No description provided for @demoNoUnsavedChanges.
  ///
  /// In en, this message translates to:
  /// **'No unsaved changes'**
  String get demoNoUnsavedChanges;

  /// No description provided for @demoCorrectEmail.
  ///
  /// In en, this message translates to:
  /// **'Correct the email field and save again.'**
  String get demoCorrectEmail;

  /// No description provided for @demoSave.
  ///
  /// In en, this message translates to:
  /// **'Save changes'**
  String get demoSave;

  /// No description provided for @demoRetrySave.
  ///
  /// In en, this message translates to:
  /// **'Retry save'**
  String get demoRetrySave;

  /// No description provided for @demoProfileSaved.
  ///
  /// In en, this message translates to:
  /// **'Profile saved for this demo session.'**
  String get demoProfileSaved;

  /// No description provided for @demoAvatarDescription.
  ///
  /// In en, this message translates to:
  /// **'Initials, icon fallback, different sizes, and a selected local image.'**
  String get demoAvatarDescription;

  /// No description provided for @demoMediaAttachments.
  ///
  /// In en, this message translates to:
  /// **'Images & videos'**
  String get demoMediaAttachments;

  /// No description provided for @demoMediaAttachmentsHint.
  ///
  /// In en, this message translates to:
  /// **'Up to 3 items, 25 MiB each. Images: up to 4096 × 4096 pixels. Videos: up to 30 seconds. Tap an image preview to zoom.'**
  String get demoMediaAttachmentsHint;

  /// No description provided for @demoDocuments.
  ///
  /// In en, this message translates to:
  /// **'Documents'**
  String get demoDocuments;

  /// No description provided for @demoDocumentsHint.
  ///
  /// In en, this message translates to:
  /// **'PDF or text files, up to 3 items and 10 MiB per file.'**
  String get demoDocumentsHint;

  /// No description provided for @demoNetworkImage.
  ///
  /// In en, this message translates to:
  /// **'Network image & viewer'**
  String get demoNetworkImage;

  /// No description provided for @demoNetworkImageHint.
  ///
  /// In en, this message translates to:
  /// **'Enter an HTTPS image URL to try loading and full-screen zoom. Failed images retry automatically and when the connection returns. Requests start when you select Load image.'**
  String get demoNetworkImageHint;

  /// No description provided for @demoImageUrl.
  ///
  /// In en, this message translates to:
  /// **'Image URL'**
  String get demoImageUrl;

  /// No description provided for @demoImageUrlError.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid HTTPS URL.'**
  String get demoImageUrlError;

  /// No description provided for @demoLoadImage.
  ///
  /// In en, this message translates to:
  /// **'Load image'**
  String get demoLoadImage;

  /// No description provided for @demoOpenViewer.
  ///
  /// In en, this message translates to:
  /// **'Open image viewer'**
  String get demoOpenViewer;

  /// No description provided for @internetCheckingMessage.
  ///
  /// In en, this message translates to:
  /// **'Checking internet connection...'**
  String get internetCheckingMessage;

  /// No description provided for @internetOfflineMessage.
  ///
  /// In en, this message translates to:
  /// **'No internet connection. Check your Wi-Fi or mobile data.'**
  String get internetOfflineMessage;

  /// No description provided for @internetReconnectedMessage.
  ///
  /// In en, this message translates to:
  /// **'Connection restored.'**
  String get internetReconnectedMessage;

  /// No description provided for @forceUpdateTitle.
  ///
  /// In en, this message translates to:
  /// **'Update required'**
  String get forceUpdateTitle;

  /// No description provided for @forceUpdateMessage.
  ///
  /// In en, this message translates to:
  /// **'This app version is no longer supported. Update now to continue.'**
  String get forceUpdateMessage;

  /// No description provided for @forceUpdateAction.
  ///
  /// In en, this message translates to:
  /// **'Update now'**
  String get forceUpdateAction;

  /// No description provided for @forceUpdateOpenStoreFailed.
  ///
  /// In en, this message translates to:
  /// **'We could not open the store link. Please try again.'**
  String get forceUpdateOpenStoreFailed;

  /// No description provided for @appUpdateOptionalTitle.
  ///
  /// In en, this message translates to:
  /// **'Update available'**
  String get appUpdateOptionalTitle;

  /// No description provided for @appUpdateOptionalMessage.
  ///
  /// In en, this message translates to:
  /// **'A newer version of this app is available. Update to get the latest improvements.'**
  String get appUpdateOptionalMessage;

  /// No description provided for @appUpdateVersionSummary.
  ///
  /// In en, this message translates to:
  /// **'Installed {localVersion} · Available {storeVersion}'**
  String appUpdateVersionSummary(String localVersion, String storeVersion);

  /// No description provided for @appUpdateDontShowAgain.
  ///
  /// In en, this message translates to:
  /// **'Don’t show this update again'**
  String get appUpdateDontShowAgain;

  /// No description provided for @appUpdateMaybeLater.
  ///
  /// In en, this message translates to:
  /// **'Maybe later'**
  String get appUpdateMaybeLater;

  /// No description provided for @relativeTimeNow.
  ///
  /// In en, this message translates to:
  /// **'now'**
  String get relativeTimeNow;

  /// No description provided for @relativeTimeMinutes.
  ///
  /// In en, this message translates to:
  /// **'{count}m'**
  String relativeTimeMinutes(int count);

  /// No description provided for @relativeTimeHours.
  ///
  /// In en, this message translates to:
  /// **'{count}h'**
  String relativeTimeHours(int count);

  /// No description provided for @relativeTimeDays.
  ///
  /// In en, this message translates to:
  /// **'{count}d'**
  String relativeTimeDays(int count);

  /// No description provided for @relativeTimeWeeks.
  ///
  /// In en, this message translates to:
  /// **'{count}w'**
  String relativeTimeWeeks(int count);

  /// No description provided for @relativeTimeMonths.
  ///
  /// In en, this message translates to:
  /// **'{count}mo'**
  String relativeTimeMonths(int count);

  /// No description provided for @relativeTimeYears.
  ///
  /// In en, this message translates to:
  /// **'{count}y'**
  String relativeTimeYears(int count);

  /// No description provided for @errorUnexpectedMessage.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong. Please try again.'**
  String get errorUnexpectedMessage;

  /// No description provided for @errorNetworkConnectionMessage.
  ///
  /// In en, this message translates to:
  /// **'No internet connection. Check your Wi-Fi or mobile data and try again.'**
  String get errorNetworkConnectionMessage;

  /// No description provided for @errorRequestCancelledMessage.
  ///
  /// In en, this message translates to:
  /// **'Request cancelled.'**
  String get errorRequestCancelledMessage;

  /// No description provided for @errorUnexpectedNetworkMessage.
  ///
  /// In en, this message translates to:
  /// **'Unable to connect. Please try again.'**
  String get errorUnexpectedNetworkMessage;

  /// No description provided for @errorServerMessage.
  ///
  /// In en, this message translates to:
  /// **'Server temporarily unavailable. Please try again.'**
  String get errorServerMessage;

  /// No description provided for @errorUnauthorizedMessage.
  ///
  /// In en, this message translates to:
  /// **'Your session has expired. Please sign in again.'**
  String get errorUnauthorizedMessage;

  /// No description provided for @errorValidationMessage.
  ///
  /// In en, this message translates to:
  /// **'Please check your information and try again.'**
  String get errorValidationMessage;

  /// No description provided for @baseWelcome.
  ///
  /// In en, this message translates to:
  /// **'Welcome'**
  String get baseWelcome;

  /// No description provided for @baseWelcomeMessage.
  ///
  /// In en, this message translates to:
  /// **'Make this app your own. Your language, appearance, and connection settings are ready to use.'**
  String get baseWelcomeMessage;

  /// No description provided for @baseSettings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get baseSettings;

  /// No description provided for @baseLanguage.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get baseLanguage;

  /// No description provided for @baseAppearance.
  ///
  /// In en, this message translates to:
  /// **'Appearance'**
  String get baseAppearance;

  /// No description provided for @baseThemeSystem.
  ///
  /// In en, this message translates to:
  /// **'Use device setting'**
  String get baseThemeSystem;

  /// No description provided for @baseThemeLight.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get baseThemeLight;

  /// No description provided for @baseThemeDark.
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get baseThemeDark;

  /// No description provided for @baseConnectionTitle.
  ///
  /// In en, this message translates to:
  /// **'Internet connection'**
  String get baseConnectionTitle;

  /// No description provided for @baseConnectionOnline.
  ///
  /// In en, this message translates to:
  /// **'Connected'**
  String get baseConnectionOnline;

  /// No description provided for @baseCheckConnection.
  ///
  /// In en, this message translates to:
  /// **'Check connection'**
  String get baseCheckConnection;

  /// No description provided for @baseSaveFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not save your preference. Please try again.'**
  String get baseSaveFailed;

  /// No description provided for @baseUpdates.
  ///
  /// In en, this message translates to:
  /// **'App updates'**
  String get baseUpdates;

  /// No description provided for @baseUpdatesEnabled.
  ///
  /// In en, this message translates to:
  /// **'Automatic update checks are on.'**
  String get baseUpdatesEnabled;

  /// No description provided for @baseUpdatesDisabled.
  ///
  /// In en, this message translates to:
  /// **'Automatic update checks are off.'**
  String get baseUpdatesDisabled;

  /// No description provided for @appTextFieldShowPassword.
  ///
  /// In en, this message translates to:
  /// **'Show password'**
  String get appTextFieldShowPassword;

  /// No description provided for @appTextFieldHidePassword.
  ///
  /// In en, this message translates to:
  /// **'Hide password'**
  String get appTextFieldHidePassword;

  /// No description provided for @appExitPromptMessage.
  ///
  /// In en, this message translates to:
  /// **'Press back again to exit.'**
  String get appExitPromptMessage;

  /// No description provided for @settingsSwipeBackTitle.
  ///
  /// In en, this message translates to:
  /// **'Interactive swipe back'**
  String get settingsSwipeBackTitle;

  /// No description provided for @settingsSwipeBackDescription.
  ///
  /// In en, this message translates to:
  /// **'Pages follow your finger as you swipe back. Turn off for simpler transitions.'**
  String get settingsSwipeBackDescription;

  /// No description provided for @appPullToRefresh.
  ///
  /// In en, this message translates to:
  /// **'Pull to refresh'**
  String get appPullToRefresh;

  /// No description provided for @appReleaseToRefresh.
  ///
  /// In en, this message translates to:
  /// **'Release to refresh'**
  String get appReleaseToRefresh;

  /// No description provided for @galleryTitle.
  ///
  /// In en, this message translates to:
  /// **'Component gallery'**
  String get galleryTitle;

  /// No description provided for @galleryDescription.
  ///
  /// In en, this message translates to:
  /// **'Explore the shared components and try their supported variants. Use the theme button to preview light and dark appearances.'**
  String get galleryDescription;

  /// No description provided for @galleryButtons.
  ///
  /// In en, this message translates to:
  /// **'Buttons'**
  String get galleryButtons;

  /// No description provided for @galleryInputs.
  ///
  /// In en, this message translates to:
  /// **'Inputs & selection'**
  String get galleryInputs;

  /// No description provided for @galleryFeedback.
  ///
  /// In en, this message translates to:
  /// **'Feedback'**
  String get galleryFeedback;

  /// No description provided for @galleryScrolling.
  ///
  /// In en, this message translates to:
  /// **'Lists & refresh'**
  String get galleryScrolling;

  /// No description provided for @galleryMotion.
  ///
  /// In en, this message translates to:
  /// **'Motion & navigation'**
  String get galleryMotion;

  /// No description provided for @galleryFoundations.
  ///
  /// In en, this message translates to:
  /// **'Design tokens'**
  String get galleryFoundations;

  /// No description provided for @galleryActionComplete.
  ///
  /// In en, this message translates to:
  /// **'Example action completed.'**
  String get galleryActionComplete;

  /// No description provided for @galleryCompactNote.
  ///
  /// In en, this message translates to:
  /// **'The compact constructor currently uses the same filled style and 48 dp minimum height as primary.'**
  String get galleryCompactNote;

  /// No description provided for @galleryDefault.
  ///
  /// In en, this message translates to:
  /// **'Default'**
  String get galleryDefault;

  /// No description provided for @galleryWithIcon.
  ///
  /// In en, this message translates to:
  /// **'With icon'**
  String get galleryWithIcon;

  /// No description provided for @galleryWidgetIcon.
  ///
  /// In en, this message translates to:
  /// **'Widget icon'**
  String get galleryWidgetIcon;

  /// No description provided for @galleryDisabled.
  ///
  /// In en, this message translates to:
  /// **'Disabled'**
  String get galleryDisabled;

  /// No description provided for @galleryLoading.
  ///
  /// In en, this message translates to:
  /// **'Loading'**
  String get galleryLoading;

  /// No description provided for @gallerySizing.
  ///
  /// In en, this message translates to:
  /// **'Size & shape'**
  String get gallerySizing;

  /// No description provided for @galleryFullWidth.
  ///
  /// In en, this message translates to:
  /// **'Full width'**
  String get galleryFullWidth;

  /// No description provided for @galleryCustomSize.
  ///
  /// In en, this message translates to:
  /// **'Tall · rounded'**
  String get galleryCustomSize;

  /// No description provided for @galleryNameHint.
  ///
  /// In en, this message translates to:
  /// **'Enter a name'**
  String get galleryNameHint;

  /// No description provided for @galleryDecoratedField.
  ///
  /// In en, this message translates to:
  /// **'Leading icon, prefix & trailing icon'**
  String get galleryDecoratedField;

  /// No description provided for @galleryEmailField.
  ///
  /// In en, this message translates to:
  /// **'Email keyboard & autofill'**
  String get galleryEmailField;

  /// No description provided for @galleryEmailHint.
  ///
  /// In en, this message translates to:
  /// **'Email address'**
  String get galleryEmailHint;

  /// No description provided for @galleryValidation.
  ///
  /// In en, this message translates to:
  /// **'Validation error'**
  String get galleryValidation;

  /// No description provided for @galleryValidationMessage.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid email address.'**
  String get galleryValidationMessage;

  /// No description provided for @gallerySearchHint.
  ///
  /// In en, this message translates to:
  /// **'Search components'**
  String get gallerySearchHint;

  /// No description provided for @galleryPasswordHint.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get galleryPasswordHint;

  /// No description provided for @gallerySelected.
  ///
  /// In en, this message translates to:
  /// **'Selected / on'**
  String get gallerySelected;

  /// No description provided for @galleryUnselected.
  ///
  /// In en, this message translates to:
  /// **'Unselected / off'**
  String get galleryUnselected;

  /// No description provided for @gallerySwitchHint.
  ///
  /// In en, this message translates to:
  /// **'Tap or drag the enabled switches. Disabled switches retain their appearance but do not respond.'**
  String get gallerySwitchHint;

  /// No description provided for @galleryTypographyNote.
  ///
  /// In en, this message translates to:
  /// **'The text styles defined by the base theme, using Geist with Noto Sans SC fallback.'**
  String get galleryTypographyNote;

  /// No description provided for @galleryTypeSample.
  ///
  /// In en, this message translates to:
  /// **'Build something useful'**
  String get galleryTypeSample;

  /// No description provided for @gallerySizeTokensNote.
  ///
  /// In en, this message translates to:
  /// **'Available size constants. These are design tokens; they do not imply that an avatar component or a small button variant exists.'**
  String get gallerySizeTokensNote;

  /// No description provided for @galleryResponsiveNote.
  ///
  /// In en, this message translates to:
  /// **'Simulate a viewport width to inspect breakpoints and scaling at a 900 dp height. The gallery keeps its actual layout width.'**
  String get galleryResponsiveNote;

  /// No description provided for @galleryMaxWidthNote.
  ///
  /// In en, this message translates to:
  /// **'Centered content with a width limit. This sample uses 240 dp; the shared component defaults to 720 dp.'**
  String get galleryMaxWidthNote;

  /// No description provided for @galleryFeedbackToasts.
  ///
  /// In en, this message translates to:
  /// **'Toasts'**
  String get galleryFeedbackToasts;

  /// No description provided for @galleryFeedbackToastsDescription.
  ///
  /// In en, this message translates to:
  /// **'AppToastContent in all eight style combinations. Try AppToast.show through the page messenger or AppToast.showOverlay above the page. Identical messages are suppressed for two seconds.'**
  String get galleryFeedbackToastsDescription;

  /// No description provided for @galleryFeedbackSheets.
  ///
  /// In en, this message translates to:
  /// **'Bottom sheets'**
  String get galleryFeedbackSheets;

  /// No description provided for @galleryFeedbackSheetsDescription.
  ///
  /// In en, this message translates to:
  /// **'Open the real AppPrimaryBottomSheet with its default edge, rounded corners, scrollable content, custom color and padding, or explicit dismissal.'**
  String get galleryFeedbackSheetsDescription;

  /// No description provided for @galleryFeedbackDialogs.
  ///
  /// In en, this message translates to:
  /// **'Dialogs'**
  String get galleryFeedbackDialogs;

  /// No description provided for @galleryFeedbackDialogsDescription.
  ///
  /// In en, this message translates to:
  /// **'Custom app dialogs in neutral, success, warning, and destructive styles. Try confirmations, unsaved changes, and a single-action notice.'**
  String get galleryFeedbackDialogsDescription;

  /// No description provided for @galleryFeedbackOpenDialog.
  ///
  /// In en, this message translates to:
  /// **'Open dialog'**
  String get galleryFeedbackOpenDialog;

  /// No description provided for @galleryDialogNeutral.
  ///
  /// In en, this message translates to:
  /// **'Neutral · confirm changes'**
  String get galleryDialogNeutral;

  /// No description provided for @galleryDialogSuccess.
  ///
  /// In en, this message translates to:
  /// **'Success · completed action'**
  String get galleryDialogSuccess;

  /// No description provided for @galleryDialogWarning.
  ///
  /// In en, this message translates to:
  /// **'Warning · replace file'**
  String get galleryDialogWarning;

  /// No description provided for @galleryDialogDestructive.
  ///
  /// In en, this message translates to:
  /// **'Destructive · delete item'**
  String get galleryDialogDestructive;

  /// No description provided for @galleryDialogAcknowledgment.
  ///
  /// In en, this message translates to:
  /// **'Single action · custom icon'**
  String get galleryDialogAcknowledgment;

  /// No description provided for @galleryDialogNeutralTitle.
  ///
  /// In en, this message translates to:
  /// **'Apply these changes?'**
  String get galleryDialogNeutralTitle;

  /// No description provided for @galleryDialogNeutralMessage.
  ///
  /// In en, this message translates to:
  /// **'Your preferences will be updated.'**
  String get galleryDialogNeutralMessage;

  /// No description provided for @galleryDialogApply.
  ///
  /// In en, this message translates to:
  /// **'Apply'**
  String get galleryDialogApply;

  /// No description provided for @galleryDialogSuccessMessage.
  ///
  /// In en, this message translates to:
  /// **'The save action completed in this example.'**
  String get galleryDialogSuccessMessage;

  /// No description provided for @galleryDialogWarningTitle.
  ///
  /// In en, this message translates to:
  /// **'Replace this file?'**
  String get galleryDialogWarningTitle;

  /// No description provided for @galleryDialogWarningMessage.
  ///
  /// In en, this message translates to:
  /// **'The current file will be replaced with your new selection.'**
  String get galleryDialogWarningMessage;

  /// No description provided for @galleryDialogReplace.
  ///
  /// In en, this message translates to:
  /// **'Replace'**
  String get galleryDialogReplace;

  /// No description provided for @galleryDialogContinue.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get galleryDialogContinue;

  /// No description provided for @galleryDialogGotIt.
  ///
  /// In en, this message translates to:
  /// **'Got it'**
  String get galleryDialogGotIt;

  /// No description provided for @galleryFeedbackOpenSheet.
  ///
  /// In en, this message translates to:
  /// **'Open preview'**
  String get galleryFeedbackOpenSheet;

  /// No description provided for @galleryFeedbackSheetDefault.
  ///
  /// In en, this message translates to:
  /// **'Default · square top edge'**
  String get galleryFeedbackSheetDefault;

  /// No description provided for @galleryFeedbackSheetRounded.
  ///
  /// In en, this message translates to:
  /// **'Rounded top corners'**
  String get galleryFeedbackSheetRounded;

  /// No description provided for @galleryFeedbackSheetScrolling.
  ///
  /// In en, this message translates to:
  /// **'Scrollable content · taller sheet'**
  String get galleryFeedbackSheetScrolling;

  /// No description provided for @galleryFeedbackSheetCustom.
  ///
  /// In en, this message translates to:
  /// **'Custom surface color · spacious padding'**
  String get galleryFeedbackSheetCustom;

  /// No description provided for @galleryFeedbackSheetExplicit.
  ///
  /// In en, this message translates to:
  /// **'Close button only'**
  String get galleryFeedbackSheetExplicit;

  /// No description provided for @galleryFeedbackSheetExplicitDescription.
  ///
  /// In en, this message translates to:
  /// **'Outside taps, swipes, and back navigation are disabled in this example. Use the close button below.'**
  String get galleryFeedbackSheetExplicitDescription;

  /// No description provided for @galleryFeedbackSheetDismissDescription.
  ///
  /// In en, this message translates to:
  /// **'Dismiss by tapping outside, swiping down, navigating back, or using the close button.'**
  String get galleryFeedbackSheetDismissDescription;

  /// No description provided for @galleryFeedbackSheetItem.
  ///
  /// In en, this message translates to:
  /// **'Sample item'**
  String get galleryFeedbackSheetItem;

  /// No description provided for @galleryFeedbackClosePreview.
  ///
  /// In en, this message translates to:
  /// **'Close preview'**
  String get galleryFeedbackClosePreview;

  /// No description provided for @galleryFeedbackUpdates.
  ///
  /// In en, this message translates to:
  /// **'App update prompts'**
  String get galleryFeedbackUpdates;

  /// No description provided for @galleryFeedbackUpdatesDescription.
  ///
  /// In en, this message translates to:
  /// **'Preview both update modes using sample versions. Update shows a brief loading state and simulates a store response. Successful updates close this preview. No store opens and preferences are not saved.'**
  String get galleryFeedbackUpdatesDescription;

  /// No description provided for @galleryFeedbackUpdateSimulateError.
  ///
  /// In en, this message translates to:
  /// **'Simulate an error on the first attempt'**
  String get galleryFeedbackUpdateSimulateError;

  /// No description provided for @galleryFeedbackUpdateErrorHint.
  ///
  /// In en, this message translates to:
  /// **'The first Update tap shows an error toast. Tap Update again to succeed and close the preview, including forced mode.'**
  String get galleryFeedbackUpdateErrorHint;

  /// No description provided for @galleryFeedbackUpdateSuccessHint.
  ///
  /// In en, this message translates to:
  /// **'Tap Update to see the loading state, then close the preview successfully. Forced mode also exits through Update.'**
  String get galleryFeedbackUpdateSuccessHint;

  /// No description provided for @galleryFeedbackUpdateOptional.
  ///
  /// In en, this message translates to:
  /// **'Optional · later and reminder checkbox'**
  String get galleryFeedbackUpdateOptional;

  /// No description provided for @galleryFeedbackUpdateForced.
  ///
  /// In en, this message translates to:
  /// **'Forced · update action only'**
  String get galleryFeedbackUpdateForced;

  /// No description provided for @galleryFeedbackToastSuccess.
  ///
  /// In en, this message translates to:
  /// **'Success'**
  String get galleryFeedbackToastSuccess;

  /// No description provided for @galleryFeedbackToastError.
  ///
  /// In en, this message translates to:
  /// **'Error'**
  String get galleryFeedbackToastError;

  /// No description provided for @galleryFeedbackToastSuccessMessage.
  ///
  /// In en, this message translates to:
  /// **'Changes saved'**
  String get galleryFeedbackToastSuccessMessage;

  /// No description provided for @galleryFeedbackToastErrorMessage.
  ///
  /// In en, this message translates to:
  /// **'Could not save changes'**
  String get galleryFeedbackToastErrorMessage;

  /// No description provided for @galleryFeedbackToastDetail.
  ///
  /// In en, this message translates to:
  /// **'A short supporting description.'**
  String get galleryFeedbackToastDetail;

  /// No description provided for @galleryFeedbackToastDescription.
  ///
  /// In en, this message translates to:
  /// **'With description'**
  String get galleryFeedbackToastDescription;

  /// No description provided for @galleryFeedbackToastClose.
  ///
  /// In en, this message translates to:
  /// **'With close action'**
  String get galleryFeedbackToastClose;

  /// No description provided for @galleryFeedbackToastPlain.
  ///
  /// In en, this message translates to:
  /// **'Message only'**
  String get galleryFeedbackToastPlain;

  /// No description provided for @galleryFeedbackRestoreToast.
  ///
  /// In en, this message translates to:
  /// **'Restore inline preview'**
  String get galleryFeedbackRestoreToast;

  /// No description provided for @galleryFeedbackShowToast.
  ///
  /// In en, this message translates to:
  /// **'Show in page'**
  String get galleryFeedbackShowToast;

  /// No description provided for @galleryFeedbackShowOverlay.
  ///
  /// In en, this message translates to:
  /// **'Show overlay'**
  String get galleryFeedbackShowOverlay;

  /// No description provided for @galleryFeedbackConnectivity.
  ///
  /// In en, this message translates to:
  /// **'Connection banners'**
  String get galleryFeedbackConnectivity;

  /// No description provided for @galleryFeedbackConnectivityDescription.
  ///
  /// In en, this message translates to:
  /// **'Choose any of the five connection states. This preview has its own state and does not change or check the device connection.'**
  String get galleryFeedbackConnectivityDescription;

  /// No description provided for @galleryFeedbackChecking.
  ///
  /// In en, this message translates to:
  /// **'Checking'**
  String get galleryFeedbackChecking;

  /// No description provided for @galleryFeedbackOnline.
  ///
  /// In en, this message translates to:
  /// **'Online'**
  String get galleryFeedbackOnline;

  /// No description provided for @galleryFeedbackOffline.
  ///
  /// In en, this message translates to:
  /// **'Offline'**
  String get galleryFeedbackOffline;

  /// No description provided for @galleryFeedbackServerUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Server unavailable'**
  String get galleryFeedbackServerUnavailable;

  /// No description provided for @galleryFeedbackConnectionFailed.
  ///
  /// In en, this message translates to:
  /// **'Connection failed'**
  String get galleryFeedbackConnectionFailed;

  /// No description provided for @galleryFeedbackBannerEnabled.
  ///
  /// In en, this message translates to:
  /// **'Enable banner gate'**
  String get galleryFeedbackBannerEnabled;

  /// No description provided for @galleryFeedbackSampleContent.
  ///
  /// In en, this message translates to:
  /// **'Page content remains available.'**
  String get galleryFeedbackSampleContent;

  /// No description provided for @galleryFeedbackConnectivityHint.
  ///
  /// In en, this message translates to:
  /// **'Checking and online states have no banner. The first connection is silent. After going online, choose an unavailable state and then online again to preview the recovery toast. Turning the gate off hides the banner.'**
  String get galleryFeedbackConnectivityHint;

  /// No description provided for @galleryMotionTitle.
  ///
  /// In en, this message translates to:
  /// **'Animated reveal · AppAnimatedReveal'**
  String get galleryMotionTitle;

  /// No description provided for @galleryMotionDescription.
  ///
  /// In en, this message translates to:
  /// **'Compare reveal alignment and initial animation. Hide keeps the content mounted until its exit finishes.'**
  String get galleryMotionDescription;

  /// No description provided for @galleryMotionVisible.
  ///
  /// In en, this message translates to:
  /// **'Show content'**
  String get galleryMotionVisible;

  /// No description provided for @galleryMotionReduced.
  ///
  /// In en, this message translates to:
  /// **'Preview reduced motion'**
  String get galleryMotionReduced;

  /// No description provided for @galleryMotionReplay.
  ///
  /// In en, this message translates to:
  /// **'Replay initial appearance'**
  String get galleryMotionReplay;

  /// No description provided for @galleryMotionTop.
  ///
  /// In en, this message translates to:
  /// **'Top alignment · animate initially'**
  String get galleryMotionTop;

  /// No description provided for @galleryMotionBottom.
  ///
  /// In en, this message translates to:
  /// **'Bottom alignment · animate initially'**
  String get galleryMotionBottom;

  /// No description provided for @galleryMotionNoInitial.
  ///
  /// In en, this message translates to:
  /// **'Top alignment · no initial animation'**
  String get galleryMotionNoInitial;

  /// No description provided for @galleryMotionContent.
  ///
  /// In en, this message translates to:
  /// **'This content expands, fades, and slides into place.'**
  String get galleryMotionContent;

  /// No description provided for @galleryNavigationTitle.
  ///
  /// In en, this message translates to:
  /// **'Navigation & back behavior'**
  String get galleryNavigationTitle;

  /// No description provided for @galleryNavigationDescription.
  ///
  /// In en, this message translates to:
  /// **'Try AppTabShell, AppShellTabScope, and AppShellTabActions with independent tab state and detail stacks.'**
  String get galleryNavigationDescription;

  /// No description provided for @galleryNavigationOpen.
  ///
  /// In en, this message translates to:
  /// **'Open tab navigation demo'**
  String get galleryNavigationOpen;

  /// No description provided for @galleryNavigationGestures.
  ///
  /// In en, this message translates to:
  /// **'SwipeBackSettings · SwipeBackGestureRegion'**
  String get galleryNavigationGestures;

  /// No description provided for @galleryNavigationGesturesDescription.
  ///
  /// In en, this message translates to:
  /// **'The demo switches between standard and interactive swipe-back locally. Its detail page shows enabled, blocked, and claimed gesture regions. SwipeBackHitTest resolves touch eligibility; gesture behavior requires Android or iOS.'**
  String get galleryNavigationGesturesDescription;

  /// No description provided for @galleryNavigationInteractivePush.
  ///
  /// In en, this message translates to:
  /// **'InteractiveSlidePushSession · InteractiveSlidePushRoute'**
  String get galleryNavigationInteractivePush;

  /// No description provided for @galleryNavigationInteractivePushDescription.
  ///
  /// In en, this message translates to:
  /// **'These routing helpers support a typed page push that follows a drag, then commits or cancels. They are integration helpers without a standalone visual; the demo below uses ordinary typed pushes.'**
  String get galleryNavigationInteractivePushDescription;

  /// No description provided for @galleryNavigationStatusBar.
  ///
  /// In en, this message translates to:
  /// **'AppStatusBarScrollToTop · AppScrollToTopBoundary'**
  String get galleryNavigationStatusBar;

  /// No description provided for @galleryNavigationStatusBarDescription.
  ///
  /// In en, this message translates to:
  /// **'The app already hosts status-bar tap handling once. On iOS, tap the status bar above a scrolled page to return its foreground content to the top. Boundaries suspend it during unsettled tab transitions. This needs a device gesture to verify.'**
  String get galleryNavigationStatusBarDescription;

  /// No description provided for @galleryNavigationDoubleBack.
  ///
  /// In en, this message translates to:
  /// **'AppDoubleBackExitScope'**
  String get galleryNavigationDoubleBack;

  /// No description provided for @galleryNavigationDoubleBackDescription.
  ///
  /// In en, this message translates to:
  /// **'Send Back twice within two seconds. This isolated Android preview injects a harmless exit handler, so the second request records an event and keeps the app open.'**
  String get galleryNavigationDoubleBackDescription;

  /// No description provided for @galleryNavigationDoubleBackNative.
  ///
  /// In en, this message translates to:
  /// **'This Android scope is disabled on web. Use a native app to try it.'**
  String get galleryNavigationDoubleBackNative;

  /// No description provided for @galleryNavigationBackReady.
  ///
  /// In en, this message translates to:
  /// **'Ready for the first Back request.'**
  String get galleryNavigationBackReady;

  /// No description provided for @galleryNavigationBackFirst.
  ///
  /// In en, this message translates to:
  /// **'First Back received. Send Back again within two seconds.'**
  String get galleryNavigationBackFirst;

  /// No description provided for @galleryNavigationBackSecond.
  ///
  /// In en, this message translates to:
  /// **'Second Back received. Exit simulated; the app stays open.'**
  String get galleryNavigationBackSecond;

  /// No description provided for @galleryNavigationSendBack.
  ///
  /// In en, this message translates to:
  /// **'Send Back'**
  String get galleryNavigationSendBack;

  /// No description provided for @galleryNavigationInteractive.
  ///
  /// In en, this message translates to:
  /// **'Interactive swipe back'**
  String get galleryNavigationInteractive;

  /// No description provided for @galleryNavigationLocalSetting.
  ///
  /// In en, this message translates to:
  /// **'Changes only this demo.'**
  String get galleryNavigationLocalSetting;

  /// No description provided for @galleryNavigationFirstTab.
  ///
  /// In en, this message translates to:
  /// **'Home tab'**
  String get galleryNavigationFirstTab;

  /// No description provided for @galleryNavigationSecondTab.
  ///
  /// In en, this message translates to:
  /// **'Saved tab'**
  String get galleryNavigationSecondTab;

  /// No description provided for @galleryNavigationTabDescription.
  ///
  /// In en, this message translates to:
  /// **'Change the counter, switch tabs, and return to see retained state. Select the active tab again to trigger its reselection action. From a detail page, reselecting the tab returns to its root.'**
  String get galleryNavigationTabDescription;

  /// No description provided for @galleryNavigationRetainedCount.
  ///
  /// In en, this message translates to:
  /// **'Retained counter'**
  String get galleryNavigationRetainedCount;

  /// No description provided for @galleryNavigationIncrement.
  ///
  /// In en, this message translates to:
  /// **'Increment counter'**
  String get galleryNavigationIncrement;

  /// No description provided for @galleryNavigationReselectionCount.
  ///
  /// In en, this message translates to:
  /// **'Reselection events'**
  String get galleryNavigationReselectionCount;

  /// No description provided for @galleryNavigationOpenDetail.
  ///
  /// In en, this message translates to:
  /// **'Push detail page'**
  String get galleryNavigationOpenDetail;

  /// No description provided for @galleryNavigationDetail.
  ///
  /// In en, this message translates to:
  /// **'Detail page'**
  String get galleryNavigationDetail;

  /// No description provided for @galleryNavigationDetailDescription.
  ///
  /// In en, this message translates to:
  /// **'Use Back or reselect the current bottom tab to return. On Android and iOS, compare the swipe regions with interactive mode enabled.'**
  String get galleryNavigationDetailDescription;

  /// No description provided for @galleryNavigationRegionEnabled.
  ///
  /// In en, this message translates to:
  /// **'Gesture region · enabled'**
  String get galleryNavigationRegionEnabled;

  /// No description provided for @galleryNavigationSwipeHere.
  ///
  /// In en, this message translates to:
  /// **'Start a back swipe here.'**
  String get galleryNavigationSwipeHere;

  /// No description provided for @galleryNavigationRegionDisabled.
  ///
  /// In en, this message translates to:
  /// **'Gesture region · disabled'**
  String get galleryNavigationRegionDisabled;

  /// No description provided for @galleryNavigationRegionDisabledDescription.
  ///
  /// In en, this message translates to:
  /// **'Dragging this slider stays with the control.'**
  String get galleryNavigationRegionDisabledDescription;

  /// No description provided for @galleryNavigationRegionClaimed.
  ///
  /// In en, this message translates to:
  /// **'Gesture region · claim dismissal'**
  String get galleryNavigationRegionClaimed;

  /// No description provided for @galleryNavigationRegionClaimedDescription.
  ///
  /// In en, this message translates to:
  /// **'A one-finger dismissal can take priority over this scale recognizer. Two-finger gestures remain with the child.'**
  String get galleryNavigationRegionClaimedDescription;

  /// No description provided for @galleryNavigationReturn.
  ///
  /// In en, this message translates to:
  /// **'Return to tab'**
  String get galleryNavigationReturn;

  /// No description provided for @galleryScrollStatuses.
  ///
  /// In en, this message translates to:
  /// **'List states'**
  String get galleryScrollStatuses;

  /// No description provided for @galleryScrollStatusesDescription.
  ///
  /// In en, this message translates to:
  /// **'Every lazy-list state, with compact spacing, recovery actions, and a custom icon.'**
  String get galleryScrollStatusesDescription;

  /// No description provided for @galleryScrollCompact.
  ///
  /// In en, this message translates to:
  /// **'Compact spacing'**
  String get galleryScrollCompact;

  /// No description provided for @galleryScrollEmpty.
  ///
  /// In en, this message translates to:
  /// **'Nothing here yet'**
  String get galleryScrollEmpty;

  /// No description provided for @galleryScrollOffline.
  ///
  /// In en, this message translates to:
  /// **'You\'re offline'**
  String get galleryScrollOffline;

  /// No description provided for @galleryScrollError.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load this list'**
  String get galleryScrollError;

  /// No description provided for @galleryScrollLoading.
  ///
  /// In en, this message translates to:
  /// **'Loading'**
  String get galleryScrollLoading;

  /// No description provided for @galleryScrollEnd.
  ///
  /// In en, this message translates to:
  /// **'All caught up'**
  String get galleryScrollEnd;

  /// No description provided for @galleryScrollStatusMessage.
  ///
  /// In en, this message translates to:
  /// **'This is a preview. Tap Retry to see the action\'s loading state.'**
  String get galleryScrollStatusMessage;

  /// No description provided for @galleryScrollRetry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get galleryScrollRetry;

  /// No description provided for @galleryScrollCustomStatus.
  ///
  /// In en, this message translates to:
  /// **'Custom icon · no message or action'**
  String get galleryScrollCustomStatus;

  /// No description provided for @galleryScrollSavedEmpty.
  ///
  /// In en, this message translates to:
  /// **'No saved items'**
  String get galleryScrollSavedEmpty;

  /// No description provided for @galleryScrollRefreshStates.
  ///
  /// In en, this message translates to:
  /// **'Refresh feedback'**
  String get galleryScrollRefreshStates;

  /// No description provided for @galleryScrollRefreshStatesDescription.
  ///
  /// In en, this message translates to:
  /// **'Compare pull progress and tab loading. Interactive demos below show the complete gesture.'**
  String get galleryScrollRefreshStatesDescription;

  /// No description provided for @galleryScrollIdle.
  ///
  /// In en, this message translates to:
  /// **'Idle · progress 0'**
  String get galleryScrollIdle;

  /// No description provided for @galleryScrollDragging.
  ///
  /// In en, this message translates to:
  /// **'Dragging · progress 0.55'**
  String get galleryScrollDragging;

  /// No description provided for @galleryScrollArmed.
  ///
  /// In en, this message translates to:
  /// **'Ready to release · progress 1'**
  String get galleryScrollArmed;

  /// No description provided for @galleryScrollRefreshing.
  ///
  /// In en, this message translates to:
  /// **'Refreshing · external viewport indicator'**
  String get galleryScrollRefreshing;

  /// No description provided for @galleryScrollAnimateTab.
  ///
  /// In en, this message translates to:
  /// **'Show tab loading'**
  String get galleryScrollAnimateTab;

  /// No description provided for @galleryScrollTabLatest.
  ///
  /// In en, this message translates to:
  /// **'Latest'**
  String get galleryScrollTabLatest;

  /// No description provided for @galleryScrollTabSaved.
  ///
  /// In en, this message translates to:
  /// **'Saved'**
  String get galleryScrollTabSaved;

  /// No description provided for @galleryScrollDemos.
  ///
  /// In en, this message translates to:
  /// **'Interactive scroll demos'**
  String get galleryScrollDemos;

  /// No description provided for @galleryScrollDemosDescription.
  ///
  /// In en, this message translates to:
  /// **'Open a full-screen demo to try refresh, pagination, retained tabs, and scroll-to-top with local sample data.'**
  String get galleryScrollDemosDescription;

  /// No description provided for @galleryScrollNestedDemo.
  ///
  /// In en, this message translates to:
  /// **'Nested tabs & reselection'**
  String get galleryScrollNestedDemo;

  /// No description provided for @galleryScrollDemoInstructions.
  ///
  /// In en, this message translates to:
  /// **'Pull down from the top to refresh. Scroll toward the bottom to load more, up to 36 items. The toolbar button starts an external refresh.'**
  String get galleryScrollDemoInstructions;

  /// No description provided for @galleryScrollRefreshCount.
  ///
  /// In en, this message translates to:
  /// **'Completed refreshes'**
  String get galleryScrollRefreshCount;

  /// No description provided for @galleryScrollOptions.
  ///
  /// In en, this message translates to:
  /// **'Demo options'**
  String get galleryScrollOptions;

  /// No description provided for @galleryScrollShowIndicator.
  ///
  /// In en, this message translates to:
  /// **'Show refresh spinner'**
  String get galleryScrollShowIndicator;

  /// No description provided for @galleryScrollShowExternal.
  ///
  /// In en, this message translates to:
  /// **'Show externally triggered refresh'**
  String get galleryScrollShowExternal;

  /// No description provided for @galleryScrollShowPullOverlay.
  ///
  /// In en, this message translates to:
  /// **'Show pull progress overlay'**
  String get galleryScrollShowPullOverlay;

  /// No description provided for @galleryScrollStatusBar.
  ///
  /// In en, this message translates to:
  /// **'Allow iOS status-bar scroll-to-top'**
  String get galleryScrollStatusBar;

  /// No description provided for @galleryScrollStatusBarHint.
  ///
  /// In en, this message translates to:
  /// **'On an iOS device, tap the status bar after scrolling down to return to the top.'**
  String get galleryScrollStatusBarHint;

  /// No description provided for @galleryScrollItem.
  ///
  /// In en, this message translates to:
  /// **'Sample item'**
  String get galleryScrollItem;

  /// No description provided for @galleryScrollLocalData.
  ///
  /// In en, this message translates to:
  /// **'Local sample data'**
  String get galleryScrollLocalData;

  /// No description provided for @galleryScrollLoadMore.
  ///
  /// In en, this message translates to:
  /// **'Load more'**
  String get galleryScrollLoadMore;

  /// No description provided for @galleryScrollRefreshNow.
  ///
  /// In en, this message translates to:
  /// **'Refresh now'**
  String get galleryScrollRefreshNow;

  /// No description provided for @galleryScrollNestedInstructions.
  ///
  /// In en, this message translates to:
  /// **'Switch tabs to keep each list\'s position. Reselect first returns the active list to the top; tap again at the top to refresh. Rapid refreshes use the shared cooldown.'**
  String get galleryScrollNestedInstructions;

  /// No description provided for @galleryScrollSwipeBack.
  ///
  /// In en, this message translates to:
  /// **'Allow swipe back from the first tab'**
  String get galleryScrollSwipeBack;

  /// No description provided for @galleryScrollReselect.
  ///
  /// In en, this message translates to:
  /// **'Reselect current tab'**
  String get galleryScrollReselect;

  /// No description provided for @galleryScrollHorizontalInstructions.
  ///
  /// In en, this message translates to:
  /// **'Swipe toward the end of the cards to load more. The toolbar refresh button resets the local list. Pagination follows the horizontal axis.'**
  String get galleryScrollHorizontalInstructions;

  /// No description provided for @galleryScrollFloatHeader.
  ///
  /// In en, this message translates to:
  /// **'Float the nested header'**
  String get galleryScrollFloatHeader;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'id', 'zh'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'id':
      return AppLocalizationsId();
    case 'zh':
      return AppLocalizationsZh();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
