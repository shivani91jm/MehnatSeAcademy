import 'dart:convert';

import 'package:flutter/material.dart' hide ConnectionState;
import 'package:get/get.dart';
import 'package:livekit_client/livekit_client.dart';
import 'package:mehnatse_product/controller/CourseControllerl.dart';
import 'package:mehnatse_product/controller/home_controller.dart';
import 'package:mehnatse_product/core/AppColors.dart';
import 'package:mehnatse_product/core/responsive.dart';
import 'package:mehnatse_product/pages/course/LiveChat.dart';
import 'package:mehnatse_product/repositories/CourseRepository.dart';

class LiveClassPage extends StatefulWidget {
  final String title;
  final String roomName;
  final String role;
  final int? courseId;
  final int? sectionId;
  final int? lectureId;

  const LiveClassPage({
    super.key,
    required this.title,
    required this.roomName,
    this.role = 'student',
    this.courseId,
    this.sectionId,
    this.lectureId,
  });

  @override
  State<LiveClassPage> createState() => _LiveClassPageState();
}

class _LiveClassPageState extends State<LiveClassPage> {
  late CourseController viewModel;
  Room? room;
  EventsListener<RoomEvent>? roomListener;
  ConnectionState connectionState = ConnectionState.connecting;
  String errorMessage = '';
  late String role;
  bool micEnabled = false;
  bool cameraEnabled = false;
  bool screenShareEnabled = false;
  bool panelOpen = true;

  @override
  void initState() {
    super.initState();
    role = widget.role;
    viewModel = Get.isRegistered<CourseController>()
        ? Get.find<CourseController>()
        : Get.put(CourseController(repository: CourseRepository()));
    _connectToLiveKit();
  }

  Future<void> _connectToLiveKit() async {
    if (!mounted) return;
    setState(() {
      connectionState = ConnectionState.connecting;
      errorMessage = '';
    });
    await viewModel.generateLiveKitToken(roomName: widget.roomName);
    final tokenData = viewModel.liveKitToken.value;
    if (tokenData == null) {
      if (mounted) {
        setState(() {
          connectionState = ConnectionState.disconnected;
          errorMessage = viewModel.liveKitError.value.isNotEmpty
              ? viewModel.liveKitError.value
              : 'LiveKit token not received.';
        });
      }
      return;
    }
    role = tokenData.role.toLowerCase() == 'teacher' ? 'teacher' : role;
    if (tokenData.role.isEmpty) role = widget.role;
    try {
      final newRoom = Room(
        roomOptions: const RoomOptions(adaptiveStream: true, dynacast: true),
      );
      await newRoom.connect(tokenData.livekitUrl, tokenData.token);
      if (!mounted) {
        await newRoom.disconnect();
        await newRoom.dispose();
        return;
      }
      room = newRoom;
      _attachRoomListener(newRoom);
      setState(() => connectionState = newRoom.connectionState);
    } catch (error) {
      if (mounted) {
        setState(() {
          connectionState = ConnectionState.disconnected;
          errorMessage = 'Unable to connect to the live class.';
        });
      }
    }
  }

  void _attachRoomListener(Room room) {
    roomListener?.dispose();
    roomListener = room.createListener();
    roomListener!.listen((event) async {
      if (!mounted) return;
      if (event is RoomConnectedEvent ||
          event is RoomReconnectedEvent ||
          event is RoomReconnectingEvent ||
          event is RoomDisconnectedEvent ||
          event is ParticipantConnectedEvent ||
          event is ParticipantDisconnectedEvent ||
          event is ActiveSpeakersChangedEvent ||
          event is TrackPublishedEvent ||
          event is TrackUnpublishedEvent ||
          event is TrackSubscribedEvent ||
          event is TrackUnsubscribedEvent) {
        setState(() => connectionState = room.connectionState);
      }
      if (event is DataReceivedEvent) {
        await _handleControlData(event);
      }
    });
  }

  Future<void> _handleControlData(DataReceivedEvent event) async {
    try {
      final decoded = jsonDecode(utf8.decode(event.data));
      if (decoded is! Map) return;
      final type = decoded['type']?.toString();
      final local = room?.localParticipant;
      if (local == null) return;
      if (type == 'mute_mic') {
        await local.setMicrophoneEnabled(false);
        if (mounted) setState(() => micEnabled = false);
      }
      if (type == 'class_end') {
        if (mounted) {
          await _disconnect();
          if (mounted) Get.back();
        }
      }
    } catch (_) {}
  }

  Future<void> _toggleMicrophone() async {
    final local = room?.localParticipant;
    if (local == null) return;
    await local.setMicrophoneEnabled(!micEnabled);
    if (mounted) setState(() => micEnabled = !micEnabled);
  }

  Future<void> _toggleCamera() async {
    final local = room?.localParticipant;
    if (local == null) return;
    await local.setCameraEnabled(!cameraEnabled);
    if (mounted) setState(() => cameraEnabled = !cameraEnabled);
  }

  Future<void> _toggleScreenShare() async {
    final local = room?.localParticipant;
    if (local == null || role != 'teacher') return;
    await local.setScreenShareEnabled(!screenShareEnabled);
    if (mounted) setState(() => screenShareEnabled = !screenShareEnabled);
  }

  Future<void> _publishControl(
    String type, {
    List<String>? destinationIdentities,
  }) async {
    final local = room?.localParticipant;
    if (local == null) return;
    await local.publishData(
      utf8.encode(jsonEncode({'type': type})),
      reliable: true,
      destinationIdentities: destinationIdentities,
    );
  }

  Future<void> _muteAll() async {
    await _publishControl('mute_mic');
  }

  Future<void> _muteParticipant(RemoteParticipant participant) async {
    await _publishControl(
      'mute_mic',
      destinationIdentities: [participant.identity],
    );
  }

  Future<void> _toggleRecording() async {
    final courseId = widget.courseId;
    final sectionId = widget.sectionId;
    final lectureId = widget.lectureId;
    if (courseId == null || sectionId == null || lectureId == null ||
        courseId <= 0 || sectionId <= 0 || lectureId <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Select a course lecture before starting its recording.')),
      );
      return;
    }
    if (viewModel.isRecording.value) {
      final stopped = await viewModel.stopRecording();
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text(stopped ? 'Recording stopped. Replay is being finalized.' : viewModel.egressError.value),
      ));
      return;
    }
    final started = await viewModel.startRecording(
      roomName: widget.roomName,
      courseId: courseId,
      sectionId: sectionId,
      lectureId: lectureId,
      title: widget.title,
    );
    if (!mounted) return;
    final response = viewModel.egressResponse.value;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(started
          ? (response?.hlsLiveUrl?.isNotEmpty == true
              ? 'Live DVR recording started.'
              : 'Recording started. Waiting for the live playlist.')
          : viewModel.egressError.value),
    ));
  }

  Future<void> _endClass() async {
    await _publishControl('class_end');
    await _disconnect();
    if (mounted) Get.back();
  }

  Future<void> _disconnect() async {
    await roomListener?.dispose();
    roomListener = null;
    final current = room;
    room = null;
    if (current != null) {
      await current.disconnect();
      await current.dispose();
    }
  }

  @override
  void dispose() {
    _disconnect();
    super.dispose();
  }

  VideoTrack? _videoTrack(Participant participant, TrackSource source) {
    final publication = participant.getTrackPublicationBySource(source);
    final track = publication?.track;
    return track is VideoTrack ? track : null;
  }

  VideoTrack? _stageTrack() {
    final currentRoom = room;
    if (currentRoom == null) return null;
    final local = currentRoom.localParticipant;
    if (local != null) {
      final screen = _videoTrack(local, TrackSource.screenShareVideo);
      if (screen != null) return screen;
    }
    for (final participant in currentRoom.remoteParticipants.values) {
      final screen = _videoTrack(participant, TrackSource.screenShareVideo);
      if (screen != null) return screen;
    }
    for (final participant in currentRoom.activeSpeakers) {
      final camera = _videoTrack(participant, TrackSource.camera);
      if (camera != null) return camera;
    }
    for (final participant in currentRoom.remoteParticipants.values) {
      final camera = _videoTrack(participant, TrackSource.camera);
      if (camera != null) return camera;
    }
    if (local == null) return null;
    return _videoTrack(local, TrackSource.camera);
  }

  @override
  Widget build(BuildContext context) {
    if (Get.isRegistered<HomeController>()) {
      Get.find<HomeController>().syncSelectedNav('/live-class');
    }
    final width = MediaQuery.of(context).size.width;
    final isMobile = width < Responsive.mobileBreakpoint;
    final isTablet =
        width >= Responsive.mobileBreakpoint &&
        width < Responsive.tabletBreakpoint;

    return Scaffold(
      backgroundColor: const Color(0xFF10152A),
      appBar: AppBar(
        title: Text(widget.title),
        backgroundColor: AppColors.navy,
        foregroundColor: Colors.white,
        actions: [
          if (role == 'teacher')
            Obx(() => IconButton(
              tooltip: viewModel.isRecording.value ? 'Stop recording' : 'Start live DVR recording',
              onPressed: viewModel.isRecordingLoading.value ||
                      widget.courseId == null || widget.sectionId == null || widget.lectureId == null
                  ? null
                  : _toggleRecording,
              icon: Icon(
                viewModel.isRecording.value ? Icons.stop_circle_rounded : Icons.fiber_manual_record_rounded,
                color: viewModel.isRecording.value ? Colors.red : Colors.white,
              ),
            )),
          if (role == 'teacher')
            IconButton(
              tooltip: 'Mute all',
              onPressed: _muteAll,
              icon: const Icon(Icons.volume_off),
            ),
          if (role == 'teacher')
            IconButton(
              tooltip: 'End class',
              onPressed: _endClass,
              icon: const Icon(Icons.call_end),
            ),
        ],
      ),
      body: connectionState != ConnectionState.connected
          ? _ConnectionOverlay(
              state: connectionState,
              errorMessage: errorMessage,
              onRetry: _connectToLiveKit,
            )
          : isMobile
          ? _mobileLayout()
          : _wideLayout(isTablet),
      floatingActionButton: isMobile && room != null ? null : null,
    );
  }

  Widget _wideLayout(bool isTablet) {
    final sideWidth = isTablet ? 300.0 : 360.0;
    return Row(
      children: [
        Expanded(child: _stage()),
        AnimatedContainer(
          duration: const Duration(milliseconds: 220),
          width: panelOpen ? sideWidth : 0,
          child: panelOpen
              ? ClipRect(child: _sidePanel())
              : const SizedBox.shrink(),
        ),
      ],
    );
  }

  Widget _mobileLayout() {
    return Stack(
      children: [
        Positioned.fill(child: _stage()),
        Positioned(left: 16, right: 16, bottom: 18, child: _controlBar()),
        Positioned(
          top: 12,
          right: 12,
          child: IconButton.filled(
            onPressed: _openMobileDrawer,
            icon: const Icon(Icons.people_alt),
            style: IconButton.styleFrom(backgroundColor: AppColors.navy),
          ),
        ),
      ],
    );
  }

  Widget _stage() {
    final track = _stageTrack();
    return Container(
      color: Colors.black,
      alignment: Alignment.center,
      child: track == null
          ? const Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.person_outline, size: 72, color: Colors.white70),
                SizedBox(height: 12),
                Text(
                  'Waiting for video',
                  style: TextStyle(color: Colors.white70),
                ),
              ],
            )
          : VideoTrackRenderer(track),
    );
  }

  Widget _sidePanel() {
    final currentRoom = room;
    if (currentRoom == null) return const SizedBox.shrink();
    return DefaultTabController(
      length: 2,
      child: Container(
        color: Colors.white,
        child: Column(
          children: [
            TabBar(
              labelColor: AppColors.primary,
              tabs: const [
                Tab(text: 'Chat'),
                Tab(text: 'Participants'),
              ],
            ),
            Expanded(
              child: TabBarView(
                children: [
                  LiveChat(room: currentRoom, role: role),
                  _participants(currentRoom),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _participants(Room currentRoom) {
    final participants = <Participant>[
      if (currentRoom.localParticipant != null) currentRoom.localParticipant!,
      ...currentRoom.remoteParticipants.values,
    ];
    return ListView.builder(
      itemCount: participants.length,
      itemBuilder: (context, index) {
        final participant = participants[index];
        final remote = participant is RemoteParticipant ? participant : null;
        return ListTile(
          leading: CircleAvatar(
            child: Text(
              participant.name.isEmpty
                  ? participant.identity.substring(0, 1).toUpperCase()
                  : participant.name.substring(0, 1).toUpperCase(),
            ),
          ),
          title: Text(
            participant.name.isEmpty ? participant.identity : participant.name,
          ),
          trailing: role == 'teacher' && remote != null
              ? IconButton(
                  tooltip: 'Mute participant',
                  onPressed: () => _muteParticipant(remote),
                  icon: const Icon(Icons.mic_off),
                )
              : null,
        );
      },
    );
  }

  void _openMobileDrawer() {
    final currentRoom = room;
    if (currentRoom == null) return;
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      builder: (_) => SizedBox(
        height: MediaQuery.of(context).size.height * .72,
        child: DefaultTabController(
          length: 2,
          child: Column(
            children: [
              const TabBar(
                tabs: [
                  Tab(text: 'Chat'),
                  Tab(text: 'Participants'),
                ],
              ),
              Expanded(
                child: TabBarView(
                  children: [
                    LiveChat(room: currentRoom, role: role),
                    _participants(currentRoom),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _controlBar() {
    return ClipRRect(
      borderRadius: BorderRadius.circular(28),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
        decoration: BoxDecoration(
          color: AppColors.navy.withOpacity(.92),
          borderRadius: BorderRadius.circular(28),
          border: Border.all(color: Colors.white24),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            IconButton(
              onPressed: _toggleMicrophone,
              tooltip: 'Microphone',
              color: Colors.white,
              icon: Icon(micEnabled ? Icons.mic : Icons.mic_off),
            ),
            IconButton(
              onPressed: cameraEnabled ? _toggleCamera : _toggleCamera,
              tooltip: 'Camera',
              color: Colors.white,
              icon: Icon(cameraEnabled ? Icons.videocam : Icons.videocam_off),
            ),
            if (role == 'teacher')
              IconButton(
                onPressed: _toggleScreenShare,
                tooltip: 'Screen share',
                color: screenShareEnabled ? AppColors.secondary : Colors.white,
                icon: const Icon(Icons.screen_share),
              ),
          ],
        ),
      ),
    );
  }
}

class _ConnectionOverlay extends StatelessWidget {
  final ConnectionState state;
  final String errorMessage;
  final VoidCallback onRetry;

  const _ConnectionOverlay({
    required this.state,
    required this.errorMessage,
    required this.onRetry,
  });

  @override
  Widget build(BuildContext context) {
    final reconnecting = state == ConnectionState.reconnecting;
    final connecting = state == ConnectionState.connecting;
    return Container(
      color: const Color(0xFF10152A),
      alignment: Alignment.center,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (connecting || reconnecting)
            const CircularProgressIndicator()
          else
            const Icon(Icons.wifi_off, color: Colors.white70, size: 48),
          const SizedBox(height: 16),
          Text(
            errorMessage.isNotEmpty
                ? errorMessage
                : reconnecting
                ? 'Reconnecting…'
                : connecting
                ? 'Connecting…'
                : 'Disconnected',
            textAlign: TextAlign.center,
            style: const TextStyle(color: Colors.white),
          ),
          if (errorMessage.isNotEmpty || state == ConnectionState.disconnected)
            TextButton(onPressed: onRetry, child: const Text('Retry')),
        ],
      ),
    );
  }
}
