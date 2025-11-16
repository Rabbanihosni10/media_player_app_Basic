// main.dart
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'dart:async';

// Media packages
import 'package:video_player/video_player.dart';
import 'package:audioplayers/audioplayers.dart';

void main() {
  runApp(const MyApp());
}

// Custom broadcast input and receiver screens
class CustomBroadcastInputScreen extends StatefulWidget {
  const CustomBroadcastInputScreen({super.key});
  @override
  State<CustomBroadcastInputScreen> createState() =>
      _CustomBroadcastInputScreenState();
}

class _CustomBroadcastInputScreenState
    extends State<CustomBroadcastInputScreen> {
  final TextEditingController _controller = TextEditingController();
  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Custom Broadcast Input')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            TextField(
              controller: _controller,
              decoration: const InputDecoration(labelText: 'Message'),
            ),
            const SizedBox(height: 12),
            ElevatedButton(
              onPressed: () {
                if (_controller.text.isNotEmpty) {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => CustomBroadcastReceiverScreen(
                        message: _controller.text,
                      ),
                    ),
                  );
                }
              },
              child: const Text('Send'),
            ),
          ],
        ),
      ),
    );
  }
}

class CustomBroadcastReceiverScreen extends StatelessWidget {
  final String message;
  const CustomBroadcastReceiverScreen({super.key, required this.message});
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Custom Broadcast Receiver')),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Text('Received: $message'),
        ),
      ),
    );
  }
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'All in one Player',
      theme: ThemeData(primarySwatch: Colors.blue),
      home: const MainScreen(),
      debugShowCheckedModeBanner: false,
    );
  }
}

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});
  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  Widget _currentScreen = const HomeScreen();
  String _title = 'Player-Multimedia Platform';

  void _navigateTo(Widget screen, String title) {
    setState(() {
      _currentScreen = screen;
      _title = title;
    });
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(_title)),
      drawer: Drawer(
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            const DrawerHeader(
              decoration: BoxDecoration(color: Colors.blue),
              child: Text(
                'Menu',
                style: TextStyle(color: Colors.white, fontSize: 28),
              ),
            ),
            ListTile(
              leading: const Icon(Icons.home),
              title: const Text('Home'),
              onTap: () => _navigateTo(
                const HomeScreen(),
                'Player(A Multimedia Platform)',
              ),
            ),
            ListTile(
              leading: const Icon(Icons.notifications),
              title: const Text('Broadcast Receiver'),
              onTap: () => _navigateTo(
                const BroadcastReceiverScreen(),
                'Broadcast Receiver',
              ),
            ),
            ListTile(
              leading: const Icon(Icons.image),
              title: const Text('Image Scale'),
              onTap: () => _navigateTo(const ImageScaleScreen(), 'Image Scale'),
            ),
            ListTile(
              leading: const Icon(Icons.video_library),
              title: const Text('Video Player'),
              onTap: () =>
                  _navigateTo(const VideoPlayerScreen(), 'Video Player'),
            ),
            ListTile(
              leading: const Icon(Icons.music_note),
              title: const Text('Audio Player'),
              onTap: () =>
                  _navigateTo(const AudioPlayerScreen(), 'Audio Player'),
            ),
          ],
        ),
      ),
      body: _currentScreen,
    );
  }
}

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});
  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: const [
            Icon(Icons.play_circle_filled, size: 80, color: Colors.blue),
            SizedBox(height: 24),
            Text(
              'Player (A Multimedia Platform)',
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
              textAlign: TextAlign.center,
            ),
            SizedBox(height: 12),
            Text(
              'Use the drawer to navigate to video or audio player screens.',
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}

// Battery receiver (method channel)
class BatteryReceiverScreen extends StatefulWidget {
  const BatteryReceiverScreen({super.key});
  @override
  State<BatteryReceiverScreen> createState() => _BatteryReceiverScreenState();
}

class _BatteryReceiverScreenState extends State<BatteryReceiverScreen> {
  static const platform = MethodChannel('com.example.cse489/battery');
  int _batteryLevel = 0;
  String _batteryStatus = 'Unknown';

  @override
  void initState() {
    super.initState();
    _getBatteryInfo();
  }

  Future<void> _getBatteryInfo() async {
    try {
      final dynamic level = await platform.invokeMethod('getBatteryLevel');
      final dynamic status = await platform.invokeMethod('getBatteryStatus');
      final int lvl = level is int
          ? level
          : int.tryParse(level?.toString() ?? '') ?? 0;
      final String st = status?.toString() ?? 'Unknown';
      if (!mounted) return;
      setState(() {
        _batteryLevel = lvl;
        _batteryStatus = st;
      });
    } on MissingPluginException {
      if (!mounted) return;
      setState(() {
        _batteryLevel = 85;
        _batteryStatus = 'Simulated (Not Charging)';
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _batteryLevel = 85;
        _batteryStatus = 'Simulated (Error)';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Battery Status')),
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.battery_charging_full,
              size: 80,
              color: Colors.green,
            ),
            const SizedBox(height: 8),
            Text(
              '$_batteryLevel%',
              style: const TextStyle(fontSize: 36, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Text(_batteryStatus),
            const SizedBox(height: 8),
            ElevatedButton.icon(
              onPressed: _getBatteryInfo,
              icon: const Icon(Icons.refresh),
              label: const Text('Refresh'),
            ),
          ],
        ),
      ),
    );
  }
}

// Simple Broadcast selector screen (navigates to custom input or battery receiver)
class BroadcastReceiverScreen extends StatefulWidget {
  const BroadcastReceiverScreen({super.key});
  @override
  State<BroadcastReceiverScreen> createState() =>
      _BroadcastReceiverScreenState();
}

class _BroadcastReceiverScreenState extends State<BroadcastReceiverScreen> {
  String? _selectedOption;
  final List<String> _options = [
    'Custom broadcast receiver',
    'System battery notification receiver',
  ];

  void _proceed() {
    if (_selectedOption == _options[0]) {
      Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => const CustomBroadcastInputScreen()),
      );
    } else if (_selectedOption == _options[1]) {
      Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => const BatteryReceiverScreen()),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Broadcast Receiver')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            DropdownButtonFormField<String>(
              value: _selectedOption,
              items: _options
                  .map((o) => DropdownMenuItem(value: o, child: Text(o)))
                  .toList(),
              onChanged: (v) => setState(() => _selectedOption = v),
              decoration: const InputDecoration(border: OutlineInputBorder()),
            ),
            const SizedBox(height: 12),
            ElevatedButton(
              onPressed: _selectedOption == null ? null : _proceed,
              child: const Text('Proceed'),
            ),
          ],
        ),
      ),
    );
  }
}

// Image scale screen
class ImageScaleScreen extends StatefulWidget {
  const ImageScaleScreen({super.key});
  @override
  State<ImageScaleScreen> createState() => _ImageScaleScreenState();
}

class _ImageScaleScreenState extends State<ImageScaleScreen>
    with SingleTickerProviderStateMixin {
  late TransformationController _transformationController;
  late AnimationController _animationController;
  Animation<Matrix4>? _animation;
  TapDownDetails? _doubleTapDetails;

  final List<String> _images = [
    'https://images.unsplash.com/photo-1516117172878-fd2c41f4a759?q=80&w=1200&h=900&fit=crop',
    'https://images.unsplash.com/photo-1532009324734-20a7a5813719?q=80&w=1200&h=900&fit=crop',
    'https://images.unsplash.com/photo-1524429656589-6633a470097c?q=80&w=1200&h=900&fit=crop',
  ];
  int _curIndex = 0;
  BoxFit _fit = BoxFit.contain;
  double _minScale = 0.5;
  double _maxScale = 5.0;

  String get _imageUrl => _images[_curIndex];

  @override
  void initState() {
    super.initState();
    _transformationController = TransformationController();
    _animationController =
        AnimationController(
          vsync: this,
          duration: const Duration(milliseconds: 300),
        )..addListener(() {
          if (_animation != null) {
            _transformationController.value = _animation!.value;
          }
        });
  }

  @override
  void dispose() {
    _transformationController.dispose();
    _animationController.dispose();
    super.dispose();
  }

  void _handleDoubleTapDown(TapDownDetails details) {
    _doubleTapDetails = details;
  }

  void _handleDoubleTap() {
    if (_doubleTapDetails == null) return;
    final current = _transformationController.value.getMaxScaleOnAxis();
    final target = current > 1.1 ? 1.0 : 2.2;
    final end = Matrix4.identity()..scale(target);
    _animation = Matrix4Tween(begin: _transformationController.value, end: end)
        .animate(
          CurvedAnimation(parent: _animationController, curve: Curves.easeOut),
        );
    _animationController.forward(from: 0);
  }

  void _resetTransformation() {
    _animation =
        Matrix4Tween(
          begin: _transformationController.value,
          end: Matrix4.identity(),
        ).animate(
          CurvedAnimation(parent: _animationController, curve: Curves.easeOut),
        );
    _animationController.forward(from: 0);
  }

  void _zoomBy(double f) {
    final current = _transformationController.value.getMaxScaleOnAxis();
    final newScale = (current * f).clamp(_minScale, _maxScale);
    final end = Matrix4.identity()..scale(newScale);
    _animation = Matrix4Tween(begin: _transformationController.value, end: end)
        .animate(
          CurvedAnimation(parent: _animationController, curve: Curves.easeOut),
        );
    _animationController.forward(from: 0);
  }

  void _nextImage() {
    setState(() => _curIndex = (_curIndex + 1) % _images.length);
    _resetTransformation();
  }

  void _changeFit(BoxFit f) => setState(() => _fit = f);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Image Scale'),
        actions: [
          IconButton(
            onPressed: _resetTransformation,
            icon: const Icon(Icons.refresh),
            tooltip: 'Reset',
          ),
          IconButton(
            onPressed: _nextImage,
            icon: const Icon(Icons.skip_next),
            tooltip: 'Next',
          ),
          PopupMenuButton<String>(
            onSelected: (v) {
              if (v == 'contain') _changeFit(BoxFit.contain);
              if (v == 'cover') _changeFit(BoxFit.cover);
              if (v == 'fitWidth') _changeFit(BoxFit.fitWidth);
            },
            itemBuilder: (_) => const [
              PopupMenuItem(value: 'contain', child: Text('Fit: contain')),
              PopupMenuItem(value: 'cover', child: Text('Fit: cover')),
              PopupMenuItem(value: 'fitWidth', child: Text('Fit: fitWidth')),
            ],
          ),
        ],
      ),
      body: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            color: Colors.blue.shade50,
            child: const Text(
              'Pinch to zoom • Double tap to zoom • Drag to pan',
            ),
          ),
          Expanded(
            child: GestureDetector(
              onDoubleTapDown: _handleDoubleTapDown,
              onDoubleTap: _handleDoubleTap,
              child: InteractiveViewer(
                transformationController: _transformationController,
                minScale: _minScale,
                maxScale: _maxScale,
                boundaryMargin: const EdgeInsets.all(20),
                child: Center(
                  child: Image.network(
                    _imageUrl,
                    loadingBuilder: (context, child, loadingProgress) {
                      if (loadingProgress == null) return child;
                      return const Center(child: CircularProgressIndicator());
                    },
                    errorBuilder: (context, error, st) => Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.error, size: 48, color: Colors.red),
                        const SizedBox(height: 8),
                        Text('Failed to load image: ${error.toString()}'),
                      ],
                    ),
                    fit: _fit,
                  ),
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    IconButton(
                      icon: const Icon(Icons.remove),
                      onPressed: () => _zoomBy(0.8),
                    ),
                    ValueListenableBuilder<Matrix4>(
                      valueListenable: _transformationController,
                      builder: (context, matrix, child) {
                        final scale = matrix.getMaxScaleOnAxis();
                        return Text('Scale: ${scale.toStringAsFixed(2)}x');
                      },
                    ),
                    IconButton(
                      icon: const Icon(Icons.add),
                      onPressed: () => _zoomBy(1.25),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                SizedBox(
                  height: 64,
                  child: ListView.builder(
                    scrollDirection: Axis.horizontal,
                    itemCount: _images.length,
                    itemBuilder: (context, i) => Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 6),
                      child: GestureDetector(
                        onTap: () {
                          setState(() => _curIndex = i);
                          _resetTransformation();
                        },
                        child: Opacity(
                          opacity: i == _curIndex ? 1.0 : 0.6,
                          child: Image.network(
                            _images[i],
                            width: 96,
                            height: 64,
                            fit: BoxFit.cover,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                const Text(
                  'Tip: Tap a thumbnail to switch image • Use fit menu to change fit',
                  style: TextStyle(fontSize: 12, color: Colors.grey),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// Video player screen
class VideoPlayerScreen extends StatefulWidget {
  const VideoPlayerScreen({super.key});
  @override
  State<VideoPlayerScreen> createState() => _VideoPlayerScreenState();
}

class _VideoPlayerScreenState extends State<VideoPlayerScreen> {
  late VideoPlayerController _controller;
  bool _ready = false;
  final String _videoUrl =
      'https://commondatastorage.googleapis.com/gtv-videos-bucket/sample/ElephantsDream.mp4';

  @override
  void initState() {
    super.initState();
    _controller = VideoPlayerController.networkUrl(Uri.parse(_videoUrl))
      ..initialize().then((_) {
        setState(() {
          _ready = true;
        });
      });
    _controller.addListener(() {
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  String _fmt(Duration d) {
    final two = (int n) => n.toString().padLeft(2, '0');
    final m = two(d.inMinutes.remainder(60));
    final s = two(d.inSeconds.remainder(60));
    return '${d.inHours > 0 ? two(d.inHours) + ":" : ""}$m:$s';
  }

  @override
  Widget build(BuildContext context) {
    final pos = _ready ? _controller.value.position : Duration.zero;
    final dur = _ready ? _controller.value.duration : Duration.zero;
    final playing = _ready ? _controller.value.isPlaying : false;

    return Column(
      children: [
        Expanded(
          child: Container(
            color: Colors.black,
            child: Center(
              child: _ready
                  ? AspectRatio(
                      aspectRatio: _controller.value.aspectRatio,
                      child: VideoPlayer(_controller),
                    )
                  : const CircularProgressIndicator(),
            ),
          ),
        ),
        if (_ready)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: Row(
              children: [
                Text(_fmt(pos)),
                Expanded(
                  child: Slider(
                    value: dur.inMilliseconds > 0
                        ? pos.inMilliseconds.toDouble().clamp(
                            0,
                            dur.inMilliseconds.toDouble(),
                          )
                        : 0,
                    min: 0,
                    max: dur.inMilliseconds > 0
                        ? dur.inMilliseconds.toDouble()
                        : 1,
                    onChanged: (v) {
                      _controller.seekTo(Duration(milliseconds: v.toInt()));
                    },
                  ),
                ),
                Text(_fmt(dur)),
              ],
            ),
          ),
        Container(
          color: Colors.grey.shade900,
          padding: const EdgeInsets.all(8),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              IconButton(
                icon: Icon(playing ? Icons.pause_circle : Icons.play_circle),
                iconSize: 56,
                color: Colors.blue,
                onPressed: _ready
                    ? () {
                        playing ? _controller.pause() : _controller.play();
                        setState(() {});
                      }
                    : null,
              ),
              const SizedBox(width: 12),
              IconButton(
                icon: const Icon(Icons.stop),
                iconSize: 48,
                color: Colors.red,
                onPressed: _ready
                    ? () {
                        _controller.pause();
                        _controller.seekTo(Duration.zero);
                      }
                    : null,
              ),
              const SizedBox(width: 12),
              IconButton(
                icon: const Icon(Icons.fullscreen),
                onPressed: _ready
                    ? () {
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) => Scaffold(
                              backgroundColor: Colors.black,
                              body: Center(
                                child: AspectRatio(
                                  aspectRatio: _controller.value.aspectRatio,
                                  child: VideoPlayer(_controller),
                                ),
                              ),
                            ),
                          ),
                        );
                      }
                    : null,
              ),
            ],
          ),
        ),
        const Padding(
          padding: EdgeInsets.all(8),
          child: Text(
            'Video: BigBuckBunny (network sample)',
            style: TextStyle(fontSize: 12, color: Colors.grey),
          ),
        ),
      ],
    );
  }
}

// Audio player screen
class AudioPlayerScreen extends StatefulWidget {
  const AudioPlayerScreen({super.key});
  @override
  State<AudioPlayerScreen> createState() => _AudioPlayerScreenState();
}

class _AudioPlayerScreenState extends State<AudioPlayerScreen> {
  final AudioPlayer _player = AudioPlayer();
  // list of selectable audio tracks
  final List<Map<String, String>> _tracks = [
    {
      'title': 'T-Rex Roar (MDN example)',
      'url':
          'https://interactive-examples.mdn.mozilla.net/media/cc0-audio/t-rex-roar.mp3',
    },
    {
      'title': 'SoundHelix Song 1',
      'url': 'https://www.soundhelix.com/examples/mp3/SoundHelix-Song-1.mp3',
    },
    {
      'title': 'SoundHelix Song 2',
      'url': 'https://www.soundhelix.com/examples/mp3/SoundHelix-Song-2.mp3',
    },
    {
      'title': 'Sample MP3 700KB',
      'url':
          'https://file-examples-com.github.io/uploads/2017/11/file_example_MP3_700KB.mp3',
    },
  ];

  late String _audioUrl; // current track url
  late String _selectedTitle; // current track title
  Duration _duration = Duration.zero;
  Duration _position = Duration.zero;
  bool _playing = false;
  StreamSubscription<Duration>? _posSub;
  StreamSubscription<Duration>? _durSub;
  StreamSubscription<PlayerState>? _stateSub;

  @override
  void initState() {
    super.initState();
    // default to first track
    _audioUrl = _tracks[0]['url']!;
    _selectedTitle = _tracks[0]['title']!;

    _durSub = _player.onDurationChanged.listen(
      (d) => setState(() => _duration = d),
    );
    _posSub = _player.onPositionChanged.listen(
      (p) => setState(() => _position = p),
    );
    _stateSub = _player.onPlayerStateChanged.listen(
      (s) => setState(() => _playing = s == PlayerState.playing),
    );
  }

  @override
  void dispose() {
    _posSub?.cancel();
    _durSub?.cancel();
    _stateSub?.cancel();
    _player.dispose();
    super.dispose();
  }

  Future<void> _play() async {
    try {
      await _player.play(UrlSource(_audioUrl));
      if (mounted) setState(() => _playing = true);
    } catch (e, st) {
      debugPrint('Audio play error: $e\n$st');
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Audio play failed: $e')));
      }
    }
  }

  Future<void> _pause() async {
    await _player.pause();
    if (mounted) setState(() => _playing = false);
  }

  Future<void> _seek(double seconds) async {
    try {
      await _player.seek(Duration(seconds: seconds.toInt()));
    } catch (e) {
      debugPrint('Seek error: $e');
    }
  }

  String _fmt(Duration d) {
    final two = (int n) => n.toString().padLeft(2, '0');
    final m = two(d.inMinutes.remainder(60));
    final s = two(d.inSeconds.remainder(60));
    return '${d.inHours > 0 ? two(d.inHours) + ":" : ""}$m:$s';
  }

  @override
  Widget build(BuildContext context) {
    final total = _duration.inSeconds.toDouble();
    final pos = _position.inSeconds
        .toDouble()
        .clamp(0, total > 0 ? total : 0)
        .toDouble();

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Track selector
            DropdownButtonFormField<String>(
              value: _selectedTitle,
              decoration: const InputDecoration(labelText: 'Select track'),
              items: _tracks
                  .map(
                    (t) => DropdownMenuItem(
                      value: t['title'],
                      child: Text(t['title']!),
                    ),
                  )
                  .toList(),
              onChanged: (v) async {
                if (v == null) return;
                final selected = _tracks.firstWhere((t) => t['title'] == v);
                final url = selected['url']!;
                await _player.stop();
                setState(() {
                  _audioUrl = url;
                  _selectedTitle = v;
                  _position = Duration.zero;
                  _duration = Duration.zero;
                  _playing = false;
                });
                await _play();
              },
            ),
            const SizedBox(height: 12),
            Text(
              'Now playing: $_selectedTitle',
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
            ),
            const SizedBox(height: 12),
            const Icon(Icons.music_note, size: 120, color: Colors.blue),
            const SizedBox(height: 12),
            const Text(
              'Audio Track',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Text(_playing ? 'Playing' : 'Paused'),
            Row(
              children: [
                Text(_fmt(_position)),
                Expanded(
                  child: Slider(
                    value: total > 0 ? pos : 0,
                    max: total > 0 ? total : 1,
                    onChanged: (v) => _seek(v),
                  ),
                ),
                Text(_fmt(_duration)),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                IconButton(
                  icon: const Icon(Icons.skip_previous),
                  iconSize: 48,
                  onPressed: () {
                    final newPos =
                        (_position - const Duration(seconds: 10)).inSeconds;
                    _seek(newPos.toDouble());
                  },
                ),
                const SizedBox(width: 12),
                IconButton(
                  icon: Icon(
                    _playing
                        ? Icons.pause_circle_filled
                        : Icons.play_circle_filled,
                  ),
                  iconSize: 64,
                  color: Colors.blue,
                  onPressed: () {
                    _playing ? _pause() : _play();
                  },
                ),
                const SizedBox(width: 12),
                IconButton(
                  icon: const Icon(Icons.skip_next),
                  iconSize: 48,
                  onPressed: () {
                    final newPos =
                        (_position + const Duration(seconds: 10)).inSeconds;
                    _seek(newPos.toDouble());
                  },
                ),
              ],
            ),
            const SizedBox(height: 12),
            ElevatedButton.icon(
              onPressed: () async {
                await _player.stop();
                setState(() => _position = Duration.zero);
              },
              icon: const Icon(Icons.stop),
              label: const Text('Stop'),
            ),
            const SizedBox(height: 8),
            const Text(
              'Note: audio/video are only visible when network is there',
              style: TextStyle(fontSize: 12, color: Colors.grey),
            ),
          ],
        ),
      ),
    );
  }
}
