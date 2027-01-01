import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:media_kit/media_kit.dart';
import 'package:media_kit_video/media_kit_video.dart';
import 'package:mehnatse_product/config/demo_mode.dart';
import 'package:mehnatse_product/models/course/CourseDetails.dart';
import 'package:mehnatse_product/network/ApiConfig.dart';
import 'package:mehnatse_product/pages/widget/CourseHtmlDescription.dart';
import 'package:mehnatse_product/services/demo_session_store.dart';
import 'package:syncfusion_flutter_pdfviewer/pdfviewer.dart';
class StudentCourseVideoPage extends StatefulWidget {
  final int lectureId;
  final String title;
  final String videoUrl;

  final String liveUrl;
  final String archiveUrl;
  final bool isLive;
  final String pdfUrl;
  final String description;
  final List<Lecture> playlist;
  final int currentLectureId;
  final ValueChanged<Lecture>? onSelectLecture;
  final bool hasNextVideo;
  final VoidCallback? onNextVideo;

  const StudentCourseVideoPage({
    super.key,
    required this.lectureId,
    required this.title,
    required this.videoUrl,
    required this.liveUrl,
    required this.archiveUrl,
    required this.isLive,
    this.pdfUrl = '',
    this.description = '',
    this.playlist = const [],
    this.currentLectureId = 0,
    this.onSelectLecture,
    this.hasNextVideo = false,
    this.onNextVideo,
  });

  @override
  State<StudentCourseVideoPage> createState() =>
      _StudentCourseVideoPageState();
}
class _StudentCourseVideoPageState extends State<StudentCourseVideoPage> {
  bool isLiveMode = true;
  bool isSwitchingStream = false;
  int _selectedInfoTab = 0;
  late final Player player;
  late final VideoController videoController;

  final TextEditingController chatController =
  TextEditingController();

  final ScrollController chatScrollController =
  ScrollController();

  final List<ChatMessage> messages = [];

  StreamSubscription<Duration>? _positionSubscription;
  StreamSubscription<Duration>? _durationSubscription;
  StreamSubscription<bool>? _playingSubscription;
  StreamSubscription<bool>? _completedSubscription;

  Duration position = Duration.zero;
  Duration duration = Duration.zero;

  bool isPlaying = false;
  bool isMuted = false;
  bool _videoCompleted = false;
  double volume = 100;
  BoxFit _videoFit = BoxFit.contain;

  double playbackSpeed = 1.0;
  int _lastSavedDemoSecond = -10;

  String selectedQuality = "Auto";

  bool showControls = true;

  Timer? controlsTimer;

  // @override
  // void initState() {
  //   super.initState();
  //
  //   player = Player(
  //     configuration: const PlayerConfiguration(
  //       title: "MehnatSe",
  //     ),
  //   );
  //
  //   videoController = VideoController(player);
  //
  //   _listenPlayer();
  //
  //   _openVideo();
  //
  //   _addDemoMessages();
  // }

  @override
  void initState() {
    super.initState();

    isLiveMode = widget.isLive;

    player = Player(
      configuration: const PlayerConfiguration(
        title: "MehnatSe",
      ),
    );

    videoController = VideoController(player);

    _listenPlayer();
    _openVideo();
    if (isLiveMode) _addDemoMessages();
  }

  // Future<void> _openVideo() async {
  //   try {
  //     await player.open(
  //       Media(widget.videoUrl),
  //       play: true,
  //     );
  //
  //     await player.setRate(1.0);
  //
  //     if (mounted) {
  //       setState(() {
  //         isPlaying = true;
  //       });
  //     }
  //
  //     _startControlsTimer();
  //   } catch (e) {
  //     debugPrint("VIDEO ERROR: $e");
  //   }
  // }
  Future<void> _openVideo() async {
    try {
      final url = isLiveMode
          ? (widget.liveUrl.isNotEmpty ? widget.liveUrl : widget.videoUrl)
          : (widget.archiveUrl.isNotEmpty ? widget.archiveUrl : widget.videoUrl);

      if (!url.startsWith('http')) {
        throw Exception("Valid video URL not found");
      }

      await player.open(
        Media(url),
        play: true,
      );

      await player.setRate(playbackSpeed);
      if (DemoMode.enabled) {
        final savedSecond = await DemoSessionStore.lectureProgress(widget.lectureId);
        if (savedSecond > 0) {
          await player.seek(Duration(seconds: savedSecond));
          _lastSavedDemoSecond = savedSecond;
        }
      }

      if (!mounted) return;

      setState(() {
        isPlaying = true;
        isSwitchingStream = false;
        _videoCompleted = false;
      });

      _startControlsTimer();
    } catch (e) {
      debugPrint("VIDEO ERROR: $e");

      if (mounted) {
        setState(() {
          isSwitchingStream = false;
        });

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text("Video error: $e"),
          ),
        );
      }
    }
  }

  // ignore: unused_element
  Future<void> _switchStream({required bool live}) async {
    if (isSwitchingStream) return;

    final targetUrl = live
        ? (widget.liveUrl.isNotEmpty ? widget.liveUrl : widget.videoUrl)
        : (widget.archiveUrl.isNotEmpty ? widget.archiveUrl : widget.videoUrl);

    if (!targetUrl.startsWith('http')) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("This video is not available yet"),
        ),
      );
      return;
    }

    if (live == isLiveMode) return;

    setState(() {
      isSwitchingStream = true;
      isLiveMode = live;
      position = Duration.zero;
      duration = Duration.zero;
    });

    try {
      await player.stop();
      await _openVideo();
    } catch (e) {
      debugPrint("STREAM SWITCH ERROR: $e");

      if (mounted) {
        setState(() {
          isSwitchingStream = false;
        });
      }
    }
  }
  void _listenPlayer() {
    _positionSubscription =
        player.stream.position.listen((value) {
          if (!mounted) return;

          setState(() {
            position = value;
          });
          if (DemoMode.enabled &&
              value.inSeconds - _lastSavedDemoSecond >= 10) {
            _lastSavedDemoSecond = value.inSeconds;
            DemoSessionStore.saveLectureProgress(widget.lectureId, value.inSeconds);
          }
        });

    _durationSubscription =
        player.stream.duration.listen((value) {
          if (!mounted) return;

          setState(() {
            duration = value;
          });
        });

    _playingSubscription =
        player.stream.playing.listen((value) {
          if (!mounted) return;

          setState(() {
            isPlaying = value;
          });
        });

    _completedSubscription = player.stream.completed.listen((completed) async {
      if (!mounted) return;
      setState(() => _videoCompleted = completed);
      if (completed && DemoMode.enabled) {
        await DemoSessionStore.saveLectureProgress(widget.lectureId, duration.inSeconds);
        _lastSavedDemoSecond = duration.inSeconds;
      }
    });
  }

// ============================================================
// DEMO CHAT
// ============================================================

  void _addDemoMessages() {
    messages.add(
      ChatMessage(
        sender: "Rahul",
        message: "Sir ye question ek baar explain kar dijiye.",
        isMe: false,
      ),
    );

    messages.add(
      ChatMessage(
        sender: "Teacher",
        message: "Bilkul, next example me explain karunga.",
        isMe: false,
      ),
    );
  }

// ============================================================
// PLAY / PAUSE
// ============================================================

  Future<void> _togglePlay() async {
    await player.playOrPause();

    _showControlsTemporarily();
  }

// ============================================================
// SEEK BACK
// ============================================================

  Future<void> _seekBack() async {
    final newPosition =
        position - const Duration(seconds: 10);

    await player.seek(
      newPosition < Duration.zero
          ? Duration.zero
          : newPosition,
    );

    _showControlsTemporarily();
  }

// ============================================================
// SEEK FORWARD
// ============================================================

  Future<void> _seekForward() async {
    final newPosition =
        position + const Duration(seconds: 10);

    final maxDuration = duration;

    await player.seek(
      newPosition > maxDuration
          ? maxDuration
          : newPosition,
    );

    _showControlsTemporarily();
  }

// ============================================================
// SEEK BAR
// ============================================================

  Future<void> _seek(double value) async {
    if (duration == Duration.zero) return;

    final newPosition = Duration(
      milliseconds:
      (duration.inMilliseconds * value).round(),
    );

    await player.seek(newPosition);
  }

// ============================================================
// SPEED
// ============================================================


  Future<void> _changeSpeed(double speed) async {
    try {
      await player.setRate(speed);

      if (!mounted) return;

      setState(() {
        playbackSpeed = speed;
      });

      _showControlsTemporarily();

      debugPrint("Playback Speed Changed: ${speed}x");
    } catch (e) {
      debugPrint("Speed Change Error: $e");
    }
  }


// ============================================================
// VOLUME
// ============================================================

  Future<void> _toggleMute() async {
    if (isMuted) {
      await player.setVolume(100);

      setState(() {
        isMuted = false;
        volume = 100;
      });
    } else {
      await player.setVolume(0);

      setState(() {
        isMuted = true;
        volume = 0;
      });
    }
  }

// ============================================================
// VOLUME SLIDER
// ============================================================

  Future<void> _setVolume(double value) async {
    await player.setVolume(value);

    if (mounted) {
      setState(() {
        volume = value;
        isMuted = value == 0;
      });
    }
  }

// ============================================================
// CONTROLS TIMER
// ============================================================

  void _startControlsTimer() {
    controlsTimer?.cancel();

    setState(() {
      showControls = true;
    });

    controlsTimer = Timer(
      const Duration(seconds: 4),
          () {
        if (!mounted) return;

        setState(() {
          showControls = false;
        });
      },
    );
  }

  void _showControlsTemporarily() {
    controlsTimer?.cancel();

    if (!mounted) return;

    setState(() {
      showControls = true;
    });

    controlsTimer = Timer(
      const Duration(seconds: 4),
          () {
        if (!mounted) return;

        setState(() {
          showControls = false;
        });
      },
    );
  }



  void _sendMessage() {
    if (!isLiveMode) return;
    final text = chatController.text.trim();

    if (text.isEmpty) return;

    setState(() {
      messages.add(
        ChatMessage(
          sender: "You",
          message: text,
          isMe: true,
        ),
      );
    });

    chatController.clear();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!chatScrollController.hasClients) return;

      chatScrollController.animateTo(
        chatScrollController.position.maxScrollExtent,
        duration: const Duration(milliseconds: 250),
        curve: Curves.easeOut,
      );
    });
  }

// ============================================================
// FORMAT TIME
// ============================================================

  String _formatDuration(Duration value) {
    final hours = value.inHours;

    final minutes =
    value.inMinutes.remainder(60).toString().padLeft(2, '0');

    final seconds =
    value.inSeconds.remainder(60).toString().padLeft(2, '0');

    if (hours > 0) {
      return "$hours:$minutes:$seconds";
    }

    return "$minutes:$seconds";
  }

// ============================================================
// QUALITY
// ============================================================

  Future<void> _changeQuality(String quality) async {
    if (quality != 'Auto') return;
    setState(() => selectedQuality = 'Auto');
    _showControlsTemporarily();
  }



  @override
  void dispose() {
    controlsTimer?.cancel();
    if (DemoMode.enabled && position.inSeconds > 0) {
      DemoSessionStore.saveLectureProgress(widget.lectureId, position.inSeconds);
    }

    _positionSubscription?.cancel();
    _durationSubscription?.cancel();
    _playingSubscription?.cancel();
    _completedSubscription?.cancel();

    chatController.dispose();
    chatScrollController.dispose();

    player.dispose();

    super.dispose();
  }

// ============================================================
// BUILD
// ============================================================

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    return Scaffold(
      backgroundColor: dark ? const Color(0xff06152d) : const Color(0xfff5f6f8),
      appBar: AppBar(
        backgroundColor: dark ? const Color(0xff102b4b) : Colors.white,
        elevation: 1,
        title: Text(
          widget.title,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
      ),
      body: LayoutBuilder(
        builder: (context, constraints) {
          return _buildResponsivePage(constraints);
        },
      ),
    );
  }

// RESPONSIVE VIDEO PAGE
  // The lecture playlist panel is removed. The player and information
  // panel share the available viewport without an outer scroll view.
  Widget _buildResponsivePage(BoxConstraints constraints) {
    final isCompact = constraints.maxWidth < 750;
    final horizontalPadding = isCompact ? 10.0 : 22.0;
    final verticalPadding = isCompact ? 8.0 : 16.0;
    final availableWidth =
        math.max(0.0, constraints.maxWidth - horizontalPadding * 2);
    final availableHeight =
        math.max(0.0, constraints.maxHeight - verticalPadding * 2);
    final maxPlayerHeight =
        availableHeight * (isCompact ? 0.36 : 0.55);
    final playerHeight = math.min(
      maxPlayerHeight,
      availableWidth * 9 / 16,
    );
    final playerWidth = playerHeight * 16 / 9;

    return Padding(
      padding: EdgeInsets.symmetric(
        horizontal: horizontalPadding,
        vertical: verticalPadding,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Center(
            child: SizedBox(
              width: playerWidth,
              child: AspectRatio(
                aspectRatio: 16 / 9,
                child: _buildPlayer(),
              ),
            ),
          ),
          SizedBox(height: isCompact ? 8 : 12),
          if (widget.hasNextVideo && widget.onNextVideo != null)
            _buildNextVideoBar(),
          if (_videoCompleted) _buildCompletionAction(),
          if (widget.hasNextVideo || _videoCompleted)
            SizedBox(height: isCompact ? 6 : 10),
          Expanded(
            child: _buildDescriptionNotesTabs(),
          ),
        ],
      ),
    );
  }

  Widget _buildDescriptionNotesTabs() {
    final dark = Theme.of(context).brightness == Brightness.dark;
    final panel = dark ? const Color(0xff102b4b) : Colors.white;
    final border = dark ? const Color(0xff42658b) : const Color(0xffdbe7f5);
    final primary = dark ? const Color(0xfff4f7ff) : const Color(0xff172554);
    final secondary = dark ? const Color(0xffcad8ee) : const Color(0xff64748b);

    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: panel,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              _infoTabButton('Description', 0, Icons.description_outlined),
              _infoTabButton('Notes', 1, Icons.picture_as_pdf_outlined),
            ],
          ),
          Divider(height: 1, color: border),
          Expanded(
            child: LayoutBuilder(
              builder: (context, contentConstraints) {
                return Padding(
                  padding: EdgeInsets.all(
                    contentConstraints.maxWidth < 500 ? 12 : 18,
                  ),
                  child: _selectedInfoTab == 0
                      ? (widget.description.trim().isEmpty
                          ? Align(
                              alignment: Alignment.topLeft,
                              child: Text(
                                'Description is not available for this lecture.',
                                style: TextStyle(
                                  color: secondary,
                                  height: 1.6,
                                ),
                              ),
                            )
                          : CourseHtmlDescription(
                              html: widget.description,
                              fontSize: contentConstraints.maxWidth < 500
                                  ? 12
                                  : 14,
                              lineHeight: 1.55,
                              textColor: primary,
                              maxHeight: math.max(
                                0.0,
                                contentConstraints.maxHeight - 24,
                              ),
                            ))
                      : _buildNotesContent(primary, secondary),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _infoTabButton(String label, int index, IconData icon) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    final selected = _selectedInfoTab == index;
    return Expanded(
      child: InkWell(
        onTap: () => setState(() => _selectedInfoTab = index),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 15, horizontal: 12),
          decoration: BoxDecoration(
            border: Border(
              bottom: BorderSide(
                color: selected
                    ? const Color(0xff5b65e8)
                    : Colors.transparent,
                width: 3,
              ),
            ),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                icon,
                size: 18,
                color: selected
                    ? const Color(0xff5b65e8)
                    : (dark ? Colors.white70 : Colors.blueGrey),
              ),
              const SizedBox(width: 8),
              Text(
                label,
                style: TextStyle(
                  fontWeight: FontWeight.w800,
                  color: selected
                      ? const Color(0xff5b65e8)
                      : (dark ? Colors.white70 : Colors.blueGrey),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildNotesContent(Color primary, Color secondary) {
    final raw = widget.pdfUrl.trim();

    if (raw.isEmpty) {
      return Align(
        alignment: Alignment.topLeft,
        child: Row(
          children: [
            Icon(Icons.info_outline, color: secondary),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                'PDF notes have not been uploaded for this lecture yet.',
                style: TextStyle(color: secondary, height: 1.5),
              ),
            ),
          ],
        ),
      );
    }

    // API may return either a complete URL or a relative upload path.
    final resolved = ApiConfig.resolveResourceUrl(raw);
    final uri = Uri.tryParse(resolved);
    final valid = uri != null &&
        (uri.scheme == 'https' || uri.scheme == 'http') &&
        uri.host.isNotEmpty;

    if (!valid) {
      return Align(
        alignment: Alignment.topLeft,
        child: Text(
          'The PDF URL received from the server is not valid.',
          style: TextStyle(color: secondary, height: 1.5),
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            const Icon(
              Icons.picture_as_pdf_rounded,
              color: Color(0xffe34b4b),
              size: 25,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                'Lecture notes (PDF)',
                style: TextStyle(
                  color: primary,
                  fontSize: 14,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        Expanded(
          child: ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: Container(
              color: Colors.white,
              child: SfPdfViewer.network(
                resolved,
                canShowScrollHead: true,
                canShowScrollStatus: true,
                enableDoubleTapZooming: true,
                onDocumentLoadFailed: (details) {
                  debugPrint('PDF LOAD ERROR: $details');
                  if (!mounted) return;
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text(
                        'Unable to load this PDF. Check the file URL and server CORS settings.',
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildPlaylistPanel({required bool showChat}) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    final panel = dark ? const Color(0xff102b4b) : Colors.white;
    final border = dark ? const Color(0xff42658b) : const Color(0xffdbe7f5);
    final primary = dark ? const Color(0xfff4f7ff) : const Color(0xff172554);
    final secondary = dark ? const Color(0xffcad8ee) : const Color(0xff64748b);

    return Container(
      decoration: BoxDecoration(
        color: panel,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 15, 16, 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Course content',
                  style: TextStyle(
                    color: primary,
                    fontSize: 17,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '${widget.playlist.length} lectures',
                  style: TextStyle(color: secondary, fontSize: 12),
                ),
              ],
            ),
          ),
          Divider(height: 1, color: border),
          Expanded(
            child: widget.playlist.isEmpty
                ? Center(
                    child: Text(
                      'No other lectures available.',
                      style: TextStyle(color: secondary),
                    ),
                  )
                : ListView.separated(
                    padding: const EdgeInsets.all(10),
                    itemCount: widget.playlist.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 7),
                    itemBuilder: (context, index) {
                      final lecture = widget.playlist[index];
                      final selected = lecture.id == widget.currentLectureId;
                      final title = (lecture.title ?? 'Lecture').trim();
                      final description = (lecture.description ?? '').trim();
                      final durationSeconds = lecture.duration ?? 0;
                      final status = (lecture.recordingStatus ?? '').toLowerCase();
                      final hasPlayableVideo = status == 'recording'
                          ? ((lecture.hlsLiveUrl ?? '').trim().isNotEmpty ||
                              (lecture.videoUrl ?? '').trim().isNotEmpty)
                          : ((lecture.videoUrl ?? '').trim().isNotEmpty ||
                              (lecture.recordingUrl ?? '').trim().isNotEmpty ||
                              (lecture.hlsArchiveUrl ?? '').trim().isNotEmpty);
                      return Material(
                        color: selected
                            ? (dark
                                ? const Color(0xff263f73)
                                : const Color(0xffeef2ff))
                            : Colors.transparent,
                        borderRadius: BorderRadius.circular(10),
                        child: InkWell(
                          borderRadius: BorderRadius.circular(10),
                          onTap: selected ||
                                  !hasPlayableVideo ||
                                  widget.onSelectLecture == null
                              ? null
                              : () => widget.onSelectLecture!(lecture),
                          child: Padding(
                            padding: const EdgeInsets.all(11),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Container(
                                  width: 34,
                                  height: 34,
                                  alignment: Alignment.center,
                                  decoration: BoxDecoration(
                                    color: selected
                                        ? const Color(0xff4f46e5)
                                        : (dark
                                            ? const Color(0xff29496c)
                                            : const Color(0xffedf2ff)),
                                    borderRadius: BorderRadius.circular(9),
                                  ),
                                  child: Icon(
                                    selected
                                        ? Icons.equalizer_rounded
                                        : Icons.play_arrow_rounded,
                                    color: selected
                                        ? Colors.white
                                        : const Color(0xff4f46e5),
                                    size: 20,
                                  ),
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        title,
                                        maxLines: 2,
                                        overflow: TextOverflow.ellipsis,
                                        style: TextStyle(
                                          color: primary,
                                          fontSize: 13,
                                          fontWeight: FontWeight.w800,
                                        ),
                                      ),
                                      if (description.isNotEmpty) ...[
                                        const SizedBox(height: 4),
                                        Text(
                                          description.replaceAll(RegExp(r'<[^>]*>'), ' ').replaceAll(RegExp(r'\s+'), ' ').trim(),
                                          maxLines: 2,
                                          overflow: TextOverflow.ellipsis,
                                          style: TextStyle(
                                            color: secondary,
                                            fontSize: 11,
                                            height: 1.35,
                                          ),
                                        ),
                                      ],
                                      if (durationSeconds > 0) ...[
                                        const SizedBox(height: 5),
                                        Text(
                                          '${Duration(seconds: durationSeconds).inMinutes} min',
                                          style: TextStyle(
                                            color: secondary,
                                            fontSize: 11,
                                          ),
                                        ),
                                      ],
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    },
                  ),
          ),
          if (showChat) ...[
            Divider(height: 1, color: border),
            SizedBox(height: 270, child: _buildChat()),
          ],
        ],
      ),
    );
  }

// ============================================================
// VIDEO PLAYER
// ============================================================




  Widget _buildPlayer() {
    return AspectRatio(
      aspectRatio: 16 / 9,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(12),
        child: GestureDetector(
          onTap: _showControlsTemporarily,
          child: Container(
            color: Colors.black,
            child: Stack(
              fit: StackFit.expand,
              children: [
                Video(
                  controller: videoController,
                  fit: _videoFit,
                  controls: NoVideoControls,
                ),

                if (showControls)
                  _buildVideoOverlay(),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildVideoOverlay() {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          stops: const [
            0.0,
            0.25,
            0.7,
            1.0,
          ],
          colors: [
            Colors.black.withOpacity(0.65),
            Colors.transparent,
            Colors.transparent,
            Colors.black.withOpacity(0.85),
          ],
        ),
      ),
      child: Column(
        children: [
// TOP
          Padding(
            padding: const EdgeInsets.fromLTRB(
              14,
              12,
              14,
              0,
            ),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    widget.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),

                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.15),
                    borderRadius: BorderRadius.circular(5),
                  ),
                  child: Text(
                    isLiveMode ? "LIVE" : "RECORDED",
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
          ),

          const Spacer(),

// CENTER CONTROLS
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _playerButton(
                icon: Icons.replay_10,
                size: 35,
                onTap: _seekBack,
              ),

              const SizedBox(width: 30),

              Container(
                width: 58,
                height: 58,
                decoration: const BoxDecoration(
                  color: Colors.white,
                  shape: BoxShape.circle,
                ),
                child: IconButton(
                  onPressed: _togglePlay,
                  icon: Icon(
                    isPlaying
                        ? Icons.pause
                        : Icons.play_arrow,
                    color: Colors.black,
                    size: 32,
                  ),
                ),
              ),

              const SizedBox(width: 30),

              _playerButton(
                icon: Icons.forward_10,
                size: 35,
                onTap: _seekForward,
              ),
            ],
          ),

          const Spacer(),

// BOTTOM CONTROLS
          Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: 10,
              vertical: 8,
            ),
            child: Column(
              children: [
// PROGRESS
                Row(
                  children: [
                    Text(
                      _formatDuration(position),
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 11,
                      ),
                    ),

                    const SizedBox(width: 5),

                    Expanded(
                      child: SliderTheme(
                        data: SliderTheme.of(context).copyWith(
                          trackHeight: 3,
                          thumbShape:
                          const RoundSliderThumbShape(
                            enabledThumbRadius: 5,
                          ),
                          overlayShape:
                          const RoundSliderOverlayShape(
                            overlayRadius: 10,
                          ),
                        ),
                        child: Slider(
                          value: duration.inMilliseconds == 0
                              ? 0
                              : (position.inMilliseconds /
                              duration.inMilliseconds)
                              .clamp(0.0, 1.0),
                          onChanged: (value) {
                            _seek(value);
                          },
                        ),
                      ),
                    ),

                    const SizedBox(width: 5),

                    Text(
                      _formatDuration(duration),
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 11,
                      ),
                    ),
                  ],
                ),

                Row(
                  children: [
                    IconButton(
                      onPressed: _togglePlay,
                      icon: Icon(
                        isPlaying
                            ? Icons.pause
                            : Icons.play_arrow,
                        color: Colors.white,
                      ),
                    ),

                    IconButton(
                      onPressed: _toggleMute,
                      icon: Icon(
                        isMuted
                            ? Icons.volume_off
                            : Icons.volume_up,
                        color: Colors.white,
                      ),
                    ),

                    SizedBox(
                      width: 90,
                      child: SliderTheme(
                        data: SliderTheme.of(context).copyWith(
                          trackHeight: 3,
                          thumbShape:
                          const RoundSliderThumbShape(
                            enabledThumbRadius: 5,
                          ),
                        ),
                        child: Slider(
                          value: volume,
                          min: 0,
                          max: 100,
                          onChanged: _setVolume,
                        ),
                      ),
                    ),

                    const Spacer(),

                    _qualityMenu(),

                    const SizedBox(width: 5),

                    _fitMenu(),

                    const SizedBox(width: 5),

                    _speedMenu(),

                    const SizedBox(width: 5),

                    IconButton(
                      tooltip: "Fullscreen",
                      onPressed: _openFullscreen,
                      icon: const Icon(
                        Icons.fullscreen,
                        color: Colors.white,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _openFullscreen() {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => Scaffold(
          backgroundColor: Colors.black,
          body: SafeArea(
            child: Stack(
              children: [
                Center(
                  child: Video(
                    controller: videoController,
                    fit: BoxFit.contain,
                    controls: NoVideoControls,
                  ),
                ),

                Positioned(
                  top: 10,
                  left: 10,
                  child: IconButton(
                    onPressed: () {
                      Navigator.pop(context);
                    },
                    icon: const Icon(
                      Icons.fullscreen_exit,
                      color: Colors.white,
                      size: 30,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }





  Widget _playerButton({
    required IconData icon,
    required double size,
    required VoidCallback onTap,
  }) {
    return IconButton(
      onPressed: onTap,
      icon: Icon(
        icon,
        color: Colors.white,
        size: size,
      ),
    );
  }

// ============================================================
// QUALITY MENU
// ============================================================

  Widget _qualityMenu() {
    final dark = Theme.of(context).brightness == Brightness.dark;
    final menuBackground = dark ? const Color(0xff102b4b) : Colors.white;
    final menuForeground = dark ? const Color(0xfff4f7ff) : const Color(0xff172554);
    return PopupMenuButton<String>(
      tooltip: "Quality",
      color: menuBackground,
      onSelected: _changeQuality,
      itemBuilder: (context) {
        return [
          PopupMenuItem(
            value: "Auto",
            child: Text("Auto (adaptive source quality)", style: TextStyle(color: menuForeground)),
          ),
          PopupMenuItem<String>(
            enabled: false,
            child: Text(
              "Manual quality requires a multi-rendition HLS stream",
              style: TextStyle(color: menuForeground.withOpacity(.72)),
            ),
          ),
        ];
      },
      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: 7,
          vertical: 6,
        ),
        decoration: BoxDecoration(
          color: Colors.black.withOpacity(0.4),
          borderRadius: BorderRadius.circular(5),
        ),
        child: Row(
          children: [
            const Icon(
              Icons.settings,
              color: Colors.white,
              size: 17,
            ),
            const SizedBox(width: 4),
            Text(
              selectedQuality,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 11,
              ),
            ),
          ],
        ),
      ),
    );
  }




  Widget _fitMenu() {
    final dark = Theme.of(context).brightness == Brightness.dark;
    final menuBackground = dark ? const Color(0xff102b4b) : Colors.white;
    final menuForeground = dark ? const Color(0xfff4f7ff) : const Color(0xff172554);
    return PopupMenuButton<BoxFit>(
      tooltip: 'Video display mode',
      color: menuBackground,
      onSelected: (fit) {
        setState(() => _videoFit = fit);
        _showControlsTemporarily();
      },
      itemBuilder: (context) => [
        PopupMenuItem(value: BoxFit.contain, child: Text('Fit to screen', style: TextStyle(color: menuForeground))),
        PopupMenuItem(value: BoxFit.cover, child: Text('Fill screen', style: TextStyle(color: menuForeground))),
        PopupMenuItem(value: BoxFit.fill, child: Text('Stretch video', style: TextStyle(color: menuForeground))),
      ],
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 6),
        decoration: BoxDecoration(color: Colors.black.withOpacity(.4), borderRadius: BorderRadius.circular(5)),
        child: const Icon(Icons.aspect_ratio_rounded, color: Colors.white, size: 18),
      ),
    );
  }

  Widget _speedMenu() {
    final dark = Theme.of(context).brightness == Brightness.dark;
    final menuBackground = dark ? const Color(0xff102b4b) : Colors.white;
    final menuForeground = dark ? const Color(0xfff4f7ff) : const Color(0xff172554);
    return PopupMenuButton<double>(
      tooltip: "Playback Speed",
      color: menuBackground,
      initialValue: playbackSpeed,
      onSelected: (speed) {
        _changeSpeed(speed);
      },
      itemBuilder: (context) {
        return [
          PopupMenuItem(
            value: 0.5,
            child: Text("0.5x - Slow", style: TextStyle(color: menuForeground)),
          ),
          PopupMenuItem(
            value: 0.75,
            child: Text("0.75x", style: TextStyle(color: menuForeground)),
          ),
          PopupMenuItem(
            value: 1.0,
            child: Text("1.0x - Normal", style: TextStyle(color: menuForeground)),
          ),
          PopupMenuItem(
            value: 1.25,
            child: Text("1.25x", style: TextStyle(color: menuForeground)),
          ),
          PopupMenuItem(
            value: 1.5,
            child: Text("1.5x", style: TextStyle(color: menuForeground)),
          ),
          PopupMenuItem(
            value: 1.75,
            child: Text("1.75x", style: TextStyle(color: menuForeground)),
          ),
          PopupMenuItem(
            value: 2.0,
            child: Text("2.0x", style: TextStyle(color: menuForeground)),
          ),
        ];
      },
      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: 9,
          vertical: 7,
        ),
        decoration: BoxDecoration(
          color: Colors.black.withOpacity(0.5),
          borderRadius: BorderRadius.circular(5),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.speed,
              color: Colors.white,
              size: 17,
            ),
            const SizedBox(width: 5),
            Text(
              "${playbackSpeed.toStringAsFixed(2).replaceAll(RegExp(r'0+$'), '').replaceAll(RegExp(r'\.$'), '')}x",
              style: const TextStyle(
                color: Colors.white,
                fontSize: 12,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
    );
  }


// ============================================================
// LECTURE INFO
// ============================================================

  Widget _buildCompletionAction() {
    final dark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: dark ? const Color(0xff102b4b) : Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: dark ? const Color(0xff42658b) : const Color(0xffdbeafe)),
      ),
      child: Row(
        children: [
          const Icon(Icons.check_circle_rounded, color: Color(0xff16a36a), size: 26),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              widget.hasNextVideo ? 'Lesson completed. Ready for the next lesson?' : 'Lesson completed. You have reached the end of this course playlist.',
              style: TextStyle(color: dark ? Colors.white : const Color(0xff172554), fontWeight: FontWeight.w800),
            ),
          ),

        ],
      ),
    );
  }


  Future<void> _downloadLecturePdf() async {
    final value = widget.pdfUrl.trim();
    if (isLiveMode || value.isEmpty) return;

    final uri = Uri.tryParse(value);
    if (uri == null ||
        (uri.scheme != 'https' && uri.scheme != 'http')) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Lecture PDF URL is invalid.')),
      );
      return;
    }

    try {
      final opened = await launchUrl(
        uri,
        mode: LaunchMode.externalApplication,
      );
      if (!opened && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Unable to open lecture PDF.')),
        );
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('PDF open failed: $e')),
      );
    }
  }

  Widget _buildPdfDownloadCard() {
    final dark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: dark ? const Color(0xff102b4b) : Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: dark ? const Color(0xff42658b) : const Color(0xffdbe7f5),
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 46,
            height: 46,
            decoration: BoxDecoration(
              color: const Color(0xffdc2626).withOpacity(.10),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(
              Icons.picture_as_pdf_rounded,
              color: Color(0xffdc2626),
              size: 27,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Lecture Notes PDF',
                  style: TextStyle(
                    color: dark ? Colors.white : const Color(0xff172554),
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  'Open or download study material',
                  style: TextStyle(
                    color: dark
                        ? const Color(0xffcad8ee)
                        : const Color(0xff64748b),
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          FilledButton.icon(
            onPressed: _downloadLecturePdf,
            icon: const Icon(Icons.download_rounded, size: 18),
            label: const Text('Download'),
          ),
        ],
      ),
    );
  }

  Widget _buildLectureInfo() {
    final dark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: dark ? const Color(0xff102b4b) : Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: dark ? const Color(0xff42658b) : const Color(0xffdbeafe),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            widget.title,
            style: TextStyle(
              color: dark ? const Color(0xfff4f7ff) : const Color(0xff172554),
              fontSize: 19,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            "Lecture ${widget.lectureId}",
            style: TextStyle(
              color: dark ? const Color(0xffcad8ee) : const Color(0xff64748b),
              fontSize: 13,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNextVideoBar() {
    final dark = Theme.of(context).brightness == Brightness.dark;
    final title = Text(
      'Continue learning',
      style: TextStyle(
        color: dark ? const Color(0xfff4f7ff) : const Color(0xff172554),
        fontWeight: FontWeight.w800,
      ),
    );
    final subtitle = Text(
      'Move to the next lesson in this course',
      style: TextStyle(
        color: dark ? const Color(0xffcad8ee) : const Color(0xff526783),
        fontSize: 12,
      ),
    );
    final nextButton = ElevatedButton.icon(
      onPressed: widget.onNextVideo,
      icon: const Icon(Icons.skip_next_rounded),
      label: const Text('Next video'),
      style: ElevatedButton.styleFrom(
        backgroundColor: const Color(0xff3155d9),
        foregroundColor: Colors.white,
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      ),
    );
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: dark ? const Color(0xff172f55) : const Color(0xffeef4ff),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: dark ? const Color(0xff5476a2) : const Color(0xffc7d9ff),
        ),
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final compact = constraints.maxWidth < 430;
          final information = Row(
            children: [
              Icon(
                Icons.play_circle_outline_rounded,
                color: dark ? const Color(0xffffd76a) : const Color(0xff3155d9),
                size: 28,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [title, const SizedBox(height: 3), subtitle],
                ),
              ),
            ],
          );
          return compact
              ? Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [information, const SizedBox(height: 12), nextButton],
                )
              : Row(
                  children: [
                    Expanded(child: information),
                    const SizedBox(width: 12),
                    nextButton,
                  ],
                );
        },
      ),
    );
  }


// ============================================================
// CHAT
// ============================================================

  Widget _buildChat() {
    final dark = Theme.of(context).brightness == Brightness.dark;
    final panel = dark ? const Color(0xff102b4b) : Colors.white;
    final border = dark ? const Color(0xff42658b) : const Color(0xffe2e8f0);
    final primaryText = dark ? const Color(0xfff4f7ff) : const Color(0xff172554);
    final secondaryText = dark ? const Color(0xffcad8ee) : const Color(0xff64748b);
    return Container(
      decoration: BoxDecoration(
        color: panel,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: border),
      ),
      child: Column(
        children: [
// HEADER
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: 15,
              vertical: 13,
            ),
            decoration: BoxDecoration(
              border: Border(
                bottom: BorderSide(
                  color: border,
                ),
              ),
            ),
            child: Row(
              children: [
                Container(
                  width: 38,
                  height: 38,
                  decoration: BoxDecoration(
                    color: dark ? const Color(0xff29496c) : const Color(0xffeef2ff),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(
                    Icons.chat_bubble_outline,
                    size: 20,
                    color: dark ? const Color(0xffdce8ff) : const Color(0xff3155d9),
                  ),
                ),

                const SizedBox(width: 10),

                Expanded(
                  child: Column(
                    crossAxisAlignment:
                    CrossAxisAlignment.start,
                    children: [
                      Text(
                        "Discussion",
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                          color: primaryText,
                        ),
                      ),
                      SizedBox(height: 2),
                      Text(
                        "Ask your doubt",
                        style: TextStyle(
                          fontSize: 11,
                          color: secondaryText,
                        ),
                      ),
                    ],
                  ),
                ),

                Text(
                  "${messages.length}",
                  style: TextStyle(color: secondaryText),
                ),
              ],
            ),
          ),

// MESSAGES
          Expanded(
            child: messages.isEmpty
                ? Center(
              child: Text("No messages yet", style: TextStyle(color: secondaryText)),
            )
                : ListView.builder(
              controller: chatScrollController,
              padding: const EdgeInsets.all(12),
              itemCount: messages.length,
              itemBuilder: (context, index) {
                return _buildChatMessage(
                  messages[index],
                );
              },
            ),
          ),

// INPUT
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              border: Border(
                top: BorderSide(color: border),
              ),
            ),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: chatController,
                    textInputAction:
                    TextInputAction.send,
                    onSubmitted: (_) {
                      _sendMessage();
                    },
                    style: TextStyle(color: primaryText),
                    decoration: InputDecoration(
                      hintText: "Type message...",
                      filled: true,
                      fillColor: dark ? const Color(0xff1a3556) : const Color(0xfff5f6f8),
                      hintStyle: TextStyle(color: secondaryText),
                      prefixIconColor: secondaryText,
                      border: OutlineInputBorder(
                        borderRadius:
                        BorderRadius.circular(22),
                        borderSide: BorderSide.none,
                      ),
                      contentPadding:
                      const EdgeInsets.symmetric(
                        horizontal: 15,
                        vertical: 11,
                      ),
                    ),
                  ),
                ),

                const SizedBox(width: 6),

                Material(
                  color:
                  Theme.of(context).primaryColor,
                  shape: const CircleBorder(),
                  child: IconButton(
                    onPressed: _sendMessage,
                    icon: const Icon(
                      Icons.send,
                      color: Colors.white,
                      size: 19,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

// ============================================================
// CHAT MESSAGE
// ============================================================

  Widget _buildChatMessage(ChatMessage message) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    const textColor = Color(0xff172554);
    return Align(
      alignment: message.isMe
          ? Alignment.centerRight
          : Alignment.centerLeft,
      child: Container(
        constraints: const BoxConstraints(
          maxWidth: 290,
        ),
        margin: const EdgeInsets.only(
          bottom: 10,
        ),
        padding: const EdgeInsets.symmetric(
          horizontal: 12,
          vertical: 9,
        ),
        decoration: BoxDecoration(
          color: dark
              ? (message.isMe ? const Color(0xffc9dcff) : const Color(0xffdce8f5))
              : (message.isMe ? const Color(0xffe8f0fe) : const Color(0xfff1f3f4)),
          borderRadius: BorderRadius.only(
            topLeft: const Radius.circular(12),
            topRight: const Radius.circular(12),
            bottomLeft: Radius.circular(
              message.isMe ? 12 : 3,
            ),
            bottomRight: Radius.circular(
              message.isMe ? 3 : 12,
            ),
          ),
        ),
        child: Column(
          crossAxisAlignment:
          CrossAxisAlignment.start,
          children: [
            Text(
              message.isMe
                  ? "You"
                  : message.sender,
              style: const TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.bold,
                color: textColor,
              ),
            ),
            const SizedBox(height: 3),
            Text(
              message.message,
              style: const TextStyle(
                fontSize: 14,
                color: textColor,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ============================================================
// CHAT MODEL
// ============================================================

class ChatMessage {
  final String sender;
  final String message;
  final bool isMe;

  ChatMessage({
    required this.sender,
    required this.message,
    required this.isMe,
  });
}





