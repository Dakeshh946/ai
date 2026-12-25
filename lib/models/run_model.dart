import 'package:cloud_firestore/cloud_firestore.dart';

enum TimingMethod { manual, video }

class RunModel {
  final String id;
  final String uid;
  final String event;
  final int totalTimeMs;
  final int? split30mMs;
  final int? split60mMs;
  final TimingMethod timingMethod;
  final bool isOfficial;
  final String? videoStoragePath;
  final int? gapAt30mMs;
  final int? gapAt60mMs;
  final int? gapAtFinishMs;
  final DateTime recordedAt;
  final bool synced;
  final String deviceId;
  final DateTime? deletedAt;

  RunModel({
    required this.id,
    required this.uid,
    required this.event,
    required this.totalTimeMs,
    this.split30mMs,
    this.split60mMs,
    required this.timingMethod,
    required this.isOfficial,
    this.videoStoragePath,
    this.gapAt30mMs,
    this.gapAt60mMs,
    this.gapAtFinishMs,
    required this.recordedAt,
    this.synced = false,
    required this.deviceId,
    this.deletedAt,
  });

  /// A split is only set from a real mark on the video. Null means not marked.
  bool get hasSplit30m => split30mMs != null;
  bool get hasSplit60m => split60mMs != null;

  factory RunModel.fromDoc(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return RunModel(
      id: doc.id,
      uid: data['uid'] ?? '',
      event: data['event'] ?? '',
      totalTimeMs: data['totalTimeMs'] ?? 0,
      split30mMs: data['split30mMs'],
      split60mMs: data['split60mMs'],
      timingMethod: TimingMethod.values.firstWhere(
        (e) => e.toString() == 'TimingMethod.${data['timingMethod'] ?? 'manual'}',
        orElse: () => TimingMethod.manual,
      ),
      isOfficial: data['isOfficial'] ?? false,
      videoStoragePath: data['videoStoragePath'],
      gapAt30mMs: data['gapAt30mMs'],
      gapAt60mMs: data['gapAt60mMs'],
      gapAtFinishMs: data['gapAtFinishMs'],
      recordedAt: data['recordedAt'] != null
          ? (data['recordedAt'] as Timestamp).toDate()
          : DateTime.now(),
      synced: data['synced'] ?? false,
      deviceId: data['deviceId'] ?? '',
      deletedAt: data['deletedAt'] != null
          ? (data['deletedAt'] as Timestamp).toDate()
          : null,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'uid': uid,
      'event': event,
      'totalTimeMs': totalTimeMs,
      'split30mMs': split30mMs,
      'split60mMs': split60mMs,
      'timingMethod': timingMethod.toString().split('.').last,
      'isOfficial': isOfficial,
      'videoStoragePath': videoStoragePath,
      'gapAt30mMs': gapAt30mMs,
      'gapAt60mMs': gapAt60mMs,
      'gapAtFinishMs': gapAtFinishMs,
      'recordedAt': Timestamp.fromDate(recordedAt),
      'synced': synced,
      'deviceId': deviceId,
      'deletedAt': deletedAt != null ? Timestamp.fromDate(deletedAt!) : null,
    };
  }
}
