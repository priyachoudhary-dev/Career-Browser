import 'package:flutter/material.dart';

import '_section.dart';

/// Terms of Service for Career Browser, written for a general audience.
class TermsOfServiceScreen extends StatelessWidget {
  const TermsOfServiceScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const LegalScaffold(
      title: 'Terms of Service',
      lastUpdated: '13 June 2026',
      intro:
          'By installing or using Career Browser you agree to these terms. '
          'They are deliberately short and plain — please read them.',
      sections: [
        LegalSection(
          heading: 'Acceptance of these terms',
          body:
              'Career Browser ("the app") is provided by Cinute InfoMedia. '
              'When you launched the app for the first time, you were asked '
              'to accept a Disclaimer screen. Continuing to use the app after '
              'that acceptance means you also accept these Terms of Service, '
              'the Privacy Policy, and the Quiz & Content Disclaimer.\n\n'
              'If you do not agree with any part of these terms, please stop '
              'using the app and uninstall it.',
        ),
        LegalSection(
          heading: 'Eligibility',
          body:
              'The app is intended for users who are at least 13 years old. '
              'If your country sets a higher minimum age for using an app '
              'without parental consent, that higher age applies to you.\n\n'
              'If you are below the age of majority in your jurisdiction, '
              'please use the app with the awareness and, where appropriate, '
              'the supervision of a parent or guardian.',
        ),
        LegalSection(
          heading: 'Permitted use',
          body:
              'You may use Career Browser for personal, non-commercial, '
              'educational purposes. That includes exploring professions, '
              'taking the self-assessment quizzes, sharing screenshots of '
              'your own results, and recommending the app to friends.',
        ),
        LegalSection(
          heading: 'What you must not do',
          body:
              'You agree not to:\n\n'
              '• Reverse engineer, decompile, or disassemble the app except '
              'to the limited extent allowed by applicable law.\n\n'
              '• Scrape or bulk-download the backend (for example by '
              'automating profession-card requests).\n\n'
              '• Resell, republish, or commercially distribute the AI-'
              'generated content (profession descriptions and images) as if '
              'it were your own or a paid product.\n\n'
              '• Use the app to harass anyone, to attempt to make the app '
              'misbehave, or to interfere with other users.\n\n'
              '• Send malicious payloads or attempt to exploit the backend.',
        ),
        LegalSection(
          heading: 'Intellectual property',
          body:
              'The Career Browser app code, brand, and visual design are '
              '© Cinute InfoMedia and are protected by Indian and '
              'international copyright law. The profession item banks are '
              'either drawn from public-domain instruments (see the '
              'Acknowledgements page) or were authored originally for this '
              'app.\n\n'
              'AI-generated profession descriptions and images do not '
              'themselves carry a copyright claim by us. We do not assert '
              'authorship of model output, and we do not grant you ownership '
              'of it either.',
        ),
        LegalSection(
          heading: 'Your text in "My interests"',
          body:
              'You retain all rights to any text you type into the "My '
              'interests" field. By submitting that text, you grant Cinute '
              'InfoMedia a transient, royalty-free, non-exclusive licence to '
              'transmit it to our backend solely for the purpose of computing '
              'profession matches for you in that session. We do not store '
              'this text after the request completes and we do not use it to '
              'train any model.',
        ),
        LegalSection(
          heading: 'Service availability',
          body:
              'We provide Career Browser on a best-effort basis. The backend '
              'may be slow, may be unavailable for maintenance, or may go '
              'down without notice. We do not guarantee any particular '
              'uptime, response time, or feature set.\n\n'
              'Some features (notably AI-generated profession details) will '
              'not work without an internet connection. The quizzes work '
              'fully offline once the app is open.',
        ),
        LegalSection(
          heading: 'Changes to the app',
          body:
              'We may add, change, or remove features at any time. We may '
              'reorder the catalogue of professions, retire old quizzes, or '
              'introduce new ones. We may change how results are presented. '
              'We will try not to break things you depend on, but we cannot '
              'commit to keeping every feature available forever.',
        ),
        LegalSection(
          heading: 'Termination',
          body:
              'You can stop using the app at any time by uninstalling it. We '
              'may, at our discretion, suspend or terminate access to the '
              'backend for any user we reasonably believe is misusing the '
              'service (for example by automated scraping). We may also '
              'discontinue the app entirely with or without notice.',
        ),
        LegalSection(
          heading: 'Governing law and jurisdiction',
          body:
              'These terms are governed by the laws of the Republic of India, '
              'without regard to its conflict-of-laws principles. You and '
              'Cinute InfoMedia agree that the courts located in Pune, '
              'Maharashtra, India will have exclusive jurisdiction over any '
              'dispute arising out of or relating to the app or these terms.',
        ),
        LegalSection(
          heading: 'How disputes are handled',
          body:
              'If you have a complaint about the app, please first email '
              'support@cinuteinfomedia.com so we can try to resolve it '
              'informally. Most issues can be sorted out this way. If we '
              'cannot reach a resolution within a reasonable time, either '
              'side may pursue the matter in the Pune courts as described '
              'above.',
        ),
        LegalSection(
          heading: 'Severability and entire agreement',
          body:
              'If any clause in these terms is found unenforceable, the rest '
              'of the terms remain in force. Together with the Privacy '
              'Policy, the Quiz & Content Disclaimer, the Limitation of '
              'Liability, and the AI & Content Policy, these terms form the '
              'entire agreement between you and Cinute InfoMedia regarding '
              'your use of Career Browser. They replace any earlier '
              'understanding on the same subject.',
        ),
      ],
    );
  }
}
