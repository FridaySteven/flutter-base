// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get mediaImageUnavailable => 'Image unavailable';

  @override
  String get mediaRetryImage => 'Retry image';

  @override
  String get mediaEditAvatar => 'Change profile photo';

  @override
  String mediaImagePosition(int current, int total) {
    return 'Image $current of $total';
  }

  @override
  String get mediaPreviousImage => 'Previous image';

  @override
  String get mediaNextImage => 'Next image';

  @override
  String get mediaChooseSource => 'Choose a source';

  @override
  String get mediaNothingToRecover =>
      'There is no interrupted selection to recover.';

  @override
  String get mediaPickerUnavailable =>
      'Media selection is not available in this app or on this platform.';

  @override
  String get mediaPermissionDenied =>
      'Access was denied. Allow camera or photo access in your device settings, then try again.';

  @override
  String get mediaPickerBusy =>
      'Another selection is already open. Finish it before trying again.';

  @override
  String get mediaReadFailed =>
      'We could not read this file or verify its media details. Choose another file.';

  @override
  String get mediaPreviewImage => 'Preview image';

  @override
  String get mediaRemoveFile => 'Remove file';

  @override
  String get mediaChooseFiles => 'Choose files';

  @override
  String get mediaReplaceSelection => 'Replace selection';

  @override
  String get mediaRecoverSelection => 'Recover interrupted selection';

  @override
  String mediaTooManyFiles(int count) {
    return 'Choose no more than $count files.';
  }

  @override
  String get mediaInvalidType =>
      'This file type is not allowed. Choose one of the supported formats.';

  @override
  String mediaFileTooLarge(String size) {
    return 'Each file must be $size or smaller.';
  }

  @override
  String get mediaInvalidDimensions =>
      'The image dimensions do not meet this field’s requirements.';

  @override
  String mediaInvalidAspectRatio(String ratio) {
    return 'Choose an image with a width-to-height ratio of $ratio.';
  }

  @override
  String mediaVideoTooLong(int seconds) {
    return 'Choose a video no longer than $seconds seconds.';
  }

  @override
  String get mediaTakePhoto => 'Take a photo';

  @override
  String get mediaRecordVideo => 'Record a video';

  @override
  String get mediaGalleryImages => 'Choose images from gallery';

  @override
  String get mediaGalleryVideos => 'Choose videos from gallery';

  @override
  String get mediaGalleryMixed => 'Choose images and videos';

  @override
  String get mediaBrowseFiles => 'Browse files';

  @override
  String get appSelectionSearch => 'Search options';

  @override
  String get appSelectionNoResults => 'No matching options.';

  @override
  String get appSelectionDone => 'Done';

  @override
  String get appDiscardChangesTitle => 'Discard changes?';

  @override
  String get appDiscardChangesMessage => 'Your unsaved changes will be lost.';

  @override
  String get appDiscardChangesConfirm => 'Discard changes';

  @override
  String get appDiscardChangesKeepEditing => 'Keep editing';

  @override
  String get appSkeletonLoading => 'Loading content';

  @override
  String appCountBadge(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count items',
      one: '1 item',
    );
    return '$_temp0';
  }

  @override
  String get galleryForms => 'Forms';

  @override
  String get galleryMedia => 'Media';

  @override
  String get galleryDisplay => 'Display';

  @override
  String get galleryExamples => 'Example flows';

  @override
  String get galleryPreviewControls => 'Preview controls';

  @override
  String get galleryPreviewLanguage => 'Language';

  @override
  String get galleryPreviewDevice => 'Device default';

  @override
  String get galleryPreviewTextSize => 'Text size';

  @override
  String get galleryPreviewWidth => 'Width';

  @override
  String get galleryPreviewReduceMotion => 'Reduce motion in previews';

  @override
  String get galleryFormsDescription =>
      'Try validation, keyboard actions, formatting, and editable states. Selection fields participate in the same form.';

  @override
  String get demoName => 'Name';

  @override
  String get demoEmail => 'Email';

  @override
  String get demoRequired => 'This field is required.';

  @override
  String get demoQuantity => 'Quantity';

  @override
  String get demoDigitsHint => 'Digits only, up to 4 characters.';

  @override
  String get demoAbout => 'About you';

  @override
  String get demoReadOnly => 'Read only';

  @override
  String get demoSelection => 'Selection & date fields';

  @override
  String get demoCountry => 'Country';

  @override
  String get demoInterests => 'Interests';

  @override
  String get demoDate => 'Date';

  @override
  String get demoTime => 'Time';

  @override
  String get demoSegmented => 'Segmented selection';

  @override
  String get demoCompact => 'Compact';

  @override
  String get demoComfortable => 'Comfortable';

  @override
  String get demoValidate => 'Validate form';

  @override
  String get demoReset => 'Reset';

  @override
  String get demoFormValid => 'The form is valid.';

  @override
  String get demoMalaysia => 'Malaysia';

  @override
  String get demoIndonesia => 'Indonesia';

  @override
  String get demoSingapore => 'Singapore';

  @override
  String get demoDesign => 'Design';

  @override
  String get demoTechnology => 'Technology';

  @override
  String get demoTravel => 'Travel';

  @override
  String get demoDisplayComponents => 'Rows, labels & badges';

  @override
  String get demoAccount => 'Account';

  @override
  String get demoAccountHint => 'Reusable display components';

  @override
  String get demoNotifications => 'Notifications';

  @override
  String get demoNotificationHint => 'A count badge with an accessible label';

  @override
  String get demoDraft => 'Draft';

  @override
  String get demoActive => 'Active';

  @override
  String get demoPending => 'Pending';

  @override
  String get demoFailed => 'Failed';

  @override
  String get demoInitialLoading => 'Initial loading';

  @override
  String get demoInitialLoadingHint =>
      'Static placeholders for profile, list, and card content. Existing list states handle empty, offline, and retry cases.';

  @override
  String get demoConfirmations => 'Confirmation dialogs';

  @override
  String get demoDelete => 'Delete';

  @override
  String get demoDeleteTitle => 'Delete this item?';

  @override
  String get demoDeleteMessage =>
      'This example only previews the confirmation. It does not delete any data.';

  @override
  String get demoDeleteConfirmed => 'Delete action confirmed in the demo.';

  @override
  String get demoUnsavedChanges => 'Unsaved changes';

  @override
  String get demoDiscardConfirmed => 'Discard action confirmed in the demo.';

  @override
  String get demoEditProfile => 'Edit profile';

  @override
  String get demoProfileDescription =>
      'A complete form with avatar selection, validation, save states, retry, and an unsaved-change confirmation.';

  @override
  String get demoProfileLocalOnly =>
      'Demo only. Changes stay on this screen; no files are uploaded and nothing is saved to an account.';

  @override
  String get demoOpenProfile => 'Open profile demo';

  @override
  String get demoChangeAvatar => 'Change avatar';

  @override
  String get demoAvatar => 'Avatar';

  @override
  String get demoAvatarHint =>
      'One image, up to 5 MiB. The circular preview does not crop the original file.';

  @override
  String get demoEmailInUse =>
      'This email is already used. Try a different email.';

  @override
  String get demoNextSave => 'Next save response';

  @override
  String get demoNextSaveHint =>
      'Choose a simulated response. After one attempt it returns to success, so you can retry.';

  @override
  String get demoSaveSuccess => 'Success';

  @override
  String get demoSaveFailure => 'Server error';

  @override
  String get demoSaveEmailError => 'Email field error';

  @override
  String get demoNoUnsavedChanges => 'No unsaved changes';

  @override
  String get demoCorrectEmail => 'Correct the email field and save again.';

  @override
  String get demoSave => 'Save changes';

  @override
  String get demoRetrySave => 'Retry save';

  @override
  String get demoProfileSaved => 'Profile saved for this demo session.';

  @override
  String get demoAvatarDescription =>
      'Initials, icon fallback, different sizes, and a selected local image.';

  @override
  String get demoMediaAttachments => 'Images & videos';

  @override
  String get demoMediaAttachmentsHint =>
      'Up to 3 items, 25 MiB each. Images: up to 4096 × 4096 pixels. Videos: up to 30 seconds. Tap an image preview to zoom.';

  @override
  String get demoDocuments => 'Documents';

  @override
  String get demoDocumentsHint =>
      'PDF or text files, up to 3 items and 10 MiB per file.';

  @override
  String get demoNetworkImage => 'Network image & viewer';

  @override
  String get demoNetworkImageHint =>
      'Enter an HTTPS image URL to try loading and full-screen zoom. Failed images retry automatically and when the connection returns. Requests start when you select Load image.';

  @override
  String get demoImageUrl => 'Image URL';

  @override
  String get demoImageUrlError => 'Enter a valid HTTPS URL.';

  @override
  String get demoLoadImage => 'Load image';

  @override
  String get demoOpenViewer => 'Open image viewer';

  @override
  String get internetCheckingMessage => 'Checking internet connection...';

  @override
  String get internetOfflineMessage =>
      'No internet connection. Check your Wi-Fi or mobile data.';

  @override
  String get internetReconnectedMessage => 'Connection restored.';

  @override
  String get forceUpdateTitle => 'Update required';

  @override
  String get forceUpdateMessage =>
      'This app version is no longer supported. Update now to continue.';

  @override
  String get forceUpdateAction => 'Update now';

  @override
  String get forceUpdateOpenStoreFailed =>
      'We could not open the store link. Please try again.';

  @override
  String get appUpdateOptionalTitle => 'Update available';

  @override
  String get appUpdateOptionalMessage =>
      'A newer version of this app is available. Update to get the latest improvements.';

  @override
  String appUpdateVersionSummary(String localVersion, String storeVersion) {
    return 'Installed $localVersion · Available $storeVersion';
  }

  @override
  String get appUpdateDontShowAgain => 'Don’t show this update again';

  @override
  String get appUpdateMaybeLater => 'Maybe later';

  @override
  String get relativeTimeNow => 'now';

  @override
  String relativeTimeMinutes(int count) {
    return '${count}m';
  }

  @override
  String relativeTimeHours(int count) {
    return '${count}h';
  }

  @override
  String relativeTimeDays(int count) {
    return '${count}d';
  }

  @override
  String relativeTimeWeeks(int count) {
    return '${count}w';
  }

  @override
  String relativeTimeMonths(int count) {
    return '${count}mo';
  }

  @override
  String relativeTimeYears(int count) {
    return '${count}y';
  }

  @override
  String get errorUnexpectedMessage =>
      'Something went wrong. Please try again.';

  @override
  String get errorNetworkConnectionMessage =>
      'No internet connection. Check your Wi-Fi or mobile data and try again.';

  @override
  String get errorRequestCancelledMessage => 'Request cancelled.';

  @override
  String get errorUnexpectedNetworkMessage =>
      'Unable to connect. Please try again.';

  @override
  String get errorServerMessage =>
      'Server temporarily unavailable. Please try again.';

  @override
  String get errorUnauthorizedMessage =>
      'Your session has expired. Please sign in again.';

  @override
  String get errorValidationMessage =>
      'Please check your information and try again.';

  @override
  String get baseWelcome => 'Welcome';

  @override
  String get baseWelcomeMessage =>
      'Make this app your own. Your language, appearance, and connection settings are ready to use.';

  @override
  String get baseSettings => 'Settings';

  @override
  String get baseLanguage => 'Language';

  @override
  String get baseAppearance => 'Appearance';

  @override
  String get baseThemeSystem => 'Use device setting';

  @override
  String get baseThemeLight => 'Light';

  @override
  String get baseThemeDark => 'Dark';

  @override
  String get baseConnectionTitle => 'Internet connection';

  @override
  String get baseConnectionOnline => 'Connected';

  @override
  String get baseCheckConnection => 'Check connection';

  @override
  String get baseSaveFailed =>
      'Could not save your preference. Please try again.';

  @override
  String get baseUpdates => 'App updates';

  @override
  String get baseUpdatesEnabled => 'Automatic update checks are on.';

  @override
  String get baseUpdatesDisabled => 'Automatic update checks are off.';

  @override
  String get appTextFieldShowPassword => 'Show password';

  @override
  String get appTextFieldHidePassword => 'Hide password';

  @override
  String get appExitPromptMessage => 'Press back again to exit.';

  @override
  String get settingsSwipeBackTitle => 'Interactive swipe back';

  @override
  String get settingsSwipeBackDescription =>
      'Pages follow your finger as you swipe back. Turn off for simpler transitions.';

  @override
  String get appPullToRefresh => 'Pull to refresh';

  @override
  String get appReleaseToRefresh => 'Release to refresh';

  @override
  String get galleryTitle => 'Component gallery';

  @override
  String get galleryDescription =>
      'Explore the shared components and try their supported variants. Use the theme button to preview light and dark appearances.';

  @override
  String get galleryButtons => 'Buttons';

  @override
  String get galleryInputs => 'Inputs & selection';

  @override
  String get galleryFeedback => 'Feedback';

  @override
  String get galleryScrolling => 'Lists & refresh';

  @override
  String get galleryMotion => 'Motion & navigation';

  @override
  String get galleryFoundations => 'Design tokens';

  @override
  String get galleryActionComplete => 'Example action completed.';

  @override
  String get galleryCompactNote =>
      'The compact constructor currently uses the same filled style and 48 dp minimum height as primary.';

  @override
  String get galleryDefault => 'Default';

  @override
  String get galleryWithIcon => 'With icon';

  @override
  String get galleryWidgetIcon => 'Widget icon';

  @override
  String get galleryDisabled => 'Disabled';

  @override
  String get galleryLoading => 'Loading';

  @override
  String get gallerySizing => 'Size & shape';

  @override
  String get galleryFullWidth => 'Full width';

  @override
  String get galleryCustomSize => 'Tall · rounded';

  @override
  String get galleryNameHint => 'Enter a name';

  @override
  String get galleryDecoratedField => 'Leading icon, prefix & trailing icon';

  @override
  String get galleryEmailField => 'Email keyboard & autofill';

  @override
  String get galleryEmailHint => 'Email address';

  @override
  String get galleryValidation => 'Validation error';

  @override
  String get galleryValidationMessage => 'Enter a valid email address.';

  @override
  String get gallerySearchHint => 'Search components';

  @override
  String get galleryPasswordHint => 'Password';

  @override
  String get gallerySelected => 'Selected / on';

  @override
  String get galleryUnselected => 'Unselected / off';

  @override
  String get gallerySwitchHint =>
      'Tap or drag the enabled switches. Disabled switches retain their appearance but do not respond.';

  @override
  String get galleryTypographyNote =>
      'The text styles defined by the base theme, using Geist with Noto Sans SC fallback.';

  @override
  String get galleryTypeSample => 'Build something useful';

  @override
  String get gallerySizeTokensNote =>
      'Available size constants. These are design tokens; they do not imply that an avatar component or a small button variant exists.';

  @override
  String get galleryResponsiveNote =>
      'Simulate a viewport width to inspect breakpoints and scaling at a 900 dp height. The gallery keeps its actual layout width.';

  @override
  String get galleryMaxWidthNote =>
      'Centered content with a width limit. This sample uses 240 dp; the shared component defaults to 720 dp.';

  @override
  String get galleryFeedbackToasts => 'Toasts';

  @override
  String get galleryFeedbackToastsDescription =>
      'AppToastContent in all eight style combinations. Try AppToast.show through the page messenger or AppToast.showOverlay above the page. Identical messages are suppressed for two seconds.';

  @override
  String get galleryFeedbackSheets => 'Bottom sheets';

  @override
  String get galleryFeedbackSheetsDescription =>
      'Open the real AppPrimaryBottomSheet with its default edge, rounded corners, scrollable content, custom color and padding, or explicit dismissal.';

  @override
  String get galleryFeedbackDialogs => 'Dialogs';

  @override
  String get galleryFeedbackDialogsDescription =>
      'Custom app dialogs in neutral, success, warning, and destructive styles. Try confirmations, unsaved changes, and a single-action notice.';

  @override
  String get galleryFeedbackOpenDialog => 'Open dialog';

  @override
  String get galleryDialogNeutral => 'Neutral · confirm changes';

  @override
  String get galleryDialogSuccess => 'Success · completed action';

  @override
  String get galleryDialogWarning => 'Warning · replace file';

  @override
  String get galleryDialogDestructive => 'Destructive · delete item';

  @override
  String get galleryDialogAcknowledgment => 'Single action · custom icon';

  @override
  String get galleryDialogNeutralTitle => 'Apply these changes?';

  @override
  String get galleryDialogNeutralMessage => 'Your preferences will be updated.';

  @override
  String get galleryDialogApply => 'Apply';

  @override
  String get galleryDialogSuccessMessage =>
      'The save action completed in this example.';

  @override
  String get galleryDialogWarningTitle => 'Replace this file?';

  @override
  String get galleryDialogWarningMessage =>
      'The current file will be replaced with your new selection.';

  @override
  String get galleryDialogReplace => 'Replace';

  @override
  String get galleryDialogContinue => 'Continue';

  @override
  String get galleryDialogGotIt => 'Got it';

  @override
  String get galleryFeedbackOpenSheet => 'Open preview';

  @override
  String get galleryFeedbackSheetDefault => 'Default · square top edge';

  @override
  String get galleryFeedbackSheetRounded => 'Rounded top corners';

  @override
  String get galleryFeedbackSheetScrolling =>
      'Scrollable content · taller sheet';

  @override
  String get galleryFeedbackSheetCustom =>
      'Custom surface color · spacious padding';

  @override
  String get galleryFeedbackSheetExplicit => 'Close button only';

  @override
  String get galleryFeedbackSheetExplicitDescription =>
      'Outside taps, swipes, and back navigation are disabled in this example. Use the close button below.';

  @override
  String get galleryFeedbackSheetDismissDescription =>
      'Dismiss by tapping outside, swiping down, navigating back, or using the close button.';

  @override
  String get galleryFeedbackSheetItem => 'Sample item';

  @override
  String get galleryFeedbackClosePreview => 'Close preview';

  @override
  String get galleryFeedbackUpdates => 'App update prompts';

  @override
  String get galleryFeedbackUpdatesDescription =>
      'Preview both update modes using sample versions. Update shows a brief loading state and simulates a store response. Successful updates close this preview. No store opens and preferences are not saved.';

  @override
  String get galleryFeedbackUpdateSimulateError =>
      'Simulate an error on the first attempt';

  @override
  String get galleryFeedbackUpdateErrorHint =>
      'The first Update tap shows an error toast. Tap Update again to succeed and close the preview, including forced mode.';

  @override
  String get galleryFeedbackUpdateSuccessHint =>
      'Tap Update to see the loading state, then close the preview successfully. Forced mode also exits through Update.';

  @override
  String get galleryFeedbackUpdateOptional =>
      'Optional · later and reminder checkbox';

  @override
  String get galleryFeedbackUpdateForced => 'Forced · update action only';

  @override
  String get galleryFeedbackToastSuccess => 'Success';

  @override
  String get galleryFeedbackToastError => 'Error';

  @override
  String get galleryFeedbackToastSuccessMessage => 'Changes saved';

  @override
  String get galleryFeedbackToastErrorMessage => 'Could not save changes';

  @override
  String get galleryFeedbackToastDetail => 'A short supporting description.';

  @override
  String get galleryFeedbackToastDescription => 'With description';

  @override
  String get galleryFeedbackToastClose => 'With close action';

  @override
  String get galleryFeedbackToastPlain => 'Message only';

  @override
  String get galleryFeedbackRestoreToast => 'Restore inline preview';

  @override
  String get galleryFeedbackShowToast => 'Show in page';

  @override
  String get galleryFeedbackShowOverlay => 'Show overlay';

  @override
  String get galleryFeedbackConnectivity => 'Connection banners';

  @override
  String get galleryFeedbackConnectivityDescription =>
      'Choose any of the five connection states. This preview has its own state and does not change or check the device connection.';

  @override
  String get galleryFeedbackChecking => 'Checking';

  @override
  String get galleryFeedbackOnline => 'Online';

  @override
  String get galleryFeedbackOffline => 'Offline';

  @override
  String get galleryFeedbackServerUnavailable => 'Server unavailable';

  @override
  String get galleryFeedbackConnectionFailed => 'Connection failed';

  @override
  String get galleryFeedbackBannerEnabled => 'Enable banner gate';

  @override
  String get galleryFeedbackSampleContent => 'Page content remains available.';

  @override
  String get galleryFeedbackConnectivityHint =>
      'Checking and online states have no banner. The first connection is silent. After going online, choose an unavailable state and then online again to preview the recovery toast. Turning the gate off hides the banner.';

  @override
  String get galleryMotionTitle => 'Animated reveal · AppAnimatedReveal';

  @override
  String get galleryMotionDescription =>
      'Compare reveal alignment and initial animation. Hide keeps the content mounted until its exit finishes.';

  @override
  String get galleryMotionVisible => 'Show content';

  @override
  String get galleryMotionReduced => 'Preview reduced motion';

  @override
  String get galleryMotionReplay => 'Replay initial appearance';

  @override
  String get galleryMotionTop => 'Top alignment · animate initially';

  @override
  String get galleryMotionBottom => 'Bottom alignment · animate initially';

  @override
  String get galleryMotionNoInitial => 'Top alignment · no initial animation';

  @override
  String get galleryMotionContent =>
      'This content expands, fades, and slides into place.';

  @override
  String get galleryNavigationTitle => 'Navigation & back behavior';

  @override
  String get galleryNavigationDescription =>
      'Try AppTabShell, AppShellTabScope, and AppShellTabActions with independent tab state and detail stacks.';

  @override
  String get galleryNavigationOpen => 'Open tab navigation demo';

  @override
  String get galleryNavigationGestures =>
      'SwipeBackSettings · SwipeBackGestureRegion';

  @override
  String get galleryNavigationGesturesDescription =>
      'The demo switches between standard and interactive swipe-back locally. Its detail page shows enabled, blocked, and claimed gesture regions. SwipeBackHitTest resolves touch eligibility; gesture behavior requires Android or iOS.';

  @override
  String get galleryNavigationInteractivePush =>
      'InteractiveSlidePushSession · InteractiveSlidePushRoute';

  @override
  String get galleryNavigationInteractivePushDescription =>
      'These routing helpers support a typed page push that follows a drag, then commits or cancels. They are integration helpers without a standalone visual; the demo below uses ordinary typed pushes.';

  @override
  String get galleryNavigationStatusBar =>
      'AppStatusBarScrollToTop · AppScrollToTopBoundary';

  @override
  String get galleryNavigationStatusBarDescription =>
      'The app already hosts status-bar tap handling once. On iOS, tap the status bar above a scrolled page to return its foreground content to the top. Boundaries suspend it during unsettled tab transitions. This needs a device gesture to verify.';

  @override
  String get galleryNavigationDoubleBack => 'AppDoubleBackExitScope';

  @override
  String get galleryNavigationDoubleBackDescription =>
      'Send Back twice within two seconds. This isolated Android preview injects a harmless exit handler, so the second request records an event and keeps the app open.';

  @override
  String get galleryNavigationDoubleBackNative =>
      'This Android scope is disabled on web. Use a native app to try it.';

  @override
  String get galleryNavigationBackReady => 'Ready for the first Back request.';

  @override
  String get galleryNavigationBackFirst =>
      'First Back received. Send Back again within two seconds.';

  @override
  String get galleryNavigationBackSecond =>
      'Second Back received. Exit simulated; the app stays open.';

  @override
  String get galleryNavigationSendBack => 'Send Back';

  @override
  String get galleryNavigationInteractive => 'Interactive swipe back';

  @override
  String get galleryNavigationLocalSetting => 'Changes only this demo.';

  @override
  String get galleryNavigationFirstTab => 'Home tab';

  @override
  String get galleryNavigationSecondTab => 'Saved tab';

  @override
  String get galleryNavigationTabDescription =>
      'Change the counter, switch tabs, and return to see retained state. Select the active tab again to trigger its reselection action. From a detail page, reselecting the tab returns to its root.';

  @override
  String get galleryNavigationRetainedCount => 'Retained counter';

  @override
  String get galleryNavigationIncrement => 'Increment counter';

  @override
  String get galleryNavigationReselectionCount => 'Reselection events';

  @override
  String get galleryNavigationOpenDetail => 'Push detail page';

  @override
  String get galleryNavigationDetail => 'Detail page';

  @override
  String get galleryNavigationDetailDescription =>
      'Use Back or reselect the current bottom tab to return. On Android and iOS, compare the swipe regions with interactive mode enabled.';

  @override
  String get galleryNavigationRegionEnabled => 'Gesture region · enabled';

  @override
  String get galleryNavigationSwipeHere => 'Start a back swipe here.';

  @override
  String get galleryNavigationRegionDisabled => 'Gesture region · disabled';

  @override
  String get galleryNavigationRegionDisabledDescription =>
      'Dragging this slider stays with the control.';

  @override
  String get galleryNavigationRegionClaimed =>
      'Gesture region · claim dismissal';

  @override
  String get galleryNavigationRegionClaimedDescription =>
      'A one-finger dismissal can take priority over this scale recognizer. Two-finger gestures remain with the child.';

  @override
  String get galleryNavigationReturn => 'Return to tab';

  @override
  String get galleryScrollStatuses => 'List states';

  @override
  String get galleryScrollStatusesDescription =>
      'Every lazy-list state, with compact spacing, recovery actions, and a custom icon.';

  @override
  String get galleryScrollCompact => 'Compact spacing';

  @override
  String get galleryScrollEmpty => 'Nothing here yet';

  @override
  String get galleryScrollOffline => 'You\'re offline';

  @override
  String get galleryScrollError => 'Couldn\'t load this list';

  @override
  String get galleryScrollLoading => 'Loading';

  @override
  String get galleryScrollEnd => 'All caught up';

  @override
  String get galleryScrollStatusMessage =>
      'This is a preview. Tap Retry to see the action\'s loading state.';

  @override
  String get galleryScrollRetry => 'Retry';

  @override
  String get galleryScrollCustomStatus => 'Custom icon · no message or action';

  @override
  String get galleryScrollSavedEmpty => 'No saved items';

  @override
  String get galleryScrollRefreshStates => 'Refresh feedback';

  @override
  String get galleryScrollRefreshStatesDescription =>
      'Compare pull progress and tab loading. Interactive demos below show the complete gesture.';

  @override
  String get galleryScrollIdle => 'Idle · progress 0';

  @override
  String get galleryScrollDragging => 'Dragging · progress 0.55';

  @override
  String get galleryScrollArmed => 'Ready to release · progress 1';

  @override
  String get galleryScrollRefreshing =>
      'Refreshing · external viewport indicator';

  @override
  String get galleryScrollAnimateTab => 'Show tab loading';

  @override
  String get galleryScrollTabLatest => 'Latest';

  @override
  String get galleryScrollTabSaved => 'Saved';

  @override
  String get galleryScrollDemos => 'Interactive scroll demos';

  @override
  String get galleryScrollDemosDescription =>
      'Open a full-screen demo to try refresh, pagination, retained tabs, and scroll-to-top with local sample data.';

  @override
  String get galleryScrollNestedDemo => 'Nested tabs & reselection';

  @override
  String get galleryScrollDemoInstructions =>
      'Pull down from the top to refresh. Scroll toward the bottom to load more, up to 36 items. The toolbar button starts an external refresh.';

  @override
  String get galleryScrollRefreshCount => 'Completed refreshes';

  @override
  String get galleryScrollOptions => 'Demo options';

  @override
  String get galleryScrollShowIndicator => 'Show refresh spinner';

  @override
  String get galleryScrollShowExternal => 'Show externally triggered refresh';

  @override
  String get galleryScrollShowPullOverlay => 'Show pull progress overlay';

  @override
  String get galleryScrollStatusBar => 'Allow iOS status-bar scroll-to-top';

  @override
  String get galleryScrollStatusBarHint =>
      'On an iOS device, tap the status bar after scrolling down to return to the top.';

  @override
  String get galleryScrollItem => 'Sample item';

  @override
  String get galleryScrollLocalData => 'Local sample data';

  @override
  String get galleryScrollLoadMore => 'Load more';

  @override
  String get galleryScrollRefreshNow => 'Refresh now';

  @override
  String get galleryScrollNestedInstructions =>
      'Switch tabs to keep each list\'s position. Reselect first returns the active list to the top; tap again at the top to refresh. Rapid refreshes use the shared cooldown.';

  @override
  String get galleryScrollSwipeBack => 'Allow swipe back from the first tab';

  @override
  String get galleryScrollReselect => 'Reselect current tab';

  @override
  String get galleryScrollHorizontalInstructions =>
      'Swipe toward the end of the cards to load more. The toolbar refresh button resets the local list. Pagination follows the horizontal axis.';

  @override
  String get galleryScrollFloatHeader => 'Float the nested header';
}
