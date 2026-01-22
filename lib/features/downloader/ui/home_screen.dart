import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../bloc/downloader_bloc.dart';
import '../bloc/downloader_event.dart';
import '../bloc/downloader_state.dart';
import 'downloads_screen.dart';
import 'media_info_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _selectedIndex = 0;

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
    if (index == 1) {
      context.read<DownloaderBloc>().add(LoadDownloadsEvent());
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _selectedIndex,
        children: const [
          _YouTubeFetcherPage(),
          DownloadsScreen(),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _selectedIndex,
        onDestinationSelected: _onItemTapped,
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.cloud_download_outlined),
            selectedIcon: Icon(Icons.cloud_download),
            label: 'Fetch',
          ),
          NavigationDestination(
            icon: Icon(Icons.folder_outlined),
            selectedIcon: Icon(Icons.folder),
            label: 'Downloads',
          ),
        ],
      ),
    );
  }
}

class _YouTubeFetcherPage extends StatefulWidget {
  const _YouTubeFetcherPage();

  @override
  State<_YouTubeFetcherPage> createState() => _YouTubeFetcherPageState();
}

class _YouTubeFetcherPageState extends State<_YouTubeFetcherPage> {
  final TextEditingController _urlController = TextEditingController();

  void _fetchMedia() {
    final url = _urlController.text.trim();
    if (url.isNotEmpty) {
      context.read<DownloaderBloc>().add(FetchMediaEvent(url));
    }
  }

  Future<void> _pasteFromClipboard() async {
    final data = await Clipboard.getData(Clipboard.kTextPlain);
    if (data?.text != null) {
      setState(() {
        _urlController.text = data!.text!;
      });
      _fetchMedia();
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    
    return BlocListener<DownloaderBloc, DownloaderState>(
      listener: (context, state) {
        if (state is MediaLoaded) {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => MediaInfoScreen(mediaInfo: state.mediaInfo),
            ),
          );
        } else if (state is DownloaderError) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(state.message),
              backgroundColor: theme.colorScheme.error,
              behavior: SnackBarBehavior.floating,
            ),
          );
        }
      },
      child: Scaffold(
        appBar: AppBar(
          title: Text(
            'YouTube Downloader',
            style: theme.textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.bold,
              color: theme.colorScheme.primary,
            ),
          ),
        ),
        body: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 24.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: theme.colorScheme.primaryContainer.withValues(alpha: 0.3),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    Icons.play_circle_fill_rounded,
                    size: 80,
                    color: theme.colorScheme.primary,
                  ),
                ),
                const SizedBox(height: 40),
                Text(
                  'Paste YouTube Link',
                  style: theme.textTheme.headlineMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 8),
                Text(
                  'Download video or audio in high quality',
                  style: theme.textTheme.bodyLarge?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 40),
                TextField(
                  controller: _urlController,
                  decoration: InputDecoration(
                    hintText: 'https://youtu.be/...',
                    prefixIcon: const Icon(Icons.link),
                    suffixIcon: IconButton(
                      icon: const Icon(Icons.paste),
                      tooltip: 'Paste',
                      onPressed: _pasteFromClipboard,
                    ),
                  ),
                  onSubmitted: (_) => _fetchMedia(),
                  keyboardType: TextInputType.url,
                  textInputAction: TextInputAction.go,
                ),
                const SizedBox(height: 24),
                BlocBuilder<DownloaderBloc, DownloaderState>(
                  builder: (context, state) {
                    if (state is DownloaderLoading) {
                      return Center(
                        child: CircularProgressIndicator(
                          color: theme.colorScheme.primary,
                        ),
                      );
                    }
                    return FilledButton.icon(
                      onPressed: _fetchMedia,
                      icon: const Icon(Icons.download),
                      label: const Text('Fetch Video'),
                      style: FilledButton.styleFrom(
                        padding: const EdgeInsets.all(16),
                      ),
                    );
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
