# Checks do scanner de débitos

O scanner roda todos os checks quando não há configuração. Para escolher quais rodar, a seção `scanners.debt` do `.parrot` (ou do `service.yaml`) lista os tipos:

```yaml
scanners:
  debt:
    checks:
      - type: overdue-debt
      - type: missing-ci-workflow
```

Listar `debt:` sem `checks` habilita o scanner com todos os checks. Para não rodar o scanner de débitos, não o liste em `scanners` quando houver outros scanners configurados.

Uma lista vazia não roda nenhum check. Um tipo desconhecido ou uma lista mal formada gera um erro que lista os checks disponíveis.

## `overdue-debt`

Reporta comentários de linha inteira `TODO(debt: AAAA-MM-DD)` ou `FIXME(debt: AAAA-MM-DD)` cuja data é anterior a hoje (UTC). Reconhece os prefixos `//`, `#` e `--` nas extensões `.go`, `.java`, `.js`, `.jsx`, `.kt`, `.py`, `.rb`, `.rs`, `.sh`, `.sql`, `.ts`, `.tsx`, `.yaml` e `.yml`. Datas inválidas e anotações que vencem hoje ou depois são ignoradas.

- `severity`: `medium`.
- `key`: o texto do comentário. O finding não muda de identidade se o comentário mudar de linha.
- `evidence`: `due_on` e `annotation`.

## `missing-ci-workflow`

Reporta um repositório que não rastreia nenhum workflow do GitHub Actions (`.github/workflows/*.yml` ou `*.yaml`).

- `severity`: `medium`.
- `location`: `.github/workflows`, sem linha.
- `key`: `no-workflow`.

## Planejados

Dependências vulneráveis (OSV-Scanner), dependências defasadas (deps.dev, endpoint a confirmar), `TODO`/`FIXME` antigos pela idade no git e desvio do `service.yaml`.
