import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_ar.dart';
import 'app_localizations_en.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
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

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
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
    Locale('ar'),
    Locale('en'),
  ];

  /// No description provided for @appTitle.
  ///
  /// In en, this message translates to:
  /// **'Smart Student Planner'**
  String get appTitle;

  /// No description provided for @navHome.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get navHome;

  /// No description provided for @navTasks.
  ///
  /// In en, this message translates to:
  /// **'Tasks'**
  String get navTasks;

  /// No description provided for @navCalendar.
  ///
  /// In en, this message translates to:
  /// **'Calendar'**
  String get navCalendar;

  /// No description provided for @navFocus.
  ///
  /// In en, this message translates to:
  /// **'Focus'**
  String get navFocus;

  /// No description provided for @navProfile.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get navProfile;

  /// No description provided for @greeting.
  ///
  /// In en, this message translates to:
  /// **'Welcome back'**
  String get greeting;

  /// No description provided for @studentName.
  ///
  /// In en, this message translates to:
  /// **'Your name'**
  String get studentName;

  /// No description provided for @motivation.
  ///
  /// In en, this message translates to:
  /// **'A little progress each day adds up.'**
  String get motivation;

  /// No description provided for @notificationsLabel.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get notificationsLabel;

  /// No description provided for @taskOverviewTitle.
  ///
  /// In en, this message translates to:
  /// **'Task overview'**
  String get taskOverviewTitle;

  /// No description provided for @taskOverviewSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Counts reflect all saved tasks in your planner.'**
  String get taskOverviewSubtitle;

  /// No description provided for @tasksTotal.
  ///
  /// In en, this message translates to:
  /// **'Total tasks'**
  String get tasksTotal;

  /// No description provided for @tasksCompletedCount.
  ///
  /// In en, this message translates to:
  /// **'{completed} of {total}'**
  String tasksCompletedCount(String completed, String total);

  /// No description provided for @tasksRemaining.
  ///
  /// In en, this message translates to:
  /// **'Tasks remaining'**
  String get tasksRemaining;

  /// No description provided for @quickAdd.
  ///
  /// In en, this message translates to:
  /// **'Quick add'**
  String get quickAdd;

  /// No description provided for @dashboardTodayTasksEmpty.
  ///
  /// In en, this message translates to:
  /// **'Tasks due today will appear here as you add them.'**
  String get dashboardTodayTasksEmpty;

  /// No description provided for @upcomingLectures.
  ///
  /// In en, this message translates to:
  /// **'Upcoming lectures'**
  String get upcomingLectures;

  /// No description provided for @pendingAssignments.
  ///
  /// In en, this message translates to:
  /// **'Pending assignments'**
  String get pendingAssignments;

  /// No description provided for @upcomingDeadlines.
  ///
  /// In en, this message translates to:
  /// **'Upcoming deadlines'**
  String get upcomingDeadlines;

  /// No description provided for @deadlinesEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No upcoming deadlines'**
  String get deadlinesEmptyTitle;

  /// No description provided for @deadlinesEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'Assignment deadlines you add will appear here.'**
  String get deadlinesEmptyBody;

  /// No description provided for @tasksCompleted.
  ///
  /// In en, this message translates to:
  /// **'Tasks done'**
  String get tasksCompleted;

  /// No description provided for @quickActions.
  ///
  /// In en, this message translates to:
  /// **'Quick actions'**
  String get quickActions;

  /// No description provided for @quickTasks.
  ///
  /// In en, this message translates to:
  /// **'Tasks'**
  String get quickTasks;

  /// No description provided for @quickCalendar.
  ///
  /// In en, this message translates to:
  /// **'Calendar'**
  String get quickCalendar;

  /// No description provided for @quickFocus.
  ///
  /// In en, this message translates to:
  /// **'Focus'**
  String get quickFocus;

  /// No description provided for @quickNotes.
  ///
  /// In en, this message translates to:
  /// **'Notes'**
  String get quickNotes;

  /// No description provided for @quickAssistant.
  ///
  /// In en, this message translates to:
  /// **'AI assistant'**
  String get quickAssistant;

  /// No description provided for @quickLearning.
  ///
  /// In en, this message translates to:
  /// **'Flashcards & quiz'**
  String get quickLearning;

  /// No description provided for @assistantTitle.
  ///
  /// In en, this message translates to:
  /// **'AI study assistant'**
  String get assistantTitle;

  /// No description provided for @assistantDescription.
  ///
  /// In en, this message translates to:
  /// **'Ask a question about a subject, or save your study-material summaries here.'**
  String get assistantDescription;

  /// No description provided for @assistantNewConversation.
  ///
  /// In en, this message translates to:
  /// **'Start a conversation'**
  String get assistantNewConversation;

  /// No description provided for @assistantSelectSubject.
  ///
  /// In en, this message translates to:
  /// **'Choose a subject'**
  String get assistantSelectSubject;

  /// No description provided for @assistantHistory.
  ///
  /// In en, this message translates to:
  /// **'Conversation history'**
  String get assistantHistory;

  /// No description provided for @assistantEmptyHistory.
  ///
  /// In en, this message translates to:
  /// **'Your saved conversations will appear here.'**
  String get assistantEmptyHistory;

  /// No description provided for @assistantChooseSubject.
  ///
  /// In en, this message translates to:
  /// **'Add a subject before starting a conversation.'**
  String get assistantChooseSubject;

  /// No description provided for @assistantTypeMessage.
  ///
  /// In en, this message translates to:
  /// **'Ask a study question'**
  String get assistantTypeMessage;

  /// No description provided for @assistantAsk.
  ///
  /// In en, this message translates to:
  /// **'Send question'**
  String get assistantAsk;

  /// No description provided for @assistantSummarize.
  ///
  /// In en, this message translates to:
  /// **'Summarize a PDF'**
  String get assistantSummarize;

  /// No description provided for @assistantGenerateQuestions.
  ///
  /// In en, this message translates to:
  /// **'Generate practice questions'**
  String get assistantGenerateQuestions;

  /// No description provided for @assistantPracticePrompt.
  ///
  /// In en, this message translates to:
  /// **'Create a short practice quiz from this PDF. Include multiple-choice options, identify each correct answer, and explain it briefly.'**
  String get assistantPracticePrompt;

  /// No description provided for @assistantSelectMaterial.
  ///
  /// In en, this message translates to:
  /// **'Choose study material'**
  String get assistantSelectMaterial;

  /// No description provided for @assistantNoMaterials.
  ///
  /// In en, this message translates to:
  /// **'No matching study materials are available.'**
  String get assistantNoMaterials;

  /// No description provided for @assistantNoMessages.
  ///
  /// In en, this message translates to:
  /// **'Ask a question to begin this conversation.'**
  String get assistantNoMessages;

  /// No description provided for @assistantError.
  ///
  /// In en, this message translates to:
  /// **'The assistant could not respond. Check your connection and try again.'**
  String get assistantError;

  /// No description provided for @assistantUnsupportedMaterial.
  ///
  /// In en, this message translates to:
  /// **'AI processing currently supports PDF study materials only.'**
  String get assistantUnsupportedMaterial;

  /// No description provided for @assistantPermissionError.
  ///
  /// In en, this message translates to:
  /// **'Your account cannot access that subject or material.'**
  String get assistantPermissionError;

  /// No description provided for @assistantRateLimit.
  ///
  /// In en, this message translates to:
  /// **'You have reached today\'s AI request limit. Try again tomorrow.'**
  String get assistantRateLimit;

  /// No description provided for @assistantInvalidResponse.
  ///
  /// In en, this message translates to:
  /// **'The AI response could not be validated. Please try again.'**
  String get assistantInvalidResponse;

  /// No description provided for @assistantDeleteConversation.
  ///
  /// In en, this message translates to:
  /// **'Delete conversation?'**
  String get assistantDeleteConversation;

  /// No description provided for @assistantDeleteConfirmation.
  ///
  /// In en, this message translates to:
  /// **'This conversation and its messages will be permanently deleted.'**
  String get assistantDeleteConfirmation;

  /// No description provided for @flashcardsTitle.
  ///
  /// In en, this message translates to:
  /// **'Flashcards'**
  String get flashcardsTitle;

  /// No description provided for @quizzesTitle.
  ///
  /// In en, this message translates to:
  /// **'Quizzes'**
  String get quizzesTitle;

  /// No description provided for @studySubject.
  ///
  /// In en, this message translates to:
  /// **'Subject'**
  String get studySubject;

  /// No description provided for @allSubjects.
  ///
  /// In en, this message translates to:
  /// **'All subjects'**
  String get allSubjects;

  /// No description provided for @flashcardAdd.
  ///
  /// In en, this message translates to:
  /// **'Create flashcard'**
  String get flashcardAdd;

  /// No description provided for @flashcardQuestion.
  ///
  /// In en, this message translates to:
  /// **'Question'**
  String get flashcardQuestion;

  /// No description provided for @flashcardAnswer.
  ///
  /// In en, this message translates to:
  /// **'Answer'**
  String get flashcardAnswer;

  /// No description provided for @flashcardKnown.
  ///
  /// In en, this message translates to:
  /// **'Known'**
  String get flashcardKnown;

  /// No description provided for @flashcardNeedsReview.
  ///
  /// In en, this message translates to:
  /// **'Need review'**
  String get flashcardNeedsReview;

  /// No description provided for @flashcardProgress.
  ///
  /// In en, this message translates to:
  /// **'{known} of {total} cards known'**
  String flashcardProgress(int known, int total);

  /// No description provided for @flashcardEmpty.
  ///
  /// In en, this message translates to:
  /// **'No flashcards yet. Create cards or generate them from a PDF study material.'**
  String get flashcardEmpty;

  /// No description provided for @flashcardStartReview.
  ///
  /// In en, this message translates to:
  /// **'Study cards'**
  String get flashcardStartReview;

  /// No description provided for @flashcardTapToFlip.
  ///
  /// In en, this message translates to:
  /// **'Tap the card to reveal its answer.'**
  String get flashcardTapToFlip;

  /// No description provided for @flashcardPrevious.
  ///
  /// In en, this message translates to:
  /// **'Previous'**
  String get flashcardPrevious;

  /// No description provided for @flashcardNext.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get flashcardNext;

  /// No description provided for @flashcardGenerate.
  ///
  /// In en, this message translates to:
  /// **'Generate from PDF'**
  String get flashcardGenerate;

  /// No description provided for @flashcardGenerated.
  ///
  /// In en, this message translates to:
  /// **'Generated and saved {count} flashcards.'**
  String flashcardGenerated(int count);

  /// No description provided for @aiGenerationError.
  ///
  /// In en, this message translates to:
  /// **'AI generation failed. Check that the selected material is a supported PDF and try again.'**
  String get aiGenerationError;

  /// No description provided for @studySaveError.
  ///
  /// In en, this message translates to:
  /// **'The change could not be saved. Check your connection and try again.'**
  String get studySaveError;

  /// No description provided for @quizAdd.
  ///
  /// In en, this message translates to:
  /// **'Create quiz'**
  String get quizAdd;

  /// No description provided for @quizGenerate.
  ///
  /// In en, this message translates to:
  /// **'Generate quiz from PDF'**
  String get quizGenerate;

  /// No description provided for @quizEmpty.
  ///
  /// In en, this message translates to:
  /// **'No quizzes yet. Create a quiz or generate one from a PDF study material.'**
  String get quizEmpty;

  /// No description provided for @quizTitle.
  ///
  /// In en, this message translates to:
  /// **'Quiz title'**
  String get quizTitle;

  /// No description provided for @quizQuestion.
  ///
  /// In en, this message translates to:
  /// **'Question'**
  String get quizQuestion;

  /// No description provided for @quizOptionNumber.
  ///
  /// In en, this message translates to:
  /// **'Option {number}'**
  String quizOptionNumber(int number);

  /// No description provided for @quizCorrectOption.
  ///
  /// In en, this message translates to:
  /// **'Correct option'**
  String get quizCorrectOption;

  /// No description provided for @quizExplanation.
  ///
  /// In en, this message translates to:
  /// **'Explanation (optional)'**
  String get quizExplanation;

  /// No description provided for @quizCheckAnswer.
  ///
  /// In en, this message translates to:
  /// **'Check answer'**
  String get quizCheckAnswer;

  /// No description provided for @quizStart.
  ///
  /// In en, this message translates to:
  /// **'Start quiz'**
  String get quizStart;

  /// No description provided for @quizNext.
  ///
  /// In en, this message translates to:
  /// **'Next question'**
  String get quizNext;

  /// No description provided for @quizFinish.
  ///
  /// In en, this message translates to:
  /// **'Finish quiz'**
  String get quizFinish;

  /// No description provided for @quizScore.
  ///
  /// In en, this message translates to:
  /// **'Score: {score} of {total}'**
  String quizScore(int score, int total);

  /// No description provided for @quizCorrect.
  ///
  /// In en, this message translates to:
  /// **'Correct answer'**
  String get quizCorrect;

  /// No description provided for @quizIncorrect.
  ///
  /// In en, this message translates to:
  /// **'Not quite'**
  String get quizIncorrect;

  /// No description provided for @quizQuestionProgress.
  ///
  /// In en, this message translates to:
  /// **'Question {current} of {total}'**
  String quizQuestionProgress(int current, int total);

  /// No description provided for @quizQuestionCount.
  ///
  /// In en, this message translates to:
  /// **'{count} questions'**
  String quizQuestionCount(int count);

  /// No description provided for @quizLastScore.
  ///
  /// In en, this message translates to:
  /// **'Last result: {score}/{total} · {attempts} attempts'**
  String quizLastScore(int score, int total, int attempts);

  /// No description provided for @quizAddQuestion.
  ///
  /// In en, this message translates to:
  /// **'Add question'**
  String get quizAddQuestion;

  /// No description provided for @quizQuestionNumber.
  ///
  /// In en, this message translates to:
  /// **'Question {number}'**
  String quizQuestionNumber(int number);

  /// No description provided for @quizYourAnswer.
  ///
  /// In en, this message translates to:
  /// **'Your answer'**
  String get quizYourAnswer;

  /// No description provided for @quizCorrectAnswer.
  ///
  /// In en, this message translates to:
  /// **'Correct answer'**
  String get quizCorrectAnswer;

  /// No description provided for @quizNoAnswer.
  ///
  /// In en, this message translates to:
  /// **'No answer'**
  String get quizNoAnswer;

  /// No description provided for @quizSubjectPerformance.
  ///
  /// In en, this message translates to:
  /// **'Subject performance: {score} correct out of {total} questions across {attempts} attempts'**
  String quizSubjectPerformance(int score, int total, int attempts);

  /// No description provided for @backToStudyTools.
  ///
  /// In en, this message translates to:
  /// **'Back to study tools'**
  String get backToStudyTools;

  /// No description provided for @todayTasks.
  ///
  /// In en, this message translates to:
  /// **'Today\'s tasks'**
  String get todayTasks;

  /// No description provided for @seeAll.
  ///
  /// In en, this message translates to:
  /// **'See all'**
  String get seeAll;

  /// No description provided for @priorityHigh.
  ///
  /// In en, this message translates to:
  /// **'High'**
  String get priorityHigh;

  /// No description provided for @priorityMedium.
  ///
  /// In en, this message translates to:
  /// **'Medium'**
  String get priorityMedium;

  /// No description provided for @priorityLow.
  ///
  /// In en, this message translates to:
  /// **'Low'**
  String get priorityLow;

  /// No description provided for @taskStatusComplete.
  ///
  /// In en, this message translates to:
  /// **'Completed'**
  String get taskStatusComplete;

  /// No description provided for @taskStatusPending.
  ///
  /// In en, this message translates to:
  /// **'Not completed'**
  String get taskStatusPending;

  /// No description provided for @tasksEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No tasks yet'**
  String get tasksEmptyTitle;

  /// No description provided for @tasksEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'Start organizing your study life by adding your first task.'**
  String get tasksEmptyBody;

  /// No description provided for @calendarEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'Your week, at a glance'**
  String get calendarEmptyTitle;

  /// No description provided for @calendarEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'A thoughtful view of your study schedule will live here.'**
  String get calendarEmptyBody;

  /// No description provided for @calendarMonth.
  ///
  /// In en, this message translates to:
  /// **'Month'**
  String get calendarMonth;

  /// No description provided for @calendarWeek.
  ///
  /// In en, this message translates to:
  /// **'Week'**
  String get calendarWeek;

  /// No description provided for @calendarDay.
  ///
  /// In en, this message translates to:
  /// **'Day'**
  String get calendarDay;

  /// No description provided for @calendarToday.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get calendarToday;

  /// No description provided for @calendarNoEvents.
  ///
  /// In en, this message translates to:
  /// **'Nothing scheduled for this day'**
  String get calendarNoEvents;

  /// No description provided for @calendarNoEventsBody.
  ///
  /// In en, this message translates to:
  /// **'Your tasks, lectures, assignments, and appointments with dates will appear here.'**
  String get calendarNoEventsBody;

  /// No description provided for @calendarAddAppointment.
  ///
  /// In en, this message translates to:
  /// **'Add appointment'**
  String get calendarAddAppointment;

  /// No description provided for @calendarAppointmentDate.
  ///
  /// In en, this message translates to:
  /// **'Appointment date and time'**
  String get calendarAppointmentDate;

  /// No description provided for @calendarAppointmentDateRequired.
  ///
  /// In en, this message translates to:
  /// **'Choose a date and time for this appointment.'**
  String get calendarAppointmentDateRequired;

  /// No description provided for @appointmentLocationOptional.
  ///
  /// In en, this message translates to:
  /// **'Location (optional)'**
  String get appointmentLocationOptional;

  /// No description provided for @calendarPreviousDay.
  ///
  /// In en, this message translates to:
  /// **'Previous day'**
  String get calendarPreviousDay;

  /// No description provided for @calendarNextDay.
  ///
  /// In en, this message translates to:
  /// **'Next day'**
  String get calendarNextDay;

  /// No description provided for @focusEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'Find your flow'**
  String get focusEmptyTitle;

  /// No description provided for @profileHeading.
  ///
  /// In en, this message translates to:
  /// **'Your space'**
  String get profileHeading;

  /// No description provided for @profileDescription.
  ///
  /// In en, this message translates to:
  /// **'Make the planner feel like yours.'**
  String get profileDescription;

  /// No description provided for @appearance.
  ///
  /// In en, this message translates to:
  /// **'Appearance'**
  String get appearance;

  /// No description provided for @appearanceDescription.
  ///
  /// In en, this message translates to:
  /// **'Choose how Smart Student Planner looks.'**
  String get appearanceDescription;

  /// No description provided for @theme.
  ///
  /// In en, this message translates to:
  /// **'Theme'**
  String get theme;

  /// No description provided for @themeSystem.
  ///
  /// In en, this message translates to:
  /// **'System'**
  String get themeSystem;

  /// No description provided for @themeLight.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get themeLight;

  /// No description provided for @themeDark.
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get themeDark;

  /// No description provided for @language.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get language;

  /// No description provided for @languageEnglish.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get languageEnglish;

  /// No description provided for @languageArabic.
  ///
  /// In en, this message translates to:
  /// **'Arabic'**
  String get languageArabic;

  /// No description provided for @notesHeading.
  ///
  /// In en, this message translates to:
  /// **'Notes'**
  String get notesHeading;

  /// No description provided for @notesEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'A space for your thoughts'**
  String get notesEmptyTitle;

  /// No description provided for @notesEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'Your study notes will have a home here.'**
  String get notesEmptyBody;

  /// No description provided for @backToHome.
  ///
  /// In en, this message translates to:
  /// **'Back to home'**
  String get backToHome;

  /// No description provided for @homePageLabel.
  ///
  /// In en, this message translates to:
  /// **'Home screen'**
  String get homePageLabel;

  /// No description provided for @taskAccessibilityLabel.
  ///
  /// In en, this message translates to:
  /// **'{title}, {subject}, {time}, {status}'**
  String taskAccessibilityLabel(
    Object title,
    Object subject,
    Object time,
    Object status,
  );

  /// No description provided for @greetingWithName.
  ///
  /// In en, this message translates to:
  /// **'Welcome back, {name}'**
  String greetingWithName(Object name);

  /// No description provided for @homeGreetingMorning.
  ///
  /// In en, this message translates to:
  /// **'Good morning, {name}'**
  String homeGreetingMorning(Object name);

  /// No description provided for @homeGreetingAfternoon.
  ///
  /// In en, this message translates to:
  /// **'Good afternoon, {name}'**
  String homeGreetingAfternoon(Object name);

  /// No description provided for @homeGreetingEvening.
  ///
  /// In en, this message translates to:
  /// **'Good evening, {name}'**
  String homeGreetingEvening(Object name);

  /// No description provided for @homeTodayProgressLabel.
  ///
  /// In en, this message translates to:
  /// **'Today\'s progress'**
  String get homeTodayProgressLabel;

  /// No description provided for @homeNextUp.
  ///
  /// In en, this message translates to:
  /// **'Next up'**
  String get homeNextUp;

  /// No description provided for @homeNoUpcoming.
  ///
  /// In en, this message translates to:
  /// **'Nothing upcoming'**
  String get homeNoUpcoming;

  /// No description provided for @homeStartsIn.
  ///
  /// In en, this message translates to:
  /// **'Starts in {duration}'**
  String homeStartsIn(Object duration);

  /// No description provided for @homeOverdueTask.
  ///
  /// In en, this message translates to:
  /// **'You have 1 overdue task'**
  String get homeOverdueTask;

  /// No description provided for @homeOverdueTasks.
  ///
  /// In en, this message translates to:
  /// **'You have {count} overdue tasks'**
  String homeOverdueTasks(int count);

  /// No description provided for @homeAgenda.
  ///
  /// In en, this message translates to:
  /// **'Your schedule'**
  String get homeAgenda;

  /// No description provided for @homeDueOverdue.
  ///
  /// In en, this message translates to:
  /// **'Overdue'**
  String get homeDueOverdue;

  /// No description provided for @homeDueToday.
  ///
  /// In en, this message translates to:
  /// **'Due today'**
  String get homeDueToday;

  /// No description provided for @homeDueTomorrow.
  ///
  /// In en, this message translates to:
  /// **'Due tomorrow'**
  String get homeDueTomorrow;

  /// No description provided for @homeDueInDays.
  ///
  /// In en, this message translates to:
  /// **'Due in {days} days'**
  String homeDueInDays(int days);

  /// No description provided for @homeTaskCompleted.
  ///
  /// In en, this message translates to:
  /// **'Task marked as complete'**
  String get homeTaskCompleted;

  /// No description provided for @undoAction.
  ///
  /// In en, this message translates to:
  /// **'Undo'**
  String get undoAction;

  /// No description provided for @splashTagline.
  ///
  /// In en, this message translates to:
  /// **'Make space for what matters.'**
  String get splashTagline;

  /// No description provided for @onboardingSkip.
  ///
  /// In en, this message translates to:
  /// **'Skip'**
  String get onboardingSkip;

  /// No description provided for @onboardingBack.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get onboardingBack;

  /// No description provided for @onboardingNext.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get onboardingNext;

  /// No description provided for @onboardingGetStarted.
  ///
  /// In en, this message translates to:
  /// **'Get started'**
  String get onboardingGetStarted;

  /// No description provided for @onboardingPageIndicator.
  ///
  /// In en, this message translates to:
  /// **'Page {current} of {total}'**
  String onboardingPageIndicator(Object current, Object total);

  /// No description provided for @onboardingLanguage.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get onboardingLanguage;

  /// No description provided for @onboardingEnglish.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get onboardingEnglish;

  /// No description provided for @onboardingArabic.
  ///
  /// In en, this message translates to:
  /// **'العربية'**
  String get onboardingArabic;

  /// No description provided for @onboardingTitle1.
  ///
  /// In en, this message translates to:
  /// **'Organize Your Student Life'**
  String get onboardingTitle1;

  /// No description provided for @onboardingBody1.
  ///
  /// In en, this message translates to:
  /// **'Manage tasks, lectures, exams, and personal appointments in one place.'**
  String get onboardingBody1;

  /// No description provided for @onboardingTitle2.
  ///
  /// In en, this message translates to:
  /// **'Plan Your Study Smarter'**
  String get onboardingTitle2;

  /// No description provided for @onboardingBody2.
  ///
  /// In en, this message translates to:
  /// **'Organize study time around your real schedule and make room for what matters.'**
  String get onboardingBody2;

  /// No description provided for @onboardingTitle3.
  ///
  /// In en, this message translates to:
  /// **'Your AI Study Assistant'**
  String get onboardingTitle3;

  /// No description provided for @onboardingBody3.
  ///
  /// In en, this message translates to:
  /// **'Plan study sessions, prioritize tasks, organize time, spot schedule conflicts, and build realistic study plans.'**
  String get onboardingBody3;

  /// No description provided for @onboardingTitle4.
  ///
  /// In en, this message translates to:
  /// **'Everything In One Place'**
  String get onboardingTitle4;

  /// No description provided for @onboardingBody4.
  ///
  /// In en, this message translates to:
  /// **'Bring your academic and personal schedules together in one thoughtfully organized app.'**
  String get onboardingBody4;

  /// No description provided for @onboardingVisualTasks.
  ///
  /// In en, this message translates to:
  /// **'Tasks'**
  String get onboardingVisualTasks;

  /// No description provided for @onboardingVisualLectures.
  ///
  /// In en, this message translates to:
  /// **'Lectures'**
  String get onboardingVisualLectures;

  /// No description provided for @onboardingVisualExams.
  ///
  /// In en, this message translates to:
  /// **'Exams'**
  String get onboardingVisualExams;

  /// No description provided for @onboardingVisualStudy.
  ///
  /// In en, this message translates to:
  /// **'Study time'**
  String get onboardingVisualStudy;

  /// No description provided for @onboardingVisualSchedule.
  ///
  /// In en, this message translates to:
  /// **'Your schedule'**
  String get onboardingVisualSchedule;

  /// No description provided for @onboardingVisualFocus.
  ///
  /// In en, this message translates to:
  /// **'Focus time'**
  String get onboardingVisualFocus;

  /// No description provided for @onboardingVisualSmartPlan.
  ///
  /// In en, this message translates to:
  /// **'A plan that fits'**
  String get onboardingVisualSmartPlan;

  /// No description provided for @onboardingVisualAcademic.
  ///
  /// In en, this message translates to:
  /// **'Academic'**
  String get onboardingVisualAcademic;

  /// No description provided for @onboardingVisualPersonal.
  ///
  /// In en, this message translates to:
  /// **'Personal'**
  String get onboardingVisualPersonal;

  /// No description provided for @authWelcomeBack.
  ///
  /// In en, this message translates to:
  /// **'Welcome back'**
  String get authWelcomeBack;

  /// No description provided for @authLoginSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Sign in to pick up where you left off.'**
  String get authLoginSubtitle;

  /// No description provided for @authCreateAccount.
  ///
  /// In en, this message translates to:
  /// **'Create your account'**
  String get authCreateAccount;

  /// No description provided for @authRegisterSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Start with a calmer, more considered study plan.'**
  String get authRegisterSubtitle;

  /// No description provided for @authForgotPasswordTitle.
  ///
  /// In en, this message translates to:
  /// **'Reset your password'**
  String get authForgotPasswordTitle;

  /// No description provided for @authForgotPasswordSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Enter your email and we\'ll send a password reset link.'**
  String get authForgotPasswordSubtitle;

  /// No description provided for @authFullName.
  ///
  /// In en, this message translates to:
  /// **'Full name'**
  String get authFullName;

  /// No description provided for @authEmail.
  ///
  /// In en, this message translates to:
  /// **'Email address'**
  String get authEmail;

  /// No description provided for @authPassword.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get authPassword;

  /// No description provided for @authConfirmPassword.
  ///
  /// In en, this message translates to:
  /// **'Confirm password'**
  String get authConfirmPassword;

  /// No description provided for @authLoginAction.
  ///
  /// In en, this message translates to:
  /// **'Sign in'**
  String get authLoginAction;

  /// No description provided for @authRegisterAction.
  ///
  /// In en, this message translates to:
  /// **'Create account'**
  String get authRegisterAction;

  /// No description provided for @authSendResetAction.
  ///
  /// In en, this message translates to:
  /// **'Send reset link'**
  String get authSendResetAction;

  /// No description provided for @authForgotPasswordAction.
  ///
  /// In en, this message translates to:
  /// **'Forgot password?'**
  String get authForgotPasswordAction;

  /// No description provided for @authNoAccount.
  ///
  /// In en, this message translates to:
  /// **'New to Smart Student Planner?'**
  String get authNoAccount;

  /// No description provided for @authAlreadyHaveAccount.
  ///
  /// In en, this message translates to:
  /// **'Already have an account?'**
  String get authAlreadyHaveAccount;

  /// No description provided for @authPasswordHint.
  ///
  /// In en, this message translates to:
  /// **'At least 8 characters, including a letter and a number'**
  String get authPasswordHint;

  /// No description provided for @authShowPassword.
  ///
  /// In en, this message translates to:
  /// **'Show password'**
  String get authShowPassword;

  /// No description provided for @authHidePassword.
  ///
  /// In en, this message translates to:
  /// **'Hide password'**
  String get authHidePassword;

  /// No description provided for @authResetSent.
  ///
  /// In en, this message translates to:
  /// **'If an account exists for this address, a reset link will be sent.'**
  String get authResetSent;

  /// No description provided for @authFirebaseNotConfigured.
  ///
  /// In en, this message translates to:
  /// **'Email and password sign-in isn\'t enabled for this Firebase project. Enable it in Firebase Console under Authentication > Sign-in method.'**
  String get authFirebaseNotConfigured;

  /// No description provided for @authInvalidCredentials.
  ///
  /// In en, this message translates to:
  /// **'The email or password is incorrect.'**
  String get authInvalidCredentials;

  /// No description provided for @authEmailAlreadyInUse.
  ///
  /// In en, this message translates to:
  /// **'An account already exists for this email.'**
  String get authEmailAlreadyInUse;

  /// No description provided for @authWeakPassword.
  ///
  /// In en, this message translates to:
  /// **'Choose a stronger password.'**
  String get authWeakPassword;

  /// No description provided for @authTooManyRequests.
  ///
  /// In en, this message translates to:
  /// **'There have been too many attempts. Please wait and try again.'**
  String get authTooManyRequests;

  /// No description provided for @authNetworkError.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t connect. Check your internet connection and try again.'**
  String get authNetworkError;

  /// No description provided for @authUnknownError.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong. Please try again.'**
  String get authUnknownError;

  /// No description provided for @validationNameRequired.
  ///
  /// In en, this message translates to:
  /// **'Enter your full name.'**
  String get validationNameRequired;

  /// No description provided for @validationEmailRequired.
  ///
  /// In en, this message translates to:
  /// **'Enter your email address.'**
  String get validationEmailRequired;

  /// No description provided for @validationEmailInvalid.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid email address.'**
  String get validationEmailInvalid;

  /// No description provided for @validationPasswordRequired.
  ///
  /// In en, this message translates to:
  /// **'Enter your password.'**
  String get validationPasswordRequired;

  /// No description provided for @validationPasswordTooShort.
  ///
  /// In en, this message translates to:
  /// **'Use at least 8 characters.'**
  String get validationPasswordTooShort;

  /// No description provided for @validationPasswordNeedsLetter.
  ///
  /// In en, this message translates to:
  /// **'Include at least one letter.'**
  String get validationPasswordNeedsLetter;

  /// No description provided for @validationPasswordNeedsNumber.
  ///
  /// In en, this message translates to:
  /// **'Include at least one number.'**
  String get validationPasswordNeedsNumber;

  /// No description provided for @validationConfirmationRequired.
  ///
  /// In en, this message translates to:
  /// **'Confirm your password.'**
  String get validationConfirmationRequired;

  /// No description provided for @validationPasswordMismatch.
  ///
  /// In en, this message translates to:
  /// **'Your passwords don\'t match.'**
  String get validationPasswordMismatch;

  /// No description provided for @profileSetupTitle.
  ///
  /// In en, this message translates to:
  /// **'Set Up Your Student Profile'**
  String get profileSetupTitle;

  /// No description provided for @profileSetupSubtitle.
  ///
  /// In en, this message translates to:
  /// **'A few optional details help tailor your study space. You can skip any of these.'**
  String get profileSetupSubtitle;

  /// No description provided for @profileUniversity.
  ///
  /// In en, this message translates to:
  /// **'University / College'**
  String get profileUniversity;

  /// No description provided for @profileDepartment.
  ///
  /// In en, this message translates to:
  /// **'Department / Major'**
  String get profileDepartment;

  /// No description provided for @profileAcademicYear.
  ///
  /// In en, this message translates to:
  /// **'Academic year'**
  String get profileAcademicYear;

  /// No description provided for @profileAcademicYearHint.
  ///
  /// In en, this message translates to:
  /// **'Select your year'**
  String get profileAcademicYearHint;

  /// No description provided for @profileYear1.
  ///
  /// In en, this message translates to:
  /// **'Year 1'**
  String get profileYear1;

  /// No description provided for @profileYear2.
  ///
  /// In en, this message translates to:
  /// **'Year 2'**
  String get profileYear2;

  /// No description provided for @profileYear3.
  ///
  /// In en, this message translates to:
  /// **'Year 3'**
  String get profileYear3;

  /// No description provided for @profileYear4.
  ///
  /// In en, this message translates to:
  /// **'Year 4'**
  String get profileYear4;

  /// No description provided for @profileYear5Plus.
  ///
  /// In en, this message translates to:
  /// **'Year 5 or later'**
  String get profileYear5Plus;

  /// No description provided for @profileStudyTime.
  ///
  /// In en, this message translates to:
  /// **'When do you prefer to study?'**
  String get profileStudyTime;

  /// No description provided for @profileStudyTimeMorning.
  ///
  /// In en, this message translates to:
  /// **'Morning'**
  String get profileStudyTimeMorning;

  /// No description provided for @profileStudyTimeAfternoon.
  ///
  /// In en, this message translates to:
  /// **'Afternoon'**
  String get profileStudyTimeAfternoon;

  /// No description provided for @profileStudyTimeEvening.
  ///
  /// In en, this message translates to:
  /// **'Evening'**
  String get profileStudyTimeEvening;

  /// No description provided for @profileStudyTimeFlexible.
  ///
  /// In en, this message translates to:
  /// **'Flexible'**
  String get profileStudyTimeFlexible;

  /// No description provided for @profileStudyGoals.
  ///
  /// In en, this message translates to:
  /// **'What would you like to focus on?'**
  String get profileStudyGoals;

  /// No description provided for @profileGoalImproveGrades.
  ///
  /// In en, this message translates to:
  /// **'Improve grades'**
  String get profileGoalImproveGrades;

  /// No description provided for @profileGoalOrganizeAssignments.
  ///
  /// In en, this message translates to:
  /// **'Organize assignments'**
  String get profileGoalOrganizeAssignments;

  /// No description provided for @profileGoalPrepareForExams.
  ///
  /// In en, this message translates to:
  /// **'Prepare for exams'**
  String get profileGoalPrepareForExams;

  /// No description provided for @profileGoalBuildStudyHabits.
  ///
  /// In en, this message translates to:
  /// **'Build study habits'**
  String get profileGoalBuildStudyHabits;

  /// No description provided for @profileGoalManageUniversitySchedule.
  ///
  /// In en, this message translates to:
  /// **'Manage university schedule'**
  String get profileGoalManageUniversitySchedule;

  /// No description provided for @profileFinish.
  ///
  /// In en, this message translates to:
  /// **'Continue to planner'**
  String get profileFinish;

  /// No description provided for @profileSkip.
  ///
  /// In en, this message translates to:
  /// **'Skip for now'**
  String get profileSkip;

  /// No description provided for @profileSaved.
  ///
  /// In en, this message translates to:
  /// **'Your profile is ready. Welcome in.'**
  String get profileSaved;

  /// No description provided for @profileIdentity.
  ///
  /// In en, this message translates to:
  /// **'Student profile'**
  String get profileIdentity;

  /// No description provided for @profileSaveError.
  ///
  /// In en, this message translates to:
  /// **'Your profile could not be saved. Please try again.'**
  String get profileSaveError;

  /// No description provided for @profileEditTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit your student profile'**
  String get profileEditTitle;

  /// No description provided for @profileEditSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Update your study details and preferences.'**
  String get profileEditSubtitle;

  /// No description provided for @profileEditAction.
  ///
  /// In en, this message translates to:
  /// **'Edit profile'**
  String get profileEditAction;

  /// No description provided for @profileSaveChanges.
  ///
  /// In en, this message translates to:
  /// **'Save changes'**
  String get profileSaveChanges;

  /// No description provided for @profileSettingsSaved.
  ///
  /// In en, this message translates to:
  /// **'Your preference was saved to your profile.'**
  String get profileSettingsSaved;

  /// No description provided for @profileSettingsCloudError.
  ///
  /// In en, this message translates to:
  /// **'This preference is saved on this device, but could not be synced to your profile.'**
  String get profileSettingsCloudError;

  /// No description provided for @profileOfflineCached.
  ///
  /// In en, this message translates to:
  /// **'Offline: showing your last synced profile. Changes will need an internet connection to sync.'**
  String get profileOfflineCached;

  /// No description provided for @profileLoadErrorTitle.
  ///
  /// In en, this message translates to:
  /// **'Your profile is temporarily unavailable'**
  String get profileLoadErrorTitle;

  /// No description provided for @profileLoadError.
  ///
  /// In en, this message translates to:
  /// **'We couldn\'t load your student profile. Please try again.'**
  String get profileLoadError;

  /// No description provided for @profileNetworkError.
  ///
  /// In en, this message translates to:
  /// **'Your profile couldn\'t be reached. Check your connection and try again.'**
  String get profileNetworkError;

  /// No description provided for @profilePermissionError.
  ///
  /// In en, this message translates to:
  /// **'This account can\'t access that profile. Check your Firebase security rules.'**
  String get profilePermissionError;

  /// No description provided for @firebaseNotConfigured.
  ///
  /// In en, this message translates to:
  /// **'Your student profile service isn\'t available right now. Please try again later.'**
  String get firebaseNotConfigured;

  /// No description provided for @authSessionExpired.
  ///
  /// In en, this message translates to:
  /// **'Your session has expired. Sign in again to continue.'**
  String get authSessionExpired;

  /// No description provided for @authLogoutAction.
  ///
  /// In en, this message translates to:
  /// **'Sign out'**
  String get authLogoutAction;

  /// No description provided for @retryAction.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get retryAction;

  /// No description provided for @authGoBack.
  ///
  /// In en, this message translates to:
  /// **'Go back'**
  String get authGoBack;

  /// No description provided for @taskAdd.
  ///
  /// In en, this message translates to:
  /// **'Add task'**
  String get taskAdd;

  /// No description provided for @taskEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit task'**
  String get taskEdit;

  /// No description provided for @taskTitle.
  ///
  /// In en, this message translates to:
  /// **'Task title'**
  String get taskTitle;

  /// No description provided for @taskDescription.
  ///
  /// In en, this message translates to:
  /// **'Description'**
  String get taskDescription;

  /// No description provided for @taskSubjectOptional.
  ///
  /// In en, this message translates to:
  /// **'Subject or course (optional)'**
  String get taskSubjectOptional;

  /// No description provided for @taskPriority.
  ///
  /// In en, this message translates to:
  /// **'Priority'**
  String get taskPriority;

  /// No description provided for @taskDueDate.
  ///
  /// In en, this message translates to:
  /// **'Due date and time'**
  String get taskDueDate;

  /// No description provided for @taskNoDueDate.
  ///
  /// In en, this message translates to:
  /// **'No due date'**
  String get taskNoDueDate;

  /// No description provided for @taskMarkCompleted.
  ///
  /// In en, this message translates to:
  /// **'Mark as completed'**
  String get taskMarkCompleted;

  /// No description provided for @taskFilterAll.
  ///
  /// In en, this message translates to:
  /// **'All tasks'**
  String get taskFilterAll;

  /// No description provided for @taskFilterOpen.
  ///
  /// In en, this message translates to:
  /// **'Open'**
  String get taskFilterOpen;

  /// No description provided for @taskFilterCompleted.
  ///
  /// In en, this message translates to:
  /// **'Completed'**
  String get taskFilterCompleted;

  /// No description provided for @taskFilterPriority.
  ///
  /// In en, this message translates to:
  /// **'Any priority'**
  String get taskFilterPriority;

  /// No description provided for @taskSortBy.
  ///
  /// In en, this message translates to:
  /// **'Sort tasks by'**
  String get taskSortBy;

  /// No description provided for @plannerSearch.
  ///
  /// In en, this message translates to:
  /// **'Search'**
  String get plannerSearch;

  /// No description provided for @plannerNoResults.
  ///
  /// In en, this message translates to:
  /// **'No tasks match your search or filters.'**
  String get plannerNoResults;

  /// No description provided for @plannerLoadError.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load your planner items. Check your connection and try again.'**
  String get plannerLoadError;

  /// No description provided for @plannerSaveError.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t save this item. Please try again.'**
  String get plannerSaveError;

  /// No description provided for @plannerDeleteError.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t delete this item. Please try again.'**
  String get plannerDeleteError;

  /// No description provided for @plannerDeleteTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete item?'**
  String get plannerDeleteTitle;

  /// No description provided for @plannerDeleteConfirm.
  ///
  /// In en, this message translates to:
  /// **'This action can\'t be undone.'**
  String get plannerDeleteConfirm;

  /// No description provided for @cancelAction.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancelAction;

  /// No description provided for @deleteAction.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get deleteAction;

  /// No description provided for @editAction.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get editAction;

  /// No description provided for @saveAction.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get saveAction;

  /// No description provided for @clearAction.
  ///
  /// In en, this message translates to:
  /// **'Clear'**
  String get clearAction;

  /// No description provided for @subjectsTitle.
  ///
  /// In en, this message translates to:
  /// **'Subjects'**
  String get subjectsTitle;

  /// No description provided for @subjectsEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No subjects yet'**
  String get subjectsEmptyTitle;

  /// No description provided for @subjectsEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'Create your own subjects to organize tasks, lectures, and assignments.'**
  String get subjectsEmptyBody;

  /// No description provided for @subjectAdd.
  ///
  /// In en, this message translates to:
  /// **'Add subject'**
  String get subjectAdd;

  /// No description provided for @subjectEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit subject'**
  String get subjectEdit;

  /// No description provided for @subjectName.
  ///
  /// In en, this message translates to:
  /// **'Subject name'**
  String get subjectName;

  /// No description provided for @subjectColor.
  ///
  /// In en, this message translates to:
  /// **'Subject color'**
  String get subjectColor;

  /// No description provided for @subjectNone.
  ///
  /// In en, this message translates to:
  /// **'No subject'**
  String get subjectNone;

  /// No description provided for @subjectRelatedCount.
  ///
  /// In en, this message translates to:
  /// **'{count} linked items'**
  String subjectRelatedCount(int count);

  /// No description provided for @subjectDeleteRelated.
  ///
  /// In en, this message translates to:
  /// **'This subject is linked to {count} items. Deleting it won\'t delete those items.'**
  String subjectDeleteRelated(int count);

  /// No description provided for @lecturesTitle.
  ///
  /// In en, this message translates to:
  /// **'Lectures'**
  String get lecturesTitle;

  /// No description provided for @lecturesEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No lectures yet'**
  String get lecturesEmptyTitle;

  /// No description provided for @lecturesEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'Add your first lecture to keep your class schedule organized.'**
  String get lecturesEmptyBody;

  /// No description provided for @lectureAdd.
  ///
  /// In en, this message translates to:
  /// **'Add lecture'**
  String get lectureAdd;

  /// No description provided for @lectureEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit lecture'**
  String get lectureEdit;

  /// No description provided for @lectureLecturerOptional.
  ///
  /// In en, this message translates to:
  /// **'Lecturer (optional)'**
  String get lectureLecturerOptional;

  /// No description provided for @lectureLocationOptional.
  ///
  /// In en, this message translates to:
  /// **'Location (optional)'**
  String get lectureLocationOptional;

  /// No description provided for @lectureStartTime.
  ///
  /// In en, this message translates to:
  /// **'Date and start time'**
  String get lectureStartTime;

  /// No description provided for @lectureEndTime.
  ///
  /// In en, this message translates to:
  /// **'Date and end time'**
  String get lectureEndTime;

  /// No description provided for @lectureAttachFile.
  ///
  /// In en, this message translates to:
  /// **'Attach lecture material'**
  String get lectureAttachFile;

  /// No description provided for @plannerTitle.
  ///
  /// In en, this message translates to:
  /// **'Title'**
  String get plannerTitle;

  /// No description provided for @plannerUploadError.
  ///
  /// In en, this message translates to:
  /// **'The item was saved, but its file could not be uploaded. Check your connection and try again.'**
  String get plannerUploadError;

  /// No description provided for @plannerAttachmentCount.
  ///
  /// In en, this message translates to:
  /// **'{count} attachments'**
  String plannerAttachmentCount(int count);

  /// No description provided for @viewAction.
  ///
  /// In en, this message translates to:
  /// **'View details'**
  String get viewAction;

  /// No description provided for @assignmentsTitle.
  ///
  /// In en, this message translates to:
  /// **'Assignments'**
  String get assignmentsTitle;

  /// No description provided for @assignmentsEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No assignments yet'**
  String get assignmentsEmptyTitle;

  /// No description provided for @assignmentsEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'Add an assignment to keep its description and deadline in one place.'**
  String get assignmentsEmptyBody;

  /// No description provided for @assignmentAdd.
  ///
  /// In en, this message translates to:
  /// **'Add assignment'**
  String get assignmentAdd;

  /// No description provided for @assignmentEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit assignment'**
  String get assignmentEdit;

  /// No description provided for @assignmentDeadline.
  ///
  /// In en, this message translates to:
  /// **'Deadline'**
  String get assignmentDeadline;

  /// No description provided for @assignmentAttachFile.
  ///
  /// In en, this message translates to:
  /// **'Attach assignment file'**
  String get assignmentAttachFile;

  /// No description provided for @assignmentStatus.
  ///
  /// In en, this message translates to:
  /// **'Status'**
  String get assignmentStatus;

  /// No description provided for @assignmentStatusPlanned.
  ///
  /// In en, this message translates to:
  /// **'Not started'**
  String get assignmentStatusPlanned;

  /// No description provided for @assignmentStatusInProgress.
  ///
  /// In en, this message translates to:
  /// **'In progress'**
  String get assignmentStatusInProgress;

  /// No description provided for @assignmentStatusSubmitted.
  ///
  /// In en, this message translates to:
  /// **'Submitted'**
  String get assignmentStatusSubmitted;

  /// No description provided for @assignmentStatusCompleted.
  ///
  /// In en, this message translates to:
  /// **'Completed'**
  String get assignmentStatusCompleted;

  /// No description provided for @appointmentsTitle.
  ///
  /// In en, this message translates to:
  /// **'Appointments'**
  String get appointmentsTitle;

  /// No description provided for @appointmentsEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No appointments yet'**
  String get appointmentsEmptyTitle;

  /// No description provided for @appointmentsEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'Add personal events to see them alongside your study schedule.'**
  String get appointmentsEmptyBody;

  /// No description provided for @appointmentAdd.
  ///
  /// In en, this message translates to:
  /// **'Add appointment'**
  String get appointmentAdd;

  /// No description provided for @appointmentEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit appointment'**
  String get appointmentEdit;

  /// No description provided for @materialsTitle.
  ///
  /// In en, this message translates to:
  /// **'Study materials'**
  String get materialsTitle;

  /// No description provided for @materialsEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No study materials yet'**
  String get materialsEmptyTitle;

  /// No description provided for @materialsEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'Upload a study file to keep your resources organized.'**
  String get materialsEmptyBody;

  /// No description provided for @materialUpload.
  ///
  /// In en, this message translates to:
  /// **'Upload material'**
  String get materialUpload;

  /// No description provided for @materialEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit material'**
  String get materialEdit;

  /// No description provided for @materialChooseFile.
  ///
  /// In en, this message translates to:
  /// **'Choose a study file'**
  String get materialChooseFile;

  /// No description provided for @materialFileRequired.
  ///
  /// In en, this message translates to:
  /// **'Select at least one file before saving study material.'**
  String get materialFileRequired;

  /// No description provided for @materialOpen.
  ///
  /// In en, this message translates to:
  /// **'Open file'**
  String get materialOpen;

  /// No description provided for @materialOpenError.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t open this file. Check your connection and try again.'**
  String get materialOpenError;

  /// No description provided for @materialsSearch.
  ///
  /// In en, this message translates to:
  /// **'Search study materials'**
  String get materialsSearch;

  /// No description provided for @materialsNoResults.
  ///
  /// In en, this message translates to:
  /// **'No study materials match your search.'**
  String get materialsNoResults;

  /// No description provided for @plannerCollections.
  ///
  /// In en, this message translates to:
  /// **'More planner tools'**
  String get plannerCollections;

  /// No description provided for @plannerFileTooLarge.
  ///
  /// In en, this message translates to:
  /// **'Choose a file smaller than 10 MB.'**
  String get plannerFileTooLarge;

  /// No description provided for @plannerFileReadError.
  ///
  /// In en, this message translates to:
  /// **'This file could not be read. Choose it again.'**
  String get plannerFileReadError;

  /// No description provided for @notificationsTitle.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get notificationsTitle;

  /// No description provided for @notificationsHistoryTab.
  ///
  /// In en, this message translates to:
  /// **'History'**
  String get notificationsHistoryTab;

  /// No description provided for @notificationsSettingsTab.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get notificationsSettingsTab;

  /// No description provided for @notificationsMarkAllRead.
  ///
  /// In en, this message translates to:
  /// **'Mark all as read'**
  String get notificationsMarkAllRead;

  /// No description provided for @notificationsMarkRead.
  ///
  /// In en, this message translates to:
  /// **'Mark as read'**
  String get notificationsMarkRead;

  /// No description provided for @notificationsEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No notifications yet'**
  String get notificationsEmptyTitle;

  /// No description provided for @notificationsEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'Reminders for tasks, assignments, and upcoming lectures will appear here.'**
  String get notificationsEmptyBody;

  /// No description provided for @notificationsLoadError.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load your notifications. Check your connection and try again.'**
  String get notificationsLoadError;

  /// No description provided for @notificationsSaveError.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t save notification settings. Please try again.'**
  String get notificationsSaveError;

  /// No description provided for @notificationsPermissionTitle.
  ///
  /// In en, this message translates to:
  /// **'Notifications are turned off'**
  String get notificationsPermissionTitle;

  /// No description provided for @notificationsPermissionBody.
  ///
  /// In en, this message translates to:
  /// **'Allow notification permission so study reminders can reach you on time.'**
  String get notificationsPermissionBody;

  /// No description provided for @notificationsPermissionAction.
  ///
  /// In en, this message translates to:
  /// **'Allow notifications'**
  String get notificationsPermissionAction;

  /// No description provided for @notificationsExactAlarmTitle.
  ///
  /// In en, this message translates to:
  /// **'Exact reminder timing is off'**
  String get notificationsExactAlarmTitle;

  /// No description provided for @notificationsExactAlarmBody.
  ///
  /// In en, this message translates to:
  /// **'Allow exact alarms so reminders arrive at the exact minute you choose.'**
  String get notificationsExactAlarmBody;

  /// No description provided for @notificationsExactAlarmAction.
  ///
  /// In en, this message translates to:
  /// **'Allow exact timing'**
  String get notificationsExactAlarmAction;

  /// No description provided for @notificationsOpenSettings.
  ///
  /// In en, this message translates to:
  /// **'System settings'**
  String get notificationsOpenSettings;

  /// No description provided for @notificationsTypesTitle.
  ///
  /// In en, this message translates to:
  /// **'Reminder types'**
  String get notificationsTypesTitle;

  /// No description provided for @notificationsTypesSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Choose which study events trigger reminders and how early to notify you.'**
  String get notificationsTypesSubtitle;

  /// No description provided for @notificationsTaskReminders.
  ///
  /// In en, this message translates to:
  /// **'Task deadline reminders'**
  String get notificationsTaskReminders;

  /// No description provided for @notificationsAssignmentReminders.
  ///
  /// In en, this message translates to:
  /// **'Assignment deadline reminders'**
  String get notificationsAssignmentReminders;

  /// No description provided for @notificationsLectureReminders.
  ///
  /// In en, this message translates to:
  /// **'Upcoming lecture reminders'**
  String get notificationsLectureReminders;

  /// No description provided for @notificationsTimingLabel.
  ///
  /// In en, this message translates to:
  /// **'Remind me'**
  String get notificationsTimingLabel;

  /// No description provided for @notificationsTimingMinutes.
  ///
  /// In en, this message translates to:
  /// **'{minutes} min before'**
  String notificationsTimingMinutes(int minutes);

  /// No description provided for @notificationsTimingHours.
  ///
  /// In en, this message translates to:
  /// **'{hours} hr before'**
  String notificationsTimingHours(int hours);

  /// No description provided for @notificationsTimingDays.
  ///
  /// In en, this message translates to:
  /// **'{days} day before'**
  String notificationsTimingDays(int days);

  /// No description provided for @notificationsCustomTiming.
  ///
  /// In en, this message translates to:
  /// **'Custom timing'**
  String get notificationsCustomTiming;

  /// No description provided for @notificationsCustomMinutesLabel.
  ///
  /// In en, this message translates to:
  /// **'Minutes before event (1–10080)'**
  String get notificationsCustomMinutesLabel;

  /// No description provided for @notificationsCustomMinutesInvalid.
  ///
  /// In en, this message translates to:
  /// **'Enter a number between 1 and 10080 minutes.'**
  String get notificationsCustomMinutesInvalid;

  /// No description provided for @notificationsScheduledSummary.
  ///
  /// In en, this message translates to:
  /// **'{count} upcoming reminders scheduled'**
  String notificationsScheduledSummary(int count);

  /// No description provided for @notificationsSendTest.
  ///
  /// In en, this message translates to:
  /// **'Send test notification'**
  String get notificationsSendTest;

  /// No description provided for @notificationsTestTitle.
  ///
  /// In en, this message translates to:
  /// **'Study reminder check'**
  String get notificationsTestTitle;

  /// No description provided for @notificationsTestBody.
  ///
  /// In en, this message translates to:
  /// **'Notifications are working on this device.'**
  String get notificationsTestBody;

  /// No description provided for @notificationsTestSent.
  ///
  /// In en, this message translates to:
  /// **'Test notification sent.'**
  String get notificationsTestSent;

  /// No description provided for @notificationsTaskReminderTitle.
  ///
  /// In en, this message translates to:
  /// **'Task due soon: {title}'**
  String notificationsTaskReminderTitle(Object title);

  /// No description provided for @notificationsAssignmentReminderTitle.
  ///
  /// In en, this message translates to:
  /// **'Assignment deadline: {title}'**
  String notificationsAssignmentReminderTitle(Object title);

  /// No description provided for @notificationsLectureReminderTitle.
  ///
  /// In en, this message translates to:
  /// **'Upcoming lecture: {title}'**
  String notificationsLectureReminderTitle(Object title);

  /// No description provided for @notificationsReminderTimeBody.
  ///
  /// In en, this message translates to:
  /// **'Scheduled for {time}'**
  String notificationsReminderTimeBody(Object time);

  /// No description provided for @notificationsUnreadBadge.
  ///
  /// In en, this message translates to:
  /// **'{count} unread'**
  String notificationsUnreadBadge(int count);

  /// No description provided for @notificationsProfileSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Manage study reminders and alert timing'**
  String get notificationsProfileSubtitle;

  /// No description provided for @focusSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Stay distraction-free with timed study sessions.'**
  String get focusSubtitle;

  /// No description provided for @focusStart.
  ///
  /// In en, this message translates to:
  /// **'Start'**
  String get focusStart;

  /// No description provided for @focusPause.
  ///
  /// In en, this message translates to:
  /// **'Pause'**
  String get focusPause;

  /// No description provided for @focusResume.
  ///
  /// In en, this message translates to:
  /// **'Resume'**
  String get focusResume;

  /// No description provided for @focusReset.
  ///
  /// In en, this message translates to:
  /// **'Reset'**
  String get focusReset;

  /// No description provided for @focusStartAnother.
  ///
  /// In en, this message translates to:
  /// **'Start another'**
  String get focusStartAnother;

  /// No description provided for @focusStatusReady.
  ///
  /// In en, this message translates to:
  /// **'Ready to focus'**
  String get focusStatusReady;

  /// No description provided for @focusStatusRunning.
  ///
  /// In en, this message translates to:
  /// **'Focusing'**
  String get focusStatusRunning;

  /// No description provided for @focusStatusPaused.
  ///
  /// In en, this message translates to:
  /// **'Paused'**
  String get focusStatusPaused;

  /// No description provided for @focusStatusCompleted.
  ///
  /// In en, this message translates to:
  /// **'Session complete'**
  String get focusStatusCompleted;

  /// No description provided for @focusCompletedTitle.
  ///
  /// In en, this message translates to:
  /// **'Timer completed!'**
  String get focusCompletedTitle;

  /// No description provided for @focusCompletedBody.
  ///
  /// In en, this message translates to:
  /// **'Great work. Take a short break or start another focus session.'**
  String get focusCompletedBody;

  /// No description provided for @focusDurationTitle.
  ///
  /// In en, this message translates to:
  /// **'Session length'**
  String get focusDurationTitle;

  /// No description provided for @focusDurationMinutes.
  ///
  /// In en, this message translates to:
  /// **'{minutes} min'**
  String focusDurationMinutes(int minutes);

  /// No description provided for @focusCustomDuration.
  ///
  /// In en, this message translates to:
  /// **'Custom'**
  String get focusCustomDuration;

  /// No description provided for @focusCustomMinutesLabel.
  ///
  /// In en, this message translates to:
  /// **'Focus minutes (1–180)'**
  String get focusCustomMinutesLabel;

  /// No description provided for @focusCustomMinutesInvalid.
  ///
  /// In en, this message translates to:
  /// **'Enter a number between 1 and 180 minutes.'**
  String get focusCustomMinutesInvalid;

  /// No description provided for @focusResetToChangeDuration.
  ///
  /// In en, this message translates to:
  /// **'Reset the timer to change session length.'**
  String get focusResetToChangeDuration;

  /// No description provided for @focusSessionsCompleted.
  ///
  /// In en, this message translates to:
  /// **'{count} completed'**
  String focusSessionsCompleted(int count);

  /// No description provided for @focusTaskLabel.
  ///
  /// In en, this message translates to:
  /// **'Focus task (optional)'**
  String get focusTaskLabel;

  /// No description provided for @focusNoTaskSelected.
  ///
  /// In en, this message translates to:
  /// **'No specific task'**
  String get focusNoTaskSelected;

  /// No description provided for @focusNoTasksHint.
  ///
  /// In en, this message translates to:
  /// **'Open tasks from your planner will appear here so you can focus on one.'**
  String get focusNoTasksHint;

  /// No description provided for @noteAdd.
  ///
  /// In en, this message translates to:
  /// **'Add note'**
  String get noteAdd;

  /// No description provided for @noteEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit note'**
  String get noteEdit;

  /// No description provided for @noteDeleteTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete note?'**
  String get noteDeleteTitle;

  /// No description provided for @noteTitleLabel.
  ///
  /// In en, this message translates to:
  /// **'Title'**
  String get noteTitleLabel;

  /// No description provided for @noteContentLabel.
  ///
  /// In en, this message translates to:
  /// **'Content'**
  String get noteContentLabel;

  /// No description provided for @noteTitleRequired.
  ///
  /// In en, this message translates to:
  /// **'Enter a note title.'**
  String get noteTitleRequired;

  /// No description provided for @noteContentRequired.
  ///
  /// In en, this message translates to:
  /// **'Enter note content.'**
  String get noteContentRequired;

  /// No description provided for @noteSaved.
  ///
  /// In en, this message translates to:
  /// **'Note saved.'**
  String get noteSaved;

  /// No description provided for @noteDeleted.
  ///
  /// In en, this message translates to:
  /// **'Note deleted.'**
  String get noteDeleted;

  /// No description provided for @notesSearch.
  ///
  /// In en, this message translates to:
  /// **'Search notes'**
  String get notesSearch;

  /// No description provided for @notesNoResults.
  ///
  /// In en, this message translates to:
  /// **'No notes match your search.'**
  String get notesNoResults;

  /// No description provided for @notesLoadError.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load your notes. Check your connection and try again.'**
  String get notesLoadError;

  /// No description provided for @notesSaveError.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t save this note. Please try again.'**
  String get notesSaveError;

  /// No description provided for @notesDeleteError.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t delete this note. Please try again.'**
  String get notesDeleteError;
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
      <String>['ar', 'en'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'ar':
      return AppLocalizationsAr();
    case 'en':
      return AppLocalizationsEn();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
