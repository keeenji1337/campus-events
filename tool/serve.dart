import 'dart:io'; // файлы и сеть

const types = {                              // типы файлов для браузера
  'html': 'text/html; charset=utf-8',        // страница
  'js': 'text/javascript; charset=utf-8',    // код
  'mjs': 'text/javascript; charset=utf-8',   // код модулей
  'json': 'application/json; charset=utf-8', // данные
  'wasm': 'application/wasm',                // движок Flutter
  'png': 'image/png',                        // картинки
  'ttf': 'font/ttf',                         // шрифты
  'otf': 'font/otf',                         // шрифты
};                                           // конец блока

Future<void> main(List<String> args) async {                                     // запуск сервера
  final port = args.isEmpty ? 5000 : int.parse(args[0]);                         // номер порта
  final root = Directory(args.length > 1 ? args[1] : 'build/web').absolute.path; // папка сборки
  final server = await HttpServer.bind(InternetAddress.loopbackIPv4, port);      // только этот компьютер
  server.autoCompress = true;                                                    // сжимаем, грузится быстрее
  stdout.writeln('Campus Events: http://localhost:$port');                       // адрес для браузера
  await for (final request in server) {                                          // каждый запрос
    await answer(request, root);                                                 // отвечаем файлом
  }                                                                              // конец цикла
}                                                                                // конец main

Future<void> answer(HttpRequest request, String root) async {                  // ответ на один запрос
  final path = Uri.decodeComponent(request.uri.path);                          // какой файл просят
  final safe = !path.contains('..');                                           // не выходим из папки
  var file = File('$root${path == '/' ? '/index.html' : path}');               // ищем файл
  if (!safe || !file.existsSync()) file = File('$root/index.html');            // нет файла — главная
  final type = types[file.path.split('.').last] ?? 'application/octet-stream'; // тип файла
  request.response.headers                                                     // заголовки ответа
    ..set('content-type', type)                                                // тип файла
    ..set('cache-control', 'no-cache');                                        // всегда свежая версия
  try {                                                                        // пробуем отправить
    await request.response.addStream(file.openRead());                         // отправляем файл
    await request.response.close();                                            // завершаем ответ
  } catch (_) {                                                                // браузер прервал загрузку
    stderr.writeln('Прервано: $path');                                         // сообщаем и продолжаем
  }                                                                            // конец обработки ошибки
}                                                                              // конец answer
