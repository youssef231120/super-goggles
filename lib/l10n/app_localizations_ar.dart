// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Arabic (`ar`).
class AppLocalizationsAr extends AppLocalizations {
  AppLocalizationsAr([String locale = 'ar']) : super(locale);

  @override
  String get appTitle => 'مخطط الطالب الذكي';

  @override
  String get navHome => 'الرئيسية';

  @override
  String get navTasks => 'المهام';

  @override
  String get navCalendar => 'التقويم';

  @override
  String get navFocus => 'التركيز';

  @override
  String get navProfile => 'حسابي';

  @override
  String get greeting => 'أهلًا بعودتك';

  @override
  String get studentName => 'اسمك';

  @override
  String get motivation => 'خطوة صغيرة كل يوم تصنع فرقًا كبيرًا.';

  @override
  String get notificationsLabel => 'الإشعارات';

  @override
  String get taskOverviewTitle => 'ملخص المهام';

  @override
  String get taskOverviewSubtitle =>
      'تعكس الأعداد جميع المهام المحفوظة في مخططك.';

  @override
  String get tasksTotal => 'إجمالي المهام';

  @override
  String tasksCompletedCount(String completed, String total) {
    return '$completed من $total';
  }

  @override
  String get tasksRemaining => 'المهام المتبقية';

  @override
  String get quickAdd => 'إضافة سريعة';

  @override
  String get dashboardTodayTasksEmpty =>
      'ستظهر هنا المهام المستحقة اليوم عند إضافتها.';

  @override
  String get upcomingLectures => 'المحاضرات القادمة';

  @override
  String get pendingAssignments => 'الواجبات المعلّقة';

  @override
  String get upcomingDeadlines => 'المواعيد النهائية القادمة';

  @override
  String get deadlinesEmptyTitle => 'لا توجد مواعيد نهائية قادمة';

  @override
  String get deadlinesEmptyBody =>
      'ستظهر هنا مواعيد تسليم الواجبات التي تضيفها.';

  @override
  String get tasksCompleted => 'مهام منجزة';

  @override
  String get quickActions => 'وصول سريع';

  @override
  String get quickTasks => 'المهام';

  @override
  String get quickCalendar => 'التقويم';

  @override
  String get quickFocus => 'التركيز';

  @override
  String get quickNotes => 'ملاحظات';

  @override
  String get todayTasks => 'مهام اليوم';

  @override
  String get seeAll => 'عرض الكل';

  @override
  String get priorityHigh => 'عالية';

  @override
  String get priorityMedium => 'متوسطة';

  @override
  String get priorityLow => 'منخفضة';

  @override
  String get taskStatusComplete => 'مكتملة';

  @override
  String get taskStatusPending => 'غير مكتملة';

  @override
  String get tasksEmptyTitle => 'لا توجد مهام بعد';

  @override
  String get tasksEmptyBody => 'ابدأ بتنظيم حياتك الدراسية وأضف مهمتك الأولى.';

  @override
  String get calendarEmptyTitle => 'أسبوعك في لمحة';

  @override
  String get calendarEmptyBody => 'ستجد هنا عرضًا بسيطًا وأنيقًا لجدول دراستك.';

  @override
  String get calendarMonth => 'الشهر';

  @override
  String get calendarWeek => 'الأسبوع';

  @override
  String get calendarDay => 'اليوم';

  @override
  String get calendarToday => 'اليوم';

  @override
  String get calendarNoEvents => 'لا توجد أحداث مجدولة لهذا اليوم';

  @override
  String get calendarNoEventsBody =>
      'ستظهر هنا مهامك ومحاضراتك وواجباتك ومواعيدك المؤرخة.';

  @override
  String get calendarAddAppointment => 'إضافة موعد';

  @override
  String get calendarAppointmentDate => 'تاريخ ووقت الموعد';

  @override
  String get calendarAppointmentDateRequired =>
      'اختر تاريخًا ووقتًا لهذا الموعد.';

  @override
  String get appointmentLocationOptional => 'المكان (اختياري)';

  @override
  String get calendarPreviousDay => 'اليوم السابق';

  @override
  String get calendarNextDay => 'اليوم التالي';

  @override
  String get focusEmptyTitle => 'ابدأ بتركيز';

  @override
  String get focusEmptyBody =>
      'مساحة هادئة لجلسات الدراسة المركّزة ستكون هنا قريبًا.';

  @override
  String get profileHeading => 'مساحتك';

  @override
  String get profileDescription => 'اجعل المخطط أقرب إلى أسلوبك.';

  @override
  String get appearance => 'المظهر';

  @override
  String get appearanceDescription => 'اختر مظهر مخطط الطالب الذكي.';

  @override
  String get theme => 'السمة';

  @override
  String get themeSystem => 'النظام';

  @override
  String get themeLight => 'فاتح';

  @override
  String get themeDark => 'داكن';

  @override
  String get language => 'اللغة';

  @override
  String get languageEnglish => 'English';

  @override
  String get languageArabic => 'العربية';

  @override
  String get notesHeading => 'الملاحظات';

  @override
  String get notesEmptyTitle => 'مساحة لأفكارك';

  @override
  String get notesEmptyBody => 'ستجد ملاحظات دراستك مكانها هنا.';

  @override
  String get backToHome => 'العودة للرئيسية';

  @override
  String get homePageLabel => 'الشاشة الرئيسية';

  @override
  String taskAccessibilityLabel(
    Object title,
    Object subject,
    Object time,
    Object status,
  ) {
    return '$title، $subject، $time، $status';
  }

  @override
  String greetingWithName(Object name) {
    return 'أهلًا بعودتك، $name';
  }

  @override
  String get splashTagline => 'فسحة لما يستحق اهتمامك.';

  @override
  String get onboardingSkip => 'تخطي';

  @override
  String get onboardingBack => 'السابق';

  @override
  String get onboardingNext => 'التالي';

  @override
  String get onboardingGetStarted => 'ابدأ الآن';

  @override
  String onboardingPageIndicator(Object current, Object total) {
    return 'الصفحة $current من $total';
  }

  @override
  String get onboardingLanguage => 'اللغة';

  @override
  String get onboardingEnglish => 'English';

  @override
  String get onboardingArabic => 'العربية';

  @override
  String get onboardingTitle1 => 'نظّم حياتك الدراسية';

  @override
  String get onboardingBody1 =>
      'اجمع مهامك ومحاضراتك واختباراتك ومواعيدك الشخصية في مكان واحد.';

  @override
  String get onboardingTitle2 => 'خطّط لدراستك بذكاء';

  @override
  String get onboardingBody2 =>
      'نظّم وقت الدراسة بما يناسب جدولك الحقيقي، واترك مساحة لما يهمك.';

  @override
  String get onboardingTitle3 => 'مساعدك الذكي للدراسة';

  @override
  String get onboardingBody3 =>
      'خطّط لجلسات الدراسة، ورتّب أولويات المهام، واكتشف تعارض المواعيد، وابنِ خططًا واقعية.';

  @override
  String get onboardingTitle4 => 'كل ما تحتاجه في مكان واحد';

  @override
  String get onboardingBody4 =>
      'اجمع مواعيدك الدراسية والشخصية في تطبيق واحد منظّم بعناية.';

  @override
  String get onboardingVisualTasks => 'المهام';

  @override
  String get onboardingVisualLectures => 'المحاضرات';

  @override
  String get onboardingVisualExams => 'الاختبارات';

  @override
  String get onboardingVisualStudy => 'وقت الدراسة';

  @override
  String get onboardingVisualSchedule => 'جدولك';

  @override
  String get onboardingVisualFocus => 'وقت التركيز';

  @override
  String get onboardingVisualSmartPlan => 'خطة تناسبك';

  @override
  String get onboardingVisualAcademic => 'دراسي';

  @override
  String get onboardingVisualPersonal => 'شخصي';

  @override
  String get authWelcomeBack => 'أهلًا بعودتك';

  @override
  String get authLoginSubtitle => 'سجّل الدخول وتابع من حيث وصلت.';

  @override
  String get authCreateAccount => 'أنشئ حسابك';

  @override
  String get authRegisterSubtitle => 'ابدأ بتنظيم دراستك بطريقة أهدأ وأوضح.';

  @override
  String get authForgotPasswordTitle => 'إعادة تعيين كلمة المرور';

  @override
  String get authForgotPasswordSubtitle =>
      'أدخل بريدك الإلكتروني لنرسل إليك رابط إعادة التعيين.';

  @override
  String get authFullName => 'الاسم الكامل';

  @override
  String get authEmail => 'البريد الإلكتروني';

  @override
  String get authPassword => 'كلمة المرور';

  @override
  String get authConfirmPassword => 'تأكيد كلمة المرور';

  @override
  String get authLoginAction => 'تسجيل الدخول';

  @override
  String get authRegisterAction => 'إنشاء حساب';

  @override
  String get authSendResetAction => 'إرسال رابط التعيين';

  @override
  String get authForgotPasswordAction => 'نسيت كلمة المرور؟';

  @override
  String get authNoAccount => 'جديد في مخطط الطالب الذكي؟';

  @override
  String get authAlreadyHaveAccount => 'لديك حساب بالفعل؟';

  @override
  String get authPasswordHint => '٨ أحرف على الأقل، تتضمن حرفًا ورقمًا';

  @override
  String get authShowPassword => 'إظهار كلمة المرور';

  @override
  String get authHidePassword => 'إخفاء كلمة المرور';

  @override
  String get authResetSent =>
      'إذا كان هناك حساب بهذا البريد، فسيصلك رابط إعادة التعيين.';

  @override
  String get authFirebaseNotConfigured =>
      'تسجيل الدخول بالبريد الإلكتروني وكلمة المرور غير مفعّل لهذا المشروع. فعّله من Firebase Console ضمن Authentication ثم Sign-in method.';

  @override
  String get authInvalidCredentials =>
      'البريد الإلكتروني أو كلمة المرور غير صحيحة.';

  @override
  String get authEmailAlreadyInUse => 'يوجد حساب مسجّل بهذا البريد الإلكتروني.';

  @override
  String get authWeakPassword => 'اختر كلمة مرور أقوى.';

  @override
  String get authTooManyRequests =>
      'محاولات كثيرة. انتظر قليلًا ثم حاول مرة أخرى.';

  @override
  String get authNetworkError =>
      'تعذّر الاتصال. تحقق من اتصالك بالإنترنت وحاول مجددًا.';

  @override
  String get authUnknownError => 'حدث خطأ ما. يرجى المحاولة مرة أخرى.';

  @override
  String get validationNameRequired => 'أدخل اسمك الكامل.';

  @override
  String get validationEmailRequired => 'أدخل بريدك الإلكتروني.';

  @override
  String get validationEmailInvalid => 'أدخل بريدًا إلكترونيًا صحيحًا.';

  @override
  String get validationPasswordRequired => 'أدخل كلمة المرور.';

  @override
  String get validationPasswordTooShort => 'استخدم ٨ أحرف على الأقل.';

  @override
  String get validationPasswordNeedsLetter => 'أضف حرفًا واحدًا على الأقل.';

  @override
  String get validationPasswordNeedsNumber => 'أضف رقمًا واحدًا على الأقل.';

  @override
  String get validationConfirmationRequired => 'أكد كلمة المرور.';

  @override
  String get validationPasswordMismatch => 'كلمتا المرور غير متطابقتين.';

  @override
  String get profileSetupTitle => 'أكمل ملفك الدراسي';

  @override
  String get profileSetupSubtitle =>
      'تفاصيل اختيارية تساعد على تخصيص مساحة دراستك. يمكنك تخطي أي منها.';

  @override
  String get profileUniversity => 'الجامعة / الكلية';

  @override
  String get profileDepartment => 'القسم / التخصص';

  @override
  String get profileAcademicYear => 'السنة الدراسية';

  @override
  String get profileAcademicYearHint => 'اختر سنتك الدراسية';

  @override
  String get profileYear1 => 'السنة الأولى';

  @override
  String get profileYear2 => 'السنة الثانية';

  @override
  String get profileYear3 => 'السنة الثالثة';

  @override
  String get profileYear4 => 'السنة الرابعة';

  @override
  String get profileYear5Plus => 'السنة الخامسة أو أكثر';

  @override
  String get profileStudyTime => 'متى تفضل الدراسة؟';

  @override
  String get profileStudyTimeMorning => 'الصباح';

  @override
  String get profileStudyTimeAfternoon => 'بعد الظهر';

  @override
  String get profileStudyTimeEvening => 'المساء';

  @override
  String get profileStudyTimeFlexible => 'مرن';

  @override
  String get profileStudyGoals => 'ما الذي ترغب في التركيز عليه؟';

  @override
  String get profileGoalImproveGrades => 'تحسين الدرجات';

  @override
  String get profileGoalOrganizeAssignments => 'تنظيم الواجبات';

  @override
  String get profileGoalPrepareForExams => 'الاستعداد للاختبارات';

  @override
  String get profileGoalBuildStudyHabits => 'بناء عادات دراسية';

  @override
  String get profileGoalManageUniversitySchedule => 'إدارة الجدول الجامعي';

  @override
  String get profileFinish => 'متابعة إلى المخطط';

  @override
  String get profileSkip => 'تخطي الآن';

  @override
  String get profileSaved => 'ملفك جاهز. أهلًا بك.';

  @override
  String get profileIdentity => 'الملف الدراسي';

  @override
  String get profileSaveError => 'تعذّر حفظ ملفك. يرجى المحاولة مرة أخرى.';

  @override
  String get profileEditTitle => 'تعديل ملفك الدراسي';

  @override
  String get profileEditSubtitle => 'حدّث بياناتك الدراسية وتفضيلاتك.';

  @override
  String get profileEditAction => 'تعديل الملف';

  @override
  String get profileSaveChanges => 'حفظ التغييرات';

  @override
  String get profileSettingsSaved => 'تم حفظ تفضيلك في ملفك.';

  @override
  String get profileSettingsCloudError =>
      'حُفظ هذا التفضيل على جهازك، لكن تعذّر مزامنته مع ملفك.';

  @override
  String get profileOfflineCached =>
      'أنت غير متصل بالإنترنت: نعرض آخر ملف تمت مزامنته. يلزم الاتصال لمزامنة التغييرات.';

  @override
  String get profileLoadErrorTitle => 'ملفك غير متاح مؤقتًا';

  @override
  String get profileLoadError =>
      'تعذّر تحميل ملفك الدراسي. يرجى المحاولة مرة أخرى.';

  @override
  String get profileNetworkError =>
      'تعذّر الوصول إلى ملفك. تحقق من اتصالك وحاول مجددًا.';

  @override
  String get profilePermissionError =>
      'لا يملك هذا الحساب صلاحية الوصول إلى الملف. تحقق من قواعد أمان Firebase.';

  @override
  String get firebaseNotConfigured =>
      'خدمة ملفك الدراسي غير متاحة الآن. يرجى المحاولة لاحقًا.';

  @override
  String get authSessionExpired =>
      'انتهت صلاحية جلستك. سجّل الدخول مجددًا للمتابعة.';

  @override
  String get authLogoutAction => 'تسجيل الخروج';

  @override
  String get retryAction => 'إعادة المحاولة';

  @override
  String get authGoBack => 'رجوع';

  @override
  String get taskAdd => 'إضافة مهمة';

  @override
  String get taskEdit => 'تعديل المهمة';

  @override
  String get taskTitle => 'عنوان المهمة';

  @override
  String get taskDescription => 'الوصف';

  @override
  String get taskSubjectOptional => 'المادة أو المقرر (اختياري)';

  @override
  String get taskPriority => 'الأولوية';

  @override
  String get taskDueDate => 'موعد الاستحقاق';

  @override
  String get taskNoDueDate => 'دون موعد استحقاق';

  @override
  String get taskMarkCompleted => 'تحديد كمكتملة';

  @override
  String get taskFilterAll => 'كل المهام';

  @override
  String get taskFilterOpen => 'غير مكتملة';

  @override
  String get taskFilterCompleted => 'مكتملة';

  @override
  String get taskFilterPriority => 'كل الأولويات';

  @override
  String get plannerSearch => 'بحث';

  @override
  String get plannerNoResults => 'لا توجد مهام تطابق البحث أو عوامل التصفية.';

  @override
  String get plannerLoadError =>
      'تعذّر تحميل عناصر مخططك. تحقق من اتصالك وحاول مجددًا.';

  @override
  String get plannerSaveError => 'تعذّر حفظ العنصر. يرجى المحاولة مرة أخرى.';

  @override
  String get plannerDeleteError => 'تعذّر حذف العنصر. يرجى المحاولة مرة أخرى.';

  @override
  String get plannerDeleteTitle => 'حذف العنصر؟';

  @override
  String get plannerDeleteConfirm => 'لا يمكن التراجع عن هذا الإجراء.';

  @override
  String get cancelAction => 'إلغاء';

  @override
  String get deleteAction => 'حذف';

  @override
  String get editAction => 'تعديل';

  @override
  String get saveAction => 'حفظ';

  @override
  String get clearAction => 'مسح';

  @override
  String get subjectsTitle => 'المواد';

  @override
  String get subjectsEmptyTitle => 'لا توجد مواد بعد';

  @override
  String get subjectsEmptyBody =>
      'أنشئ موادك الخاصة لتنظيم المهام والمحاضرات والواجبات.';

  @override
  String get subjectAdd => 'إضافة مادة';

  @override
  String get subjectEdit => 'تعديل المادة';

  @override
  String get subjectName => 'اسم المادة';

  @override
  String get subjectColor => 'لون المادة';

  @override
  String get subjectNone => 'دون مادة';

  @override
  String subjectRelatedCount(int count) {
    return '$count عناصر مرتبطة';
  }

  @override
  String subjectDeleteRelated(int count) {
    return 'هذه المادة مرتبطة بـ $count عناصر. حذفها لن يحذف العناصر المرتبطة.';
  }

  @override
  String get lecturesTitle => 'المحاضرات';

  @override
  String get lecturesEmptyTitle => 'لا توجد محاضرات بعد';

  @override
  String get lecturesEmptyBody => 'أضف محاضرتك الأولى لتنظيم جدول دروسك.';

  @override
  String get lectureAdd => 'إضافة محاضرة';

  @override
  String get lectureEdit => 'تعديل المحاضرة';

  @override
  String get lectureLecturerOptional => 'المحاضر (اختياري)';

  @override
  String get lectureLocationOptional => 'المكان (اختياري)';

  @override
  String get lectureStartTime => 'التاريخ ووقت البدء';

  @override
  String get lectureEndTime => 'التاريخ ووقت الانتهاء';

  @override
  String get lectureAttachFile => 'إرفاق مادة للمحاضرة';

  @override
  String get plannerTitle => 'العنوان';

  @override
  String get plannerUploadError =>
      'تم حفظ العنصر، لكن تعذّر رفع الملف. تحقق من اتصالك وحاول مجددًا.';

  @override
  String plannerAttachmentCount(int count) {
    return '$count مرفقات';
  }

  @override
  String get viewAction => 'عرض التفاصيل';

  @override
  String get assignmentsTitle => 'الواجبات';

  @override
  String get assignmentsEmptyTitle => 'لا توجد واجبات بعد';

  @override
  String get assignmentsEmptyBody =>
      'أضف واجبًا لحفظ وصفه وموعد تسليمه في مكان واحد.';

  @override
  String get assignmentAdd => 'إضافة واجب';

  @override
  String get assignmentEdit => 'تعديل الواجب';

  @override
  String get assignmentDeadline => 'موعد التسليم';

  @override
  String get assignmentAttachFile => 'إرفاق ملف الواجب';

  @override
  String get assignmentStatus => 'الحالة';

  @override
  String get assignmentStatusPlanned => 'لم يبدأ';

  @override
  String get assignmentStatusInProgress => 'قيد التنفيذ';

  @override
  String get assignmentStatusSubmitted => 'تم التسليم';

  @override
  String get assignmentStatusCompleted => 'مكتمل';

  @override
  String get appointmentsTitle => 'المواعيد';

  @override
  String get appointmentsEmptyTitle => 'لا توجد مواعيد بعد';

  @override
  String get appointmentsEmptyBody =>
      'أضف أحداثك الشخصية لتظهر بجانب جدولك الدراسي.';

  @override
  String get appointmentAdd => 'إضافة موعد';

  @override
  String get appointmentEdit => 'تعديل الموعد';

  @override
  String get materialsTitle => 'المواد الدراسية';

  @override
  String get materialsEmptyTitle => 'لا توجد مواد دراسية بعد';

  @override
  String get materialsEmptyBody => 'ارفع ملفًا دراسيًا لتنظيم مراجعك.';

  @override
  String get materialUpload => 'رفع مادة';

  @override
  String get materialEdit => 'تعديل المادة';

  @override
  String get materialChooseFile => 'اختيار ملف دراسي';

  @override
  String get materialFileRequired =>
      'اختر ملفًا واحدًا على الأقل قبل حفظ المادة الدراسية.';

  @override
  String get materialOpen => 'فتح الملف';

  @override
  String get materialOpenError =>
      'تعذّر فتح هذا الملف. تحقق من اتصالك وحاول مجددًا.';

  @override
  String get materialsSearch => 'بحث في المواد الدراسية';

  @override
  String get materialsNoResults => 'لا توجد مواد دراسية تطابق بحثك.';

  @override
  String get plannerCollections => 'أدوات المخطط الإضافية';

  @override
  String get plannerFileTooLarge => 'اختر ملفًا أصغر من ١٠ ميغابايت.';

  @override
  String get plannerFileReadError => 'تعذّرت قراءة هذا الملف. اختره مرة أخرى.';

  @override
  String get notificationsTitle => 'الإشعارات';

  @override
  String get notificationsHistoryTab => 'السجل';

  @override
  String get notificationsSettingsTab => 'الإعدادات';

  @override
  String get notificationsMarkAllRead => 'تحديد الكل كمقروء';

  @override
  String get notificationsMarkRead => 'تحديد كمقروء';

  @override
  String get notificationsEmptyTitle => 'لا توجد إشعارات بعد';

  @override
  String get notificationsEmptyBody =>
      'ستظهر هنا تذكيرات المهام والواجبات والمحاضرات القادمة.';

  @override
  String get notificationsLoadError =>
      'تعذّر تحميل الإشعارات. تحقق من اتصالك وحاول مجددًا.';

  @override
  String get notificationsSaveError =>
      'تعذّر حفظ إعدادات الإشعارات. يرجى المحاولة مرة أخرى.';

  @override
  String get notificationsPermissionTitle => 'الإشعارات غير مفعّلة';

  @override
  String get notificationsPermissionBody =>
      'اسمح بإذن الإشعارات لتصلك تذكيرات الدراسة في وقتها.';

  @override
  String get notificationsPermissionAction => 'تفعيل الإشعارات';

  @override
  String get notificationsExactAlarmTitle => 'التوقيت الدقيق للتنبيهات متوقف';

  @override
  String get notificationsExactAlarmBody =>
      'اسمح بالمنبهات الدقيقة لتصل التذكيرات في الدقيقة المحددة تمامًا.';

  @override
  String get notificationsExactAlarmAction => 'السماح بالتوقيت الدقيق';

  @override
  String get notificationsOpenSettings => 'إعدادات النظام';

  @override
  String get notificationsTypesTitle => 'أنواع التذكيرات';

  @override
  String get notificationsTypesSubtitle =>
      'اختر أحداث الدراسة التي ترسل تذكيرًا وموعد التنبيه المسبق.';

  @override
  String get notificationsTaskReminders => 'تذكيرات مواعيد المهام';

  @override
  String get notificationsAssignmentReminders =>
      'تذكيرات مواعيد تسليم الواجبات';

  @override
  String get notificationsLectureReminders => 'تذكيرات المحاضرات القادمة';

  @override
  String get notificationsTimingLabel => 'التذكير قبل الموعد';

  @override
  String notificationsTimingMinutes(int minutes) {
    return 'قبل $minutes دقيقة';
  }

  @override
  String notificationsTimingHours(int hours) {
    return 'قبل $hours ساعة';
  }

  @override
  String notificationsTimingDays(int days) {
    return 'قبل $days يوم';
  }

  @override
  String get notificationsCustomTiming => 'توقيت مخصص';

  @override
  String get notificationsCustomMinutesLabel =>
      'عدد الدقائق قبل الموعد (١–١٠٠٨٠)';

  @override
  String get notificationsCustomMinutesInvalid =>
      'أدخل رقمًا بين ١ و١٠٠٨٠ دقيقة.';

  @override
  String notificationsScheduledSummary(int count) {
    return 'تمت جدولة $count تذكيرات قادمة';
  }

  @override
  String get notificationsSendTest => 'إرسال إشعار تجريبي';

  @override
  String get notificationsTestTitle => 'اختبار تذكيرات الدراسة';

  @override
  String get notificationsTestBody => 'الإشعارات تعمل على هذا الجهاز.';

  @override
  String get notificationsTestSent => 'تم إرسال الإشعار التجريبي.';

  @override
  String notificationsTaskReminderTitle(Object title) {
    return 'مهمة مستحقة قريبًا: $title';
  }

  @override
  String notificationsAssignmentReminderTitle(Object title) {
    return 'موعد تسليم واجب: $title';
  }

  @override
  String notificationsLectureReminderTitle(Object title) {
    return 'محاضرة قادمة: $title';
  }

  @override
  String notificationsReminderTimeBody(Object time) {
    return 'الموعد المحدد: $time';
  }

  @override
  String notificationsUnreadBadge(int count) {
    return '$count غير مقروء';
  }

  @override
  String get notificationsProfileSubtitle =>
      'إدارة تذكيرات الدراسة وتوقيت التنبيهات';
}
