import 'package:path_provider/path_provider.dart';

// No banco eu guardo só o nome do arquivo da foto, porque o caminho
// completo da pasta do app pode mudar (principalmente no iOS).
class Arquivos {
  static String _pasta = '';

  static Future<void> iniciar() async {
    final dir = await getApplicationDocumentsDirectory();
    _pasta = dir.path;
  }

  static String caminhoCompleto(String nomeArquivo) {
    return '$_pasta/$nomeArquivo';
  }
}
