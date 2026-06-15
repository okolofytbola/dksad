import 'dart:isolate';

class ReportData {
  final int totalParticipants;
  final int totalEvents;
  final int totalRegistrations;
  final int totalResults;
  final int paidCount;
  final int pendingCount;
  final int finishedCount;
  final int dnfCount;
  final String? fastestTime;
  final double avgEntryFee;

  ReportData({
    required this.totalParticipants,
    required this.totalEvents,
    required this.totalRegistrations,
    required this.totalResults,
    required this.paidCount,
    required this.pendingCount,
    required this.finishedCount,
    required this.dnfCount,
    required this.fastestTime,
    required this.avgEntryFee,
  });
}

void _reportIsolate(List<Object?> args) {
  final sendPort = args[0] as SendPort;
  final participants = args[1] as List<Map<String, dynamic>>;
  final events = args[2] as List<Map<String, dynamic>>;
  final registrations = args[3] as List<Map<String, dynamic>>;
  final results = args[4] as List<Map<String, dynamic>>;

  final paidCount = registrations.where((r) => r['paymentStatus'] == 'paid').length;
  final pendingCount = registrations.where((r) => r['paymentStatus'] == 'pending').length;
  final finishedCount = results.where((r) => r['status'] == 'finished').length;
  final dnfCount = results.where((r) => r['status'] == 'dnf').length;

  int? fastestSeconds;
  for (final r in results) {
    final t = r['finishTimeSeconds'];
    if (t != null) {
      final secs = t is int ? t : int.tryParse(t.toString());
      if (secs != null) {
        if (fastestSeconds == null || secs < fastestSeconds) {
          fastestSeconds = secs;
        }
      }
    }
  }

  String? fastestFormatted;
  if (fastestSeconds != null) {
    final h = fastestSeconds ~/ 3600;
    final m = (fastestSeconds % 3600) ~/ 60;
    final s = fastestSeconds % 60;
    fastestFormatted =
        '${h.toString().padLeft(2, '0')}:${m.toString().padLeft(2, '0')}:${s.toString().padLeft(2, '0')}';
  }

  double totalFee = 0;
  for (final e in events) {
    final fee = e['entryFee'];
    if (fee != null) {
      totalFee += fee is num ? fee.toDouble() : double.tryParse(fee.toString()) ?? 0;
    }
  }
  final avgFee = events.isEmpty ? 0.0 : totalFee / events.length;

  sendPort.send(ReportData(
    totalParticipants: participants.length,
    totalEvents: events.length,
    totalRegistrations: registrations.length,
    totalResults: results.length,
    paidCount: paidCount,
    pendingCount: pendingCount,
    finishedCount: finishedCount,
    dnfCount: dnfCount,
    fastestTime: fastestFormatted,
    avgEntryFee: avgFee,
  ));
}

Future<ReportData> generateReport({
  required List<Map<String, dynamic>> participants,
  required List<Map<String, dynamic>> events,
  required List<Map<String, dynamic>> registrations,
  required List<Map<String, dynamic>> results,
}) async {
  final receivePort = ReceivePort();
  await Isolate.spawn(
    _reportIsolate,
    [receivePort.sendPort, participants, events, registrations, results],
  );
  final data = await receivePort.first as ReportData;
  receivePort.close();
  return data;
}
