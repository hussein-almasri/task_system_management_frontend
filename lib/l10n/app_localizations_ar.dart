// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Arabic (`ar`).
class AppLocalizationsAr extends AppLocalizations {
  AppLocalizationsAr([String locale = 'ar']) : super(locale);

  @override
  String get appTitle => 'نظام إدارة المهام';

  @override
  String get overview => 'نظرة عامة';

  @override
  String get tasks => 'المهام';

  @override
  String get myTasks => 'مهامي';

  @override
  String get reports => 'التقارير';

  @override
  String get notifications => 'الإشعارات';

  @override
  String get more => 'المزيد';

  @override
  String get profile => 'الملف الشخصي';

  @override
  String get signOut => 'تسجيل الخروج';

  @override
  String get userManagement => 'إدارة المستخدمين';

  @override
  String get departmentManagement => 'إدارة الأقسام';

  @override
  String get name => 'الاسم';

  @override
  String get email => 'البريد الإلكتروني';

  @override
  String get role => 'الدور الوظيفي';

  @override
  String get department => 'القسم';

  @override
  String get notAssigned => 'غير محدد';

  @override
  String get language => 'اللغة';

  @override
  String get english => 'English';

  @override
  String get arabic => 'العربية';

  @override
  String get cancel => 'إلغاء';

  @override
  String get save => 'حفظ';

  @override
  String get retry => 'إعادة المحاولة';

  @override
  String get loading => 'جارٍ التحميل…';

  @override
  String get unknownError => 'حدث خطأ. يُرجى المحاولة مرة أخرى.';

  @override
  String get pending => 'قيد الانتظار';

  @override
  String get inProgress => 'قيد التنفيذ';

  @override
  String get onHold => 'معلّقة';

  @override
  String get completed => 'مكتملة';

  @override
  String get cancelled => 'ملغاة';

  @override
  String get low => 'منخفضة';

  @override
  String get medium => 'متوسطة';

  @override
  String get high => 'عالية';

  @override
  String get urgent => 'عاجلة';

  @override
  String get admin => 'مسؤول النظام';

  @override
  String get departmentManager => 'مدير القسم';

  @override
  String get employee => 'موظف';

  @override
  String get overdue => 'متأخرة';

  @override
  String get dueToday => 'موعدها اليوم';

  @override
  String get dueTomorrow => 'موعدها غدًا';

  @override
  String dueInDays(Object count) {
    return 'موعدها بعد $count أيام';
  }

  @override
  String dueOn(Object date) {
    return 'موعدها $date';
  }

  @override
  String createdOn(Object date) {
    return 'أُنشئت في $date';
  }

  @override
  String welcomeUser(Object name) {
    return 'مرحبًا، $name';
  }

  @override
  String get selectLanguage => 'اختر اللغة';

  @override
  String get languageChanged => 'تم تغيير اللغة';

  @override
  String get sessionLoading => 'جارٍ استعادة جلستك…';

  @override
  String get noTasks => 'لم يتم العثور على مهام';

  @override
  String get noNotifications => 'أنت مطّلع على كل جديد';

  @override
  String get applyFilters => 'تطبيق عوامل التصفية';

  @override
  String get clear => 'مسح';

  @override
  String get allStatuses => 'كل الحالات';

  @override
  String get allPriorities => 'كل الأولويات';

  @override
  String get allDepartments => 'كل الأقسام';

  @override
  String get allEmployees => 'جميع الموظفين';

  @override
  String get allRoles => 'كل الأدوار';

  @override
  String get allStatusesUsers => 'كل حالات الحساب';

  @override
  String get active => 'نشط';

  @override
  String get inactive => 'غير نشط';

  @override
  String get day => 'يوم';

  @override
  String get week => 'أسبوع';

  @override
  String get month => 'شهر';

  @override
  String get statusLabel => 'الحالة';

  @override
  String get priorityLabel => 'الأولوية';

  @override
  String statusFilter(Object status) {
    return 'الحالة: $status';
  }

  @override
  String priorityFilter(Object priority) {
    return 'الأولوية: $priority';
  }

  @override
  String prioritySuffix(Object priority) {
    return 'الأولوية $priority';
  }

  @override
  String get clearAll => 'مسح الكل';

  @override
  String get noDepartment => 'لا يوجد قسم';

  @override
  String get departmentNotAssigned => 'لم يتم تعيين قسم';

  @override
  String get responsible => 'المسؤول';

  @override
  String get dueDate => 'تاريخ الاستحقاق';

  @override
  String unknownUser(Object id) {
    return 'المستخدم $id';
  }

  @override
  String get saveChanges => 'حفظ التغييرات';

  @override
  String get createTask => 'إنشاء مهمة';

  @override
  String get editTask => 'تعديل المهمة';

  @override
  String get deleteTask => 'حذف المهمة';

  @override
  String get createUser => 'إنشاء مستخدم';

  @override
  String get editUser => 'تعديل المستخدم';

  @override
  String get createDepartment => 'إنشاء قسم';

  @override
  String get editDepartment => 'تعديل القسم';

  @override
  String get taskTitle => 'العنوان';

  @override
  String get description => 'الوصف';

  @override
  String get searchTasks => 'ابحث في المهام بالعنوان';

  @override
  String get searchUsers => 'ابحث بالاسم أو البريد الإلكتروني';

  @override
  String get createTaskTooltip => 'إنشاء مهمة';

  @override
  String get refreshTasks => 'تحديث المهام';

  @override
  String get clearSearch => 'مسح البحث';

  @override
  String overdueTasks(Object count) {
    return '$count متأخرة';
  }

  @override
  String get viewAllTasks => 'عرض كل المهام';

  @override
  String get totalTasks => 'إجمالي المهام';

  @override
  String get departmentTasks => 'مهام القسم';

  @override
  String get overdueLabel => 'متأخرة';

  @override
  String get completedLabel => 'مكتملة';

  @override
  String get pendingLabel => 'قيد الانتظار';

  @override
  String get inProgressLabel => 'قيد التنفيذ';

  @override
  String get openTasks => 'المهام المفتوحة';

  @override
  String get reportsAnalytics => 'التقارير والتحليلات';

  @override
  String get departmentDetails => 'تفاصيل القسم';

  @override
  String get userDetails => 'تفاصيل المستخدم';

  @override
  String get taskDetails => 'تفاصيل المهمة';

  @override
  String get departmentCreated => 'تم إنشاء القسم بنجاح.';

  @override
  String get departmentUpdated => 'تم تحديث القسم بنجاح.';

  @override
  String get userCreated => 'تم إنشاء المستخدم بنجاح.';

  @override
  String get userUpdated => 'تم تحديث المستخدم بنجاح.';

  @override
  String get commentAdded => 'تمت إضافة التعليق.';

  @override
  String get attachmentUploaded => 'تم رفع المرفق.';

  @override
  String get cancelAction => 'إلغاء';

  @override
  String get deleteTaskConfirm => 'هل تريد حذف المهمة؟';

  @override
  String get deleteTaskDescription => 'سيتم حذف هذه المهمة نهائيًا.';

  @override
  String get noTaskFound => 'لم يتم العثور على المهمة.';

  @override
  String get noUserFound => 'لم يتم العثور على المستخدم.';

  @override
  String get noDepartmentFound => 'لم يتم العثور على القسم.';

  @override
  String get noComments => 'لا توجد تعليقات بعد.';

  @override
  String get noAttachments => 'لا توجد مرفقات بعد.';

  @override
  String get noTaskHistory => 'لا يتوفر سجل لهذه المهمة.';

  @override
  String get noAssignments => 'لم يتم تعيين مستخدمين بعد.';

  @override
  String get manage => 'إدارة';

  @override
  String get postComment => 'إضافة تعليق';

  @override
  String get editComment => 'تعديل التعليق';

  @override
  String get editCommentTooltip => 'تعديل التعليق';

  @override
  String get deleteComment => 'حذف التعليق';

  @override
  String get deleteCommentTooltip => 'حذف التعليق';

  @override
  String get deleteCommentConfirm => 'هل أنت متأكد من حذف هذا التعليق؟';

  @override
  String get commentUpdated => 'تم تحديث التعليق.';

  @override
  String get commentDeleted => 'تم حذف التعليق.';

  @override
  String get enterComment => 'أدخل تعليقًا.';

  @override
  String get commentText => 'التعليق';

  @override
  String get delete => 'حذف';

  @override
  String get attachments => 'المرفقات';

  @override
  String get history => 'السجل';

  @override
  String get createAssignment => 'حفظ التعيينات';

  @override
  String get tryAgain => 'حاول مرة أخرى';

  @override
  String get dismiss => 'إغلاق';

  @override
  String get markAllRead => 'تحديد الكل كمقروء';

  @override
  String get signOutTooltip => 'تسجيل الخروج';

  @override
  String chooseDate(Object label) {
    return 'اختر $label';
  }

  @override
  String clearDate(Object label) {
    return 'مسح $label';
  }

  @override
  String get selectDepartment => 'اختر قسمًا';

  @override
  String get departmentLabel => 'القسم';

  @override
  String get employeeLabel => 'الموظف';

  @override
  String get trendInterval => 'الفترة الزمنية للمخطط';

  @override
  String get searchDepartments => 'البحث عن الأقسام بالاسم';

  @override
  String get permissionTaskManage => 'ليس لديك صلاحية لإدارة المهام.';

  @override
  String get permissionUserManage => 'ليس لديك صلاحية لإدارة المستخدمين.';

  @override
  String get permissionDepartmentManage => 'ليس لديك صلاحية لإدارة الأقسام.';

  @override
  String get permissionDepartmentView => 'ليس لديك صلاحية لعرض هذا القسم.';

  @override
  String get permissionUserView => 'ليس لديك صلاحية لعرض هذا المستخدم.';

  @override
  String get noActiveEmployees => 'لا يوجد موظفون نشطون متاحون للتعيين.';

  @override
  String get searchTaskEmpty => 'لا توجد مهام تطابق عوامل التصفية.';

  @override
  String get loadingTasks => 'جارٍ تحميل المهام…';

  @override
  String get loadingUsers => 'جارٍ تحميل المستخدمين…';

  @override
  String get loadingDepartments => 'جارٍ تحميل الأقسام…';

  @override
  String get loginTitle => 'سجّل الدخول إلى حسابك';

  @override
  String get emailAddress => 'البريد الإلكتروني';

  @override
  String get password => 'كلمة المرور';

  @override
  String get showPassword => 'إظهار كلمة المرور';

  @override
  String get hidePassword => 'إخفاء كلمة المرور';

  @override
  String get signIn => 'تسجيل الدخول';

  @override
  String get emailRequired => 'أدخل بريدك الإلكتروني.';

  @override
  String get passwordRequired => 'أدخل كلمة المرور.';

  @override
  String get noDepartmentsConfigured => 'لم يتم إعداد أي أقسام بعد.';

  @override
  String get loadingDepartmentSummary => 'جارٍ تحميل ملخص الأقسام...';

  @override
  String get reportsUnavailable => 'التقارير غير متاحة الآن.';

  @override
  String get emptyNotifications => 'أنت مطّلع على كل جديد';

  @override
  String get unreadNotifications => 'إشعارات غير مقروءة';

  @override
  String get markRead => 'تحديد كمقروء';

  @override
  String get refresh => 'تحديث';

  @override
  String get clearFilters => 'مسح عوامل التصفية';

  @override
  String get allRolesLabel => 'كل الأدوار';

  @override
  String get allStatusesLabel => 'كل الحالات';

  @override
  String get departmentSearchHint => 'ابحث في الأقسام';

  @override
  String get userSearchHint => 'ابحث عن المستخدمين';

  @override
  String get dueDateOptional => 'تاريخ الاستحقاق (اختياري)';

  @override
  String get taskInformation => 'معلومات المهمة';

  @override
  String get schedulingDepartment => 'الجدولة والقسم';

  @override
  String get accountDetails => 'تفاصيل الحساب';

  @override
  String get accessDepartment => 'الصلاحيات والقسم';

  @override
  String get departmentInformation => 'معلومات القسم';

  @override
  String get activeEmployeesTip =>
      'اختر موظفًا واحدًا أو أكثر، ثم حدد موظفًا مسؤولًا واحدًا';

  @override
  String get assigneeRemovalNote => 'لا يمكن إزالة المكلّفين الحاليين من هنا.';

  @override
  String get comments => 'التعليقات';

  @override
  String get noNotificationsYet => 'لا توجد إشعارات بعد.';

  @override
  String updatedAt(Object date) {
    return 'آخر تحديث $date';
  }

  @override
  String departmentCount(Object count) {
    return '$count أقسام';
  }

  @override
  String employeeCount(Object count) {
    return '$count موظفين';
  }

  @override
  String taskCount(Object count) {
    return '$count مهام';
  }

  @override
  String get welcomeBack => 'مرحبًا بعودتك';

  @override
  String get loginSubtitle => 'سجّل الدخول باستخدام حساب مؤسستك للمتابعة.';

  @override
  String get organizationAccessNote => 'تدير مؤسستك صلاحياتك ومساحة عملك.';

  @override
  String get emailInvalid => 'أدخل بريدًا إلكترونيًا صحيحًا.';

  @override
  String get brandSlogan => 'خطط بوضوح، وأنجز معًا.';

  @override
  String get search => 'بحث';

  @override
  String get creatorUnavailable => 'المنشئ غير متاح';

  @override
  String get addTask => 'أضف مهمة';

  @override
  String get updateTaskInfo => 'تحديث معلومات المهمة';

  @override
  String get sectionTaskSubtitle => 'أضف عنوانًا واضحًا ووصفًا للمهمة.';

  @override
  String get sectionScheduleSubtitle => 'حدد الأولوية وتاريخ الاستحقاق والقسم.';

  @override
  String get noDueDate => 'لا يوجد تاريخ استحقاق';

  @override
  String get chooseDueDate => 'اختر تاريخ الاستحقاق';

  @override
  String get clearDueDate => 'مسح تاريخ الاستحقاق';

  @override
  String get yourDepartmentUnavailable => 'القسم الخاص بك غير متاح.';

  @override
  String enterTaskField(Object field) {
    return 'أدخل $field للمهمة.';
  }

  @override
  String get titleTooLong => 'يجب ألا يتجاوز عنوان المهمة 255 حرفًا.';

  @override
  String get selectDepartmentError => 'اختر قسمًا.';

  @override
  String get companyOverview => 'نظرة عامة على الشركة';

  @override
  String get departmentTaskStatus => 'حالات مهام القسم';

  @override
  String get departmentTaskPriority => 'أولويات مهام القسم';

  @override
  String get departments => 'الأقسام';

  @override
  String get companyTaskTotals => 'إجمالي المهام ونسبة إنجازها في الشركة';

  @override
  String get quickActions => 'إجراءات سريعة';

  @override
  String get manageUsers => 'إدارة المستخدمين';

  @override
  String get manageDepartments => 'إدارة الأقسام';

  @override
  String get departmentTasksAction => 'مهام القسم';

  @override
  String get teamAssignments => 'تعيينات الفريق';

  @override
  String get teamAssignmentsDescription =>
      'المهام المعيّنة حاليًا وعدد المهام التي يتحمل الموظفون مسؤوليتها. هذه أعداد للتعيين وليست مقياسًا للإنتاجية.';

  @override
  String get myTasksHeader => 'مهامي';

  @override
  String get myTasksDescription => 'نظرة سريعة على المهام المعيّنة لك';

  @override
  String get openMyTasks => 'فتح مهامي';

  @override
  String get tasksLabel => 'المهام';

  @override
  String get completion => 'الإنجاز';

  @override
  String get noDepartmentStatistics =>
      'لا توجد إحصاءات للأقسام وفق عوامل التصفية المحددة.';

  @override
  String get departmentStatisticsDescription =>
      'ستظهر إجماليات الأقسام عند توفر بيانات التقارير.';

  @override
  String get noTeamAssignments => 'لا توجد تعيينات للفريق لعرضها';

  @override
  String get teamAssignmentsEmptyDescription =>
      'ستظهر إجماليات تعيينات الموظفين عند توفر بيانات التقارير.';

  @override
  String get assignedTasks => 'المهام المعيّنة';

  @override
  String assignedCount(Object count) {
    return '$count معيّنة';
  }

  @override
  String responsibleCount(Object count) {
    return 'المسؤولية عن $count';
  }

  @override
  String pendingCount(Object count) {
    return '$count قيد الانتظار';
  }

  @override
  String inProgressCount(Object count) {
    return '$count قيد التنفيذ';
  }

  @override
  String get noAssignedTasks => 'لا توجد مهام معيّنة بعد';

  @override
  String get assignedTasksAppear => 'ستظهر هنا المهام المعيّنة لك.';

  @override
  String dueTodayWithDate(Object date) {
    return 'موعدها اليوم · $date';
  }

  @override
  String dueTomorrowWithDate(Object date) {
    return 'موعدها غدًا · $date';
  }

  @override
  String overdueWithDate(Object date) {
    return 'متأخرة · $date';
  }

  @override
  String dueInDaysWithDate(Object count, Object date) {
    return 'موعدها بعد $count أيام · $date';
  }

  @override
  String dueDateWithDate(Object date) {
    return 'موعدها $date';
  }

  @override
  String get viewReports => 'عرض التقارير';

  @override
  String get assigned => 'مُعيّنة';

  @override
  String get responsibleCountLabel => 'مسؤول';

  @override
  String get unavailableData => 'تعذر تحميل بيانات لوحة المعلومات.';

  @override
  String get loadingOverview => 'جارٍ تحميل النظرة العامة…';

  @override
  String unreadCount(Object count) {
    return '$count غير مقروءة';
  }

  @override
  String get dateUnavailable => 'التاريخ غير متاح';

  @override
  String get newNotificationsAppear => 'ستظهر الإشعارات الجديدة هنا.';

  @override
  String get notificationsUnavailable => 'تعذر تحميل الإشعارات.';

  @override
  String get created => 'تاريخ الإنشاء';

  @override
  String get notSet => 'غير محدد';

  @override
  String get taskCreatedAction => 'تم إنشاء المهمة';

  @override
  String get taskUpdatedAction => 'تم تحديث المهمة';

  @override
  String get statusChangedAction => 'تم تغيير الحالة';

  @override
  String get taskAssignedAction => 'تم تعيين المهمة';

  @override
  String get commentAddedAction => 'تمت إضافة تعليق';

  @override
  String get attachmentAddedAction => 'تمت إضافة مرفق';

  @override
  String get assigneeScopeAnyDepartment => 'اختر موظفين نشطين من أي قسم.';

  @override
  String get assigneeScopeDepartment => 'اختر موظفين نشطين من قسمك.';

  @override
  String get assignmentTip =>
      'اختر موظفًا واحدًا أو أكثر، ثم حدد موظفًا مسؤولًا واحدًا.';

  @override
  String get assigneeApiLimit =>
      'لا يمكن إزالة المكلّفين الحاليين باستخدام الواجهة المتاحة.';

  @override
  String get assigneeIneligible =>
      'أصبح أحد المكلّفين الحاليين أو أكثر غير نشط أو غير مؤهل. لا تسمح الواجهة المتاحة بإزالتهم، لذلك تعذر تحديث التعيينات.';

  @override
  String get manageAssignees => 'إدارة المكلّفين';

  @override
  String get close => 'إغلاق';

  @override
  String get noDepartmentOption => 'لا يوجد قسم';

  @override
  String get requestTimedOut =>
      'انتهت مهلة الطلب. تحقق من اتصالك وحاول مرة أخرى.';

  @override
  String get connectionFailed =>
      'تعذر الاتصال بالخادم. تحقق من اتصالك وحاول مرة أخرى.';

  @override
  String get requestFailed => 'تعذر إكمال الطلب.';

  @override
  String get validationFailed => 'يرجى التحقق من المعلومات التي أدخلتها.';

  @override
  String get permissionDenied => 'ليس لديك صلاحية لتنفيذ هذا الإجراء.';

  @override
  String get sessionExpired => 'انتهت صلاحية جلستك. يُرجى تسجيل الدخول مجددًا.';

  @override
  String get resourceNotFound => 'تعذر العثور على العنصر المطلوب.';

  @override
  String get tooManyAttempts => 'محاولات كثيرة. انتظر قليلًا ثم حاول مرة أخرى.';

  @override
  String get serverFailure => 'حدث خطأ في الخادم. حاول مرة أخرى لاحقًا.';

  @override
  String get validationGeneric => 'يرجى التحقق من المعلومات التي أدخلتها.';

  @override
  String get userActionDeactivate => 'إلغاء التفعيل';

  @override
  String get userActionActivate => 'تفعيل';

  @override
  String get deactivateUser => 'إلغاء تفعيل المستخدم';

  @override
  String get activateUser => 'تفعيل المستخدم';

  @override
  String get deactivateUserConfirm => 'هل تريد إلغاء تفعيل المستخدم؟';

  @override
  String get userDeactivateSelf => 'لا يمكنك إلغاء تفعيل حسابك.';

  @override
  String get userDeactivated => 'تم إلغاء تفعيل المستخدم بنجاح.';

  @override
  String get userActivated => 'تم تفعيل المستخدم بنجاح.';

  @override
  String get userUpdatedReadError => 'تعذر قراءة بيانات المستخدم المحدّثة.';

  @override
  String get userSavedReadError => 'تعذر قراءة بيانات المستخدم المحفوظة.';

  @override
  String get lastUpdated => 'آخر تحديث';

  @override
  String get userId => 'معرّف المستخدم';

  @override
  String get filterByRole => 'تصفية حسب الدور';

  @override
  String get filterByStatus => 'تصفية حسب الحالة';

  @override
  String get noUsersYet => 'لا يوجد مستخدمون بعد';

  @override
  String get createUserPrompt => 'أنشئ مستخدمًا للبدء.';

  @override
  String get allAccountStatuses => 'كل حالات الحساب';

  @override
  String get selectRole => 'اختر دورًا.';

  @override
  String get selectSupportedRole => 'اختر دورًا مدعومًا.';

  @override
  String get departmentNotFound => 'لم يتم العثور على القسم.';

  @override
  String get departmentNoAccess => 'ليس لديك صلاحية لعرض هذا القسم.';

  @override
  String get userNoAccess => 'ليس لديك صلاحية لعرض هذا المستخدم.';

  @override
  String get myWorkspace => 'مساحة عملي';

  @override
  String get notAvailableYet => 'غير متاح حاليًا';

  @override
  String get systemOverview => 'نظرة عامة على النظام';

  @override
  String get totalUsers => 'إجمالي المستخدمين';

  @override
  String get employeeStatistics => 'إحصاءات الموظف';

  @override
  String get filters => 'عوامل التصفية';

  @override
  String get fromDate => 'من تاريخ';

  @override
  String get toDate => 'إلى تاريخ';

  @override
  String get employeeStatsEmpty =>
      'لا توجد إحصاءات للموظف وفق عوامل التصفية المحددة.';

  @override
  String get taskReports => 'تقارير المهام';

  @override
  String get createdBy => 'أنشأه';

  @override
  String get updateStatus => 'تحديث الحالة';

  @override
  String usersCount(Object count) {
    return '$count مستخدمين';
  }

  @override
  String userCount(Object count) {
    return 'مستخدم واحد ($count)';
  }

  @override
  String get accountHolderDescription =>
      'أدخل بيانات صاحب الحساب وبيانات تسجيل الدخول.';

  @override
  String get updateAccountInfo => 'تحديث معلومات الحساب';

  @override
  String get addNewAccount => 'إضافة حساب جديد';

  @override
  String get fullName => 'الاسم الكامل';

  @override
  String get userNameRequired => 'أدخل الاسم.';

  @override
  String get newPasswordOptional => 'كلمة مرور جديدة (اختياري)';

  @override
  String get departmentNotRequiredForAdmins => 'القسم (غير مطلوب للمسؤولين)';

  @override
  String get emailEnter => 'أدخل عنوان البريد الإلكتروني.';

  @override
  String get passwordEnter => 'أدخل كلمة المرور.';

  @override
  String get passwordLength => 'يجب أن تتراوح كلمة المرور بين 8 و128 حرفًا.';

  @override
  String get accountCannotDeactivate => 'لا يمكن تعطيل هذا الحساب';

  @override
  String get unnamedUser => 'مستخدم بلا اسم';

  @override
  String get emailNotProvided => 'لم يُقدّم عنوان بريد إلكتروني';

  @override
  String get accountStatus => 'حالة الحساب';

  @override
  String get usersCouldNotLoad => 'تعذّر تحميل المستخدمين.';

  @override
  String get searchNameEmail => 'البحث بالاسم أو البريد الإلكتروني';

  @override
  String get filterByDepartment => 'تصفية حسب القسم';

  @override
  String get noMatchingUsers => 'لا يوجد مستخدمون مطابقون';

  @override
  String get adjustSearchFilters => 'جرّب تعديل البحث أو عوامل التصفية.';

  @override
  String get anyDate => 'أي تاريخ';

  @override
  String totalTasksMetric(Object count) {
    return 'إجمالي المهام: $count';
  }

  @override
  String statusMetric(Object count, Object status) {
    return '$status: $count';
  }

  @override
  String overdueTasksMetric(Object count) {
    return 'المهام المتأخرة: $count';
  }

  @override
  String completionRate(Object rate) {
    return 'نسبة الإنجاز: $rate٪';
  }

  @override
  String assignedTasksMetric(Object count) {
    return 'المهام المسندة: $count';
  }

  @override
  String responsibleTasksMetric(Object count) {
    return 'المهام المسندة إليّ: $count';
  }

  @override
  String overdueAssignedTasksMetric(Object count) {
    return 'المهام المسندة المتأخرة: $count';
  }

  @override
  String get completionRateLabel => 'نسبة الإنجاز';

  @override
  String get reportStatusDistribution => 'توزيع الحالات';

  @override
  String get reportPriorityDistribution => 'توزيع الأولويات';

  @override
  String get completionTransitions => 'انتقالات المهام إلى حالة الإنجاز';

  @override
  String get completionTransitionsDescription =>
      'يعرض هذا المخطط عدد المهام التي انتقلت إلى حالة الإنجاز خلال الفترة المحددة.';

  @override
  String get departmentStatistics => 'إحصاءات الأقسام';

  @override
  String get currentAssignmentsOnly =>
      'تعرض الإحصاءات الحالية فقط الإسنادات النشطة في وقت الطلب.';

  @override
  String get snapshotMetricDescription =>
      'المهام المسندة والمهام المتأخرة ونسبة الإنجاز هي مقاييس حالية. أما عدد المهام المكتملة فيعتمد على الفترة المحددة.';

  @override
  String get noCompletionTransitions =>
      'لم تُسجّل انتقالات إلى حالة الإنجاز ضمن هذه الفترة.';

  @override
  String get adminWorkspace => 'مساحة عمل المسؤول';

  @override
  String get managerWorkspace => 'مساحة عمل مدير القسم';

  @override
  String signedInAs(Object name) {
    return 'تم تسجيل الدخول باسم $name';
  }

  @override
  String get viewTasksAccount => 'عرض المهام وإدارة الحساب.';

  @override
  String chooseDateLabel(Object label) {
    return 'اختيار $label';
  }

  @override
  String get accountIdentityDetails =>
      'أدخل بيانات صاحب الحساب وبيانات تسجيل الدخول.';

  @override
  String get chooseRoleDepartment => 'اختر الدور والقسم المطلوب.';

  @override
  String get assignedUsers => 'المستخدمون المعيّنون';

  @override
  String get refreshComments => 'تحديث التعليقات';

  @override
  String get addComment => 'إضافة تعليق';

  @override
  String get uploadAttachment => 'رفع مرفق';

  @override
  String get departmentId => 'معرّف القسم';

  @override
  String get departmentFormIntro =>
      'Add a recognizable name and optional description.';

  @override
  String get departmentName => 'اسم القسم';

  @override
  String get optionalDescription => 'الوصف (اختياري)';

  @override
  String get refreshDepartments => 'تحديث الأقسام';

  @override
  String get managementSection => 'الإدارة';

  @override
  String get manageAccountsAccess => 'إدارة حسابات الشركة وصلاحيات الوصول.';

  @override
  String get manageDepartmentsDescriptions => 'إدارة أقسام الشركة وأوصافها.';

  @override
  String get taskManagementSection => 'إدارة المهام';

  @override
  String get createTrackWork => 'إنشاء الأعمال ومتابعتها بين الفرق.';

  @override
  String get reviewTaskTrends => 'مراجعة اتجاهات المهام وإحصاءات الفرق.';

  @override
  String get organizationOverview => 'إليك نظرة عامة على مؤسستك.';

  @override
  String get totalDepartmentsLabel => 'إجمالي الأقسام';

  @override
  String get departmentCountExplanation =>
      'يعتمد إجمالي الأقسام على مجموعة بيانات API الكاملة.';

  @override
  String get dashboardStatsUnavailable =>
      'بعض إحصاءات لوحة المعلومات غير متاحة بعد.';

  @override
  String get comingSoonLabel => 'قريبًا';

  @override
  String get trash => 'سلة المهملات';

  @override
  String get trashTasks => 'المهام المحذوفة';

  @override
  String get trashTooltip => 'عرض المهام المحذوفة';

  @override
  String get archive => 'الأرشيف';

  @override
  String get archives => 'الأرشيفات';

  @override
  String get archiveTooltip => 'عرض الأرشيفات';

  @override
  String get restore => 'استعادة';

  @override
  String get restoreTooltip => 'استعادة المهمة';

  @override
  String get forceArchive => 'الأرشفة';

  @override
  String get forceArchiveTooltip => 'أرشفة دائمة للمهمة';

  @override
  String get archiveConfirm => 'أرشفة المهمة؟';

  @override
  String get archiveConfirmDescription =>
      'هذه العملية لا يمكن التراجع عنها. سيتم نقل المهمة إلى الأرشيف بشكل دائم.';

  @override
  String get errorRestoreFailed =>
      'فشل في استعادة المهمة. يُرجى المحاولة مرة أخرى.';

  @override
  String get errorArchiveFailed => 'فشل في الأرشفة. يُرجى المحاولة مرة أخرى.';

  @override
  String get errorRestoreActive => 'يمكن استعادة المهام المحذوفة فقط.';

  @override
  String get errorArchiveActive => 'يمكن أرشفة المهام النشطة فقط.';

  @override
  String get errorNoPermission => 'لا يمكنك أداء هذا الإجراء.';

  @override
  String get loadingArchives => 'جاري تحميل الأرشيفات…';

  @override
  String get emptyArchives => 'لا توجد أرشيفات';

  @override
  String get errorArchives =>
      'فشل في تحميل الأرشيفات. يُرجى المحاولة مرة أخرى.';

  @override
  String get archiveDetail => 'تفاصيل الأرشيف';

  @override
  String get archiveTask => 'المهمة';

  @override
  String get archiveStatus => 'الحالة';

  @override
  String get archivePriority => 'الأولوية';

  @override
  String get archiveCreated => 'مُنشأ';

  @override
  String get archiveArchived => 'أُرشِف';

  @override
  String get archiveArchiver => 'أُرشِف من قبل';

  @override
  String get archiveAssignments => 'المهام المسندة';

  @override
  String get archiveAssignmentResponsible => 'المسؤول';

  @override
  String get archiveComments => 'التعليقات';

  @override
  String get archiveComment => 'تعليق';

  @override
  String get archiveCommentDeleted => 'تعليق محذوف';

  @override
  String get archiveAttachments => 'الملفات المرفقة';

  @override
  String get archiveAttachmentName => 'اسم الملف';

  @override
  String get archiveAttachmentType => 'النوع';

  @override
  String get archiveAttachmentSize => 'الحجم';

  @override
  String get archiveAttachmentUploaded => 'تم الرفع';

  @override
  String get archiveAttachmentCleanup => 'حالة التنظيف';

  @override
  String get archiveAttachmentAttempts => 'المحاولات';

  @override
  String get archiveAttemptedAt => 'المحاولة في';

  @override
  String get archiveCompletedAt => 'تم الانتهاء في';

  @override
  String get noMoreItems => 'لا توجد عناصر إضافية';

  @override
  String get deleteDepartment => 'حذف القسم';

  @override
  String get deleteDepartmentConfirm => 'هل أنت متأكد من حذف هذا القسم؟';

  @override
  String get departmentDeleted => 'تم حذف القسم بنجاح.';

  @override
  String get employeesCountLabel => 'الموظفون';

  @override
  String get tasksCountLabel => 'المهام';

  @override
  String get removeAssignee => 'إزالة المكلف';

  @override
  String get removeAssigneeConfirm => 'هل أنت متأكد من إزالة هذا المكلف؟';

  @override
  String get cannotRemoveResponsible =>
      'لا يمكن إزالة المسؤول الوحيد. يُرجى تعيين مسؤول آخر أولًا.';

  @override
  String get assigneeRemoved => 'تم إزالة المكلف.';

  @override
  String get completedAt => 'تاريخ الإكمال';

  @override
  String get recentActivities => 'الأنشطة الأخيرة';

  @override
  String get recentActivitiesEmpty => 'لا توجد أنشطة حديثة';

  @override
  String get activityCreated => 'إنشاء مهمة';

  @override
  String get activityUpdated => 'تحديث مهمة';

  @override
  String get activityStatusChanged => 'تغيير الحالة';

  @override
  String get activityDueDateChanged => 'تغيير تاريخ الاستحقاق';

  @override
  String get activityPriorityChanged => 'تغيير الأولوية';

  @override
  String get activityDeleted => 'حذف مهمة';

  @override
  String get activityRestored => 'استعادة مهمة';

  @override
  String get activityUnknown => 'نشاط';

  @override
  String get activityBy => 'بواسطة';

  @override
  String get activityOnTask => 'على المهمة';

  @override
  String get recentActivitiesFailed => 'فشل في تحميل الأنشطة الأخيرة';

  @override
  String get retryActivities => 'إعادة تحميل الأنشطة';

  @override
  String get remove => 'إزالة';

  @override
  String get upcomingTasks => 'المهام القادمة';

  @override
  String get upcomingTasksDescription =>
      'المهام المستحقة خلال الأيام الثلاثة القادمة';

  @override
  String get noUpcomingTasks => 'لا توجد مهام قادمة';

  @override
  String get upcomingTasksEmptyDescription =>
      'ستظهر المهام المعيّنة لك ذات تواريخ الاستحقاق في الأيام الثلاثة القادمة هنا.';

  @override
  String get assignedToLabel => 'الموظف المعين';

  @override
  String get notOverdueTasks => 'غير متأخرة';

  @override
  String get sortByLabel => 'ترتيب حسب';

  @override
  String get noSorting => 'بدون ترتيب';

  @override
  String get sortCreatedAt => 'تاريخ الإنشاء';

  @override
  String get sortDueDate => 'تاريخ الاستحقاق';

  @override
  String get sortPriority => 'الأولوية';

  @override
  String get sortStatus => 'الحالة';

  @override
  String get sortTitle => 'العنوان';

  @override
  String get sortDirectionLabel => 'الاتجاه';

  @override
  String get ascending => 'تصاعدي';

  @override
  String get descending => 'تنازلي';

  @override
  String get forgotPassword => 'نسيت كلمة المرور';

  @override
  String get forgotPasswordLink => 'نسيت كلمة المرور؟';

  @override
  String get forgotPasswordTitle => 'إعادة تعيين كلمة المرور';

  @override
  String get forgotPasswordSubtitle =>
      'أدخل بريدك الإلكتروني وسنرسل لك رابط إعادة التعيين.';

  @override
  String get resetPassword => 'إعادة تعيين كلمة المرور';

  @override
  String get resetPasswordTitle => 'أدخل كلمة مرور جديدة';

  @override
  String get resetPasswordSubtitle =>
      'أدخل بريدك الإلكتروني ورمز إعادة التعيين وكلمة المرور الجديدة أدناه.';

  @override
  String get resetLinkSent =>
      'إذا كان هناك حساب لهذا البريد الإلكتروني، فقد تم إرسال رابط إعادة تعيين كلمة المرور.';

  @override
  String get resetAnother => 'إرسال رابط آخر';

  @override
  String get sendResetLinkButton => 'إرسال رابط إعادة التعيين';

  @override
  String get resetToken => 'رمز إعادة التعيين';

  @override
  String get resetTokenHint => 'أدخل الرمز من بريد إعادة التعيين';

  @override
  String get resetTokenRequired => 'الرجاء إدخال رمز إعادة التعيين.';

  @override
  String get newPassword => 'كلمة مرور جديدة';

  @override
  String get confirmPassword => 'تأكيد كلمة المرور';

  @override
  String get passwordsDoNotMatch => 'كلمات المرور غير متطابقة.';

  @override
  String get resetPasswordButton => 'إعادة تعيين كلمة المرور';

  @override
  String get passwordResetSuccess =>
      'تم إعادة تعيين كلمة المرور بنجاح. يُرجى تسجيل الدخول باستخدام كلمة المرور الجديدة.';
}
