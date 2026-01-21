import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/providers/bible_provider.dart';
import '../../../core/providers/user_provider.dart';
import '../../../core/models/bible_models.dart';

/// Bible books list and navigation screen.
class BibleScreen extends ConsumerWidget {
  const BibleScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final bibleState = ref.watch(bibleProvider);
    final user = ref.watch(userProvider);
    final currentVersion = user?.settings.preferredTranslation?.toUpperCase() ?? 'NKJV';
    
    // Divide books into OT and NT (roughly)
    // In a real app, this might be a property of BibleBook
    // For now we'll use the canonical division: first 39 are OT
    final otBooks = bibleState.books.take(39).toList();
    final ntBooks = bibleState.books.skip(39).toList();

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.pop(),
        ),
        title: const Text('Bible'),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: Center(
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: AppTheme.primary.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  currentVersion,
                  style: const TextStyle(
                    color: AppTheme.primary,
                    fontWeight: FontWeight.w600,
                    fontSize: 12,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
      body: bibleState.isLoading
          ? const Center(child: CircularProgressIndicator())
          : DefaultTabController(
              length: 2,
              child: Column(
                children: [
                  const TabBar(
                    tabs: [
                      Tab(text: 'Old Testament'),
                      Tab(text: 'New Testament'),
                    ],
                    labelColor: AppTheme.primary,
                    unselectedLabelColor: AppTheme.textSecondary,
                    indicatorColor: AppTheme.primary,
                  ),
                  Expanded(
                    child: TabBarView(
                      children: [
                        _BookList(books: otBooks),
                        _BookList(books: ntBooks),
                      ],
                    ),
                  ),
                ],
              ),
            ),
    );
  }
}

class _BookList extends ConsumerWidget {
  final List<BibleBook> books;

  const _BookList({required this.books});

  void _showChapterPicker(BuildContext context, WidgetRef ref, BibleBook book) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => _ChapterPicker(book: book),
    ).then((chapterNum) {
      if (chapterNum != null && context.mounted) {
        ref.read(bibleProvider.notifier).selectBook(book);
        ref.read(bibleProvider.notifier).selectChapter(chapterNum as int);
        context.push('/bible/read');
      }
    });
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: books.length,
      itemBuilder: (context, index) {
        final book = books[index];
        return _BookTile(
          name: book.name, onTap: () => _showChapterPicker(context, ref, book));
      },
    );
  }
}

class _ChapterPicker extends StatelessWidget {
  final BibleBook book;

  const _ChapterPicker({required this.book});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: AppTheme.background,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
      constraints: BoxConstraints(maxHeight: MediaQuery.of(context).size.height * 0.7),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              Text(book.name, style: Theme.of(context).textTheme.headlineSmall),
              const Spacer(),
              IconButton(icon: const Icon(Icons.close), onPressed: () => Navigator.pop(context)),
            ],
          ),
          const SizedBox(height: 16),
          Text(
            'Select Chapter',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: AppTheme.textSecondary),
          ),
          const SizedBox(height: 24),
          Expanded(
            child: GridView.builder(
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 5,
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
              ),
              itemCount: book.chapters.length,
              itemBuilder: (context, index) {
                final chapterNum = book.chapters[index].number;
                return InkWell(
                  onTap: () => Navigator.pop(context, chapterNum),
                  borderRadius: BorderRadius.circular(12),
                  child: Container(
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      border: Border.all(color: AppTheme.secondary),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text('$chapterNum', style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 16)),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _BookTile extends StatelessWidget {
  final String name;
  final VoidCallback? onTap;

  const _BookTile({
    required this.name,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        margin: const EdgeInsets.only(bottom: 8),
        decoration: BoxDecoration(
          color: AppTheme.surface,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          children: [
            Text(
              name,
              style: Theme.of(context).textTheme.bodyLarge,
            ),
            const Spacer(),
            Icon(
              Icons.chevron_right,
              color: AppTheme.textHint,
            ),
          ],
        ),
      ),
    );
  }
}
