import 'dart:async';

import 'package:flutter/material.dart';

import '../core/theme/app_theme.dart';
import '../core/widgets/bottom_island_nav.dart';
import '../features/dictionary/domain/dictionary_entry.dart';
import '../features/dictionary/domain/dictionary_repository.dart';
import '../features/dictionary/presentation/controllers/dictionary_home_controller.dart';
import '../features/dictionary/presentation/screens/all_words_screen.dart';
import '../features/dictionary/presentation/screens/dictionary_detail_screen.dart';
import '../features/dictionary/presentation/screens/dictionary_home_screen.dart';
import '../features/dictionary/presentation/screens/study_mode_screen.dart';
import '../features/sync/presentation/controllers/sync_settings_controller.dart';
import '../features/sync/presentation/screens/settings_screen.dart';
import '../platform/process_text_service.dart';
import '../platform/url_opener.dart';

class AdictyApp extends StatefulWidget {
  const AdictyApp({
    super.key,
    required this.processTextService,
    required this.repository,
    required this.syncSettingsController,
    required this.urlOpener,
  });

  final ProcessTextService processTextService;
  final DictionaryRepository repository;
  final SyncSettingsController syncSettingsController;
  final UrlOpener urlOpener;

  @override
  State<AdictyApp> createState() => _AdictyAppState();
}

class _AdictyAppState extends State<AdictyApp> {
  static const double _navClearance = 108;
  static const Duration _pageTransitionDuration = Duration(milliseconds: 260);

  final GlobalKey<NavigatorState> _navigatorKey = GlobalKey<NavigatorState>();
  late final DictionaryHomeController _controller;

  StreamSubscription<String>? _selectionSubscription;
  bool _handledInitialSelection = false;
  AppNavDestination _currentDestination = AppNavDestination.home;
  int _studySessionVersion = 0;

  @override
  void initState() {
    super.initState();
    _controller = DictionaryHomeController(repository: widget.repository);
    unawaited(_controller.loadEntries());

    _selectionSubscription = widget.processTextService.selectedTextStream
        .listen((text) => unawaited(_submitWord(text)));

    WidgetsBinding.instance.addPostFrameCallback((_) {
      unawaited(_consumeInitialSelection());
    });
  }

  Future<void> _consumeInitialSelection() async {
    if (_handledInitialSelection) {
      return;
    }

    _handledInitialSelection = true;
    final selection = await widget.processTextService.getInitialSelectedText();
    if (selection == null) {
      return;
    }

    await _submitWord(selection);
  }

  Future<void> _submitWord(String word) async {
    final result = await _controller.submitWord(word);
    if (!mounted || result == null) {
      return;
    }

    setState(() {
      _currentDestination = AppNavDestination.home;
    });
    await _openEntry(result.entry);
  }

  Future<void> _openEntry(DictionaryEntry entry) async {
    final navigator = _navigatorKey.currentState;
    if (navigator == null) {
      return;
    }

    await navigator.push(
      MaterialPageRoute<void>(
        builder: (_) => DictionaryDetailScreen(
          entry: entry,
          onDelete: _deleteEntry,
          onSetFavorite: _setFavorite,
          urlOpener: widget.urlOpener,
        ),
      ),
    );
  }

  void _selectDestination(AppNavDestination destination) {
    setState(() {
      _currentDestination = destination;
      if (destination == AppNavDestination.study) {
        _studySessionVersion += 1;
      }
    });
  }

  Future<void> _deleteEntry(DictionaryEntry entry) async {
    final id = entry.id;
    if (id == null) {
      return;
    }

    await _controller.deleteEntry(id);
  }

  Future<DictionaryEntry?> _setFavorite(
    DictionaryEntry entry,
    bool isFavorite,
  ) {
    return _controller.setFavorite(entry, isFavorite);
  }

  Widget _buildScreen() {
    switch (_currentDestination) {
      case AppNavDestination.home:
        return KeyedSubtree(
          key: const ValueKey('screen-home'),
          child: DictionaryHomeScreen(
            controller: _controller,
            onSubmitWord: _submitWord,
            onOpenAllWords: () async {
              _selectDestination(AppNavDestination.allWords);
            },
            onOpenStudyMode: () async {
              _selectDestination(AppNavDestination.study);
            },
            onOpenEntry: _openEntry,
            bottomInset: _navClearance,
          ),
        );
      case AppNavDestination.allWords:
        return KeyedSubtree(
          key: const ValueKey('screen-all-words'),
          child: AllWordsScreen(
            controller: _controller,
            onOpenStudyMode: () async {
              _selectDestination(AppNavDestination.study);
            },
            onOpenEntry: _openEntry,
            showBackButton: false,
            bottomInset: _navClearance,
          ),
        );
      case AppNavDestination.study:
        return KeyedSubtree(
          key: ValueKey('screen-study-$_studySessionVersion'),
          child: StudyModeScreen(
            repository: widget.repository,
            showBackButton: false,
            bottomInset: _navClearance,
          ),
        );
      case AppNavDestination.settings:
        return const SizedBox.shrink();
    }
  }

  Widget _buildRootScreen() {
    switch (_currentDestination) {
      case AppNavDestination.settings:
        return KeyedSubtree(
          key: const ValueKey('screen-settings'),
          child: SettingsScreen(
            controller: widget.syncSettingsController,
            onDictionaryChanged: _controller.loadEntries,
            showBackButton: false,
            bottomInset: _navClearance,
          ),
        );
      case AppNavDestination.home:
      case AppNavDestination.allWords:
      case AppNavDestination.study:
        return _buildScreen();
    }
  }

  @override
  void dispose() {
    _selectionSubscription?.cancel();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Adicty',
      debugShowCheckedModeBanner: false,
      navigatorKey: _navigatorKey,
      theme: AppTheme.themeData,
      home: Stack(
        children: [
          Positioned.fill(
            child: AnimatedSwitcher(
              duration: _pageTransitionDuration,
              reverseDuration: _pageTransitionDuration,
              switchInCurve: Curves.easeOutCubic,
              switchOutCurve: Curves.easeInOutCubic,
              layoutBuilder: (currentChild, previousChildren) {
                return Stack(
                  children: [
                    ...previousChildren,
                    ...(currentChild == null
                        ? const <Widget>[]
                        : <Widget>[currentChild]),
                  ],
                );
              },
              transitionBuilder: (child, animation) {
                final curvedAnimation = CurvedAnimation(
                  parent: animation,
                  curve: Curves.easeOutCubic,
                  reverseCurve: Curves.easeInOutCubic,
                );
                final slideAnimation = Tween<Offset>(
                  begin: const Offset(0.02, 0.01),
                  end: Offset.zero,
                ).animate(curvedAnimation);

                return FadeTransition(
                  opacity: curvedAnimation,
                  child: SlideTransition(
                    position: slideAnimation,
                    child: child,
                  ),
                );
              },
              child: _buildRootScreen(),
            ),
          ),
          Positioned(
            left: 16,
            right: 16,
            bottom: 16,
            child: BottomIslandNav(
              currentDestination: _currentDestination,
              onSelected: _selectDestination,
            ),
          ),
        ],
      ),
    );
  }
}
