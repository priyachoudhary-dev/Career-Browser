import 'package:flutter/material.dart';

import '_section.dart';

/// Plain-English privacy policy for the Career Browser Android app.
class PrivacyPolicyScreen extends StatelessWidget {
  const PrivacyPolicyScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const LegalScaffold(
      title: 'Privacy Policy',
      lastUpdated: '13 June 2026',
      intro:
          'Short version: there are no accounts, no analytics, no advertising '
          'IDs, and no personal data leaves your phone except when you ask the '
          'app to fetch a profession card or compute interest matches.',
      sections: [
        LegalSection(
          heading: 'Who we are',
          body:
              'Career Browser is published by Cinute InfoMedia, a small studio '
              'based in India, and was built by Sandeep Maske. You can reach '
              'us at any time at support@cinuteinfomedia.com or via '
              'www.cinuteinfomedia.com.\n\n'
              'This policy explains, in plain English, what data the app does '
              'and does not handle. If something here is unclear, please write '
              'to us — we would rather rewrite this page than leave you '
              'guessing.',
        ),
        LegalSection(
          heading: 'What we deliberately do NOT collect',
          body:
              'We do not ask you to create an account. There is no sign-up, no '
              'email, no phone number, no name, no date of birth, no school '
              'name, and no social login.\n\n'
              'We do not run analytics SDKs that track individual users. We do '
              'not measure who you are, where you tap, or how long you spend '
              'on a screen. We do not request access to your contacts, your '
              'photos, your microphone, your camera, or your location.\n\n'
              'We do not use advertising identifiers (Google Advertising ID or '
              'similar) and we do not show ads inside the app.',
        ),
        LegalSection(
          heading: 'What is stored on your device',
          body:
              'Your quiz answers, your computed scores, your saved interests, '
              'and the disclaimer-acceptance flag are written to '
              'SharedPreferences on your phone using the Android app sandbox. '
              'That data never leaves the device unless you copy it out '
              'yourself.\n\n'
              'Because nothing is synced, these results are tied to this '
              'installation only. Reinstalling the app, clearing app storage, '
              'or switching devices will start you with a clean slate.',
        ),
        LegalSection(
          heading: 'What is sent to our backend',
          body:
              'Two things, and only two, are sent to our backend (hosted on '
              'Fly.io):\n\n'
              '• When you open a profession card, the app sends the public '
              'slug of that profession (e.g. "data-scientist") so we can '
              'return the matching description and image.\n\n'
              '• When you use the "My interests" feature, the free-text '
              'description you type is sent to the backend so an AI model can '
              'compute which professions are a good match. This text is used '
              'only to serve that one request and is not stored in any '
              'database afterwards.\n\n'
              'No identifier of you, your device, or your install is attached '
              'to either request.',
        ),
        LegalSection(
          heading: 'Cookies and tracking technologies',
          body:
              'Career Browser is a native Android app, not a website, so '
              'there are no cookies in the traditional sense. We do not use '
              'fingerprinting, beacons, or any cross-app tracking technique. '
              'We do not share data with advertising networks, data brokers, '
              'or social platforms.',
        ),
        LegalSection(
          heading: "Children's privacy",
          body:
              'Career Browser is built for students, including minors, and we '
              'recommend the app for ages 13 and above. Because we do not ask '
              'for or accept personal data — no name, no age, no email — we '
              'do not knowingly collect personal information from anyone, '
              'regardless of age.\n\n'
              'If you are a parent or guardian and you believe your child has '
              'shared something through the app that you would like reviewed, '
              'please email support@cinuteinfomedia.com and we will respond '
              'within a few days.',
        ),
        LegalSection(
          heading: 'Third-party services',
          body:
              'A handful of third parties are involved in delivering the '
              'app, but none of them receive personally identifying '
              'information from us:\n\n'
              '• Fly.io hosts the backend that returns profession content.\n\n'
              '• Google Fonts CDN serves the typeface used in the app the '
              'first time it is fetched.\n\n'
              '• Google Gemini generates the textual content (overviews, '
              'day-in-the-life, etc.) that the backend returns.\n\n'
              '• Cloudflare Workers AI generates the hero images for each '
              'profession.\n\n'
              'These vendors process only the request payloads we send (a '
              'profession slug or the interest text). Their own privacy '
              'practices are governed by their respective policies.',
        ),
        LegalSection(
          heading: 'Data retention',
          body:
              'Our backend does not maintain a per-user profile of any kind. '
              'It keeps only the public catalogue of professions and any AI '
              'output that has been generated for those public slugs so the '
              'next person who opens the same card can be served faster. '
              'There is no log of who asked for which card.\n\n'
              'On-device data (your scores, interests, disclaimer state) stays '
              'on your phone for as long as you keep the app installed.',
        ),
        LegalSection(
          heading: 'Data security',
          body:
              'All network requests between the app and our backend use HTTPS '
              '(TLS) so they cannot be read in transit. Your on-device data '
              'lives inside the standard Android app sandbox, which prevents '
              'other apps from reading it.\n\n'
              'No system is perfectly secure. If you suspect a vulnerability '
              'in Career Browser, please write to '
              'support@cinuteinfomedia.com so we can address it.',
        ),
        LegalSection(
          heading: 'Your rights and how to delete your data',
          body:
              'Because we do not hold any personally identifying data about '
              'you, there is nothing for us to look up, export, or delete on '
              'our side. To delete the data the app keeps on your phone, you '
              'have two options: clear the app\'s storage from Android '
              'Settings, or uninstall the app. Either action removes every '
              'quiz answer, score, and saved interest immediately.',
        ),
        LegalSection(
          heading: 'Changes to this policy',
          body:
              'We may revise this policy from time to time, for example when '
              'we add a feature or replace a vendor. If we make a change that '
              'meaningfully affects what data is processed, we will update '
              'the "Last updated" date above and reset the in-app disclaimer '
              'acceptance so you see the updated terms on next launch.',
        ),
        LegalSection(
          heading: 'How to contact us about privacy',
          body:
              'Questions, corrections, or concerns about this policy can be '
              'sent to support@cinuteinfomedia.com. We aim to acknowledge '
              'within 24 hours and resolve within 15 days. For grievances '
              'under the Indian Information Technology Rules, 2021, see the '
              '"Contact & Grievance" page.',
        ),
      ],
    );
  }
}
