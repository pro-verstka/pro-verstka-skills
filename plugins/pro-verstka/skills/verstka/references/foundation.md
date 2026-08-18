# Фундамент стилей

Шаблоны для развёртывания основы стилей в проекте: токены, брейкпоинты, утилиты, миксины. Код — SCSS; для чистого CSS в конце каждого раздела указано, что меняется. Значения границ и макетов бери из конфига проекта (`## Вёрстка (pro-verstka)` в CLAUDE.md).

## Порядок сборки

Баррель глобальной сборки подключает слои в порядке зависимости:

```scss
/* app.scss */
@use 'mixins';       // брейкпоинты и хелперы — нужны всем ниже
@use 'config';       // :root-токены, reset, шрифты
@use 'utils';        // container, grid
@use 'components/button';
@use 'components/field';
// … по файлу на компонент, по алфавиту
@use 'widgets/header';
@use 'widgets/footer';
```

Стили страниц — отдельные entry (`styles/pages/<page>.scss`), подключаются только на своей странице и в баррель не входят.

Чистый CSS: тот же порядок через `@import` или `@layer config, utils, components, widgets;`.

## Токены (`config/_root.scss`)

```scss
:root {
	// base
	--base-font-family: system-ui;
	--base-text-color: #333;
	--base-text-line-height: 1.4;
	--base-font-size: 62.5%; // = 10px при браузерных 16px, уважает пользовательский масштаб

	// grid
	--container-max-width: 120rem;
	--container-gap: 4rem;

	// typography
	--header-text-font-family: system-ui;
	--header-text-color: inherit;

	--header-text-font-size-1: 5rem;
	--header-text-font-size-2: 3rem;
	--header-text-font-size-3: 2.8rem;
	--header-text-font-size-4: 2.4rem;
	--header-text-font-size-5: 2.2rem;
	--header-text-font-size-6: 2rem;

	--header-text-line-height-1: 1.2; // …и так для уровней 2–6
	--header-text-font-weight-1: 400;
	--header-text-bottom-offset-1: 2rem;

	--content-text-font-size: 1.8rem;
	--content-text-bottom-offset: 1rem;
	--content-text-bottom-offset-header: 3rem;

	// colors
	--color-white: #fff;
	--color-black: #000;
	--color-accent: #000;

	// transitions
	--transition-duration: 250ms;
	--transition-timing-function: cubic-bezier(0.16, 1, 0.3, 1);

	// spacing: шкала 4px-шагом, 0.4rem … 20rem
	@for $i from 1 through 50 {
		--spacing-#{$i * 4}: #{$i * 0.4}rem;
	}
}
```

Значения типографики и цветов замени на значения из макета. Уровни заголовков 2–6 разворачивай так же, как уровень 1.

Чистый CSS: шкалу отступов разверни явно (`--spacing-4: 0.4rem; --spacing-8: 0.8rem; …`) до нужного максимума.

## Брейкпоинты (`mixins/_breakpoints.scss`)

Генерация из конфига проекта, пример для макетов 1920/1440/768/360 с границами 700/1100/1600:

```scss
$mobile: 700px; // target 360
$tablet: 1100px; // target 768
$laptop: 1600px; // target 1440
$desktop: 1920px; // target 1920

@mixin bp-mobile-only() {
	@media (max-width: $mobile) {
		@content;
	}
}

@mixin bp-tablet-only() {
	@media (min-width: $mobile + 0.1px) and (max-width: $tablet) {
		@content;
	}
}

@mixin bp-tablet-up() {
	@media (min-width: $mobile + 0.1px) {
		@content;
	}
}

@mixin bp-tablet-down() {
	@media (max-width: $tablet) {
		@content;
	}
}

@mixin bp-laptop-only() {
	@media (min-width: $tablet + 0.1px) and (max-width: $laptop) {
		@content;
	}
}

@mixin bp-laptop-up() {
	@media (min-width: $tablet + 0.1px) {
		@content;
	}
}

@mixin bp-laptop-down() {
	@media (max-width: $laptop) {
		@content;
	}
}

@mixin bp-desktop-only() {
	@media (min-width: $laptop + 0.1px) and (max-width: $desktop) {
		@content;
	}
}

@mixin bp-desktop-up() {
	@media (min-width: $laptop + 0.1px) {
		@content;
	}
}
```

Правило генерации для любого набора: каждому диапазону — `-only` (между границами), `-up` (от нижней границы), `-down` (до верхней границы); нижний диапазон — только `-only` через `max-width`; верхний `-only` ограничен шириной самого крупного макета.

### Флюидный `--base-font-size`

В конец `:root` (после токенов) — переопределения по диапазонам, формула `calc(100vw / (ширина_макета / 10))`:

```scss
:root {
	// …токены…

	// target 1920
	@include mixins.bp-desktop-only {
		--base-font-size: calc(100vw / 192);
	}

	// target 1440
	@include mixins.bp-laptop-only {
		--base-font-size: calc(100vw / 144);
	}

	// target 768
	@include mixins.bp-tablet-only {
		--base-font-size: calc(100vw / 76.8);
	}

	// target 360
	@include mixins.bp-mobile-only {
		--base-font-size: calc(100vw / 36);
	}
}
```

Делитель = ширина макета ÷ 10: на ширине макета `calc` даёт ровно 10px. Переопределения только в `-only`-диапазонах: выше самого крупного макета действует базовый `--base-font-size: 62.5%` (10px), и рост останавливается.

### Вариант с двумя макетами (1440 / 375)

Одна граница 700: `bp-mobile-only` = `(max-width: 700px)`, `bp-desktop-only` = `(min-width: 700.1px) and (max-width: 1440px)`, `bp-desktop-up` = `(min-width: 700.1px)`. Переопределения: desktop → `calc(100vw / 144)` (target 1440), mobile → `calc(100vw / 37.5)` (target 375).

### Чистый CSS

Те же диапазоны прямыми запросами:

```css
/* target 768 */
@media (min-width: 700.1px) and (max-width: 1100px) {
	:root {
		--base-font-size: calc(100vw / 76.8);
	}
}
```

При PostCSS с `custom-media` — `@custom-media --bp-mobile-only (max-width: 700px);` и т.д.

## База (`config/_reset.scss` — ключевое)

```scss
* {
	box-sizing: border-box;
}

html {
	font-size: var(--base-font-size);
	scrollbar-gutter: stable;
}

html,
body {
	height: 100%;
}

body {
	min-width: 360px; // наименьший макет из конфига
	margin: 0;
	font-family: var(--base-font-family), system-ui;
	font-size: var(--content-text-font-size);
	line-height: var(--base-text-line-height);
	color: var(--base-text-color);
}
```

## Шрифты (`config/_font.scss`)

Файлы шрифтов — в проекте (например `fonts/`), формат `woff2` (+ `woff` для старых браузеров). Подключение — миксином `font-face()` из набора ниже, по вызову на начертание:

```scss
/*
 * 100 thin · 200 extra-light · 300 light · 400 normal · 500 medium
 * 600 semi-bold · 700 bold · 800 heavy · 900 black
 */

$fontName: 'ProjectSans';

@include font-face($fontName, 'ProjectSans-Regular', 400);
@include font-face($fontName, 'ProjectSans-Medium', 500);
@include font-face($fontName, 'ProjectSans-Bold', 700);
```

Variable-шрифт — один файл с диапазоном весов:

```scss
@font-face {
	font-display: swap;
	font-family: 'ProjectSans';
	font-style: normal;
	font-weight: 100 900;
	src: url('/fonts/ProjectSans-Variable.woff2') format('woff2-variations');
}
```

Кастомное семейство включается только после загрузки шрифтов — классом `.-fonts-ready` на `html`; до этого страница рендерится системным стеком из токенов:

```scss
.-fonts-ready {
	body {
		font-family: $fontName, var(--base-font-family);
	}

	h1,
	h2,
	h3,
	h4,
	h5,
	h6,
	.h1,
	.h2,
	.h3,
	.h4,
	.h5,
	.h6 {
		font-family: $fontName, var(--header-text-font-family);
	}
}
```

Механика класса — две части.

1. Инлайн-скрипт в `<head>`: повторный визит получает класс мгновенно, из `sessionStorage`; рядом — preload файлов первого экрана (обычно regular и bold):

```html
<link rel="preload" href="/fonts/ProjectSans-Regular.woff2" as="font" type="font/woff2" crossorigin>

<script>
	if (sessionStorage.fontsLoaded) {
		document.documentElement.classList.add('-fonts-ready')
	}
</script>
```

2. Запись флага в JS проекта — после фактической загрузки шрифтов:

```js
document.fonts.ready.then(() => {
	document.documentElement.classList.add('-fonts-ready')
	sessionStorage.fontsLoaded = true
})
```

Чистый CSS: `@font-face` разворачивается вручную (структура — как в variable-примере, с одним весом), в `.-fonts-ready` — явное имя семейства вместо `$fontName`.

## Утилиты (`utils/`)

```scss
.container {
	width: 100%;
	max-width: calc(var(--container-max-width) + var(--container-gap) * 2);
	padding-right: var(--container-gap);
	padding-left: var(--container-gap);
	margin-inline: auto;
}
```

Скелет страницы (sticky footer):

```scss
.wrapper {
	display: flex;
	height: 100%;
	flex-direction: column;
}

.main {
	width: 100%;
	flex: 1 0 auto;
}
```

Вертикальный ритм секций — по модели из конфига проекта.

Секции с фоном (расстояние принадлежит секции, фон закрывает отступ):

```scss
.section {
	padding-block: var(--spacing-80);
}
```

Секции без фона (расстояние одностороннее, не суммируется):

```scss
.section {
	padding-top: var(--spacing-80);

	// первая секция после шапки — свой отступ
	&:first-child {
		padding-top: var(--spacing-40);
	}

	// секция с фоном в односторонней модели
	&_filled {
		padding-block: var(--spacing-80);
		background: var(--color-surface);
	}
}
```

## Миксины-хелперы (`mixins/`)

Рекомендуемый набор; переноси в проект нужные.

```scss
@mixin transition($property: 'color, background-color, opacity, border-color') {
	& {
		transition-property: #{$property};
		transition-duration: var(--transition-duration);
		transition-timing-function: var(--transition-timing-function);
	}
}

@mixin object-fit($type: 'cover') {
	display: block;
	width: 100%;
	height: 100%;
	object-fit: #{$type};
}

@mixin line-clamp($number) {
	display: -webkit-box;
	overflow: hidden;
	-webkit-box-orient: vertical;
	-webkit-line-clamp: $number;
}

// visually-hidden: нативный input под кастомным контролом
@mixin hidden() {
	position: absolute;
	top: 0;
	left: 0;
	overflow: hidden;
	width: 0;
	height: 0;
	visibility: hidden;
}

// база псевдоэлемента
@mixin content() {
	position: absolute;
	display: block;
	content: '';
}

// обёртка раскладки: детям min-размеры против переполнения
@mixin grid($type: 'flex') {
	@if $type == 'flex' {
		display: flex;
		flex-wrap: wrap;
	}

	@if $type == 'grid' {
		display: grid;
	}

	& > * {
		min-width: 1px;
		min-height: 1px;
	}
}

// фиксированная ширина flex-ребёнка
@mixin flex-width($width) {
	@if $width == 'none' {
		max-width: none;
		flex: none;
	} @else {
		max-width: $width;
		flex: 0 0 $width;
	}
}

// подчёркивание ссылки: видимое, скрывается на hover / наоборот
@mixin link() {
	border-bottom: 1px solid currentcolor;

	&:hover {
		border-bottom-color: transparent;
	}
}

@mixin link-invert() {
	border-bottom: 1px solid transparent;

	&:hover {
		border-bottom-color: currentcolor;
	}
}

// тонкий стилизованный скроллбар
@mixin scroll() {
	&::-webkit-scrollbar {
		width: 0.4rem;
	}

	&::-webkit-scrollbar-track {
		background: transparent;
	}

	&::-webkit-scrollbar-thumb {
		border-radius: 0.8rem;
		border: 0.4rem solid transparent;
		background-clip: content-box;
		background-color: rgba(0, 0, 0, 0.5);
	}

	scrollbar-color: rgba(0, 0, 0, 0.5) transparent;
	scrollbar-width: thin;
}

@mixin scroll-hide() {
	-ms-overflow-style: none;
	scrollbar-width: none;

	&::-webkit-scrollbar {
		display: none;
		width: 0;
		height: 0;
	}
}

@mixin scroll-snap($direction: x) {
	overflow: auto;
	-webkit-overflow-scrolling: touch;
	scroll-snap-type: #{$direction} mandatory;

	> * {
		scroll-snap-align: start;
	}
}

// vh с фолбэком на --vh (JS пишет реальную высоту вьюпорта на мобильных)
@mixin vh-height($value: 100) {
	height: #{$value}vh;
	height: calc(var(--vh, 1vh) * #{$value});
}

// вывод блока за границы контейнера (на всю ширину гэпа)
@mixin wider() {
	padding-right: var(--container-gap);
	padding-left: var(--container-gap);
	margin-right: calc(var(--container-gap) * -1);
	margin-left: calc(var(--container-gap) * -1);
}

@mixin font-face($family, $filename: $family, $weight: normal, $style: normal) {
	@font-face {
		font-display: swap;
		font-family: '#{$family}';
		font-style: $style;
		font-weight: $weight;
		src: url('/fonts/#{$filename}.woff2') format('woff2'),
		url('/fonts/#{$filename}.woff') format('woff');
	}
}

// hover-эффекты только для мыши, тач-поведение — для тача
@mixin device-touch() {
	@media (any-pointer: coarse) {
		@content;
	}
}

@mixin device-pointer() {
	@media (any-pointer: fine) {
		@content;
	}
}

// px макета → vw от ширины макета (для значений, флюидных всегда)
@function vw($size, $width: 1920) {
	$vw: ($width * 0.01) * 1px;

	@return ($size / $vw) * 1vw;
}
```

Заголовки уровнями — миксины `h1`…`h6`, читающие токены (применяй и к тегам, и к классам):

```scss
@mixin h1 {
	font-family: var(--header-text-font-family), system-ui;
	font-size: var(--header-text-font-size-1);
	font-weight: var(--header-text-font-weight-1);
	line-height: var(--header-text-line-height-1);
}
// h2…h6 — аналогично со своим номером токена
```

## Паттерны

**`& { }` после миксина с вложенными правилами** — голые декларации после такого `@include` оборачивай:

```scss
.card {
	@include transition;

	& {
		display: flex;
		gap: var(--spacing-16);
	}
}
```

**Локальная палитра блока + тёмная тема** — блок объявляет свои пропсы, тема переопределяет только их:

```scss
.promo {
	--promo-bg: #f5f1ea;
	--promo-text: #1f1a13;

	background: var(--promo-bg);
	color: var(--promo-text);

	@media (prefers-color-scheme: dark) {
		--promo-bg: #14110c;
		--promo-text: #f4ede2;
	}
}
```

При теме-переключателе классом — селектор `.theme-dark .promo { … }` (или `:root[data-theme='dark']`) с теми же переопределениями пропсов.
