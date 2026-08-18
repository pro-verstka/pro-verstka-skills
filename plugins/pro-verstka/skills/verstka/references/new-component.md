# Создание нового компонента

Правила и два разобранных примера: визуальный компонент и поведенческий. HTML в примерах — целевой DOM, переноси в синтаксис разметки проекта.

## Чек-лист файлов

| Что | Когда | Куда |
|---|---|---|
| Файл стилей `_<name>.scss` (один корневой блок) + регистрация в барреле сборки | всегда, если у компонента есть вид | `styles/components/` |
| Шаблон (mixin / макрос / partial по механизму проекта) | разметка повторяется или параметризуется | директория шаблонов проекта |
| JS-модуль `<name>.js`, класс PascalCase + инициализация по `[data-<name>]` | у компонента есть поведение | директория скриптов проекта |

Инициализация: компонент общий для страниц — в глобальной точке входа JS; страничный — в скрипте страницы.

## Правила

- Перед созданием проверь, нет ли в проекте такого же или похожего блока: совпадает — переиспользуй, похож — доработай модификатором, а не копируй в новый блок. Решение (как есть / модификатор / новый) обязательно согласуй с пользователем.
- Перед созданием собери все варианты компонента из макетов: модификаторы, состояния (hover, active, disabled, пустое/заполненное) и поведение на каждом разрешении. Компонент проектируется под все варианты сразу, а не под один десктопный.
- Что-то из этого не читается из макета — спроси у пользователя до создания, не додумывай: как компонент работает, что по клику и наведению, что при переполнении.
- Имя kebab-case; имя файла = имя блока = имя data-атрибута = PascalCase JS-класса (`share-menu` → `.share-menu`, `[data-share-menu]`, `ShareMenu`).
- Классы — вид, data-атрибуты — поведение; состояния поведения — `data-state`, состояния вида — `block_modifier`.
- Все значения — из токенов; отступы (`margin`, `padding`, `gap`, `top/right/bottom/left`, `inset`) — строго `--spacing-*`, исключение только для действительно нестандартных значений; корень без внешних margin; grid/flex и остальные принципы — по SKILL.md.
- Смысловой юнит внутри, обрастающий своими элементами, — отдельный блок.
- JS-модуль экспортирует **только класс** (и при необходимости константы); инициализация — по месту использования, init-функций в модуле нет.
- Переменные с DOM-элементами — с префиксом `$` (`$root`, `$item`, `$items`); без префикса остаются данные, состояния и опции.
- JS-класс документируй JSDoc-блоком с разметкой (`Markup:`) — контракт живёт рядом с кодом.

## Пример 1 — визуальный компонент `card`

Разметка:

```html
<article class="card card_featured">
  <div class="card__media">
    <img class="card__image" src="cover.jpg" width="640" height="400" alt="Обложка статьи" loading="lazy">
  </div>
  <div class="card__body">
    <h3 class="card__title">Заголовок карточки</h3>
    <p class="card__text">Короткое описание в две строки.</p>
    <a class="card__link" href="/article">Читать</a>
  </div>
</article>
```

`styles/components/_card.scss`:

```scss
@use '../mixins' as mixins;

.card {
	@include mixins.transition('border-color, box-shadow');

	& {
		display: flex;
		flex-direction: column;
		border: 1px solid var(--color-black); // тонкие линии — в px, не в rem
	}

	&__media {
		aspect-ratio: 16 / 10;
	}

	&__image {
		@include mixins.object-fit;
	}

	&__body {
		display: flex;
		flex: 1;
		flex-direction: column;
		gap: var(--spacing-12);
		padding: var(--spacing-20);
	}

	&__title {
		font-size: var(--header-text-font-size-4);
		line-height: var(--header-text-line-height-4);
	}

	&__text {
		@include mixins.line-clamp(2);
	}

	&__link {
		margin-top: auto; // прижат к низу карточки
		color: var(--color-accent);
	}

	&_featured {
		border-color: var(--color-accent);
	}

	@include mixins.device-pointer {
		&:hover {
			box-shadow: 0 0.4rem 2rem rgb(0 0 0 / 10%);
		}
	}
}
```

Регистрация: строка `@use 'components/card';` в баррель сборки.

Сетка карточек живёт у родителя (в секции), не в карточке:

```scss
.articles {
	&__grid {
		display: grid;
		gap: var(--spacing-24);
		grid-template-columns: repeat(auto-fill, minmax(32rem, 1fr));
	}
}
```

## Пример 2 — поведенческий компонент `share`

Раскрывающийся блок кнопок «поделиться». Поведение целиком на data-атрибутах, вид — классами по месту.

Разметка:

```html
<div class="share" data-share data-state="closed">
  <button class="share__toggle" type="button" data-share-toggle>Поделиться</button>
  <ul class="share__list" data-share-list>
    <li><a class="share__link" href="…">Telegram</a></li>
    <li><a class="share__link" href="…">VK</a></li>
  </ul>
</div>
```

Стилизация состояния — атрибутным селектором:

```scss
.share {
	position: relative;

	&__list {
		position: absolute; // оверлей поверх relative-родителя — допустимое применение absolute
		inset: 100% 0 auto auto;
		display: none;
	}

	&[data-state='opened'] &__list {
		display: block;
	}
}
```

`scripts/components/share.js` — канонический скелет класса:

```js
const STATE = {
	OPENED: 'opened',
	CLOSED: 'closed',
}

const EVENT = {
	TOGGLE: 'mk:share:toggle', // префикс — единый префикс событий проекта
}

/**
 * Раскрывающийся блок «поделиться».
 *
 * Markup:
 * <div data-share data-state="closed">
 *   <button data-share-toggle type="button">Поделиться</button>
 *   <ul data-share-list>…</ul>
 * </div>
 *
 * Emits `mk:share:toggle`.
 *
 * @example
 * document.querySelectorAll('[data-share]').forEach($el => new Share($el))
 */
export class Share {
	constructor($el, options = {}) {
		if (!$el) {
			return
		}

		this.$root = $el

		this.options = {
			selectors: {
				toggle: '[data-share-toggle]',
				list: '[data-share-list]',
			},
		}

		if (typeof options === 'object') {
			this.options = {
				...this.options,
				...options,
				selectors: {
					...this.options.selectors,
					...(options.selectors || {}),
				},
			}
		}

		this.selectors = this.options.selectors

		this.#init()
	}

	#init() {
		this.#setupInitialState()
		this.#setupListeners()
	}

	get $toggle() {
		return this.$root.querySelector(this.selectors.toggle)
	}

	#setupInitialState() {
		const isValidState = Object.values(STATE).includes(this.$root.dataset.state)

		if (!isValidState) {
			this.$root.dataset.state = STATE.CLOSED
		}
	}

	#setupListeners() {
		this.$toggle?.addEventListener('click', () => this.toggle())
	}

	toggle() {
		const state = this.$root.dataset.state === STATE.OPENED ? STATE.CLOSED : STATE.OPENED
		this.$root.dataset.state = state

		this.$root.dispatchEvent(
			new CustomEvent(EVENT.TOGGLE, {
				bubbles: true,
				detail: { root: this.$root, state },
			}),
		)
	}
}
```

Опорные точки скелета:

1. Константы `STATE` / `EVENT` — сверху модуля, значения `data-state` и имена событий в одном месте.
2. JSDoc с `Markup:` — контракт разметки живёт в коде.
3. `constructor($el, options = {})` с ранним выходом без элемента; селекторы детей — в переопределяемом `options.selectors`.
4. Приватный `#init()`: нормализация начального состояния → слушатели.
5. Состояние — только `dataset.state`; классы компонент не переключает.
6. Событие пузырит с корня с деталями в `detail`.

Инициализация в точке входа JS:

```js
import { Share } from './components/share'

for (const $share of document.querySelectorAll('[data-share]')) {
	new Share($share)
}
```

Модуль компонента экспортирует **только класс** — инициализация живёт в точке входа или скрипте страницы, не в модуле:

```js
// НЕПРАВИЛЬНО: init-функция в модуле класса
export function initCounters(scope = document) {
	scope.querySelectorAll('[data-counter]').forEach(($root) => new Counter($root))
}
```
