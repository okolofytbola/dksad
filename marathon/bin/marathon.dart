import 'package:marathon/marathon.dart';

Future<void> main(List<String> arguments) async {
  final logger = LoggerService();
  await logger.init();

  final db = MarathonDatabase.inApp();
  try {
    await runMenu(db, logger);
  } finally {
    db.close();
  }
}
