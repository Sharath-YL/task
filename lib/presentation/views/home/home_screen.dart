import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/constants/app_constants.dart';
import '../../viewmodels/auth_view_model.dart';
import '../../viewmodels/home_view_model.dart';
import '../../viewmodels/theme_view_model.dart';
import '../../widgets/app_text_field.dart';
import '../../widgets/primary_button.dart';
import '../auth/login_screen.dart';
import '../pdf/pdf_preview_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  static const routeName = '/';

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _formKey = GlobalKey<FormState>();

  @override
  Widget build(BuildContext context) {
    return Consumer3<AuthViewModel, ThemeViewModel, HomeViewModel>(
      builder: (context, authVm, themeVm, homeVm, _) {
        if (!authVm.isAuthenticated) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (!mounted) return;
            Navigator.of(context).pushReplacementNamed(LoginScreen.routeName);
          });
        }
        return Scaffold(
          appBar: AppBar(
            title: const Text('MagicSlides Studio'),
            actions: [
              IconButton(
                icon: Icon(
                  themeVm.isDarkMode
                      ? Icons.dark_mode
                      : Icons.light_mode_outlined,
                ),
                tooltip: 'Toggle theme',
                onPressed: themeVm.toggleTheme,
              ),
              IconButton(
                icon: const Icon(Icons.logout),
                tooltip: 'Logout',
                onPressed: authVm.signOut,
              ),
            ],
          ),
          body: Form(
            key: _formKey,
            child: CustomScrollView(
              physics: const BouncingScrollPhysics(),
              slivers: [
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _HeroHeader(
                          userEmail: authVm.user?.email ?? '',
                          latestUrl: homeVm.latestFileUrl,
                          hasGenerated: homeVm.hasGenerated,
                          onPreview: homeVm.latestFileUrl == null
                              ? null
                              : () => _goToPreview(
                                  context,
                                  homeVm.latestFileUrl!,
                                ),
                        ),
                        const SizedBox(height: 16),
                        _buildTopicCard(homeVm),
                        const SizedBox(height: 16),
                        _buildTemplateCard(homeVm),
                        const SizedBox(height: 16),
                        _buildOptionsCard(homeVm),
                        const SizedBox(height: 16),
                        _buildWatermarkCard(homeVm),
                        const SizedBox(height: 24),
                        PrimaryButton(
                          label: 'Generate presentation',
                          icon: Icons.auto_awesome,
                          isLoading: homeVm.isLoading,
                          onPressed: homeVm.isLoading
                              ? null
                              : () async {
                                  if (!_formKey.currentState!.validate()) {
                                    return;
                                  }
                                  final result = await homeVm.generateSlides(
                                    authVm.user!.email!,
                                  );
                                  if (!context.mounted) return;
                                  if (result.isSuccess) {
                                    _goToPreview(context, result.data!);
                                  } else {
                                    _showError(
                                      context,
                                      result.error.toString(),
                                    );
                                  }
                                },
                        ),
                        const SizedBox(height: 80),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildTopicCard(HomeViewModel vm) {
    return _SectionCard(
      title: 'Topic Input',
      subtitle: 'Describe what your presentation should cover.',
      child: Column(
        children: [
          AppTextField(
            controller: vm.topicController,
            label: 'Enter your topic',
            hint: 'e.g. The future of green mobility',
            validator: (value) {
              if (value == null || value.trim().isEmpty) {
                return 'Topic is required';
              }
              return null;
            },
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Slide count'),
                    Slider(
                      value: vm.slideCount.toDouble(),
                      min: 1,
                      max: 50,
                      label: '${vm.slideCount}',
                      onChanged: vm.updateSlideCount,
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(14),
                  color: Theme.of(
                    context,
                  ).colorScheme.primary.withValues(alpha: 0.1),
                ),
                child: Text('${vm.slideCount} slides'),
              ),
            ],
          ),
          const SizedBox(height: 12),
          DropdownButtonFormField<String>(
            value: vm.language,
            decoration: const InputDecoration(labelText: 'Language'),
            items: const [
              DropdownMenuItem(value: 'en', child: Text('English')),
              DropdownMenuItem(value: 'fr', child: Text('French')),
              DropdownMenuItem(value: 'es', child: Text('Spanish')),
              DropdownMenuItem(value: 'de', child: Text('German')),
              DropdownMenuItem(value: 'hi', child: Text('Hindi')),
            ],
            onChanged: (value) => vm.updateLanguage(value ?? 'en'),
          ),
          const SizedBox(height: 12),
          DropdownButtonFormField<String>(
            value: vm.model,
            decoration: const InputDecoration(labelText: 'Model'),
            items: const [
              DropdownMenuItem(value: 'gpt-4', child: Text('GPT-4')),
              DropdownMenuItem(value: 'gpt-3.5', child: Text('GPT-3.5')),
            ],
            onChanged: (value) => vm.updateModel(value ?? 'gpt-4'),
          ),
          const SizedBox(height: 12),
          AppTextField(
            controller: vm.presentationForController,
            label: 'Presentation for',
            hint: 'student / business / teacher ...',
          ),
        ],
      ),
    );
  }

  Widget _buildTemplateCard(HomeViewModel vm) {
    return _SectionCard(
      title: 'Template',
      subtitle: 'Pick a base layout for your slides.',
      child: Wrap(
        spacing: 8,
        runSpacing: 8,
        children: TemplateCatalog.templates.map((template) {
          final isSelected = template == vm.selectedTemplate;
          return ChoiceChip(
            label: Text(template.displayName),
            selected: isSelected,
            onSelected: (_) => vm.updateTemplate(template),
            avatar: template.supportsImages
                ? const Icon(Icons.image_outlined, size: 18)
                : const Icon(Icons.notes_outlined, size: 18),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildOptionsCard(HomeViewModel vm) {
    return _SectionCard(
      title: 'Smart options',
      subtitle: 'Control the AI depth and assets.',
      child: Column(
        children: [
          SwitchListTile(
            value: vm.aiImages,
            title: const Text('AI generated images'),
            subtitle: const Text('Let MagicSlides design visuals.'),
            onChanged: vm.toggleAiImages,
          ),
          SwitchListTile(
            value: vm.imagePerSlide,
            title: const Text('Image on each slide'),
            onChanged: vm.toggleImagePerSlide,
          ),
          SwitchListTile(
            value: vm.googleImages,
            title: const Text('Google images'),
            subtitle: const Text('Pull visuals from the web.'),
            onChanged: vm.toggleGoogleImages,
          ),
          SwitchListTile(
            value: vm.googleText,
            title: const Text('Google text snippets'),
            onChanged: vm.toggleGoogleText,
          ),
        ],
      ),
    );
  }

  Widget _buildWatermarkCard(HomeViewModel vm) {
    return _SectionCard(
      title: 'Watermark (optional)',
      subtitle: 'Brand the deck with your logo.',
      child: Column(
        children: [
          AppTextField(
            controller: vm.watermarkUrlController,
            label: 'Watermark image URL',
            hint: 'https://brand.com/logo.png',
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: TextFormField(
                  decoration: const InputDecoration(labelText: 'Width (px)'),
                  keyboardType: TextInputType.number,
                  onChanged: vm.updateWatermarkWidth,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: TextFormField(
                  decoration: const InputDecoration(labelText: 'Height (px)'),
                  keyboardType: TextInputType.number,
                  onChanged: vm.updateWatermarkHeight,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          AppTextField(
            controller: vm.watermarkPositionController,
            label: 'Position',
            hint: 'top-left / center / bottom-right',
          ),
        ],
      ),
    );
  }

  void _showError(BuildContext context, String message) {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
  }

  void _goToPreview(BuildContext context, String url) {
    Navigator.of(context).pushNamed(
      PdfPreviewScreen.routeName,
      arguments: PdfPreviewArgs(url: url),
    );
  }
}

class _SectionCard extends StatelessWidget {
  const _SectionCard({
    required this.title,
    required this.subtitle,
    required this.child,
  });

  final String title;
  final String subtitle;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: Theme.of(
                context,
              ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 4),
            Text(
              subtitle,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 20),
            child,
          ],
        ),
      ),
    );
  }
}

class _HeroHeader extends StatelessWidget {
  const _HeroHeader({
    required this.userEmail,
    required this.hasGenerated,
    required this.latestUrl,
    required this.onPreview,
  });

  final String userEmail;
  final bool hasGenerated;
  final String? latestUrl;
  final VoidCallback? onPreview;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(30),
        gradient: const LinearGradient(
          colors: [AppColors.primary, AppColors.secondary],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withValues(alpha: 0.2),
            blurRadius: 24,
            offset: const Offset(0, 16),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Hi ${userEmail.split('@').first},',
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
              color: Colors.white,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Turn rough topics into polished decks with a single tap.',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: Colors.white.withValues(alpha: 0.9),
            ),
          ),
          const SizedBox(height: 20),
          if (hasGenerated && latestUrl != null)
            TextButton.icon(
              onPressed: onPreview,
              icon: const Icon(Icons.picture_as_pdf, color: Colors.white),
              label: const Text(
                'Open last presentation',
                style: TextStyle(color: Colors.white),
              ),
              style: TextButton.styleFrom(
                foregroundColor: Colors.white,
                backgroundColor: Colors.white.withValues(alpha: 0.2),
                padding: const EdgeInsets.symmetric(
                  vertical: 12,
                  horizontal: 16,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(18),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
