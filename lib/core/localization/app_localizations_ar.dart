import 'package:material_ui/material_ui.dart';
import 'app_localizations.dart';

class AppLocalizationsAr extends AppLocalizations {
  AppLocalizationsAr() : super(const Locale('ar'));

  @override
  String get appName => 'تيمبو';
  @override
  String get ok => 'حسناً';
  @override
  String get cancel => 'إلغاء';
  @override
  String get save => 'حفظ';
  @override
  String get delete => 'حذف';
  @override
  String get edit => 'تعديل';
  @override
  String get add => 'إضافة';
  @override
  String get close => 'إغلاق';
  @override
  String get confirm => 'تأكيد';
  @override
  String get retry => 'إعادة المحاولة';
  @override
  String get search => 'بحث';
  @override
  String get clear => 'مسح';
  @override
  String get today => 'اليوم';
  @override
  String get tomorrow => 'غداً';
  @override
  String get yesterday => 'أمس';
  @override
  String get none => 'بدون';
  @override
  String get optional => 'اختياري';
  @override
  String get requiredField => 'هذا الحقل مطلوب';
  @override
  String get errorGeneric => 'حدث خطأ غير متوقع. يرجى المحاولة مرة أخرى.';

  @override
  String get navDashboard => 'الرئيسية';
  @override
  String get navTasks => 'المهام';
  @override
  String get navHabits => 'العادات';
  @override
  String get navCalendar => 'التقويم';
  @override
  String get navStats => 'الإحصائيات';
  @override
  String get settings => 'الإعدادات';

  @override
  String get onboardingWelcomeTitle => 'مرحباً بك في تيمبو';
  @override
  String get onboardingWelcomeSubtitle =>
      'نظّم مهامك وعاداتك اليومية ومواعيدك في مكان واحد بهدوء ووضوح.';
  @override
  String get onboardingNameLabel => 'ما اسمك؟';
  @override
  String get onboardingNameHint => 'أدخل اسمك الشخصي';
  @override
  String get onboardingNameError => 'يرجى إدخال اسمك للمتابعة';
  @override
  String get onboardingLanguageTitle => 'اختر اللغة المفضلة';
  @override
  String get onboardingFeatureTasksTitle => 'مهام وتذكيرات دقيقة';
  @override
  String get onboardingFeatureTasksDesc =>
      'رتّب أولوياتك مع التصنيفات والتنبيهات المحلية.';
  @override
  String get onboardingFeatureHabitsTitle => 'بناء العادات اليومية';
  @override
  String get onboardingFeatureHabitsDesc =>
      'تابع التزامك وسلاسل الإنجاز الأسبوعية بسهولة.';
  @override
  String get onboardingFeatureCalendarTitle => 'تقويم وإحصائيات شاملة';
  @override
  String get onboardingFeatureCalendarDesc =>
      'اعرض جدولك اليومي والأسبوعي وراقب تقدمك.';
  @override
  String get onboardingGetStarted => 'ابدأ الآن';
  @override
  String get arabicLabel => 'العربية';
  @override
  String get englishLabel => 'English';

  @override
  String greetingMorning(String name) => 'صباح الخير، $name';
  @override
  String greetingAfternoon(String name) => 'طاب يومك، $name';
  @override
  String greetingEvening(String name) => 'مساء الخير، $name';

  @override
  String get dailyOverview => 'نظرة عامة لليوم';
  @override
  String get dailyProgress => 'تقدم اليوم';
  @override
  String tasksCompletedCount(int done, int total) => '$done من $total مهام';
  @override
  String habitsCompletedCount(int done, int total) => '$done من $total عادات';
  @override
  String get quickAddTask => 'مهمة جديدة';
  @override
  String get quickAddHabit => 'عادة جديدة';
  @override
  String get quickAddEvent => 'موعد جديد';
  @override
  String get todaysTasks => 'مهام اليوم';
  @override
  String get upcomingEvents => 'المواعيد القادمة';
  @override
  String get dailyHabits => 'عادات اليوم';
  @override
  String get upcomingReminders => 'التذكيرات القادمة';
  @override
  String get noTasksToday => 'لا توجد مهام مجدولة لليوم.';
  @override
  String get noUpcomingEvents => 'لا توجد مواعيد قادمة.';
  @override
  String get noHabitsToday => 'لا توجد عادات مجدولة لهذا اليوم.';
  @override
  String get noUpcomingReminders => 'لا توجد تذكيرات نشطة قادمة.';
  @override
  String get seeAll => 'عرض الكل';

  @override
  String get tasksTitle => 'المهام';
  @override
  String get newTask => 'إضافة مهمة';
  @override
  String get editTask => 'تعديل المهمة';
  @override
  String get deleteTaskTitle => 'حذف المهمة';
  @override
  String get deleteTaskMessage => 'هل أنت متأكد من رغبتك في حذف هذه المهمة؟';
  @override
  String get taskTitleLabel => 'عنوان المهمة';
  @override
  String get taskTitleHint => 'مثال: مراجعة محاضرة الخوارزميات';
  @override
  String get taskDescriptionLabel => 'الوصف';
  @override
  String get taskDescriptionHint => 'أضف تفاصيل أو ملاحظات إضافية';
  @override
  String get dueDate => 'التاريخ';
  @override
  String get dueTime => 'الوقت';
  @override
  String get priority => 'الأولوية';
  @override
  String get priorityLow => 'منخفضة';
  @override
  String get priorityMedium => 'متوسطة';
  @override
  String get priorityHigh => 'عالية';
  @override
  String get priorityUrgent => 'عاجلة';
  @override
  String get category => 'التصنيف';
  @override
  String get noCategory => 'بدون تصنيف';
  @override
  String get addCustomCategory => 'تصنيف جديد';
  @override
  String get filterAll => 'الكل';
  @override
  String get filterToday => 'اليوم';
  @override
  String get filterUpcoming => 'القادمة';
  @override
  String get filterCompleted => 'المكتملة';
  @override
  String get filterOverdue => 'المتأخرة';
  @override
  String get searchTasksHint => 'ابحث في المهام...';
  @override
  String get allCategories => 'كل التصنيفات';
  @override
  String get allPriorities => 'كل الأولويات';
  @override
  String get setReminder => 'تفعيل التذكير';
  @override
  String get reminderAtTime => 'عند الموعد';
  @override
  String reminderMinutesBefore(int minutes) => 'قبل الموعد بـ $minutes دقيقة';
  @override
  String get emptyTasksTitle => 'لا توجد مهام مطابقة';
  @override
  String get emptyTasksSubtitle =>
      'أضف مهمة جديدة أو جرّب تغيير خيارات التصفية والبحث.';
  @override
  String get overdueBadge => 'متأخرة';

  @override
  String get categoriesTitle => 'إدارة التصنيفات';
  @override
  String get newCategory => 'تصنيف جديد';
  @override
  String get editCategory => 'تعديل التصنيف';
  @override
  String get deleteCategoryTitle => 'حذف التصنيف';
  @override
  String get deleteCategoryMessage =>
      'سيتم حذف التصنيف مع الإبقاء على المهام المرتبطة به دون تصنيف.';
  @override
  String get categoryNameLabel => 'اسم التصنيف';
  @override
  String get categoryNameHint => 'مثال: مشاريع الجامعة';
  @override
  String get chooseColor => 'اختر اللون';
  @override
  String get chooseIcon => 'اختر الأيقونة';

  @override
  String get habitsTitle => 'العادات اليومية';
  @override
  String get newHabit => 'إضافة عادة';
  @override
  String get editHabit => 'تعديل العادة';
  @override
  String get deleteHabitTitle => 'حذف العادة';
  @override
  String get deleteHabitMessage =>
      'سيتم حذف هذه العادة وسجل إنجازاتها بالكامل.';
  @override
  String get habitNameLabel => 'اسم العادة';
  @override
  String get habitNameHint => 'مثال: قراءة ٢٠ صفحة';
  @override
  String get repeatDays => 'أيام التكرار';
  @override
  String get selectAtLeastOneDay => 'اختر يوماً واحداً على الأقل';
  @override
  String get everyDay => 'كل يوم';
  @override
  String get currentStreak => 'السلسلة الحالية';
  @override
  String get longestStreak => 'أطول سلسلة';
  @override
  String daysStreak(int days) => '$days يوم';
  @override
  String get weeklyProgress => 'التقدم الأسبوعي';
  @override
  String get completionHistory => 'سجل الإنجاز (آخر ٢٨ يوماً)';
  @override
  String get habitReminder => 'تذكير يومي للعادة';
  @override
  String get emptyHabitsTitle => 'ابدأ ببناء عاداتك';
  @override
  String get emptyHabitsSubtitle =>
      'أضف عادات مثل الدراسة أو القراءة أو شرب الماء وتابع استمراريتك.';
  @override
  String get habitCompletedToday => 'أنجزت اليوم';
  @override
  String get markDone => 'إنجاز';
  @override
  String get scheduledToday => 'مجدولة اليوم';
  @override
  String get allHabits => 'جميع العادات';
  @override
  String get habitSuggestionsLabel => 'اقتراحات سريعة';
  @override
  List<String> get habitSuggestions => const <String>[
    'الدراسة',
    'القراءة',
    'الرياضة',
    'شرب الماء',
  ];

  @override
  List<String> get weekdayShortNames => const <String>[
    'إث',
    'ثل',
    'أر',
    'خم',
    'جم',
    'سب',
    'أح',
  ];

  @override
  String weekdayShort(int isoWeekday) =>
      weekdayShortNames[(isoWeekday - 1).clamp(0, 6)];

  @override
  String get calendarTitle => 'التقويم';
  @override
  String get monthView => 'شهري';
  @override
  String get weekView => 'أسبوعي';
  @override
  String get dayView => 'يومي';
  @override
  String get agendaForDate => 'جدول اليوم المحدد';
  @override
  String get emptyAgendaTitle => 'يوم هادئ';
  @override
  String get emptyAgendaSubtitle =>
      'لا توجد مهام أو مواعيد مسجلة لهذا التاريخ.';
  @override
  String get newEvent => 'إضافة موعد';
  @override
  String get editEvent => 'تعديل الموعد';
  @override
  String get deleteEventTitle => 'حذف الموعد';
  @override
  String get deleteEventMessage => 'هل أنت متأكد من حذف هذا الموعد؟';
  @override
  String get eventTitleLabel => 'عنوان الموعد';
  @override
  String get eventTitleHint => 'مثال: اجتماع فريق المشروع';
  @override
  String get eventDescriptionLabel => 'الوصف';
  @override
  String get eventDate => 'تاريخ الموعد';
  @override
  String get startTime => 'وقت البدء';
  @override
  String get endTime => 'وقت الانتهاء';
  @override
  String get invalidTimeRange => 'يجب أن يكون وقت الانتهاء بعد وقت البدء';
  @override
  String get locationLabel => 'الموقع';
  @override
  String get locationHint => 'مثال: القاعة ٣ أو عبر الإنترنت';
  @override
  String get eventBadge => 'موعد';
  @override
  String get taskBadge => 'مهمة';

  @override
  String get statsTitle => 'إحصائيات الإنتاجية';
  @override
  String get tasksCompleted => 'المهام المنجزة';
  @override
  String get tasksRemaining => 'المهام المتبقية';
  @override
  String get completionRate => 'معدل الإنجاز';
  @override
  String get habitConsistency => 'الالتزام بالعادات';
  @override
  String get bestStreak => 'أفضل سلسلة';
  @override
  String get weeklyProductivity => 'الإنتاجية الأسبوعية';
  @override
  String get dailyTrend => 'اتجاه الإنجاز اليومي (آخر ٧ أيام)';
  @override
  String get habitBreakdown => 'أداء العادات';
  @override
  String get emptyStatsTitle => 'لا توجد بيانات كافية بعد';
  @override
  String get emptyStatsSubtitle =>
      'أضف بعض المهام أو العادات وابدأ بإنجازها لتظهر إحصائياتك الحقيقية هنا.';
  @override
  String last7DaysCompleted(int count) => '$count إنجاز خلال آخر ٧ أيام';

  @override
  String get settingsTitle => 'الإعدادات';
  @override
  String get profileSection => 'الملف الشخصي';
  @override
  String get userNameLabel => 'الاسم';
  @override
  String get editNameTitle => 'تعديل الاسم';
  @override
  String get appearanceSection => 'المظهر واللغة';
  @override
  String get languageLabel => 'اللغة';
  @override
  String get themeLabel => 'السمة';
  @override
  String get themeDark => 'داكن';
  @override
  String get themeLight => 'فاتح';
  @override
  String get themeSystem => 'تلقائي (النظام)';
  @override
  String get notificationsSection => 'الإشعارات والتذكيرات';
  @override
  String get enableNotifications => 'تفعيل الإشعارات';
  @override
  String get taskRemindersToggle => 'تذكيرات المهام';
  @override
  String get eventRemindersToggle => 'تذكيرات المواعيد';
  @override
  String get habitRemindersToggle => 'تذكيرات العادات';
  @override
  String get notificationPermissionStatus => 'حالة إذن الإشعارات';
  @override
  String get permissionGranted => 'ممنوح';
  @override
  String get permissionMissing => 'غير مفعّل';
  @override
  String get requestPermission => 'منح الإذن';
  @override
  String get exactAlarmPermission => 'إذن التنبيهات الدقيقة';
  @override
  String get rescheduleReminders => 'إعادة جدولة التذكيرات';
  @override
  String get remindersRescheduledMessage => 'تمت إعادة جدولة التذكيرات النشطة.';
  @override
  String get dataSection => 'البيانات والتصنيفات';
  @override
  String get manageCategories => 'إدارة التصنيفات';
  @override
  String get localDataSummary => 'ملخص البيانات المحلية';
  @override
  String localDataCounts(int tasks, int events, int habits) =>
      '$tasks مهمة • $events موعد • $habits عادة';
  @override
  String get clearAllData => 'مسح جميع البيانات المحلية';
  @override
  String get clearAllDataTitle => 'مسح كافة البيانات';
  @override
  String get clearAllDataMessage =>
      'سيتم حذف جميع المهام والمواعيد والعادات والتصنيفات المخصصة نهائياً من الجهاز.';
  @override
  String get dataClearedMessage => 'تم مسح جميع البيانات المحلية بنجاح.';
  @override
  String get aboutSection => 'حول التطبيق';
  @override
  String get aboutTempoDesc =>
      'تيمبو تطبيق شخصي لإدارة الوقت والمهام والعادات يعمل محلياً بالكامل دون الحاجة للإنترنت.';
  @override
  String get versionLabel => 'الإصدار';
  @override
  String get storageModeLabel => 'التخزين';
  @override
  String get storageModeValue => 'محلي فقط (SQLite)';

  @override
  String get notifTaskChannelName => 'تذكيرات المهام';
  @override
  String get notifTaskChannelDesc => 'تنبيهات مواعيد استحقاق المهام';
  @override
  String get notifEventChannelName => 'تذكيرات المواعيد';
  @override
  String get notifEventChannelDesc => 'تنبيهات الأحداث والمواعيد القادمة';
  @override
  String get notifHabitChannelName => 'تذكيرات العادات';
  @override
  String get notifHabitChannelDesc => 'تنبيهات يومية للالتزام بالعادات';
  @override
  String get notifTaskReminderTitle => 'تذكير بمهمة';
  @override
  String get notifEventReminderTitle => 'تذكير بموعد';
  @override
  String get notifHabitReminderTitle => 'حان وقت عادتك';
  @override
  String notifHabitReminderBody(String habitName) =>
      'حافظ على سلسلتك وأنجز: $habitName';
}
