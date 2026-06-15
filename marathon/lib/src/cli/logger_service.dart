import 'dart:io';
import 'dart:isolate';

enum ActionType {
  start,
  add,
  delete,
  edit,
  search,
  list,
  stats,
  viewLogs,
  report,
  exit,
  error,
}

String _actionLabel(ActionType action) {
  switch (action) {
    case ActionType.start:
      return 'START';
    case ActionType.add:
      return 'ADD';
    case ActionType.delete:
      return 'DELETE';
    case ActionType.edit:
      return 'EDIT';
    case ActionType.search:
      return 'SEARCH';
    case ActionType.list:
      return 'LIST';
    case ActionType.stats:
      return 'STATS';
    case ActionType.viewLogs:
      return 'VIEW_LOGS';
    case ActionType.report:
      return 'REPORT';
    case ActionType.exit:
      return 'EXIT';
    case ActionType.error:
      return 'ERROR';
  }
}

void _isolateEntry(SendPort sendPort) {
  final receivePort = ReceivePort();
  sendPort.send(receivePort.sendPort);

  receivePort.listen((message) {
    if (message is String) {
      try {
        final file = File('logs.txt');
        file.writeAsStringSync('$message\n', mode: FileMode.append);
      } catch (e) {
        stdout.writeln('Предупреждение: не удалось записать лог — $e');
      }
    }
  });
}

class LoggerService {
  late final SendPort _sendPort;
  bool _ready = false;

  Future<void> init() async {
    final receivePort = ReceivePort();
    await Isolate.spawn(_isolateEntry, receivePort.sendPort);
    _sendPort = await receivePort.first as SendPort;
    _ready = true;
    log(ActionType.start, 'Приложение запущено');
  }

  void log(ActionType action, String message) {
    if (!_ready) return;
    final now = DateTime.now();
    final ts =
        '${now.year.toString().padLeft(4, '0')}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')} '
        '${now.hour.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')}:${now.second.toString().padLeft(2, '0')}';
    final line = '[$ts] [${_actionLabel(action)}] $message';
    try {
      _sendPort.send(line);
    } catch (e) {
      stdout.writeln('Предупреждение: не удалось отправить лог — $e');
    }
  }

  List<String> getLastLines(int n) {
    try {
      final file = File('logs.txt');
      if (!file.existsSync()) return [];
      final lines = file.readAsLinesSync();
      if (lines.length <= n) return lines;
      return lines.sublist(lines.length - n);
    } catch (e) {
      stdout.writeln('Предупреждение: не удалось прочитать логи — $e');
      return [];
    }
  }
}
