// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Chinese (`zh`).
class AppLocalizationsZh extends AppLocalizations {
  AppLocalizationsZh([String locale = 'zh']) : super(locale);

  @override
  String get mediaImageUnavailable => '图片不可用';

  @override
  String get mediaRetryImage => '重新加载图片';

  @override
  String get mediaEditAvatar => '更换头像';

  @override
  String mediaImagePosition(int current, int total) {
    return '第 $current 张，共 $total 张';
  }

  @override
  String get mediaPreviousImage => '上一张图片';

  @override
  String get mediaNextImage => '下一张图片';

  @override
  String get mediaChooseSource => '选择来源';

  @override
  String get mediaNothingToRecover => '没有可恢复的中断选择。';

  @override
  String get mediaPickerUnavailable => '此应用或平台不支持媒体选择。';

  @override
  String get mediaPermissionDenied => '访问被拒绝。请在设备设置中允许使用相机或照片，然后重试。';

  @override
  String get mediaPickerBusy => '另一个选择窗口已打开。请先完成后再试。';

  @override
  String get mediaReadFailed => '无法读取此文件或验证媒体信息。请选择其他文件。';

  @override
  String get mediaPreviewImage => '预览图片';

  @override
  String get mediaRemoveFile => '移除文件';

  @override
  String get mediaChooseFiles => '选择文件';

  @override
  String get mediaReplaceSelection => '替换所选文件';

  @override
  String get mediaRecoverSelection => '恢复中断的选择';

  @override
  String mediaTooManyFiles(int count) {
    return '最多选择 $count 个文件。';
  }

  @override
  String get mediaInvalidType => '不支持此文件类型。请选择支持的格式。';

  @override
  String mediaFileTooLarge(String size) {
    return '每个文件不得超过 $size。';
  }

  @override
  String get mediaInvalidDimensions => '图片尺寸不符合此字段的要求。';

  @override
  String mediaInvalidAspectRatio(String ratio) {
    return '请选择宽高比为 $ratio 的图片。';
  }

  @override
  String mediaVideoTooLong(int seconds) {
    return '请选择时长不超过 $seconds 秒的视频。';
  }

  @override
  String get mediaTakePhoto => '拍照';

  @override
  String get mediaRecordVideo => '录制视频';

  @override
  String get mediaGalleryImages => '从相册选择图片';

  @override
  String get mediaGalleryVideos => '从相册选择视频';

  @override
  String get mediaGalleryMixed => '选择图片和视频';

  @override
  String get mediaBrowseFiles => '浏览文件';

  @override
  String get appSelectionSearch => '搜索选项';

  @override
  String get appSelectionNoResults => '没有匹配的选项。';

  @override
  String get appSelectionDone => '完成';

  @override
  String get appDiscardChangesTitle => '放弃更改？';

  @override
  String get appDiscardChangesMessage => '未保存的更改将丢失。';

  @override
  String get appDiscardChangesConfirm => '放弃更改';

  @override
  String get appDiscardChangesKeepEditing => '继续编辑';

  @override
  String get appSkeletonLoading => '正在加载内容';

  @override
  String appCountBadge(int count) {
    return '$count 项';
  }

  @override
  String get galleryForms => '表单';

  @override
  String get galleryMedia => '媒体';

  @override
  String get galleryDisplay => '展示';

  @override
  String get galleryExamples => '示例流程';

  @override
  String get galleryPreviewControls => '预览设置';

  @override
  String get galleryPreviewLanguage => '语言';

  @override
  String get galleryPreviewDevice => '设备默认';

  @override
  String get galleryPreviewTextSize => '文字大小';

  @override
  String get galleryPreviewWidth => '宽度';

  @override
  String get galleryPreviewReduceMotion => '减少预览动画';

  @override
  String get galleryFormsDescription => '体验验证、键盘操作、格式限制和编辑状态。选择字段也参与同一表单的验证。';

  @override
  String get demoName => '姓名';

  @override
  String get demoEmail => '邮箱';

  @override
  String get demoRequired => '此项为必填项。';

  @override
  String get demoQuantity => '数量';

  @override
  String get demoDigitsHint => '仅允许数字，最多 4 位。';

  @override
  String get demoAbout => '个人简介';

  @override
  String get demoReadOnly => '只读';

  @override
  String get demoSelection => '选择和日期字段';

  @override
  String get demoCountry => '国家';

  @override
  String get demoInterests => '兴趣';

  @override
  String get demoDate => '日期';

  @override
  String get demoTime => '时间';

  @override
  String get demoSegmented => '分段选择';

  @override
  String get demoCompact => '紧凑';

  @override
  String get demoComfortable => '宽松';

  @override
  String get demoValidate => '验证表单';

  @override
  String get demoReset => '重置';

  @override
  String get demoFormValid => '表单验证通过。';

  @override
  String get demoMalaysia => '马来西亚';

  @override
  String get demoIndonesia => '印度尼西亚';

  @override
  String get demoSingapore => '新加坡';

  @override
  String get demoDesign => '设计';

  @override
  String get demoTechnology => '科技';

  @override
  String get demoTravel => '旅行';

  @override
  String get demoDisplayComponents => '列表行、标签与徽标';

  @override
  String get demoAccount => '账户';

  @override
  String get demoAccountHint => '可复用的展示组件';

  @override
  String get demoNotifications => '通知';

  @override
  String get demoNotificationHint => '带无障碍标签的数量徽标';

  @override
  String get demoDraft => '草稿';

  @override
  String get demoActive => '已启用';

  @override
  String get demoPending => '待处理';

  @override
  String get demoFailed => '失败';

  @override
  String get demoInitialLoading => '首次加载';

  @override
  String get demoInitialLoadingHint =>
      '个人资料、列表和卡片的静态占位内容。空列表、离线和重试继续使用现有列表状态组件。';

  @override
  String get demoConfirmations => '确认对话框';

  @override
  String get demoDelete => '删除';

  @override
  String get demoDeleteTitle => '删除此项？';

  @override
  String get demoDeleteMessage => '此示例仅展示确认操作，不会删除任何数据。';

  @override
  String get demoDeleteConfirmed => '已在示例中确认删除操作。';

  @override
  String get demoUnsavedChanges => '有未保存的更改';

  @override
  String get demoDiscardConfirmed => '已在示例中确认放弃更改。';

  @override
  String get demoEditProfile => '编辑个人资料';

  @override
  String get demoProfileDescription => '包含头像选择、验证、保存状态、重试以及未保存更改确认的完整表单。';

  @override
  String get demoProfileLocalOnly => '仅供演示。更改仅保留在此页面；不会上传文件，也不会保存到账户。';

  @override
  String get demoOpenProfile => '打开个人资料示例';

  @override
  String get demoChangeAvatar => '更换头像';

  @override
  String get demoAvatar => '头像';

  @override
  String get demoAvatarHint => '选择一张不超过 5 MiB 的图片。圆形预览不会裁剪原始文件。';

  @override
  String get demoEmailInUse => '此邮箱已被使用，请尝试其他邮箱。';

  @override
  String get demoNextSave => '下次保存结果';

  @override
  String get demoNextSaveHint => '选择模拟结果。一次尝试后会恢复为成功，方便体验重试。';

  @override
  String get demoSaveSuccess => '成功';

  @override
  String get demoSaveFailure => '服务器错误';

  @override
  String get demoSaveEmailError => '邮箱字段错误';

  @override
  String get demoNoUnsavedChanges => '所有更改已保存';

  @override
  String get demoCorrectEmail => '请修改邮箱后再次保存。';

  @override
  String get demoSave => '保存更改';

  @override
  String get demoRetrySave => '重试保存';

  @override
  String get demoProfileSaved => '个人资料已保存在本次示例会话中。';

  @override
  String get demoAvatarDescription => '展示姓名首字母、默认图标、不同尺寸和所选本地图片。';

  @override
  String get demoMediaAttachments => '图片和视频';

  @override
  String get demoMediaAttachmentsHint =>
      '最多选择 3 项，每项不超过 25 MiB。图片不超过 4096 × 4096 像素，视频不超过 30 秒。点击图片预览可放大。';

  @override
  String get demoDocuments => '文档';

  @override
  String get demoDocumentsHint => 'PDF 或文本文件，最多 3 项，每项不超过 10 MiB。';

  @override
  String get demoNetworkImage => '网络图片与查看器';

  @override
  String get demoNetworkImageHint =>
      '输入 HTTPS 图片地址，体验加载与全屏缩放。图片加载失败后会自动重试，网络恢复时也会重试。点击加载图片后开始请求。';

  @override
  String get demoImageUrl => '图片地址';

  @override
  String get demoImageUrlError => '请输入有效的 HTTPS 地址。';

  @override
  String get demoLoadImage => '加载图片';

  @override
  String get demoOpenViewer => '打开图片查看器';

  @override
  String get internetCheckingMessage => '正在检查网络连接...';

  @override
  String get internetOfflineMessage => '无网络连接，请检查 Wi-Fi 或移动数据。';

  @override
  String get internetReconnectedMessage => '连接已恢复。';

  @override
  String get forceUpdateTitle => '需要更新';

  @override
  String get forceUpdateMessage => '当前应用版本已不再支持，请立即更新以继续使用。';

  @override
  String get forceUpdateAction => '立即更新';

  @override
  String get forceUpdateOpenStoreFailed => '无法打开应用商店链接。请重试。';

  @override
  String get appUpdateOptionalTitle => '有可用更新';

  @override
  String get appUpdateOptionalMessage => '此应用有新版本可用。立即更新以获取最新改进。';

  @override
  String appUpdateVersionSummary(String localVersion, String storeVersion) {
    return '当前 $localVersion · 最新 $storeVersion';
  }

  @override
  String get appUpdateDontShowAgain => '不再显示此更新';

  @override
  String get appUpdateMaybeLater => '稍后再说';

  @override
  String get relativeTimeNow => '刚刚';

  @override
  String relativeTimeMinutes(int count) {
    return '$count分钟';
  }

  @override
  String relativeTimeHours(int count) {
    return '$count小时';
  }

  @override
  String relativeTimeDays(int count) {
    return '$count天';
  }

  @override
  String relativeTimeWeeks(int count) {
    return '$count周';
  }

  @override
  String relativeTimeMonths(int count) {
    return '$count个月';
  }

  @override
  String relativeTimeYears(int count) {
    return '$count年';
  }

  @override
  String get errorUnexpectedMessage => '出了点问题，请重试。';

  @override
  String get errorNetworkConnectionMessage => '无网络连接。请检查 Wi-Fi 或移动数据后重试。';

  @override
  String get errorRequestCancelledMessage => '请求已取消。';

  @override
  String get errorUnexpectedNetworkMessage => '无法连接，请重试。';

  @override
  String get errorServerMessage => '服务器暂时不可用，请重试。';

  @override
  String get errorUnauthorizedMessage => '会话已过期，请重新登录。';

  @override
  String get errorValidationMessage => '请检查您的信息后重试。';

  @override
  String get baseWelcome => '欢迎';

  @override
  String get baseWelcomeMessage => '打造属于您的应用。语言、外观和网络连接设置已准备就绪。';

  @override
  String get baseSettings => '设置';

  @override
  String get baseLanguage => '语言';

  @override
  String get baseAppearance => '外观';

  @override
  String get baseThemeSystem => '跟随系统';

  @override
  String get baseThemeLight => '浅色';

  @override
  String get baseThemeDark => '深色';

  @override
  String get baseConnectionTitle => '网络连接';

  @override
  String get baseConnectionOnline => '已连接';

  @override
  String get baseCheckConnection => '检查连接';

  @override
  String get baseSaveFailed => '无法保存您的偏好设置，请重试。';

  @override
  String get baseUpdates => '应用更新';

  @override
  String get baseUpdatesEnabled => '已开启自动检查更新。';

  @override
  String get baseUpdatesDisabled => '已关闭自动检查更新。';

  @override
  String get appTextFieldShowPassword => '显示密码';

  @override
  String get appTextFieldHidePassword => '隐藏密码';

  @override
  String get appExitPromptMessage => '再次按返回键退出。';

  @override
  String get settingsSwipeBackTitle => '交互式滑动返回';

  @override
  String get settingsSwipeBackDescription => '滑动返回时，页面会跟随手指移动。关闭后将使用更简洁的过渡动画。';

  @override
  String get appPullToRefresh => '下拉刷新';

  @override
  String get appReleaseToRefresh => '松开刷新';

  @override
  String get galleryTitle => '组件展示';

  @override
  String get galleryDescription => '浏览共享组件并体验支持的变体。使用主题按钮预览浅色和深色外观。';

  @override
  String get galleryButtons => '按钮';

  @override
  String get galleryInputs => '输入与选择';

  @override
  String get galleryFeedback => '反馈';

  @override
  String get galleryScrolling => '列表与刷新';

  @override
  String get galleryMotion => '动画与导航';

  @override
  String get galleryFoundations => '设计变量';

  @override
  String get galleryActionComplete => '示例操作已完成。';

  @override
  String get galleryCompactNote =>
      'compact 构造函数目前使用与 primary 相同的填充样式和 48 dp 最小高度。';

  @override
  String get galleryDefault => '默认';

  @override
  String get galleryWithIcon => '带图标';

  @override
  String get galleryWidgetIcon => '组件图标';

  @override
  String get galleryDisabled => '已禁用';

  @override
  String get galleryLoading => '加载中';

  @override
  String get gallerySizing => '尺寸与形状';

  @override
  String get galleryFullWidth => '全宽';

  @override
  String get galleryCustomSize => '加高 · 圆角';

  @override
  String get galleryNameHint => '输入名称';

  @override
  String get galleryDecoratedField => '前置图标、前缀与后置图标';

  @override
  String get galleryEmailField => '邮箱键盘与自动填充';

  @override
  String get galleryEmailHint => '电子邮箱';

  @override
  String get galleryValidation => '验证错误';

  @override
  String get galleryValidationMessage => '请输入有效的电子邮箱。';

  @override
  String get gallerySearchHint => '搜索组件';

  @override
  String get galleryPasswordHint => '密码';

  @override
  String get gallerySelected => '已选中 / 开启';

  @override
  String get galleryUnselected => '未选中 / 关闭';

  @override
  String get gallerySwitchHint => '点击或拖动启用的开关。禁用的开关保留相同外观，但不响应操作。';

  @override
  String get galleryTypographyNote =>
      '基础主题定义的文字样式，使用 Geist，并以 Noto Sans SC 作为备用字体。';

  @override
  String get galleryTypeSample => '创造实用的作品';

  @override
  String get gallerySizeTokensNote => '可用的尺寸常量。这些是设计变量，并不代表已有头像组件或小号按钮变体。';

  @override
  String get galleryResponsiveNote =>
      '模拟视口宽度，查看高度为 900 dp 时的断点和缩放。展示页保持实际布局宽度。';

  @override
  String get galleryMaxWidthNote => '具有宽度限制的居中内容。此示例使用 240 dp，共享组件默认为 720 dp。';

  @override
  String get galleryFeedbackToasts => '轻提示';

  @override
  String get galleryFeedbackToastsDescription =>
      'AppToastContent 的八种样式组合。可通过页面消息栏体验 AppToast.show，或在页面上层体验 AppToast.showOverlay。两秒内不会重复显示相同消息。';

  @override
  String get galleryFeedbackSheets => '底部弹层';

  @override
  String get galleryFeedbackSheetsDescription =>
      '打开实际的 AppPrimaryBottomSheet，体验默认边缘、圆角、可滚动内容、自定义颜色及内边距，或仅通过按钮关闭的样式。';

  @override
  String get galleryFeedbackDialogs => '对话框';

  @override
  String get galleryFeedbackDialogsDescription =>
      '应用自定义对话框，提供中性、成功、警告和危险操作样式。可体验操作确认、未保存更改提醒和单按钮提示。';

  @override
  String get galleryFeedbackOpenDialog => '打开对话框';

  @override
  String get galleryDialogNeutral => '中性 · 确认更改';

  @override
  String get galleryDialogSuccess => '成功 · 操作完成';

  @override
  String get galleryDialogWarning => '警告 · 替换文件';

  @override
  String get galleryDialogDestructive => '危险操作 · 删除项目';

  @override
  String get galleryDialogAcknowledgment => '单按钮 · 自定义图标';

  @override
  String get galleryDialogNeutralTitle => '应用这些更改？';

  @override
  String get galleryDialogNeutralMessage => '您的偏好设置将被更新。';

  @override
  String get galleryDialogApply => '应用';

  @override
  String get galleryDialogSuccessMessage => '此示例中的保存操作已完成。';

  @override
  String get galleryDialogWarningTitle => '替换此文件？';

  @override
  String get galleryDialogWarningMessage => '当前文件将被新选择的文件替换。';

  @override
  String get galleryDialogReplace => '替换';

  @override
  String get galleryDialogContinue => '继续';

  @override
  String get galleryDialogGotIt => '知道了';

  @override
  String get galleryFeedbackOpenSheet => '打开预览';

  @override
  String get galleryFeedbackSheetDefault => '默认 · 直角顶部';

  @override
  String get galleryFeedbackSheetRounded => '顶部圆角';

  @override
  String get galleryFeedbackSheetScrolling => '可滚动内容 · 较高弹层';

  @override
  String get galleryFeedbackSheetCustom => '自定义背景色 · 宽松内边距';

  @override
  String get galleryFeedbackSheetExplicit => '仅通过关闭按钮退出';

  @override
  String get galleryFeedbackSheetExplicitDescription =>
      '此示例禁用点击外部、滑动和返回操作。请使用下方的关闭按钮。';

  @override
  String get galleryFeedbackSheetDismissDescription =>
      '点击外部、向下滑动、返回或使用关闭按钮即可退出。';

  @override
  String get galleryFeedbackSheetItem => '示例项目';

  @override
  String get galleryFeedbackClosePreview => '关闭预览';

  @override
  String get galleryFeedbackUpdates => '应用更新提示';

  @override
  String get galleryFeedbackUpdatesDescription =>
      '使用示例版本预览两种更新模式。更新操作会短暂显示加载状态，并模拟应用商店响应。成功后关闭预览。不会打开商店或保存偏好设置。';

  @override
  String get galleryFeedbackUpdateSimulateError => '模拟首次尝试失败';

  @override
  String get galleryFeedbackUpdateErrorHint =>
      '首次点击更新会显示错误提示。再次点击更新即可成功并关闭预览，强制更新模式也可通过此方式退出。';

  @override
  String get galleryFeedbackUpdateSuccessHint =>
      '点击更新可查看加载状态，随后成功关闭预览。强制更新模式也通过更新按钮退出。';

  @override
  String get galleryFeedbackUpdateOptional => '可选更新 · 稍后及提醒复选框';

  @override
  String get galleryFeedbackUpdateForced => '强制更新 · 仅更新操作';

  @override
  String get galleryFeedbackToastSuccess => '成功';

  @override
  String get galleryFeedbackToastError => '错误';

  @override
  String get galleryFeedbackToastSuccessMessage => '更改已保存';

  @override
  String get galleryFeedbackToastErrorMessage => '无法保存更改';

  @override
  String get galleryFeedbackToastDetail => '简短的补充说明。';

  @override
  String get galleryFeedbackToastDescription => '附带说明';

  @override
  String get galleryFeedbackToastClose => '附带关闭操作';

  @override
  String get galleryFeedbackToastPlain => '仅消息';

  @override
  String get galleryFeedbackRestoreToast => '恢复内嵌预览';

  @override
  String get galleryFeedbackShowToast => '在页面中显示';

  @override
  String get galleryFeedbackShowOverlay => '在浮层中显示';

  @override
  String get galleryFeedbackConnectivity => '连接状态横幅';

  @override
  String get galleryFeedbackConnectivityDescription =>
      '选择五种连接状态之一。此预览使用独立状态，不会更改或检查设备连接。';

  @override
  String get galleryFeedbackChecking => '检查中';

  @override
  String get galleryFeedbackOnline => '在线';

  @override
  String get galleryFeedbackOffline => '离线';

  @override
  String get galleryFeedbackServerUnavailable => '服务器不可用';

  @override
  String get galleryFeedbackConnectionFailed => '连接失败';

  @override
  String get galleryFeedbackBannerEnabled => '启用横幅开关';

  @override
  String get galleryFeedbackSampleContent => '页面内容仍然可用。';

  @override
  String get galleryFeedbackConnectivityHint =>
      '检查中和在线状态不显示横幅。首次连接不会显示提示。先切换为在线，再选择不可用状态，然后重新切换为在线，即可预览恢复提示。关闭开关会隐藏横幅。';

  @override
  String get galleryMotionTitle => '动画展开 · AppAnimatedReveal';

  @override
  String get galleryMotionDescription => '比较展开方向和初始动画。隐藏时，内容会保留到退出动画结束。';

  @override
  String get galleryMotionVisible => '显示内容';

  @override
  String get galleryMotionReduced => '预览减少动态效果';

  @override
  String get galleryMotionReplay => '重播初始显示';

  @override
  String get galleryMotionTop => '顶部对齐 · 初始动画';

  @override
  String get galleryMotionBottom => '底部对齐 · 初始动画';

  @override
  String get galleryMotionNoInitial => '顶部对齐 · 无初始动画';

  @override
  String get galleryMotionContent => '此内容通过展开、淡入和滑动显示。';

  @override
  String get galleryNavigationTitle => '导航与返回行为';

  @override
  String get galleryNavigationDescription =>
      '体验 AppTabShell、AppShellTabScope 和 AppShellTabActions 的独立标签页状态与详情导航栈。';

  @override
  String get galleryNavigationOpen => '打开标签页导航演示';

  @override
  String get galleryNavigationGestures =>
      'SwipeBackSettings · SwipeBackGestureRegion';

  @override
  String get galleryNavigationGesturesDescription =>
      '演示可局部切换标准与交互式滑动返回。详情页展示启用、禁用和优先处理的手势区域。SwipeBackHitTest 判断触摸是否可用于返回；手势行为需要 Android 或 iOS。';

  @override
  String get galleryNavigationInteractivePush =>
      'InteractiveSlidePushSession · InteractiveSlidePushRoute';

  @override
  String get galleryNavigationInteractivePushDescription =>
      '这些路由辅助类支持页面随拖动推进，并在松手后完成或取消。它们没有独立界面；本演示使用常规类型安全导航。';

  @override
  String get galleryNavigationStatusBar =>
      'AppStatusBarScrollToTop · AppScrollToTopBoundary';

  @override
  String get galleryNavigationStatusBarDescription =>
      '应用已统一处理状态栏点击。在 iOS 上，页面滚动后点击状态栏可使前台内容回到顶部。标签页切换未完成时，边界会暂停此行为。需通过设备手势验证。';

  @override
  String get galleryNavigationDoubleBack => 'AppDoubleBackExitScope';

  @override
  String get galleryNavigationDoubleBackDescription =>
      '在两秒内发送两次返回请求。此独立 Android 预览使用模拟退出处理器，第二次请求仅记录事件，应用仍保持打开。';

  @override
  String get galleryNavigationDoubleBackNative =>
      '此 Android 返回组件在网页上禁用。请在原生应用中体验。';

  @override
  String get galleryNavigationBackReady => '等待第一次返回请求。';

  @override
  String get galleryNavigationBackFirst => '已收到第一次返回请求。请在两秒内再次发送。';

  @override
  String get galleryNavigationBackSecond => '已收到第二次返回请求。已模拟退出，应用保持打开。';

  @override
  String get galleryNavigationSendBack => '发送返回请求';

  @override
  String get galleryNavigationInteractive => '交互式滑动返回';

  @override
  String get galleryNavigationLocalSetting => '仅影响本演示。';

  @override
  String get galleryNavigationFirstTab => '首页标签';

  @override
  String get galleryNavigationSecondTab => '收藏标签';

  @override
  String get galleryNavigationTabDescription =>
      '修改计数后切换标签页，再返回可看到状态保留。再次选择当前标签页会触发重复选择操作；在详情页重复选择会返回该标签页首页。';

  @override
  String get galleryNavigationRetainedCount => '保留的计数';

  @override
  String get galleryNavigationIncrement => '增加计数';

  @override
  String get galleryNavigationReselectionCount => '重复选择次数';

  @override
  String get galleryNavigationOpenDetail => '打开详情页';

  @override
  String get galleryNavigationDetail => '详情页';

  @override
  String get galleryNavigationDetailDescription =>
      '使用返回按钮或再次选择当前底部标签页返回。在 Android 和 iOS 上，可开启交互模式后比较不同滑动区域。';

  @override
  String get galleryNavigationRegionEnabled => '手势区域 · 启用';

  @override
  String get galleryNavigationSwipeHere => '从此处开始滑动返回。';

  @override
  String get galleryNavigationRegionDisabled => '手势区域 · 禁用';

  @override
  String get galleryNavigationRegionDisabledDescription => '拖动滑块时，手势由滑块处理。';

  @override
  String get galleryNavigationRegionClaimed => '手势区域 · 优先返回';

  @override
  String get galleryNavigationRegionClaimedDescription =>
      '单指返回可优先于此缩放识别器处理；双指手势仍由子组件处理。';

  @override
  String get galleryNavigationReturn => '返回标签页';

  @override
  String get galleryScrollStatuses => '列表状态';

  @override
  String get galleryScrollStatusesDescription => '展示所有列表状态，包括紧凑间距、重试操作和自定义图标。';

  @override
  String get galleryScrollCompact => '紧凑间距';

  @override
  String get galleryScrollEmpty => '暂无内容';

  @override
  String get galleryScrollOffline => '网络已断开';

  @override
  String get galleryScrollError => '无法加载列表';

  @override
  String get galleryScrollLoading => '加载中';

  @override
  String get galleryScrollEnd => '已全部加载';

  @override
  String get galleryScrollStatusMessage => '此处为预览。点击重试可查看按钮的加载状态。';

  @override
  String get galleryScrollRetry => '重试';

  @override
  String get galleryScrollCustomStatus => '自定义图标 · 无说明或操作';

  @override
  String get galleryScrollSavedEmpty => '暂无收藏';

  @override
  String get galleryScrollRefreshStates => '刷新反馈';

  @override
  String get galleryScrollRefreshStatesDescription =>
      '对比下拉进度和标签加载状态。下方互动示例可体验完整手势。';

  @override
  String get galleryScrollIdle => '空闲 · 进度 0';

  @override
  String get galleryScrollDragging => '下拉中 · 进度 0.55';

  @override
  String get galleryScrollArmed => '松开即可刷新 · 进度 1';

  @override
  String get galleryScrollRefreshing => '刷新中 · 外部触发的视口指示器';

  @override
  String get galleryScrollAnimateTab => '显示标签加载状态';

  @override
  String get galleryScrollTabLatest => '最新';

  @override
  String get galleryScrollTabSaved => '收藏';

  @override
  String get galleryScrollDemos => '互动滚动示例';

  @override
  String get galleryScrollDemosDescription =>
      '打开全屏示例，使用本地示例数据体验刷新、分页、标签状态保留和返回顶部。';

  @override
  String get galleryScrollNestedDemo => '嵌套标签与再次选择';

  @override
  String get galleryScrollDemoInstructions =>
      '在顶部下拉可刷新，向底部滚动可加载更多，最多 36 项。工具栏按钮可从外部触发刷新。';

  @override
  String get galleryScrollRefreshCount => '已完成刷新次数';

  @override
  String get galleryScrollOptions => '示例选项';

  @override
  String get galleryScrollShowIndicator => '显示刷新指示器';

  @override
  String get galleryScrollShowExternal => '显示外部触发的刷新状态';

  @override
  String get galleryScrollShowPullOverlay => '显示下拉进度浮层';

  @override
  String get galleryScrollStatusBar => '允许点击 iOS 状态栏返回顶部';

  @override
  String get galleryScrollStatusBarHint => '在 iOS 设备上向下滚动后，点击状态栏可返回顶部。';

  @override
  String get galleryScrollItem => '示例项目';

  @override
  String get galleryScrollLocalData => '本地示例数据';

  @override
  String get galleryScrollLoadMore => '加载更多';

  @override
  String get galleryScrollRefreshNow => '立即刷新';

  @override
  String get galleryScrollNestedInstructions =>
      '切换标签时会保留各列表的位置。再次选择会先将当前列表滚回顶部；在顶部再点一次即可刷新。连续刷新使用共享冷却机制。';

  @override
  String get galleryScrollSwipeBack => '允许从首个标签滑动返回';

  @override
  String get galleryScrollReselect => '再次选择当前标签';

  @override
  String get galleryScrollHorizontalInstructions =>
      '滑动至卡片末尾可加载更多。工具栏刷新按钮可重置本地列表。此示例使用横向分页。';

  @override
  String get galleryScrollFloatHeader => '浮动嵌套页头';
}
