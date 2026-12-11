// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Smart Student Planner';

  @override
  String get navHome => 'Home';

  @override
  String get navTasks => 'Tasks';

  @override
  String get navCalendar => 'Calendar';

  @override
  String get navFocus => 'Focus';

  @override
  String get navProfile => 'Profile';

  @override
  String get greeting => 'Welcome back';

  @override
  String get studentName => 'Your name';

  @override
  String get motivation => 'A little progress each day adds up.';

  @override
  String get notificationsLabel => 'Notifications';

  @override
  String get taskOverviewTitle => 'Task overview';

  @override
  String get taskOverviewSubtitle =>
      'Counts reflect all saved tasks in your planner.';

  @override
  String get tasksTotal => 'Total tasks';

  @override
  String tasksCompletedCount(String completed, String total) {
    return '$completed of $total';
  }

  @override
  String get tasksRemaining => 'Tasks remaining';

  @override
  String get quickAdd => 'Quick add';

  @override
  String get dashboardTodayTasksEmpty =>
      'Tasks due today will appear here as you add them.';

  @override
  String get upcomingLectures => 'Upcoming lectures';

  @override
  String get pendingAssignments => 'Pending assignments';

  @override
  String get upcomingDeadlines => 'Upcoming deadlines';

  @override
  String get deadlinesEmptyTitle => 'No upcoming deadlines';

  @override
  String get deadlinesEmptyBody =>
      'Assignment deadlines you add will appear here.';

  @override
  String get tasksCompleted => 'Tasks done';

  @override
  String get quickActions => 'Quick actions';

  @override
  String get quickTasks => 'Tasks';

  @override
  String get quickCalendar => 'Calendar';

  @override
  String get quickFocus => 'Focus';

  @override
  String get quickNotes => 'Notes';

  @override
  String get quickAssistant => 'AI assistant';

  @override
  String get quickLearning => 'Flashcards & quiz';

  @override
  String get assistantTitle => 'AI study assistant';

  @override
  String get assistantDescription =>
      'Ask a question about a subject, or save your study-material summaries here.';

  @override
  String get assistantNewConversation => 'Start a conversation';

  @override
  String get assistantSelectSubject => 'Choose a subject';

  @override
  String get assistantHistory => 'Conversation history';

  @override
  String get assistantEmptyHistory =>
      'Your saved conversations will appear here.';

  @override
  String get assistantChooseSubject =>
      'Add a subject before starting a conversation.';

  @override
  String get assistantTypeMessage => 'Ask a study question';

  @override
  String get assistantAsk => 'Send question';

  @override
  String get assistantSummarize => 'Summarize a PDF';

  @override
  String get assistantGenerateQuestions => 'Generate practice questions';

  @override
  String get assistantPracticePrompt =>
      'Create a short practice quiz from this PDF. Include multiple-choice options, identify each correct answer, and explain it briefly.';

  @override
  String get assistantSelectMaterial => 'Choose study material';

  @override
  String get assistantNoMaterials =>
      'No matching study materials are available.';

  @override
  String get assistantNoMessages =>
      'Ask a question to begin this conversation.';

  @override
  String get assistantError =>
      'The assistant could not respond. Check your connection and try again.';

  @override
  String get assistantUnsupportedMaterial =>
      'AI processing currently supports PDF study materials only.';

  @override
  String get assistantPermissionError =>
      'Your account cannot access that subject or material.';

  @override
  String get assistantRateLimit =>
      'You have reached today\'s AI request limit. Try again tomorrow.';

  @override
  String get assistantInvalidResponse =>
      'The AI response could not be validated. Please try again.';

  @override
  String get assistantDeleteConversation => 'Delete conversation?';

  @override
  String get assistantDeleteConfirmation =>
      'This conversation and its messages will be permanently deleted.';

  @override
  String get flashcardsTitle => 'Flashcards';

  @override
  String get quizzesTitle => 'Quizzes';

  @override
  String get studySubject => 'Subject';

  @override
  String get allSubjects => 'All subjects';

  @override
  String get flashcardAdd => 'Create flashcard';

  @override
  String get flashcardQuestion => 'Question';

  @override
  String get flashcardAnswer => 'Answer';

  @override
  String get flashcardKnown => 'Known';

  @override
  String get flashcardNeedsReview => 'Need review';

  @override
  String flashcardProgress(int known, int total) {
    return '$known of $total cards known';
  }

  @override
  String get flashcardEmpty =>
      'No flashcards yet. Create cards or generate them from a PDF study material.';

  @override
  String get flashcardStartReview => 'Study cards';

  @override
  String get flashcardTapToFlip => 'Tap the card to reveal its answer.';

  @override
  String get flashcardPrevious => 'Previous';

  @override
  String get flashcardNext => 'Next';

  @override
  String get flashcardGenerate => 'Generate from PDF';

  @override
  String flashcardGenerated(int count) {
    return 'Generated and saved $count flashcards.';
  }

  @override
  String get aiGenerationError =>
      'AI generation failed. Check that the selected material is a supported PDF and try again.';

  @override
  String get studySaveError =>
      'The change could not be saved. Check your connection and try again.';

  @override
  String get quizAdd => 'Create quiz';

  @override
  String get quizGenerate => 'Generate quiz from PDF';

  @override
  String get quizEmpty =>
      'No quizzes yet. Create a quiz or generate one from a PDF study material.';

  @override
  String get quizTitle => 'Quiz title';

  @override
  String get quizQuestion => 'Question';

  @override
  String quizOptionNumber(int number) {
    return 'Option $number';
  }

  @override
  String get quizCorrectOption => 'Correct option';

  @override
  String get quizExplanation => 'Explanation (optional)';

  @override
  String get quizCheckAnswer => 'Check answer';

  @override
  String get quizStart => 'Start quiz';

  @override
  String get quizNext => 'Next question';

  @override
  String get quizFinish => 'Finish quiz';

  @override
  String quizScore(int score, int total) {
    return 'Score: $score of $total';
  }

  @override
  String get quizCorrect => 'Correct answer';

  @override
  String get quizIncorrect => 'Not quite';

  @override
  String quizQuestionProgress(int current, int total) {
    return 'Question $current of $total';
  }

  @override
  String quizQuestionCount(int count) {
    return '$count questions';
  }

  @override
  String quizLastScore(int score, int total, int attempts) {
    return 'Last result: $score/$total · $attempts attempts';
  }

  @override
  String get quizAddQuestion => 'Add question';

  @override
  String quizQuestionNumber(int number) {
    return 'Question $number';
  }

  @override
  String get quizYourAnswer => 'Your answer';

  @override
  String get quizCorrectAnswer => 'Correct answer';

  @override
  String get quizNoAnswer => 'No answer';

  @override
  String quizSubjectPerformance(int score, int total, int attempts) {
    return 'Subject performance: $score correct out of $total questions across $attempts attempts';
  }

  @override
  String get backToStudyTools => 'Back to study tools';

  @override
  String get todayTasks => 'Today\'s tasks';

  @override
  String get seeAll => 'See all';

  @override
  String get priorityHigh => 'High';

  @override
  String get priorityMedium => 'Medium';

  @override
  String get priorityLow => 'Low';

  @override
  String get taskStatusComplete => 'Completed';

  @override
  String get taskStatusPending => 'Not completed';

  @override
  String get tasksEmptyTitle => 'No tasks yet';

  @override
  String get tasksEmptyBody =>
      'Start organizing your study life by adding your first task.';

  @override
  String get calendarEmptyTitle => 'Your week, at a glance';

  @override
  String get calendarEmptyBody =>
      'A thoughtful view of your study schedule will live here.';

  @override
  String get calendarMonth => 'Month';

  @override
  String get calendarWeek => 'Week';

  @override
  String get calendarDay => 'Day';

  @override
  String get calendarToday => 'Today';

  @override
  String get calendarNoEvents => 'Nothing scheduled for this day';

  @override
  String get calendarNoEventsBody =>
      'Your tasks, lectures, assignments, and appointments with dates will appear here.';

  @override
  String get calendarAddAppointment => 'Add appointment';

  @override
  String get calendarAppointmentDate => 'Appointment date and time';

  @override
  String get calendarAppointmentDateRequired =>
      'Choose a date and time for this appointment.';

  @override
  String get appointmentLocationOptional => 'Location (optional)';

  @override
  String get calendarPreviousDay => 'Previous day';

  @override
  String get calendarNextDay => 'Next day';

  @override
  String get focusEmptyTitle => 'Find your flow';

  @override
  String get profileHeading => 'Your space';

  @override
  String get profileDescription => 'Make the planner feel like yours.';

  @override
  String get appearance => 'Appearance';

  @override
  String get appearanceDescription => 'Choose how Smart Student Planner looks.';

  @override
  String get theme => 'Theme';

  @override
  String get themeSystem => 'System';

  @override
  String get themeLight => 'Light';

  @override
  String get themeDark => 'Dark';

  @override
  String get language => 'Language';

  @override
  String get languageEnglish => 'English';

  @override
  String get languageArabic => 'Arabic';

  @override
  String get notesHeading => 'Notes';

  @override
  String get notesEmptyTitle => 'A space for your thoughts';

  @override
  String get notesEmptyBody => 'Your study notes will have a home here.';

  @override
  String get backToHome => 'Back to home';

  @override
  String get homePageLabel => 'Home screen';

  @override
  String taskAccessibilityLabel(
    Object title,
    Object subject,
    Object time,
    Object status,
  ) {
    return '$title, $subject, $time, $status';
  }

  @override
  String greetingWithName(Object name) {
    return 'Welcome back, $name';
  }

  @override
  String homeGreetingMorning(Object name) {
    return 'Good morning, $name';
  }

  @override
  String homeGreetingAfternoon(Object name) {
    return 'Good afternoon, $name';
  }

  @override
  String homeGreetingEvening(Object name) {
    return 'Good evening, $name';
  }

  @override
  String get homeTodayProgressLabel => 'Today\'s progress';

  @override
  String get homeNextUp => 'Next up';

  @override
  String get homeNoUpcoming => 'Nothing upcoming';

  @override
  String homeStartsIn(Object duration) {
    return 'Starts in $duration';
  }

  @override
  String get homeOverdueTask => 'You have 1 overdue task';

  @override
  String homeOverdueTasks(int count) {
    return 'You have $count overdue tasks';
  }

  @override
  String get homeAgenda => 'Your schedule';

  @override
  String get homeDueOverdue => 'Overdue';

  @override
  String get homeDueToday => 'Due today';

  @override
  String get homeDueTomorrow => 'Due tomorrow';

  @override
  String homeDueInDays(int days) {
    return 'Due in $days days';
  }

  @override
  String get homeTaskCompleted => 'Task marked as complete';

  @override
  String get undoAction => 'Undo';

  @override
  String get splashTagline => 'Make space for what matters.';

  @override
  String get onboardingSkip => 'Skip';

  @override
  String get onboardingBack => 'Back';

  @override
  String get onboardingNext => 'Next';

  @override
  String get onboardingGetStarted => 'Get started';

  @override
  String onboardingPageIndicator(Object current, Object total) {
    return 'Page $current of $total';
  }

  @override
  String get onboardingLanguage => 'Language';

  @override
  String get onboardingEnglish => 'English';

  @override
  String get onboardingArabic => 'العربية';

  @override
  String get onboardingTitle1 => 'Organize Your Student Life';

  @override
  String get onboardingBody1 =>
      'Manage tasks, lectures, exams, and personal appointments in one place.';

  @override
  String get onboardingTitle2 => 'Plan Your Study Smarter';

  @override
  String get onboardingBody2 =>
      'Organize study time around your real schedule and make room for what matters.';

  @override
  String get onboardingTitle3 => 'Your AI Study Assistant';

  @override
  String get onboardingBody3 =>
      'Plan study sessions, prioritize tasks, organize time, spot schedule conflicts, and build realistic study plans.';

  @override
  String get onboardingTitle4 => 'Everything In One Place';

  @override
  String get onboardingBody4 =>
      'Bring your academic and personal schedules together in one thoughtfully organized app.';

  @override
  String get onboardingVisualTasks => 'Tasks';

  @override
  String get onboardingVisualLectures => 'Lectures';

  @override
  String get onboardingVisualExams => 'Exams';

  @override
  String get onboardingVisualStudy => 'Study time';

  @override
  String get onboardingVisualSchedule => 'Your schedule';

  @override
  String get onboardingVisualFocus => 'Focus time';

  @override
  String get onboardingVisualSmartPlan => 'A plan that fits';

  @override
  String get onboardingVisualAcademic => 'Academic';

  @override
  String get onboardingVisualPersonal => 'Personal';

  @override
  String get authWelcomeBack => 'Welcome back';

  @override
  String get authLoginSubtitle => 'Sign in to pick up where you left off.';

  @override
  String get authCreateAccount => 'Create your account';

  @override
  String get authRegisterSubtitle =>
      'Start with a calmer, more considered study plan.';

  @override
  String get authForgotPasswordTitle => 'Reset your password';

  @override
  String get authForgotPasswordSubtitle =>
      'Enter your email and we\'ll send a password reset link.';

  @override
  String get authFullName => 'Full name';

  @override
  String get authEmail => 'Email address';

  @override
  String get authPassword => 'Password';

  @override
  String get authConfirmPassword => 'Confirm password';

  @override
  String get authLoginAction => 'Sign in';

  @override
  String get authRegisterAction => 'Create account';

  @override
  String get authSendResetAction => 'Send reset link';

  @override
  String get authForgotPasswordAction => 'Forgot password?';

  @override
  String get authNoAccount => 'New to Smart Student Planner?';

  @override
  String get authAlreadyHaveAccount => 'Already have an account?';

  @override
  String get authPasswordHint =>
      'At least 8 characters, including a letter and a number';

  @override
  String get authShowPassword => 'Show password';

  @override
  String get authHidePassword => 'Hide password';

  @override
  String get authResetSent =>
      'If an account exists for this address, a reset link will be sent.';

  @override
  String get authFirebaseNotConfigured =>
      'Email and password sign-in isn\'t enabled for this Firebase project. Enable it in Firebase Console under Authentication > Sign-in method.';

  @override
  String get authInvalidCredentials => 'The email or password is incorrect.';

  @override
  String get authEmailAlreadyInUse =>
      'An account already exists for this email.';

  @override
  String get authWeakPassword => 'Choose a stronger password.';

  @override
  String get authTooManyRequests =>
      'There have been too many attempts. Please wait and try again.';

  @override
  String get authNetworkError =>
      'Couldn\'t connect. Check your internet connection and try again.';

  @override
  String get authUnknownError => 'Something went wrong. Please try again.';

  @override
  String get validationNameRequired => 'Enter your full name.';

  @override
  String get validationEmailRequired => 'Enter your email address.';

  @override
  String get validationEmailInvalid => 'Enter a valid email address.';

  @override
  String get validationPasswordRequired => 'Enter your password.';

  @override
  String get validationPasswordTooShort => 'Use at least 8 characters.';

  @override
  String get validationPasswordNeedsLetter => 'Include at least one letter.';

  @override
  String get validationPasswordNeedsNumber => 'Include at least one number.';

  @override
  String get validationConfirmationRequired => 'Confirm your password.';

  @override
  String get validationPasswordMismatch => 'Your passwords don\'t match.';

  @override
  String get profileSetupTitle => 'Set Up Your Student Profile';

  @override
  String get profileSetupSubtitle =>
      'A few optional details help tailor your study space. You can skip any of these.';

  @override
  String get profileUniversity => 'University / College';

  @override
  String get profileDepartment => 'Department / Major';

  @override
  String get profileAcademicYear => 'Academic year';

  @override
  String get profileAcademicYearHint => 'Select your year';

  @override
  String get profileYear1 => 'Year 1';

  @override
  String get profileYear2 => 'Year 2';

  @override
  String get profileYear3 => 'Year 3';

  @override
  String get profileYear4 => 'Year 4';

  @override
  String get profileYear5Plus => 'Year 5 or later';

  @override
  String get profileStudyTime => 'When do you prefer to study?';

  @override
  String get profileStudyTimeMorning => 'Morning';

  @override
  String get profileStudyTimeAfternoon => 'Afternoon';

  @override
  String get profileStudyTimeEvening => 'Evening';

  @override
  String get profileStudyTimeFlexible => 'Flexible';

  @override
  String get profileStudyGoals => 'What would you like to focus on?';

  @override
  String get profileGoalImproveGrades => 'Improve grades';

  @override
  String get profileGoalOrganizeAssignments => 'Organize assignments';

  @override
  String get profileGoalPrepareForExams => 'Prepare for exams';

  @override
  String get profileGoalBuildStudyHabits => 'Build study habits';

  @override
  String get profileGoalManageUniversitySchedule =>
      'Manage university schedule';

  @override
  String get profileFinish => 'Continue to planner';

  @override
  String get profileSkip => 'Skip for now';

  @override
  String get profileSaved => 'Your profile is ready. Welcome in.';

  @override
  String get profileIdentity => 'Student profile';

  @override
  String get profileSaveError =>
      'Your profile could not be saved. Please try again.';

  @override
  String get profileEditTitle => 'Edit your student profile';

  @override
  String get profileEditSubtitle =>
      'Update your study details and preferences.';

  @override
  String get profileEditAction => 'Edit profile';

  @override
  String get profileSaveChanges => 'Save changes';

  @override
  String get profileSettingsSaved =>
      'Your preference was saved to your profile.';

  @override
  String get profileSettingsCloudError =>
      'This preference is saved on this device, but could not be synced to your profile.';

  @override
  String get profileOfflineCached =>
      'Offline: showing your last synced profile. Changes will need an internet connection to sync.';

  @override
  String get profileLoadErrorTitle => 'Your profile is temporarily unavailable';

  @override
  String get profileLoadError =>
      'We couldn\'t load your student profile. Please try again.';

  @override
  String get profileNetworkError =>
      'Your profile couldn\'t be reached. Check your connection and try again.';

  @override
  String get profilePermissionError =>
      'This account can\'t access that profile. Check your Firebase security rules.';

  @override
  String get firebaseNotConfigured =>
      'Your student profile service isn\'t available right now. Please try again later.';

  @override
  String get authSessionExpired =>
      'Your session has expired. Sign in again to continue.';

  @override
  String get authLogoutAction => 'Sign out';

  @override
  String get retryAction => 'Try again';

  @override
  String get authGoBack => 'Go back';

  @override
  String get taskAdd => 'Add task';

  @override
  String get taskEdit => 'Edit task';

  @override
  String get taskTitle => 'Task title';

  @override
  String get taskDescription => 'Description';

  @override
  String get taskSubjectOptional => 'Subject or course (optional)';

  @override
  String get taskPriority => 'Priority';

  @override
  String get taskDueDate => 'Due date and time';

  @override
  String get taskNoDueDate => 'No due date';

  @override
  String get taskMarkCompleted => 'Mark as completed';

  @override
  String get taskFilterAll => 'All tasks';

  @override
  String get taskFilterOpen => 'Open';

  @override
  String get taskFilterCompleted => 'Completed';

  @override
  String get taskFilterPriority => 'Any priority';

  @override
  String get taskSortBy => 'Sort tasks by';

  @override
  String get plannerSearch => 'Search';

  @override
  String get plannerNoResults => 'No tasks match your search or filters.';

  @override
  String get plannerLoadError =>
      'Couldn\'t load your planner items. Check your connection and try again.';

  @override
  String get plannerSaveError => 'Couldn\'t save this item. Please try again.';

  @override
  String get plannerDeleteError =>
      'Couldn\'t delete this item. Please try again.';

  @override
  String get plannerDeleteTitle => 'Delete item?';

  @override
  String get plannerDeleteConfirm => 'This action can\'t be undone.';

  @override
  String get cancelAction => 'Cancel';

  @override
  String get deleteAction => 'Delete';

  @override
  String get editAction => 'Edit';

  @override
  String get saveAction => 'Save';

  @override
  String get clearAction => 'Clear';

  @override
  String get subjectsTitle => 'Subjects';

  @override
  String get subjectsEmptyTitle => 'No subjects yet';

  @override
  String get subjectsEmptyBody =>
      'Create your own subjects to organize tasks, lectures, and assignments.';

  @override
  String get subjectAdd => 'Add subject';

  @override
  String get subjectEdit => 'Edit subject';

  @override
  String get subjectName => 'Subject name';

  @override
  String get subjectColor => 'Subject color';

  @override
  String get subjectNone => 'No subject';

  @override
  String subjectRelatedCount(int count) {
    return '$count linked items';
  }

  @override
  String subjectDeleteRelated(int count) {
    return 'This subject is linked to $count items. Deleting it won\'t delete those items.';
  }

  @override
  String get lecturesTitle => 'Lectures';

  @override
  String get lecturesEmptyTitle => 'No lectures yet';

  @override
  String get lecturesEmptyBody =>
      'Add your first lecture to keep your class schedule organized.';

  @override
  String get lectureAdd => 'Add lecture';

  @override
  String get lectureEdit => 'Edit lecture';

  @override
  String get lectureLecturerOptional => 'Lecturer (optional)';

  @override
  String get lectureLocationOptional => 'Location (optional)';

  @override
  String get lectureStartTime => 'Date and start time';

  @override
  String get lectureEndTime => 'Date and end time';

  @override
  String get lectureAttachFile => 'Attach lecture material';

  @override
  String get plannerTitle => 'Title';

  @override
  String get plannerUploadError =>
      'The item was saved, but its file could not be uploaded. Check your connection and try again.';

  @override
  String plannerAttachmentCount(int count) {
    return '$count attachments';
  }

  @override
  String get viewAction => 'View details';

  @override
  String get assignmentsTitle => 'Assignments';

  @override
  String get assignmentsEmptyTitle => 'No assignments yet';

  @override
  String get assignmentsEmptyBody =>
      'Add an assignment to keep its description and deadline in one place.';

  @override
  String get assignmentAdd => 'Add assignment';

  @override
  String get assignmentEdit => 'Edit assignment';

  @override
  String get assignmentDeadline => 'Deadline';

  @override
  String get assignmentAttachFile => 'Attach assignment file';

  @override
  String get assignmentStatus => 'Status';

  @override
  String get assignmentStatusPlanned => 'Not started';

  @override
  String get assignmentStatusInProgress => 'In progress';

  @override
  String get assignmentStatusSubmitted => 'Submitted';

  @override
  String get assignmentStatusCompleted => 'Completed';

  @override
  String get appointmentsTitle => 'Appointments';

  @override
  String get appointmentsEmptyTitle => 'No appointments yet';

  @override
  String get appointmentsEmptyBody =>
      'Add personal events to see them alongside your study schedule.';

  @override
  String get appointmentAdd => 'Add appointment';

  @override
  String get appointmentEdit => 'Edit appointment';

  @override
  String get materialsTitle => 'Study materials';

  @override
  String get materialsEmptyTitle => 'No study materials yet';

  @override
  String get materialsEmptyBody =>
      'Upload a study file to keep your resources organized.';

  @override
  String get materialUpload => 'Upload material';

  @override
  String get materialEdit => 'Edit material';

  @override
  String get materialChooseFile => 'Choose a study file';

  @override
  String get materialFileRequired =>
      'Select at least one file before saving study material.';

  @override
  String get materialOpen => 'Open file';

  @override
  String get materialOpenError =>
      'Couldn\'t open this file. Check your connection and try again.';

  @override
  String get materialsSearch => 'Search study materials';

  @override
  String get materialsNoResults => 'No study materials match your search.';

  @override
  String get plannerCollections => 'More planner tools';

  @override
  String get plannerFileTooLarge => 'Choose a file smaller than 10 MB.';

  @override
  String get plannerFileReadError =>
      'This file could not be read. Choose it again.';

  @override
  String get notificationsTitle => 'Notifications';

  @override
  String get notificationsHistoryTab => 'History';

  @override
  String get notificationsSettingsTab => 'Settings';

  @override
  String get notificationsMarkAllRead => 'Mark all as read';

  @override
  String get notificationsMarkRead => 'Mark as read';

  @override
  String get notificationsEmptyTitle => 'No notifications yet';

  @override
  String get notificationsEmptyBody =>
      'Reminders for tasks, assignments, and upcoming lectures will appear here.';

  @override
  String get notificationsLoadError =>
      'Couldn\'t load your notifications. Check your connection and try again.';

  @override
  String get notificationsSaveError =>
      'Couldn\'t save notification settings. Please try again.';

  @override
  String get notificationsPermissionTitle => 'Notifications are turned off';

  @override
  String get notificationsPermissionBody =>
      'Allow notification permission so study reminders can reach you on time.';

  @override
  String get notificationsPermissionAction => 'Allow notifications';

  @override
  String get notificationsExactAlarmTitle => 'Exact reminder timing is off';

  @override
  String get notificationsExactAlarmBody =>
      'Allow exact alarms so reminders arrive at the exact minute you choose.';

  @override
  String get notificationsExactAlarmAction => 'Allow exact timing';

  @override
  String get notificationsOpenSettings => 'System settings';

  @override
  String get notificationsTypesTitle => 'Reminder types';

  @override
  String get notificationsTypesSubtitle =>
      'Choose which study events trigger reminders and how early to notify you.';

  @override
  String get notificationsTaskReminders => 'Task deadline reminders';

  @override
  String get notificationsAssignmentReminders =>
      'Assignment deadline reminders';

  @override
  String get notificationsLectureReminders => 'Upcoming lecture reminders';

  @override
  String get notificationsTimingLabel => 'Remind me';

  @override
  String notificationsTimingMinutes(int minutes) {
    return '$minutes min before';
  }

  @override
  String notificationsTimingHours(int hours) {
    return '$hours hr before';
  }

  @override
  String notificationsTimingDays(int days) {
    return '$days day before';
  }

  @override
  String get notificationsCustomTiming => 'Custom timing';

  @override
  String get notificationsCustomMinutesLabel =>
      'Minutes before event (1–10080)';

  @override
  String get notificationsCustomMinutesInvalid =>
      'Enter a number between 1 and 10080 minutes.';

  @override
  String notificationsScheduledSummary(int count) {
    return '$count upcoming reminders scheduled';
  }

  @override
  String get notificationsSendTest => 'Send test notification';

  @override
  String get notificationsTestTitle => 'Study reminder check';

  @override
  String get notificationsTestBody =>
      'Notifications are working on this device.';

  @override
  String get notificationsTestSent => 'Test notification sent.';

  @override
  String notificationsTaskReminderTitle(Object title) {
    return 'Task due soon: $title';
  }

  @override
  String notificationsAssignmentReminderTitle(Object title) {
    return 'Assignment deadline: $title';
  }

  @override
  String notificationsLectureReminderTitle(Object title) {
    return 'Upcoming lecture: $title';
  }

  @override
  String notificationsReminderTimeBody(Object time) {
    return 'Scheduled for $time';
  }

  @override
  String notificationsUnreadBadge(int count) {
    return '$count unread';
  }

  @override
  String get notificationsProfileSubtitle =>
      'Manage study reminders and alert timing';

  @override
  String get focusSubtitle =>
      'Stay distraction-free with timed study sessions.';

  @override
  String get focusStart => 'Start';

  @override
  String get focusPause => 'Pause';

  @override
  String get focusResume => 'Resume';

  @override
  String get focusReset => 'Reset';

  @override
  String get focusStartAnother => 'Start another';

  @override
  String get focusStatusReady => 'Ready to focus';

  @override
  String get focusStatusRunning => 'Focusing';

  @override
  String get focusStatusPaused => 'Paused';

  @override
  String get focusStatusCompleted => 'Session complete';

  @override
  String get focusCompletedTitle => 'Timer completed!';

  @override
  String get focusCompletedBody =>
      'Great work. Take a short break or start another focus session.';

  @override
  String get focusDurationTitle => 'Session length';

  @override
  String focusDurationMinutes(int minutes) {
    return '$minutes min';
  }

  @override
  String get focusCustomDuration => 'Custom';

  @override
  String get focusCustomMinutesLabel => 'Focus minutes (1–180)';

  @override
  String get focusCustomMinutesInvalid =>
      'Enter a number between 1 and 180 minutes.';

  @override
  String get focusResetToChangeDuration =>
      'Reset the timer to change session length.';

  @override
  String focusSessionsCompleted(int count) {
    return '$count completed';
  }

  @override
  String get focusTaskLabel => 'Focus task (optional)';

  @override
  String get focusNoTaskSelected => 'No specific task';

  @override
  String get focusNoTasksHint =>
      'Open tasks from your planner will appear here so you can focus on one.';

  @override
  String get noteAdd => 'Add note';

  @override
  String get noteEdit => 'Edit note';

  @override
  String get noteDeleteTitle => 'Delete note?';

  @override
  String get noteTitleLabel => 'Title';

  @override
  String get noteContentLabel => 'Content';

  @override
  String get noteTitleRequired => 'Enter a note title.';

  @override
  String get noteContentRequired => 'Enter note content.';

  @override
  String get noteSaved => 'Note saved.';

  @override
  String get noteDeleted => 'Note deleted.';

  @override
  String get notesSearch => 'Search notes';

  @override
  String get notesNoResults => 'No notes match your search.';

  @override
  String get notesLoadError =>
      'Couldn\'t load your notes. Check your connection and try again.';

  @override
  String get notesSaveError => 'Couldn\'t save this note. Please try again.';

  @override
  String get notesDeleteError =>
      'Couldn\'t delete this note. Please try again.';
}
