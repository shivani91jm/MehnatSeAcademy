import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:livekit_client/livekit_client.dart';
import 'package:mehnatse_product/core/AppColors.dart';

class LiveChat extends StatefulWidget {
  final Room room;
  final String role;

  const LiveChat({super.key, required this.room, this.role = 'student'});

  @override
  State<LiveChat> createState() => _LiveChatState();
}

class _ChatMessage {
  final String senderName;
  final String role;
  final String message;
  final DateTime timestamp;
  final bool isMe;

  _ChatMessage({
    required this.senderName,
    required this.role,
    required this.message,
    required this.timestamp,
    required this.isMe,
  });
}

class _LiveChatState extends State<LiveChat> {
  final messageController = TextEditingController();
  final scrollController = ScrollController();
  final messages = <_ChatMessage>[];
  final raisedHands = <String>{};
  EventsListener<RoomEvent>? roomListener;
  bool sending = false;

  @override
  void initState() {
    super.initState();
    roomListener = widget.room.createListener();
    roomListener!.listen((event) async {
      if (event is DataReceivedEvent) _handleData(event);
      if (event is ParticipantConnectedEvent ||
          event is ParticipantDisconnectedEvent) {
        if (mounted) setState(() {});
      }
    });
  }

  void _handleData(DataReceivedEvent event) {
    try {
      final decoded = jsonDecode(utf8.decode(event.data));
      if (decoded is! Map) return;
      final type = decoded['type']?.toString();
      final identity = event.participantIdentity.isNotEmpty
          ? event.participantIdentity
          : event.participant?.identity ?? '';
      if (type == 'hand_raise') {
        if (mounted) {
          setState(() {
            if (decoded['raised'] == true) {
              raisedHands.add(identity);
            } else {
              raisedHands.remove(identity);
            }
          });
        }
      }
      if (type == 'chat' && mounted) {
        setState(() {
          messages.add(
            _ChatMessage(
              senderName: decoded['senderName']?.toString() ?? 'Participant',
              role: decoded['role']?.toString() ?? 'student',
              message: decoded['message']?.toString() ?? '',
              timestamp: DateTime.now(),
              isMe: false,
            ),
          );
        });
        _scrollToBottom();
      }
    } catch (_) {}
  }

  Future<void> sendMessage() async {
    final message = messageController.text.trim();
    final local = widget.room.localParticipant;
    if (message.isEmpty || local == null) return;
    setState(() => sending = true);
    final senderName = local.name.isNotEmpty ? local.name : local.identity;
    final payload = jsonEncode({
      'type': 'chat',
      'message': message,
      'senderName': senderName,
      'role': widget.role,
      'timestamp': DateTime.now().toIso8601String(),
    });
    try {
      await local.publishData(utf8.encode(payload), reliable: true);
      if (!mounted) return;
      setState(() {
        messages.add(
          _ChatMessage(
            senderName: senderName,
            role: widget.role,
            message: message,
            timestamp: DateTime.now(),
            isMe: true,
          ),
        );
        messageController.clear();
      });
      _scrollToBottom();
    } finally {
      if (mounted) setState(() => sending = false);
    }
  }

  Future<void> toggleHand() async {
    final local = widget.room.localParticipant;
    if (local == null) return;
    final raised = !raisedHands.contains(local.identity);
    await local.publishData(
      utf8.encode(
        jsonEncode({
          'type': 'hand_raise',
          'raised': raised,
          'senderName': local.name.isNotEmpty ? local.name : local.identity,
          'role': widget.role,
        }),
      ),
      reliable: true,
    );
    if (mounted) {
      setState(() {
        if (raised) {
          raisedHands.add(local.identity);
        } else {
          raisedHands.remove(local.identity);
        }
      });
    }
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !scrollController.hasClients) return;
      scrollController.animateTo(
        scrollController.position.maxScrollExtent,
        duration: const Duration(milliseconds: 250),
        curve: Curves.easeOut,
      );
    });
  }

  @override
  void dispose() {
    roomListener?.dispose();
    messageController.dispose();
    scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final participants = <Participant>[
      if (widget.room.localParticipant != null) widget.room.localParticipant!,
      ...widget.room.remoteParticipants.values,
    ];
    final raised = participants
        .where((p) => raisedHands.contains(p.identity))
        .toList();

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(12),
          child: Text(
            raised.isEmpty ? 'Participants' : 'Raised hands (${raised.length})',
            style: const TextStyle(fontWeight: FontWeight.w800),
          ),
        ),
        if (raised.isNotEmpty)
          SizedBox(
            height: 54,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 8),
              children: [
                for (final p in raised)
                  Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: Chip(
                      avatar: const Icon(Icons.front_hand, size: 16),
                      label: Text(p.name.isEmpty ? p.identity : p.name),
                    ),
                  ),
              ],
            ),
          ),
        Expanded(
          child: ListView.builder(
            controller: scrollController,
            padding: const EdgeInsets.all(12),
            itemCount: messages.length,
            itemBuilder: (_, index) {
              final message = messages[index];
              final isTeacher = message.role.toLowerCase() == 'teacher';
              return Align(
                alignment: message.isMe
                    ? Alignment.centerRight
                    : Alignment.centerLeft,
                child: Container(
                  margin: const EdgeInsets.only(bottom: 10),
                  padding: const EdgeInsets.all(10),
                  constraints: const BoxConstraints(maxWidth: 460),
                  decoration: BoxDecoration(
                    color: message.isMe
                        ? AppColors.primary.withValues(alpha: .12)
                        : Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            message.senderName,
                            style: const TextStyle(fontWeight: FontWeight.w700),
                          ),
                          if (isTeacher) ...[
                            const SizedBox(width: 6),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 6,
                                vertical: 2,
                              ),
                              decoration: BoxDecoration(
                                color: AppColors.primary,
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: const Text(
                                'Teacher',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 10,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ],
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(message.message),
                      Text(
                        '${message.timestamp.hour.toString().padLeft(2, '0')}:${message.timestamp.minute.toString().padLeft(2, '0')}',
                        style: const TextStyle(
                          fontSize: 10,
                          color: AppColors.muted,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
        Padding(
          padding: const EdgeInsets.all(8),
          child: Row(
            children: [
              IconButton(
                tooltip:
                    raisedHands.contains(widget.room.localParticipant?.identity)
                    ? 'Lower hand'
                    : 'Raise hand',
                onPressed: widget.role == 'teacher' ? null : toggleHand,
                icon: Icon(
                  raisedHands.contains(widget.room.localParticipant?.identity)
                      ? Icons.front_hand
                      : Icons.front_hand_outlined,
                ),
              ),
              Expanded(
                child: TextField(
                  controller: messageController,
                  decoration: const InputDecoration(
                    hintText: 'Message',
                    isDense: true,
                  ),
                  onSubmitted: (_) => sendMessage(),
                ),
              ),
              IconButton(
                onPressed: sending ? null : sendMessage,
                icon: const Icon(Icons.send),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
