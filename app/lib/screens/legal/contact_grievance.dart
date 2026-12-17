import 'package:flutter/material.dart';

import '_section.dart';

/// Contact details and the formal grievance-officer disclosure required by
/// the Indian Information Technology Rules, 2021.
class ContactGrievanceScreen extends StatelessWidget {
  const ContactGrievanceScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const LegalScaffold(
      title: 'Contact & Grievance',
      lastUpdated: '13 June 2026',
      intro:
          'For anything at all — bug reports, content corrections, privacy '
          'questions, takedown requests, or simply a hello — please reach '
          'us at support@cinuteinfomedia.com. We read every email.',
      sections: [
        LegalSection(
          heading: 'Primary support',
          body:
              'Email: support@cinuteinfomedia.com\n\n'
              'Website: https://www.cinuteinfomedia.com\n\n'
              'We aim to acknowledge every email within 24 hours on working '
              'days and to resolve or follow up on each request within 15 '
              'days.',
        ),
        LegalSection(
          heading: 'Postal address',
          body:
              'Cinute InfoMedia\n\n'
              'Address available on request. Please email '
              'support@cinuteinfomedia.com if you need a postal address for '
              'a formal communication and we will provide one promptly.',
        ),
        LegalSection(
          heading: 'Grievance Officer (India)',
          body:
              'In compliance with the Information Technology (Intermediary '
              'Guidelines and Digital Media Ethics Code) Rules, 2021, the '
              'designated Grievance Officer for Career Browser is:\n\n'
              '• Name: Sandeep Maske\n\n'
              '• Designation: Grievance Officer, Cinute InfoMedia\n\n'
              '• Email: support@cinuteinfomedia.com\n\n'
              'Please mark your email "Attention: Grievance Officer" so it '
              'is routed correctly. The Grievance Officer will acknowledge '
              'your complaint within 24 hours and endeavour to resolve it '
              'within 15 days from the date of receipt, in line with the '
              '2021 Rules.',
        ),
        LegalSection(
          heading: 'How to report a bad profession description',
          body:
              'If a profession card shows information that is factually '
              'wrong, biased, outdated, or just badly written, please email '
              'us with:\n\n'
              '• The profession name and, if you can see it, the URL-style '
              'slug shown in the app.\n\n'
              '• What is wrong with the description.\n\n'
              '• A correction or source if you have one (no obligation).\n\n'
              '• Optionally, a screenshot.\n\n'
              'We will review and either regenerate the entry against a '
              'tighter prompt, edit it manually, or remove the profession '
              'from the catalogue.',
        ),
        LegalSection(
          heading: "How to report a quiz item that doesn't feel right",
          body:
              'If a question in any of the eleven assessments feels '
              'unclear, biased, leading, culturally inappropriate, or '
              'simply uncomfortable, please email '
              'support@cinuteinfomedia.com with:\n\n'
              '• The name of the assessment (for example "Big Five" or '
              '"Grit").\n\n'
              '• The item number or, if you cannot remember, the text of '
              'the question.\n\n'
              '• What feels off about it.\n\n'
              'We treat these reports seriously and revise wording when it '
              'is warranted.',
        ),
        LegalSection(
          heading: 'How to raise a privacy concern',
          body:
              'If you believe Career Browser is handling data in a way that '
              'breaks our Privacy Policy or applicable law, please write to '
              'support@cinuteinfomedia.com with the subject line "Privacy '
              'concern" and include as much detail as you can: what you '
              'observed, when, on what device, and any relevant '
              'screenshots. Because we do not run accounts, we cannot look '
              'up a specific user; the more context you can share, the '
              'better.',
        ),
        LegalSection(
          heading: 'How to file a takedown request',
          body:
              'If you are a rights-holder or a represented professional and '
              'you believe Career Browser is displaying content that '
              'infringes your rights or misrepresents your profession, '
              'please email support@cinuteinfomedia.com with the subject '
              'line "Takedown request" and include:\n\n'
              '• A description of the content and where in the app you '
              'found it.\n\n'
              '• A statement of why it should be removed.\n\n'
              '• Your contact details so we can follow up.\n\n'
              'We will review and respond within 15 days.',
        ),
        LegalSection(
          heading: 'For media and partnership enquiries',
          body:
              'Press, partnership, and collaboration enquiries can be sent '
              'to the same address — support@cinuteinfomedia.com — with the '
              'subject line "Media" or "Partnership". Please include a '
              'short description of your organisation and what you would '
              'like to discuss.',
        ),
        LegalSection(
          heading: 'A note on response time',
          body:
              'Career Browser is built and maintained by a very small team. '
              'We try hard to respond within a day, but some weeks we are '
              'slower. Thank you for your patience — and please do follow '
              'up if a week passes with no reply.',
        ),
      ],
    );
  }
}
