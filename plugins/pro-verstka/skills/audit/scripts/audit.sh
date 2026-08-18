#!/usr/bin/env bash
# pro-verstka audit — статические проверки соответствия методологии вёрстки.
#
# Использование:
#   audit.sh [директория ...]      по умолчанию: src/ (или текущая, если src/ нет)
#   MAX_LINES=30 audit.sh          сколько совпадений печатать на проверку (по умолчанию 12)
#
# Скрипт ничего не меняет. Находки — кандидаты на разбор, а не приговор:
# часть из них легитимна (нестандартные значения из макета, вендорные стили, демо-код).

set -uo pipefail

MAX_LINES="${MAX_LINES:-12}"

if [ "$#" -gt 0 ]; then
	TARGETS=("$@")
elif [ -d src ]; then
	TARGETS=(src)
else
	TARGETS=(.)
fi

EXC=(--exclude-dir=node_modules --exclude-dir=.git --exclude-dir=build --exclude-dir=dist
	--exclude-dir=vendor --exclude-dir=vendors --exclude-dir=coverage --exclude-dir=.next
	--exclude-dir=.nuxt --exclude-dir=.output)

STYLES=(--include='*.scss' --include='*.sass' --include='*.css' --include='*.less')
MARKUP=(--include='*.html' --include='*.pug' --include='*.twig' --include='*.jsx' --include='*.tsx'
	--include='*.vue' --include='*.php' --include='*.hbs' --include='*.ejs')
SCRIPTS=(--include='*.js' --include='*.mjs' --include='*.ts' --include='*.jsx' --include='*.tsx' --include='*.vue')

STATE="$(mktemp)"
trap 'rm -f "$STATE"' EXIT

section() {
	printf '\n━━━ %s ━━━\n' "$1"
}

# report <id> <заголовок> <подсказка>   — читает найденное со stdin
report() {
	local id="$1" title="$2" hint="${3:-}"
	local out count
	out="$(cat)"

	if [ -z "$out" ]; then
		printf '  [%s] %s — чисто\n' "$id" "$title"
		return
	fi

	count="$(printf '%s\n' "$out" | grep -c '')"
	printf '%s %s\n' "$id" "$count" >>"$STATE"

	printf '\n  [%s] %s — найдено: %s\n' "$id" "$title" "$count"
	[ -n "$hint" ] && printf '       %s\n' "$hint"
	printf '%s\n' "$out" | head -n "$MAX_LINES" | sed 's/^/       /'
	[ "$count" -gt "$MAX_LINES" ] && printf '       … ещё %s\n' "$((count - MAX_LINES))"
	printf '\n'
}

printf 'pro-verstka audit\n'
printf 'Проверяются: %s\n' "${TARGETS[*]}"

section 'A. Нейминг'

grep -rnE '(^|[^-a-zA-Z0-9])&--|\.[a-z][a-zA-Z0-9-]*--[a-zA-Z0-9]' "${EXC[@]}" "${STYLES[@]}" "${TARGETS[@]}" 2>/dev/null |
	report A1 'BEM-модификаторы через «--» в стилях' 'Модификатор — одинарное подчёркивание: .block_modifier'

grep -rnE 'class=["'"'"'][^"'"'"']*[a-zA-Z0-9]--|\.[a-z][a-zA-Z0-9-]*--[a-z]' "${EXC[@]}" "${MARKUP[@]}" "${TARGETS[@]}" 2>/dev/null |
	report A2 'BEM-модификаторы через «--» в разметке' 'Модификатор — одинарное подчёркивание: block_modifier'

grep -rnE '[a-z0-9]__[a-zA-Z0-9-]+__' "${EXC[@]}" "${STYLES[@]}" "${MARKUP[@]}" "${TARGETS[@]}" 2>/dev/null |
	report A3 'Цепочки из двух «__»' 'У имени один уровень __; вложенный юнит выделяется в отдельный блок'

grep -rnE 'querySelector(All)?\(["'"'"'`]\.' "${EXC[@]}" "${SCRIPTS[@]}" "${TARGETS[@]}" 2>/dev/null |
	report A4 'JS ищет элементы по классам' 'Поведение — на data-атрибутах: querySelector("[data-component]")'

section 'B. Размеры и отступы'

grep -rnE '^[[:space:]]*(margin|padding|gap|row-gap|column-gap|inset|top|right|bottom|left)[a-z-]*:[^;]*[0-9]px' "${EXC[@]}" "${STYLES[@]}" "${TARGETS[@]}" 2>/dev/null |
	report B1 'Отступы в px' 'Отступы — токенами --spacing-*; px остаются только для тонких линий'

grep -rnE '^[[:space:]]*(margin|padding|gap|row-gap|column-gap|inset)[a-z-]*:[^;]*[0-9]rem' "${EXC[@]}" "${STYLES[@]}" "${TARGETS[@]}" 2>/dev/null |
	report B2 'Отступы литералом в rem' 'Кандидаты на --spacing-*; литерал допустим только для нестандартного значения из макета'

grep -rnE '^[[:space:]]*(border|border-(top|right|bottom|left)|border-width|outline)[a-z-]*:[^;]*[0-9]+rem' "${EXC[@]}" "${STYLES[@]}" "${TARGETS[@]}" 2>/dev/null |
	grep -vE 'border-radius' |
	report B3 'Толщина линий в rem' 'Тонкие линии — в px: border: 1px solid …'

grep -rnE '^[[:space:]]*font-size:[^;]*[0-9]px' "${EXC[@]}" "${STYLES[@]}" "${TARGETS[@]}" 2>/dev/null |
	report B4 'Кегль в px' 'Размеры — в rem (px из макета ÷ 10) или токенами типографики'

grep -rnE '#[0-9a-fA-F]{3}([0-9a-fA-F]{3})?\b' "${EXC[@]}" "${STYLES[@]}" "${TARGETS[@]}" 2>/dev/null |
	grep -vE '/(config|tokens|variables|settings)/|_(root|variables|tokens|colors|font)\.' |
	report B5 'Цвета хардкодом вне конфига' 'Цвета — токенами :root или локальными пропсами блока'

section 'C. Принципы CSS'

grep -rn '!important' "${EXC[@]}" "${STYLES[@]}" "${TARGETS[@]}" 2>/dev/null |
	report C1 '!important' 'Снижай специфичность вместо !important'

grep -rnE '[[:space:]]style=["'"'"']' "${EXC[@]}" "${MARKUP[@]}" "${TARGETS[@]}" 2>/dev/null |
	report C2 'Инлайн-стили в разметке' 'Оформление — в файле стилей; из JS — через data-атрибуты или custom properties'

grep -rnE 'z-index:[[:space:]]*[0-9]{3,}' "${EXC[@]}" "${STYLES[@]}" "${TARGETS[@]}" 2>/dev/null |
	report C3 'Большие z-index' 'Короткая осмысленная шкала (1–10 плюс уровень оверлеев)'

printf '  [C4] Условия медиазапросов — сверь с брейкпоинтами из конфига:\n'
MQ="$(grep -rhoE '@media[^{]{0,90}' "${EXC[@]}" "${STYLES[@]}" "${TARGETS[@]}" 2>/dev/null |
	sed 's/[[:space:]]\{1,\}/ /g; s/ $//' | sort -u)"
if [ -z "$MQ" ]; then
	printf '       медиазапросов не найдено\n'
else
	printf '%s\n' "$MQ" | head -n "$MAX_LINES" | sed 's/^/       /'
fi

section 'D. JavaScript'

grep -rnE 'export (default )?function init|export const init[A-Z]' "${EXC[@]}" "${SCRIPTS[@]}" "${TARGETS[@]}" 2>/dev/null |
	report D1 'Init-функции в модулях' 'Модуль компонента экспортирует только класс; инициализация — по месту использования'

grep -rnE '(const|let)[[:space:]]+[a-z][A-Za-z0-9]*[[:space:]]*=[[:space:]]*document\.(querySelector|getElementById|getElementsBy)' "${EXC[@]}" "${SCRIPTS[@]}" "${TARGETS[@]}" 2>/dev/null |
	report D2 'DOM-переменные без префикса $' 'Переменные с элементами — $root, $item, $items'

grep -rnE 'classList\.(add|remove|toggle)\(["'"'"'`][a-zA-Z]' "${EXC[@]}" "${SCRIPTS[@]}" "${TARGETS[@]}" 2>/dev/null |
	report D3 'Классы переключаются из JS' 'Состояние — data-state; классы допустимы для глобальных состояний (.-active) и при сборке разметки'

section 'E. Структура стилей'

e1_scan() {
	grep -rlE '^\.[a-zA-Z]' "${EXC[@]}" "${STYLES[@]}" "${TARGETS[@]}" 2>/dev/null | while IFS= read -r f; do
		case "$f" in
		*/config/* | */utils/* | */pages/* | *app.* | *main.*) continue ;;
		esac
		n="$(grep -cE '^\.[a-zA-Z][a-zA-Z0-9_-]*[^{]*\{' "$f")"
		if [ "${n:-0}" -gt 1 ]; then
			printf '%s: корневых блоков %s\n' "$f" "$n"
		fi
	done
}

e1_scan | report E1 'Несколько корневых блоков в файле стилей' 'Файл стилей = один блок; лишние блоки вынеси в свои файлы'

section 'Итог'

if [ -s "$STATE" ]; then
	TOTAL="$(awk '{s += $2} END {print s}' "$STATE")"
	IDS="$(awk '{printf "%s ", $1}' "$STATE")"
	printf '  Кандидатов на разбор: %s\n' "$TOTAL"
	printf '  Сработали проверки: %s\n' "$IDS"
else
	printf '  Автоматические проверки нарушений не нашли.\n'
fi
printf '  Дальше — ручные проверки из SKILL.md: адаптив, pixel perfect, ритм секций, переиспользование блоков.\n\n'
