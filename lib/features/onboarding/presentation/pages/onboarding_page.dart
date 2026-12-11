import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:smart_student_planner/core/theme/app_design_system.dart';
import 'package:smart_student_planner/features/onboarding/presentation/widgets/onboarding_illustration.dart';
import 'package:smart_student_planner/features/settings/presentation/cubit/language_cubit.dart';
import 'package:smart_student_planner/l10n/app_localizations.dart';

class OnboardingPage extends StatefulWidget {
  const OnboardingPage({
    required this.onComplete,
    required this.onSkip,
    super.key,
  });

  final VoidCallback onComplete;
  final VoidCallback onSkip;

  @override
  State<OnboardingPage> createState() => _OnboardingPageState();
}

class _OnboardingPageState extends State<OnboardingPage> {
  static const _pageCount = 4;
  final PageController _controller = PageController();
  int _currentPage = 0;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colors = context.appColors;
    final locale = context.watch<LanguageCubit>().state;
    final isRtl = Directionality.of(context) == TextDirection.rtl;

    return Scaffold(
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            return Padding(
              padding: const EdgeInsetsDirectional.fromSTEB(
                AppSpacing.lg,
                AppSpacing.sm,
                AppSpacing.lg,
                AppSpacing.md,
              ),
              child: Column(
                children: [
                  Row(
                    children: [
                      _LanguageSelector(languageCode: locale.languageCode),
                      const Spacer(),
                      if (_currentPage < _pageCount - 1)
                        TextButton(
                          onPressed: widget.onSkip,
                          child: Text(l10n.onboardingSkip),
                        )
                      else
                        Text(
                          l10n.onboardingPageIndicator(
                            _currentPage + 1,
                            _pageCount,
                          ),
                          style: Theme.of(context).textTheme.bodySmall
                              ?.copyWith(color: colors.foregroundMuted),
                        ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  Expanded(
                    child: PageView.builder(
                      controller: _controller,
                      itemCount: _pageCount,
                      onPageChanged: (page) =>
                          setState(() => _currentPage = page),
                      itemBuilder: (context, index) => _OnboardingPageContent(
                        page: index,
                        maxHeight: constraints.maxHeight,
                      ),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  Semantics(
                    label: l10n.onboardingPageIndicator(
                      _currentPage + 1,
                      _pageCount,
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: List.generate(_pageCount, (index) {
                        final selected = index == _currentPage;
                        return AnimatedContainer(
                          duration: const Duration(milliseconds: 220),
                          curve: Curves.easeOutCubic,
                          margin: const EdgeInsets.symmetric(
                            horizontal: AppSpacing.xxs,
                          ),
                          width: selected ? 28 : 7,
                          height: 7,
                          decoration: BoxDecoration(
                            color: selected
                                ? colors.heroStart
                                : colors.sage.withValues(alpha: 0.45),
                            borderRadius: BorderRadius.circular(AppRadius.pill),
                          ),
                        );
                      }),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  Row(
                    children: [
                      if (_currentPage > 0)
                        OutlinedButton.icon(
                          onPressed: () => _controller.previousPage(
                            duration: const Duration(milliseconds: 280),
                            curve: Curves.easeOutCubic,
                          ),
                          icon: Icon(
                            isRtl
                                ? Icons.arrow_forward_rounded
                                : Icons.arrow_back_rounded,
                            size: 18,
                          ),
                          label: Text(l10n.onboardingBack),
                        )
                      else
                        const SizedBox(width: 4),
                      const Spacer(),
                      FilledButton.icon(
                        onPressed: _currentPage == _pageCount - 1
                            ? widget.onComplete
                            : () => _controller.nextPage(
                                duration: const Duration(milliseconds: 320),
                                curve: Curves.easeOutCubic,
                              ),
                        icon: Icon(
                          isRtl
                              ? Icons.arrow_back_rounded
                              : Icons.arrow_forward_rounded,
                          size: 18,
                        ),
                        label: Text(
                          _currentPage == _pageCount - 1
                              ? l10n.onboardingGetStarted
                              : l10n.onboardingNext,
                        ),
                        style: FilledButton.styleFrom(
                          backgroundColor: colors.heroStart,
                          foregroundColor: colors.onHero,
                          padding: const EdgeInsets.symmetric(
                            horizontal: AppSpacing.lg,
                            vertical: AppSpacing.md,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(AppRadius.sm),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}

class _LanguageSelector extends StatelessWidget {
  const _LanguageSelector({required this.languageCode});

  final String languageCode;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return SegmentedButton<String>(
      showSelectedIcon: false,
      style: SegmentedButton.styleFrom(
        visualDensity: VisualDensity.compact,
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm),
        textStyle: Theme.of(context).textTheme.bodySmall,
      ),
      segments: [
        ButtonSegment(value: 'en', label: Text(l10n.onboardingEnglish)),
        ButtonSegment(value: 'ar', label: Text(l10n.onboardingArabic)),
      ],
      selected: {languageCode},
      onSelectionChanged: (selection) {
        if (selection.isNotEmpty) {
          context.read<LanguageCubit>().setLanguage(selection.first);
        }
      },
    );
  }
}

class _OnboardingPageContent extends StatelessWidget {
  const _OnboardingPageContent({required this.page, required this.maxHeight});

  final int page;
  final double maxHeight;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colors = context.appColors;
    final title = switch (page) {
      0 => l10n.onboardingTitle1,
      1 => l10n.onboardingTitle2,
      2 => l10n.onboardingTitle3,
      _ => l10n.onboardingTitle4,
    };
    final description = switch (page) {
      0 => l10n.onboardingBody1,
      1 => l10n.onboardingBody2,
      2 => l10n.onboardingBody3,
      _ => l10n.onboardingBody4,
    };
    final illustrationHeight = maxHeight < 650 ? 205.0 : 260.0;

    return SingleChildScrollView(
      padding: const EdgeInsetsDirectional.only(
        top: AppSpacing.sm,
        bottom: AppSpacing.sm,
      ),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 560),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                height: illustrationHeight,
                decoration: BoxDecoration(
                  color: colors.primarySoft,
                  borderRadius: BorderRadius.circular(AppRadius.lg),
                  border: Border.all(color: colors.outline),
                  boxShadow: AppShadows.card(colors),
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(AppRadius.lg),
                  child: OnboardingIllustration(page: page),
                ),
              ),
              SizedBox(height: maxHeight < 650 ? AppSpacing.lg : AppSpacing.xl),
              AnimatedSwitcher(
                duration: const Duration(milliseconds: 200),
                child: Text(
                  title,
                  key: ValueKey('onboarding-title-$page'),
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.headlineSmall
                      ?.copyWith(color: colors.foreground),
                ),
              ),
              const SizedBox(height: AppSpacing.sm),
              AnimatedSwitcher(
                duration: const Duration(milliseconds: 220),
                child: Text(
                  description,
                  key: ValueKey('onboarding-body-$page'),
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.bodyLarge
                      ?.copyWith(color: colors.foregroundMuted),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
