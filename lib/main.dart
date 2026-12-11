import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter/services.dart';
import 'package:smart_student_planner/core/theme/app_theme.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:cloud_functions/cloud_functions.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:smart_student_planner/features/authentication/data/datasources/firebase_authentication_data_source.dart';
import 'package:smart_student_planner/features/authentication/data/datasources/firestore_student_profile_data_source.dart';
import 'package:smart_student_planner/features/authentication/data/repositories/authentication_repository_impl.dart';
import 'package:smart_student_planner/features/authentication/data/repositories/firestore_student_profile_repository.dart';
import 'package:smart_student_planner/features/authentication/data/repositories/student_profile_cache.dart';
import 'package:smart_student_planner/features/authentication/domain/repositories/authentication_repository.dart';
import 'package:smart_student_planner/features/authentication/domain/repositories/student_profile_repository.dart';
import 'package:smart_student_planner/features/authentication/domain/usecases/get_current_user.dart';
import 'package:smart_student_planner/features/authentication/domain/usecases/register_account.dart';
import 'package:smart_student_planner/features/authentication/domain/usecases/request_password_reset.dart';
import 'package:smart_student_planner/features/authentication/domain/usecases/sign_in.dart';
import 'package:smart_student_planner/features/authentication/domain/usecases/sign_out.dart';
import 'package:smart_student_planner/features/authentication/presentation/cubit/authentication_cubit.dart';
import 'package:smart_student_planner/core/ai/ai_study_service.dart';
import 'package:smart_student_planner/features/assistant/data/datasources/firestore_assistant_data_source.dart';
import 'package:smart_student_planner/features/assistant/data/repositories/firestore_assistant_repository.dart';
import 'package:smart_student_planner/features/assistant/domain/repositories/assistant_repository.dart';
import 'package:smart_student_planner/features/flashcards/data/datasources/firestore_flashcards_data_source.dart';
import 'package:smart_student_planner/features/flashcards/data/repositories/firestore_flashcards_repository.dart';
import 'package:smart_student_planner/features/flashcards/domain/repositories/flashcards_repository.dart';
import 'package:smart_student_planner/features/navigation/presentation/pages/app_flow_router.dart';
import 'package:smart_student_planner/features/notes/data/datasources/firestore_notes_data_source.dart';
import 'package:smart_student_planner/features/notes/data/repositories/firestore_notes_repository.dart';
import 'package:smart_student_planner/features/notes/domain/repositories/notes_repository.dart';
import 'package:smart_student_planner/features/notifications/data/datasources/firestore_notification_data_source.dart';
import 'package:smart_student_planner/features/notifications/data/repositories/firestore_notification_repository.dart';
import 'package:smart_student_planner/features/notifications/data/services/flutter_local_notification_scheduler.dart';
import 'package:smart_student_planner/features/notifications/domain/repositories/local_notification_scheduler.dart';
import 'package:smart_student_planner/features/notifications/domain/repositories/notification_repository.dart';
import 'package:smart_student_planner/features/planner/data/datasources/firebase_planner_data_source.dart';
import 'package:smart_student_planner/features/planner/data/repositories/firebase_planner_repository.dart';
import 'package:smart_student_planner/features/planner/domain/repositories/planner_repository.dart';
import 'package:smart_student_planner/features/quizzes/data/datasources/firestore_quizzes_data_source.dart';
import 'package:smart_student_planner/features/quizzes/data/repositories/firestore_quizzes_repository.dart';
import 'package:smart_student_planner/features/quizzes/domain/repositories/quizzes_repository.dart';
import 'package:smart_student_planner/features/settings/data/local_settings_repository.dart';
import 'package:smart_student_planner/features/settings/domain/settings_repository.dart';
import 'package:smart_student_planner/features/settings/presentation/cubit/language_cubit.dart';
import 'package:smart_student_planner/features/settings/presentation/cubit/theme_cubit.dart';
import 'package:smart_student_planner/l10n/app_localizations.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final settingsRepository = LocalSettingsRepository();
  final initialSettings = await settingsRepository.loadSettings();
  try {
    await Firebase.initializeApp();
  } on FirebaseException catch (error) {
    debugPrint(
      'Firebase initialization failed: FirebaseException('
      'code=${error.code}, message=${error.message})',
    );
    rethrow;
  } on PlatformException catch (error) {
    debugPrint(
      'Firebase initialization failed: PlatformException('
      'code=${error.code}, message=${error.message}, details=${error.details})',
    );
    rethrow;
  }

  final authenticationRepository = AuthenticationRepositoryImpl(
    FirebaseAuthenticationDataSource(FirebaseAuth.instance),
  );
  final profileRepository = FirestoreStudentProfileRepository(
    dataSource: FirestoreStudentProfileDataSource(FirebaseFirestore.instance),
    cache: SharedPreferencesStudentProfileCache(),
  );
  final plannerRepository = FirebasePlannerRepository(
    FirebasePlannerDataSource(
      FirebaseFirestore.instance,
      FirebaseStorage.instance,
      FirebaseAuth.instance,
    ),
  );
  final notificationRepository = FirestoreNotificationRepository(
    FirestoreNotificationDataSource(
      FirebaseFirestore.instance,
      FirebaseAuth.instance,
    ),
  );
  final notesRepository = FirestoreNotesRepository(
    FirestoreNotesDataSource(
      FirebaseFirestore.instance,
      FirebaseAuth.instance,
    ),
  );
  final aiStudyService = AiStudyService(FirebaseFunctions.instance);
  final assistantRepository = FirestoreAssistantRepository(
    dataSource: FirestoreAssistantDataSource(
      FirebaseFirestore.instance,
      FirebaseAuth.instance,
    ),
    aiStudyService: aiStudyService,
  );
  final flashcardsRepository = FirestoreFlashcardsRepository(
    dataSource: FirestoreFlashcardsDataSource(
      FirebaseFirestore.instance,
      FirebaseAuth.instance,
    ),
    aiStudyService: aiStudyService,
  );
  final quizzesRepository = FirestoreQuizzesRepository(
    dataSource: FirestoreQuizzesDataSource(
      FirebaseFirestore.instance,
      FirebaseAuth.instance,
    ),
    aiStudyService: aiStudyService,
  );
  final notificationScheduler = FlutterLocalNotificationScheduler();

  runApp(
    SmartStudentPlannerApp(
      settingsRepository: settingsRepository,
      initialThemeMode: initialSettings.themeMode,
      initialLocale: initialSettings.locale,
      onboardingCompleted: initialSettings.onboardingCompleted,
      authenticationRepository: authenticationRepository,
      profileRepository: profileRepository,
      plannerRepository: plannerRepository,
      notesRepository: notesRepository,
      assistantRepository: assistantRepository,
      flashcardsRepository: flashcardsRepository,
      quizzesRepository: quizzesRepository,
      notificationRepository: notificationRepository,
      notificationScheduler: notificationScheduler,
    ),
  );
}

class SmartStudentPlannerApp extends StatelessWidget {
  const SmartStudentPlannerApp({
    required this.settingsRepository,
    required this.initialThemeMode,
    required this.initialLocale,
    required this.authenticationRepository,
    required this.profileRepository,
    required this.plannerRepository,
    required this.notesRepository,
    this.assistantRepository,
    this.flashcardsRepository,
    this.quizzesRepository,
    required this.notificationRepository,
    required this.notificationScheduler,
    this.onboardingCompleted = false,
    super.key,
  });

  final SettingsRepository settingsRepository;
  final ThemeMode initialThemeMode;
  final Locale initialLocale;
  final bool onboardingCompleted;
  final AuthenticationRepository authenticationRepository;
  final StudentProfileRepository profileRepository;
  final PlannerRepository plannerRepository;
  final NotesRepository notesRepository;
  final AssistantRepository? assistantRepository;
  final FlashcardsRepository? flashcardsRepository;
  final QuizzesRepository? quizzesRepository;
  final NotificationRepository notificationRepository;
  final LocalNotificationScheduler notificationScheduler;

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(
          create: (_) => ThemeCubit(
            repository: settingsRepository,
            initialThemeMode: initialThemeMode,
          ),
        ),
        BlocProvider(
          create: (_) => LanguageCubit(
            repository: settingsRepository,
            initialLocale: initialLocale,
          ),
        ),
        BlocProvider(
          create: (_) => AuthenticationCubit(
            getCurrentUser: GetCurrentUser(authenticationRepository),
            signIn: SignIn(authenticationRepository),
            registerAccount: RegisterAccount(authenticationRepository),
            requestPasswordReset: RequestPasswordReset(
              authenticationRepository,
            ),
            signOut: SignOut(authenticationRepository),
          ),
        ),
      ],
      child: _PlannerAppView(
        settingsRepository: settingsRepository,
        profileRepository: profileRepository,
        plannerRepository: plannerRepository,
        notesRepository: notesRepository,
        assistantRepository: assistantRepository,
        flashcardsRepository: flashcardsRepository,
        quizzesRepository: quizzesRepository,
        notificationRepository: notificationRepository,
        notificationScheduler: notificationScheduler,
        onboardingCompleted: onboardingCompleted,
      ),
    );
  }
}

class _PlannerAppView extends StatelessWidget {
  const _PlannerAppView({
    required this.settingsRepository,
    required this.profileRepository,
    required this.plannerRepository,
    required this.notesRepository,
    this.assistantRepository,
    this.flashcardsRepository,
    this.quizzesRepository,
    required this.notificationRepository,
    required this.notificationScheduler,
    required this.onboardingCompleted,
  });

  final SettingsRepository settingsRepository;
  final StudentProfileRepository profileRepository;
  final PlannerRepository plannerRepository;
  final NotesRepository notesRepository;
  final AssistantRepository? assistantRepository;
  final FlashcardsRepository? flashcardsRepository;
  final QuizzesRepository? quizzesRepository;
  final NotificationRepository notificationRepository;
  final LocalNotificationScheduler notificationScheduler;
  final bool onboardingCompleted;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ThemeCubit, ThemeMode>(
      builder: (context, themeMode) {
        return BlocBuilder<LanguageCubit, Locale>(
          builder: (context, locale) {
            return MaterialApp(
              debugShowCheckedModeBanner: false,
              onGenerateTitle: (context) =>
                  AppLocalizations.of(context)!.appTitle,
              theme: AppTheme.light(locale),
              darkTheme: AppTheme.dark(locale),
              themeMode: themeMode,
              locale: locale,
              supportedLocales: AppLocalizations.supportedLocales,
              localizationsDelegates: const [
                AppLocalizations.delegate,
                GlobalMaterialLocalizations.delegate,
                GlobalWidgetsLocalizations.delegate,
                GlobalCupertinoLocalizations.delegate,
              ],
              home: AppFlowRouter(
                settingsRepository: settingsRepository,
                profileRepository: profileRepository,
                plannerRepository: plannerRepository,
                notesRepository: notesRepository,
                assistantRepository: assistantRepository,
                flashcardsRepository: flashcardsRepository,
                quizzesRepository: quizzesRepository,
                notificationRepository: notificationRepository,
                notificationScheduler: notificationScheduler,
                onboardingCompleted: onboardingCompleted,
              ),
            );
          },
        );
      },
    );
  }
}
