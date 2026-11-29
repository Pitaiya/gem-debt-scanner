# gem-debt-scanner

Scanner de débitos técnicos da Pitaiya. É uma gem Ruby carregada pelo [parrot](https://github.com/Pitaiya/parrot), que a descobre pelo arquivo `parrot/scanners/debt.rb`. A gem não depende do código do `parrot`. Veja o [handoff](handoff/README.md) para escopo e decisões e [docs/checks.md](docs/checks.md) para os checks.

## Pré-requisitos

Ruby 3.4 ou superior, Bundler e Git.

## Uso

O uso normal é pela imagem do `parrot`, que instala esta gem. Para rodar localmente com o `parrot` instalado no mesmo ambiente:

```sh
parrot scan /caminho/do/checkout --only debt
```

O diretório precisa ser a raiz de um checkout Git. Quem lista os arquivos é o `parrot`, só os rastreados; o scanner apenas os lê. A configuração fica na seção `scanners.debt` do `.parrot` (veja [docs/checks.md](docs/checks.md)).

## Verificação

```sh
bundle install
bundle exec rake test
bundle exec rubocop
```

O teste de contrato (`test/contract_test.rb`) roda o scanner pelo `parrot` baixado do GitHub, a única ocasião em que o `parrot` é usado.
