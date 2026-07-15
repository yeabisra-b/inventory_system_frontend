import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';

class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('About Developer'),
        backgroundColor: colorScheme.surface,
        scrolledUnderElevation: 0,
      ),
      body: ListView(
        padding: const EdgeInsets.all(24.0),
        children: [
          _buildHeader(theme, colorScheme),
          const SizedBox(height: 32),
          
          Text(
            'Motivated and detail-oriented Software Engineer. Enthusiastic about tackling complex challenges and building reliable, efficient solutions.',
            textAlign: TextAlign.center,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: colorScheme.onSurfaceVariant,
              height: 1.5,
            ),
          ),
          
          const SizedBox(height: 32),
          _buildSectionTitle('Contact', theme),
          const SizedBox(height: 16),
          _buildLinkItem(
            context: context,
            theme: theme,
            colorScheme: colorScheme,
            icon: Icons.code,
            title: 'GitHub',
            subtitle: 'https://github.com/yeabisra-b',
            url: 'https://github.com/yeabisra-b',
          ),
          const SizedBox(height: 12),
          _buildLinkItem(
            context: context,
            theme: theme,
            colorScheme: colorScheme,
            icon: Icons.link,
            title: 'LinkedIn',
            subtitle: 'https://www.linkedin.com/in/yeabisra-bizuwork-6159202b2',
            url: 'https://www.linkedin.com/in/yeabisra-bizuwork-6159202b2',
          ),
          
          const SizedBox(height: 32),
         
          const SizedBox(height: 32),
          _buildSectionTitle('Other Projects', theme),
          const SizedBox(height: 16),
          _buildProjectItem(
            theme: theme,
            colorScheme: colorScheme,
            title: 'tclip',
            description: 'A lightweight CLI tool in Rust to manage clipboard operations via terminal pipes.',
          ),
          const SizedBox(height: 12),
          _buildProjectItem(
            theme: theme,
            colorScheme: colorScheme,
            title: 'Vital Events & Rental Systems',
            description: 'Full-stack web applications for managing vital records and streamlining rental properties management.',
          ),
          const SizedBox(height: 32),
        ],
      ),
    );
  }

  Widget _buildHeader(ThemeData theme, ColorScheme colorScheme) {
    return Column(
      children: [
        ClipOval(
          child: Image.network(
            'https://imgur.com/G3j2sIU.jpg',
            width: 100,
            height: 100,
            fit: BoxFit.cover,
            errorBuilder: (context, error, stackTrace) {
              return Container(
                width: 100,
                height: 100,
                decoration: BoxDecoration(
                  color: colorScheme.primaryContainer,
                  shape: BoxShape.circle,
                ),
                alignment: Alignment.center,
                child: Text(
                  'YB',
                  style: theme.textTheme.displayMedium?.copyWith(
                    color: colorScheme.onPrimaryContainer,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              );
            },
            loadingBuilder: (context, child, loadingProgress) {
              if (loadingProgress == null) return child;
              return Container(
                width: 100,
                height: 100,
                decoration: BoxDecoration(
                  color: colorScheme.primaryContainer,
                  shape: BoxShape.circle,
                ),
                alignment: Alignment.center,
                child: const CircularProgressIndicator(),
              );
            },
          ),
        ),
        const SizedBox(height: 16),
        Text(
          'Yeabisra Bizuwork',
          style: theme.textTheme.headlineSmall?.copyWith(
            fontWeight: FontWeight.bold,
            color: colorScheme.onSurface,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          'Software Engineer',
          style: theme.textTheme.titleMedium?.copyWith(
            color: colorScheme.primary,
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(height: 16),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.email_outlined, size: 16, color: colorScheme.onSurfaceVariant),
            const SizedBox(width: 6),
            SelectableText(
              'byeabisra@gmail.com',
              style: theme.textTheme.bodyMedium?.copyWith(color: colorScheme.onSurfaceVariant),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildSectionTitle(String title, ThemeData theme) {
    return Text(
      title,
      style: theme.textTheme.titleMedium?.copyWith(
        fontWeight: FontWeight.bold,
        color: theme.colorScheme.onSurface,
      ),
    );
  }

  Widget _buildLinkItem({
    required BuildContext context,
    required ThemeData theme,
    required ColorScheme colorScheme,
    required IconData icon,
    required String title,
    required String subtitle,
    required String url,
  }) {
    return Material(
      color: colorScheme.surfaceContainerHighest.withValues(alpha: 0.3),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: colorScheme.outlineVariant.withValues(alpha: 0.5)),
      ),
      clipBehavior: Clip.antiAlias,
      child: ListTile(
        leading: Icon(icon, color: colorScheme.primary),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
        subtitle: SelectableText(subtitle),
        trailing: IconButton(
          icon: const Icon(Icons.copy, size: 16),
          onPressed: () {
            Clipboard.setData(ClipboardData(text: subtitle));
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text('$title link copied to clipboard')),
            );
          },
        ),
        onTap: () async {
          final uri = Uri.parse(url);
          if (await canLaunchUrl(uri)) {
            await launchUrl(uri, mode: LaunchMode.externalApplication);
          } else {
            if (context.mounted) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text('Could not open $title link')),
              );
            }
          }
        },
      ),
    );
  }

  Widget _buildProjectItem({
    required ThemeData theme,
    required ColorScheme colorScheme,
    required String title,
    required String description,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: colorScheme.surfaceContainerHighest.withValues(alpha: 0.3),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: colorScheme.outlineVariant.withValues(alpha: 0.5)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.bold,
              color: colorScheme.onSurface,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            description,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: colorScheme.onSurfaceVariant,
              height: 1.4,
            ),
          ),
        ],
      ),
    );
  }
}
