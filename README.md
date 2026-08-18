# pro-verstka

Плагин Claude Code с методологией вёрстки макетов.

## Состав

| Скилл | Зачем |
|---|---|
| `/pro-verstka:verstka` | методология: слои, нейминг, токены, адаптив, принципы вёрстки, каталог паттернов компонентов |
| `/pro-verstka:init` | настройка проекта: опрос по техчасти, расчёт брейкпоинтов из размеров макетов, конфиг в CLAUDE.md |
| `/pro-verstka:audit` | проверка проекта на соответствие правилам: статические проверки + разбор находок |

Скиллы срабатывают и сами — по задачам вида «сверстай секцию», «настрой вёрстку в проекте», «проверь вёрстку».

## Установка

```bash
/plugin marketplace add pro-verstka/pro-verstka-skills
```

```bash
/plugin install pro-verstka@pro-verstka
```

Обе команды выполняются в интерактивном терминале `claude`. Обновление до свежей версии — `/plugin update pro-verstka@pro-verstka`.

Для локальной разработки маркетплейс подключается путём к клону:

```bash
/plugin marketplace add ~/Projects/pro-verstka
```

## Кратко о методологии

- Слои: страница → каркас → секции-виджеты → компоненты → фундамент.
- BEM с одинарным подчёркиванием: `block__element`, `block_modifier` (без `--`).
- Классы отвечают за вид, поведение — только на data-атрибутах, состояния — `data-state`.
- Все значения дизайна — CSS custom properties; отступы строго `--spacing-*`.
- Desktop-first, брейкпоинты из базовых размеров макетов, флюидный rem: `1rem = 10px` на ширине макета.
- Pixel perfect обязателен; тонкие линии — в px.

## Разработка

Структура репозитория:

```
.claude-plugin/marketplace.json      манифест маркетплейса
plugins/pro-verstka/
  .claude-plugin/plugin.json         манифест плагина
  skills/verstka/                    методология + references/
  skills/init/                       настройка проекта
  skills/audit/                      аудит + references/ + scripts/audit.sh
```

После правок скиллов подними `version` в `plugins/pro-verstka/.claude-plugin/plugin.json`, запушь изменения и обнови плагин: `/plugin update pro-verstka@pro-verstka`.
