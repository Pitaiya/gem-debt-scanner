# Handoff do gem-debt-scanner

## Escopo

Plugin de scanner de débitos técnicos para o `parrot`. Ele só **detecta**: devolve achados crus e não escreve no repositório do cliente. Serviço, `fingerprint`, criticidade e envelope são responsabilidade do `parrot`.

A gem foi o protótipo `ms-debt-scanner` (CLI e GitHub Action próprios, em Ruby). Foi refatorada para o desenho combinado: o CLI, a imagem e a Action pertencem ao `parrot`.

## Contrato com o parrot

- O arquivo `lib/parrot/scanners/debt.rb` define `Parrot::Scanners::Debt` com `ID = "debt"`, `API_VERSION = 1` (a versão da interface de plugin do `parrot` para a qual foi escrito) e `call(context)`. O `parrot` recusa o scanner se a versão não bater.
- `context` tem `root` (raiz do checkout Git), `files` (os arquivos rastreados que o `parrot` listou, cada um com `path` relativo e `real_path` absoluto), `config` (a seção `scanners.debt` ou `nil`) e `today` (UTC).
- `call` devolve uma lista de hashes com `check`, `severity`, `title`, `message`, `location`, `key` e, opcionalmente, `category` e `evidence`.
- **Sem dependência de código** do `parrot` na gem. O `parrot` só aparece no `Gemfile` de desenvolvimento, para o teste de contrato.
- Namespace `Parrot::Scanners::Debt`. Nunca `Gem::...`, que colide com o RubyGems.

## Decisões

- O scanner **não percorre o repositório**: lê só a lista de arquivos que o `parrot` entrega em `context.files`, que já é só de arquivos rastreados pelo Git, sem symlinks nem caminhos fora do checkout.
- Os checks são módulos com `ID` e `scan(files, today:)`. Para adicionar um, crie o módulo em `lib/parrot/scanners/debt/` e registre em `CHECKS`.
- O `key` de cada finding é estável e **não inclui o número da linha**.
- Sem configuração, todos os checks rodam.

## Pendências

- Checks do MVP ainda por fazer: dependências vulneráveis (OSV-Scanner na imagem do `parrot`), dependências defasadas (deps.dev, endpoint a confirmar), `TODO`/`FIXME` antigos pela idade no git e desvio do `service.yaml`.
- O catálogo da Station e o `parrot` precisam instalar esta gem na imagem (por tag do git).
- `kind: app` no `service.yaml` é a opção mais próxima do formato atual da Station. Não há um tipo para biblioteca.

## Onde começar

`lib/parrot/scanners/debt.rb` é o ponto de entrada e `lib/parrot/scanners/debt/` tem os checks. Os testes ficam em `test/`.
