
class StartEgressResponse {
  final bool success;
  final String message;
  final String? egressId;
  final String? roomName;
  final String? status;
  final String? recordingPath;
  final String? hlsLiveUrl;
  final String? hlsArchiveUrl;
  final String? mp4Url;
  final String? recordingStatus;
  final int? recordingId;
  final String? livekitError;
  final int? httpCode;
  final Map<String, dynamic>? livekitResponse;

  StartEgressResponse({
    required this.success,
    required this.message,
    this.egressId,
    this.roomName,
    this.status,
    this.recordingPath,
    this.hlsLiveUrl,
    this.hlsArchiveUrl,
    this.mp4Url,
    this.recordingStatus,
    this.recordingId,
    this.livekitError,
    this.httpCode,
    this.livekitResponse,
  });

  factory StartEgressResponse.fromJson(
      Map<String, dynamic> json,
      ) {
    return StartEgressResponse(
      success: json['success'] == true,
      message: json['message']?.toString() ?? '',
      egressId: json['egress_id']?.toString(),
      roomName: json['room_name']?.toString(),
      status: json['status']?.toString(),
      recordingPath: json['recording_path']?.toString(),
      hlsLiveUrl: json['hls_live_url']?.toString(),
      hlsArchiveUrl: json['hls_archive_url']?.toString(),
      mp4Url: json['mp4_url']?.toString(),
      recordingStatus: (json['recording_status'] ?? json['status'])?.toString(),
      recordingId: int.tryParse(json['recording_id']?.toString() ?? ''),
      livekitError: json['livekit_error']?.toString(),
      httpCode: int.tryParse(
        json['http_code']?.toString() ?? '',
      ),
      livekitResponse:
      json['livekit_response'] is Map<String, dynamic>
          ? json['livekit_response']
          : null,
    );
  }
}
