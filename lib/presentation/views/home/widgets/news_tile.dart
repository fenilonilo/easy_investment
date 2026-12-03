import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../data/models/news_item_model.dart';

Future<void> openNewsLink(String link) async {
  final uri = Uri.tryParse(link);
  if (uri == null || (uri.scheme != 'http' && uri.scheme != 'https')) return;
  await launchUrl(uri, mode: LaunchMode.externalApplication);
}

/// Item de notícia em lista: fonte · tempo, título e resumo curto.
class NewsTile extends StatelessWidget {
  final NewsItemModel news;
  final bool showDivider;

  const NewsTile({super.key, required this.news, this.showDivider = true});

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final summary = news.summary ?? '';
    return InkWell(
      onTap: () => openNewsLink(news.link),
      child: Container(
        padding: const EdgeInsets.fromLTRB(20, 14, 20, 14),
        decoration: BoxDecoration(
          border: showDivider
              ? Border(bottom: BorderSide(color: p.border))
              : null,
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    [
                      news.publisher,
                      Formatters.relativeTime(news.providerPublishTime),
                    ].where((s) => s.isNotEmpty).join(' · '),
                    style: TextStyle(
                      color: p.textMuted,
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 6),
                  Text(
                    news.title,
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                      height: 1.35,
                    ),
                    maxLines: 3,
                    overflow: TextOverflow.ellipsis,
                  ),
                  if (summary.isNotEmpty) ...[
                    const SizedBox(height: 4),
                    Text(
                      summary,
                      style: TextStyle(
                        color: p.textMuted,
                        fontSize: 13,
                        height: 1.4,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(width: 12),
            Padding(
              padding: const EdgeInsets.only(top: 18),
              child: Icon(
                Icons.north_east_rounded,
                size: 16,
                color: p.textMuted,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
