# Minha Biblioteca

Trabalho de Desenvolvimento para Dispositivos Móveis. O aplicativo permite
cadastrar livros, autores, categorias e editoras.

## Tecnologias

- Flutter para as telas
- Cubit para controlar o estado das telas
- SQLite para salvar dados no celular
- Supabase para guardar dados e capas na nuvem

## Como executar

Instale as dependências:

```bash
flutter pub get
```

Depois, escolha o dispositivo e execute:

```bash
flutter run
```

No Chrome, também é possível executar com `flutter run -d chrome`.

Para usar o Supabase, crie um projeto, execute o arquivo
`supabase_script.sql` no SQL Editor e informe a URL e a chave pública em
`lib/config/supabase_config.dart`. As permissões de câmera e internet já estão
nos arquivos do Android e do iOS.

## Como os dados são salvos

No Android e no iOS, os dados são salvos primeiro no SQLite. Quando o Supabase
está configurado e há conexão, o aplicativo tenta sincronizar as alterações.
As colunas `pendente` e `excluido` ajudam a controlar o que precisa ser enviado.

No navegador, as consultas e alterações são feitas diretamente no Supabase.
A versão web precisa de internet e ainda não possui uma cópia local dos dados.

## Pastas principais

- `lib/screens`: telas do aplicativo
- `lib/models`: classes que representam os dados
- `lib/repositories`: consultas e alterações nos dados
- `lib/cubits`: estados usados pelas telas
- `lib/database`: criação do banco SQLite
- `lib/services`: acesso ao Supabase e sincronização

## Limitações

- O aplicativo não tem login. As políticas do script permitem acesso público
  aos dados; por isso, use apenas dados de teste.
- A sincronização foi pensada para um único usuário e não resolve todos os
  conflitos de alterações feitas em aparelhos diferentes.
- O app gera IDs no celular. Ao reinstalar, sincronize antes de criar novos
  registros para reduzir a chance de repetir um ID.
- Não é possível excluir autor, categoria ou editora que tenha livros vinculados.
