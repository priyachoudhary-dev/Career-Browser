import 'package:flutter/material.dart';

import '_section.dart';

/// Long-form quiz and content disclaimer. The first-launch Disclaimer screen
/// is a short summary; this is the full version.
class QuizDisclaimerScreen extends StatelessWidget {
  const QuizDisclaimerScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const LegalScaffold(
      title: 'Quiz & Content Disclaimer',
      lastUpdated: '13 June 2026',
      intro:
          'Career Browser is a self-discovery tool, not a diagnostic test and '
          'not a substitute for advice from a counsellor, teacher, or '
          'mental-health professional. Please read this page before reading '
          'too much into your results.',
      sections: [
        LegalSection(
          heading: 'The quizzes are educational, not clinical',
          body:
              'Career Browser offers eleven self-report assessments: a '
              'RIASEC interest survey, a Big Five personality questionnaire, '
              'an IPIP-VIA character-strengths inventory, a Multiple '
              'Intelligences inventory, an Emotional Intelligence self-'
              'report, a Grit scale, a General Self-Efficacy scale, a Career '
              'Decision-Making Self-Efficacy scale, a Decision-Making Style '
              'inventory, a combined Growth Mindset + Locus of Control '
              'check-in, and a Work Values exercise.\n\n'
              'These are educational and self-reflective. They are not '
              'clinical, diagnostic, or psychometric instruments in any '
              'regulated sense. They cannot diagnose a disorder, predict '
              'success, or replace the judgement of a qualified professional.',
        ),
        LegalSection(
          heading: 'Where the items come from',
          body:
              'Where the underlying instrument is in the public domain we '
              'used the published items directly: the O*NET Interest '
              'Profiler (US Department of Labor), the IPIP item pool, the '
              'IPIP-VIA strengths inventory, the Schwarzer & Jerusalem '
              '(1995) General Self-Efficacy Scale, and the Duckworth & '
              'Quinn (2009) Short Grit Scale.\n\n'
              'Where the underlying instrument is copyrighted (for example '
              'the proprietary VIA-IS, the MBTI, or the BFI-2), we authored '
              'original items in the spirit of the published framework and '
              'do not reproduce protected text. Full citations are listed on '
              'the Acknowledgements page.',
        ),
        LegalSection(
          heading: 'Results are sensitive to the moment you take them',
          body:
              'Self-report scores reflect the version of you that filled in '
              'the form at that moment. Mood, recent events, the way you '
              'happen to read a particular item, how tired or hungry you '
              'are, and the order of the questions can all nudge the result. '
              'Reliability of short self-reports like these is limited by '
              'design.\n\n'
              'If you take the same quiz again next week, your scores will '
              'almost certainly be a little different. That is normal. '
              'Trends across several attempts are more meaningful than any '
              'single result.',
        ),
        LegalSection(
          heading: 'Do not use results to gatekeep yourself',
          body:
              'Please do not use Career Browser to decide that you are or '
              'are not "cut out" for a particular career, school, college '
              'major, relationship, or hobby. A self-report score of "low" '
              'on any dimension is a snapshot, not a verdict, and certainly '
              'not a barrier.\n\n'
              'Use the results as conversation starters — with yourself, a '
              'teacher, a parent, a counsellor, or a friend — about '
              'directions worth exploring, not directions worth closing off.',
        ),
        LegalSection(
          heading: 'About the career suggestions',
          body:
              'The list of professions on each card, the descriptions, and '
              'the "match" rankings are generated and ranked using AI based '
              'on your quiz scores and on the interest text you typed. They '
              'are approximate, not authoritative.\n\n'
              'Treat them as a starting point for research. Verify any fact '
              'that matters to you — salary ranges, required degrees, '
              'licensing rules, day-to-day responsibilities — against '
              'official sources, school counsellors, or people who actually '
              'do the job.',
        ),
        LegalSection(
          heading: 'If a result upsets you',
          body:
              'A quiz result is just a list of numbers. If reading your '
              'scores leaves you feeling anxious, low, or stuck — please '
              'talk to someone you trust. A parent, a guardian, a teacher, '
              'or a counsellor are good first stops. If you are in '
              'persistent distress, please reach out to a qualified '
              'mental-health professional.\n\n'
              'In India, you can also contact the iCALL helpline at '
              '9152987821 (Mon-Sat, 8am-10pm) or any other helpline you '
              'trust.',
        ),
        LegalSection(
          heading: 'No suitability for high-stakes decisions',
          body:
              'Career Browser is not suitable for selection decisions of any '
              'kind. Do not use it as part of a recruitment process, an '
              'admissions process, a counselling assessment, a court '
              'proceeding, or any other context where a decision will be '
              'made about another person on the basis of their score.',
        ),
        LegalSection(
          heading: 'Translations and cultural fit',
          body:
              'The instruments adapted for this app were originally '
              'developed in English and largely with Western populations. '
              'Some items may translate awkwardly into local Indian context, '
              'and some may simply not fit a given community well. Bear '
              'that in mind when reading your results.',
        ),
        LegalSection(
          heading: 'Limits of our responsibility',
          body:
              'Cinute InfoMedia, Sandeep Maske, and any contributors to '
              'Career Browser are not responsible for decisions you make on '
              'the basis of your results. The app is offered as a tool for '
              'reflection. The decisions are yours. See the Limitation of '
              'Liability page for the formal version.',
        ),
        LegalSection(
          heading: 'Reporting an item that feels wrong',
          body:
              'If a quiz item seems poorly worded, offensive, ambiguous, or '
              'culturally inappropriate, please email '
              'support@cinuteinfomedia.com with the assessment name and the '
              'item number. We read every report and revise the wording '
              'when it is warranted.',
        ),
      ],
    );
  }
}
