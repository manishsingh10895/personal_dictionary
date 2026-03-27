import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/widgets/app_backdrop.dart';
import '../../../../core/widgets/status_banner.dart';
import '../../domain/sync_settings.dart';
import '../controllers/sync_settings_controller.dart';
import '../widgets/sync_actions_card.dart';
import '../widgets/sync_config_card.dart';
import '../widgets/sync_requirements_card.dart';
import '../widgets/sync_status_card.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({
    super.key,
    required this.controller,
    required this.onDictionaryChanged,
    this.bottomInset = 0,
    this.showBackButton = true,
  });

  final SyncSettingsController controller;
  final Future<void> Function() onDictionaryChanged;
  final double bottomInset;
  final bool showBackButton;

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _baseUrlController = TextEditingController();
  final TextEditingController _tokenController = TextEditingController();

  bool _syncEnabled = false;
  bool _didHydrate = false;
  bool _obscureToken = true;

  @override
  void initState() {
    super.initState();
    widget.controller.load();
  }

  @override
  void dispose() {
    _baseUrlController.dispose();
    _tokenController.dispose();
    super.dispose();
  }

  Future<void> _saveSettings() async {
    FocusScope.of(context).unfocus();
    if (!(_formKey.currentState?.validate() ?? false)) {
      return;
    }

    await widget.controller.save(
      baseUrl: _baseUrlController.text,
      bearerToken: _tokenController.text,
      syncEnabled: _syncEnabled,
    );
    _showControllerNotice();
  }

  Future<void> _testConnection() async {
    FocusScope.of(context).unfocus();
    await widget.controller.testConnection();
    _showControllerNotice();
  }

  Future<void> _confirmRestore() async {
    FocusScope.of(context).unfocus();
    final shouldRestore = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Restore from server?'),
          content: const Text(
            'This will replace your local dictionary with the latest server snapshot.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () => Navigator.of(dialogContext).pop(true),
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.negative,
              ),
              child: const Text('Restore'),
            ),
          ],
        );
      },
    );

    if (shouldRestore == true) {
      final restored = await widget.controller.restoreFromServer();
      _showControllerNotice();
      if (restored) {
        await widget.onDictionaryChanged();
      }
    }
  }

  Future<void> _syncNow() async {
    FocusScope.of(context).unfocus();
    final synced = await widget.controller.syncNow();
    _showControllerNotice();
    if (synced) {
      await widget.onDictionaryChanged();
    }
  }

  void _showControllerNotice() {
    final notice = widget.controller.notice;
    if (notice == null || !mounted) {
      return;
    }

    final messenger = ScaffoldMessenger.of(context);
    messenger.hideCurrentSnackBar();
    messenger.showSnackBar(
      SnackBar(
        content: Text(notice),
        backgroundColor: widget.controller.noticeIsError
            ? AppColors.negative
            : AppColors.positive,
      ),
    );
  }

  void _hydrateDraft(SyncSettings settings) {
    if (_didHydrate) {
      return;
    }

    _baseUrlController.text = settings.baseUrl;
    _tokenController.text = settings.bearerToken;
    _syncEnabled = settings.syncEnabled;
    _didHydrate = true;
  }

  bool _hasPendingChanges(SyncSettings settings) {
    return _baseUrlController.text.trim() != settings.baseUrl.trim() ||
        _tokenController.text.trim() != settings.bearerToken.trim() ||
        _syncEnabled != settings.syncEnabled;
  }

  bool _draftIsConfigured() {
    return _validateBaseUrl(_baseUrlController.text) == null &&
        _validateToken(_tokenController.text) == null;
  }

  String? _validateBaseUrl(String? value) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) {
      return 'Enter your server URL.';
    }

    final uri = Uri.tryParse(trimmed);
    if (uri == null || !uri.hasScheme || uri.host.isEmpty) {
      return 'Enter a valid absolute URL.';
    }

    if (uri.scheme != 'http' && uri.scheme != 'https') {
      return 'Use an http or https URL.';
    }

    return null;
  }

  String? _validateToken(String? value) {
    if ((value?.trim() ?? '').isEmpty) {
      return 'Enter the bearer token used by the server.';
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: widget.controller,
      builder: (context, _) {
        final theme = Theme.of(context).textTheme;
        final settings = widget.controller.settings;

        if (settings != null) {
          _hydrateDraft(settings);
        }

        final hasPendingChanges = settings == null
            ? false
            : _hasPendingChanges(settings);
        final canUseRemoteActions =
            settings != null &&
            settings.isConfigured &&
            !hasPendingChanges &&
            !widget.controller.isSubmitting;

        return Scaffold(
          body: AppBackdrop(
            child: SafeArea(
              child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.md,
                  AppSpacing.sm,
                  AppSpacing.md,
                  AppSpacing.xl,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (widget.showBackButton) ...[
                      IconButton.filledTonal(
                        onPressed: () => Navigator.of(context).pop(),
                        icon: const Icon(Icons.arrow_back_rounded),
                      ),
                      const SizedBox(height: AppSpacing.lg),
                    ],
                    Text('Sync', style: theme.displaySmall),
                    const SizedBox(height: 10),
                    Text(
                      'Connect Adicty to your own Rust sync server so you can back up your dictionary, run manual sync, and restore after reinstalling the app.',
                      style: theme.bodyLarge?.copyWith(color: AppColors.smoke),
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    if (widget.controller.notice case final notice?) ...[
                      StatusBanner(
                        title: widget.controller.noticeIsError
                            ? 'Sync issue'
                            : 'Sync status',
                        message: notice,
                        color: widget.controller.noticeIsError
                            ? AppColors.negative
                            : AppColors.positive,
                        icon: widget.controller.noticeIsError
                            ? Icons.warning_amber_rounded
                            : Icons.cloud_done_rounded,
                      ),
                      const SizedBox(height: AppSpacing.md),
                    ],
                    if (widget.controller.isLoading || settings == null)
                      const Center(child: CircularProgressIndicator())
                    else ...[
                      const SyncRequirementsCard(),
                      const SizedBox(height: AppSpacing.md),
                      SyncConfigCard(
                        formKey: _formKey,
                        baseUrlController: _baseUrlController,
                        tokenController: _tokenController,
                        syncEnabled: _syncEnabled,
                        onSyncEnabledChanged: (value) {
                          setState(() {
                            _syncEnabled = value;
                          });
                        },
                        onSave: _saveSettings,
                        isSubmitting: widget.controller.isSubmitting,
                        obscureToken: _obscureToken,
                        onToggleTokenVisibility: () {
                          setState(() {
                            _obscureToken = !_obscureToken;
                          });
                        },
                        baseUrlValidator: _validateBaseUrl,
                        tokenValidator: _validateToken,
                        hasPendingChanges: hasPendingChanges,
                      ),
                      const SizedBox(height: AppSpacing.md),
                      SyncActionsCard(
                        onTestConnection: _testConnection,
                        onSyncNow: _syncNow,
                        onRestore: _confirmRestore,
                        isSubmitting: widget.controller.isSubmitting,
                        canUseRemoteActions:
                            canUseRemoteActions && _draftIsConfigured(),
                        hasPendingChanges: hasPendingChanges,
                      ),
                      const SizedBox(height: AppSpacing.md),
                      SyncStatusCard(settings: settings),
                    ],
                    SizedBox(height: widget.bottomInset),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
