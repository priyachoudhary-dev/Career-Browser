import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

import '../data/profession.dart';
import '../data/profession_repository.dart';
import '../widgets/app_drawer.dart';
import '../widgets/error_view.dart';
import 'detail_screen.dart';

/// Free-text interest input → AI-matched career recommendations.
class InterestsScreen extends StatefulWidget {
  const InterestsScreen({super.key});

  @override
  State<InterestsScreen> createState() => _InterestsScreenState();
}

class _InterestsScreenState extends State<InterestsScreen> {
  final _controller = TextEditingController();
  Future<List<Profession>>? _future;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _submit() {
    final text = _controller.text.trim();
    if (text.length < 6) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Tell us a bit more — at least a sentence.')),
      );
      return;
    }
    setState(() {
      _future = ProfessionRepository.instance.matchInterests(text);
    });
  }

  void _setExample(String s) {
    _controller.text = s;
    _submit();
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Scaffold(
      drawer: const AppDrawer(),
      appBar: AppBar(title: const Text('My interests')),
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 0),
              child: Text(
                "Tell us what you love",
                style: Theme.of(context).textTheme.headlineMedium,
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 14),
              child: Text(
                "Hobbies, school subjects you enjoy, things you find yourself doing for hours — anything. We'll match you to careers that fit.",
                style: TextStyle(
                  color: scheme.onSurface.withValues(alpha: 0.65),
                  height: 1.4,
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: TextField(
                controller: _controller,
                maxLines: 4,
                minLines: 4,
                textInputAction: TextInputAction.newline,
                decoration: InputDecoration(
                  hintText:
                      'e.g. I love drawing in my free time, biology is my favourite subject, and I want to do something that helps animals…',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                  contentPadding: const EdgeInsets.all(14),
                ),
              ),
            ),
            const SizedBox(height: 10),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Row(
                children: [
                  Expanded(
                    child: FilledButton.icon(
                      onPressed: _submit,
                      icon: const Icon(Icons.auto_awesome),
                      label: const Text('Find my careers'),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 8),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  _ExampleChip(
                      label: 'Loves drawing + helping people',
                      onTap: () => _setExample(
                          'I love drawing and art class, and I want to do something that helps people in a real way.')),
                  _ExampleChip(
                      label: 'Coding + games',
                      onTap: () => _setExample(
                          'I spend hours playing and modding video games, and I enjoy maths and coding.')),
                  _ExampleChip(
                      label: 'Outdoors + curious',
                      onTap: () => _setExample(
                          'I love being outdoors, hiking, watching birds, and I am always curious about how nature works.')),
                ],
              ),
            ),
            const SizedBox(height: 12),
            Expanded(
              child: FutureBuilder<List<Profession>>(
                future: _future,
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.none) {
                    return Center(
                      child: Padding(
                        padding: const EdgeInsets.all(28),
                        child: Text(
                          'Your matches will appear here.',
                          style: TextStyle(
                            color: scheme.onSurface.withValues(alpha: 0.5),
                          ),
                        ),
                      ),
                    );
                  }
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          CircularProgressIndicator(),
                          SizedBox(height: 14),
                          Text("Thinking… (~10 seconds)"),
                        ],
                      ),
                    );
                  }
                  if (snapshot.hasError) {
                    return Padding(
                      padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                      child: Align(
                        alignment: Alignment.topCenter,
                        child: ErrorView(
                          error: asApiError(snapshot.error!),
                          onRetry: _submit,
                          compact: true,
                        ),
                      ),
                    );
                  }
                  final matches = snapshot.data ?? const [];
                  if (matches.isEmpty) {
                    return const Center(
                        child: Text('No matches found. Try rephrasing?'));
                  }
                  return ListView.separated(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                    itemCount: matches.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 10),
                    itemBuilder: (context, i) =>
                        _MatchTile(profession: matches[i]),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ExampleChip extends StatelessWidget {
  const _ExampleChip({required this.label, required this.onTap});
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return ActionChip(
      label: Text(label),
      onPressed: onTap,
      avatar: const Icon(Icons.bolt, size: 16),
      visualDensity: VisualDensity.compact,
    );
  }
}

class _MatchTile extends StatelessWidget {
  const _MatchTile({required this.profession});
  final Profession profession;

  void _open(BuildContext context) {
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => DetailScreen(seed: profession)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final posterUrl = profession.resolvedPosterUrl;
    return Material(
      color: scheme.surfaceContainerHigh,
      borderRadius: BorderRadius.circular(16),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => _open(context),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(
                width: 64,
                height: 80,
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(10),
                  child: posterUrl != null && posterUrl.isNotEmpty
                      ? CachedNetworkImage(
                          imageUrl: posterUrl,
                          fit: BoxFit.cover,
                          placeholder: (context, url) =>
                              _EmojiTile(emoji: profession.emoji),
                          errorWidget: (context, url, error) =>
                              _EmojiTile(emoji: profession.emoji),
                        )
                      : _EmojiTile(emoji: profession.emoji),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      profession.name,
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                    Text(
                      profession.category,
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: scheme.onSurface.withValues(alpha: 0.6),
                      ),
                    ),
                    if ((profession.matchReason ?? '').isNotEmpty) ...[
                      const SizedBox(height: 6),
                      Text(
                        profession.matchReason!,
                        style: const TextStyle(
                          fontSize: 14,
                          height: 1.35,
                          fontStyle: FontStyle.italic,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              Icon(Icons.chevron_right_rounded,
                  color: scheme.onSurface.withValues(alpha: 0.55)),
            ],
          ),
        ),
      ),
    );
  }
}

class _EmojiTile extends StatelessWidget {
  const _EmojiTile({required this.emoji});
  final String emoji;

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Theme.of(context).colorScheme.surfaceContainerHighest,
      alignment: Alignment.center,
      child: Text(emoji, style: const TextStyle(fontSize: 28)),
    );
  }
}
