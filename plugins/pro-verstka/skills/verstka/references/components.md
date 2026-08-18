# Каталог паттернов компонентов

Готовая разметка типовых компонентов. HTML = целевой DOM — переноси в синтаксис разметки проекта (Pug, Twig, JSX), сохраняя структуру, классы и data-атрибуты.

Как читать entry:

- **Требует** — что нужно для работы: «—» (чистые HTML+CSS), «JS по контракту» (поведение описано в **Контракте** — в Moonkake-проектах реализация уже есть, в остальных напиши класс по контракту: модуль экспортирует только класс, инициализация по месту использования), либо vendor-библиотека.
- **Контракт** — data-атрибуты, состояния и поведение, которое обеспечивает JS. Стилизация состояний — атрибутными селекторами.
- ARIA-атрибуты в разметке — часть паттерна, сохраняй их.

Состав:

- Каркас: [скелет страницы](#скелет-страницы), [section](#section--секция), [bars](#bars--бургер)
- Базовые: [button](#button--кнопка), [icon](#icon--иконка-из-svg-спрайта), [image](#image--адаптивная-картинка)
- Формы: [form](#form--форма), [field](#field--текстовое-поле), [field-file](#field-file--поле-файла), [checkbox / radio](#checkbox--radio), [select](#select--кастомный-селект), [counter](#counter--числовой-счётчик), [calendar](#calendar--выбор-даты), [autocomplete](#autocomplete--автодополнение)
- Интерактив: [tabs](#tabs--табы), [accordion](#accordion--аккордеон), [spoiler](#spoiler--спойлер), [toggler](#toggler--переключатель-по-id), [drawer](#drawer--выезжающая-панель), [modal](#modal--модальное-окно), [tooltip](#tooltip--подсказка), [scroll-to](#scroll-to--плавный-скролл-к-якорю), [fullheight](#fullheight--высота-вьюпорта), [scroll-animation](#scroll-animation--появление-при-скролле), [loader](#loader--прелоадер-страницы), [drag-scroll](#drag-scroll--скролл-перетаскиванием), [cursor](#cursor--кастомный-курсор)
- Медиа: [video](#video--ленивый-embed), [player](#player--кастомный-видеоплеер), [gallery](#gallery--лайтбокс), [slider](#slider--слайдер)
- Навигация: [breadcrumbs](#breadcrumbs--хлебные-крошки), [pagination](#pagination--пагинация)

---

## Скелет страницы

**Когда:** каркас любой страницы.
**Требует:** —.

```html
<body>
  <div class="wrapper">
    <header class="header">
      <div class="container header__container">…</div>
    </header>

    <main class="main">
      <!-- секции страницы -->
    </main>

    <footer class="footer">
      <div class="container footer__container">…</div>
    </footer>
  </div>

  <!-- оверлеи: модалки, drawer, кастомный курсор — вне .wrapper -->
</body>
```

**Ключевое:** `.wrapper` — flex-колонка на всю высоту, `.main` — `flex: 1 0 auto` (sticky footer, стили в foundation.md). Каждый крупный блок берёт `.container` вместе со своим элементом (`header__container`).

## section — секция

**Когда:** любой крупный блок страницы.
**Требует:** —.

```html
<!-- вариант 1: модификатор секции -->
<section class="section section_benefits">
  <div class="container section__container">
    <h2>Заголовок</h2>
    <div class="benefits-grid">…</div>
  </div>
</section>

<!-- вариант 2: свой блок на секции -->
<section class="section benefits">
  <div class="container benefits__container">…</div>
</section>
```

**Ключевое:** `.section` задаёт вертикальный ритм по модели проекта (двусторонний `padding-block` у секций с фоном, односторонний `padding-top` между секциями без фона); содержимое — отдельные блоки внутри контейнера, не элементы секции. Оверлеи секции (её модалки, drawer) — сиблинги контейнера в конце секции либо в конце body.

## bars — бургер

**Когда:** кнопка мобильного меню.
**Требует:** — (переключение `.-active` вешает JS проекта, например через toggler).

```html
<button class="bars" type="button" aria-label="Открыть меню">
  <span></span>
</button>
```

**Ключевое:** три полоски — `::before`, `span`, `::after`; активное состояние `.-active` превращает их в крест (стили в Moonkake: `_bars.scss`).

## button — кнопка

**Когда:** действия и ссылки-кнопки.
**Требует:** —.

```html
<button class="button" type="submit">Отправить</button>
<a class="button" href="/catalog">В каталог</a>
```

**Ключевое:** `button` — действие, `a` — переход; вид один. Модификаторы — `button_small`, `button_ghost` и т.п.

## icon — иконка из SVG-спрайта

**Когда:** любая иконка интерфейса.
**Требует:** SVG-спрайт проекта (файл с `<symbol id="…">`).

```html
<svg class="icon icon_facebook" viewBox="0 0 6 14" aria-hidden="true">
  <use xlink:href="/path/to/icons.svg#facebook"></use>
</svg>
```

**Ключевое:** класс `icon icon_<имя>`; `viewBox` — реальные пропорции символа; путь к спрайту — по конвенции проекта. Цвет — через `fill: currentcolor` в символе.

## image — адаптивная картинка

**Когда:** контентные изображения.
**Требует:** —.

```html
<picture>
  <source srcset="image@1x.webp 1x, image@2x.webp 2x" type="image/webp">
  <source srcset="image-mobile@1x.jpg 1x, image-mobile@2x.jpg 2x" media="(max-width: 700px)">
  <img src="image.jpg" srcset="image@1x.jpg 1x, image@2x.jpg 2x" width="800" height="500" alt="Описание" loading="lazy">
</picture>
```

**Ключевое:** всегда `width`/`height` (резерв места), `alt`, `loading="lazy"` вне первого экрана. Внутри блока картинка растягивается `object-fit: cover` от контейнера с `aspect-ratio`.

---

## form — форма

**Когда:** любая форма.
**Требует:** JS по контракту (валидация + маска телефона).

```html
<form class="form" id="feedback_form" action="/api/feedback" method="post" novalidate>
  <div class="form__fieldset">
    <div class="form__group">
      <div class="form__item">
        <!-- поле на всю ширину -->
      </div>
    </div>
    <div class="form__group form__group_row">
      <div class="form__item"><!-- поле в ряд --></div>
      <div class="form__item"><!-- поле в ряд --></div>
    </div>
  </div>

  <div class="form__fieldset">
    <div class="form__group">
      <div class="form__item">
        <button class="button" type="submit">Отправить</button>
      </div>
    </div>
  </div>
</form>
```

**Контракт:** фиксированная вложенность `form > __fieldset > __group[__group_row] > __item > поле`; `novalidate` — валидацию ведёт JS по `[data-field]` (см. field); `input[type="tel"]` получает маску телефона автоматически.

## field — текстовое поле

**Когда:** input и textarea в формах.
**Требует:** JS по контракту.

```html
<div class="field field_appearance_light" data-field>
  <input class="field__input" data-field-input type="text" placeholder="Имя" name="name" value="">
</div>

<div class="field field_appearance_light" data-field>
  <textarea class="field__input" data-field-input placeholder="Сообщение" name="message" rows="3"></textarea>
</div>
```

**Контракт:** корень `data-field`, контрол `data-field-input`. JS пишет на корень `data-type`, `data-state="focus|touched|empty"`, `data-disabled`, `data-readonly`, `data-required` и `data-validation-state="default|error|success"` — стилизуй ошибки селектором `[data-field][data-validation-state='error'] .field__input`.

## field-file — поле файла

**Когда:** загрузка файлов.
**Требует:** JS по контракту.

```html
<label class="field-file" data-file>
  <input type="file" name="attachment" data-file-input>
  <span class="field-file__placeholder">Выберите файл</span>
  <span class="field-file__value" data-file-value></span>
</label>
```

**Контракт:** JS выводит имена выбранных файлов в `[data-file-value]` и пишет на корень `data-state="empty|filled"`, `data-drag-state="idle|over"` (drag-and-drop включён по умолчанию). Нативный input прячется визуально (`hidden()`), не `display: none`.

## checkbox / radio

**Когда:** чекбоксы и радиокнопки.
**Требует:** —.

```html
<label class="checkbox">
  <input type="checkbox" name="agree">
  <span>Согласен с условиями</span>
</label>

<label class="radio">
  <input type="radio" name="delivery" value="courier">
  <span>Курьером</span>
</label>
```

**Ключевое:** нативный input внутри label прячется визуально, кастомный вид рисует `span` через `::before`/`::after`; состояния — селекторами `input:checked + span`, `input:disabled + span`.

## select — кастомный селект

**Когда:** выпадающий список с кастомным видом.
**Требует:** JS по контракту.

```html
<!-- нативный (мобильные, простые случаи) -->
<select class="select" name="sort">
  <option value="new">Сначала новые</option>
</select>

<!-- кастомный: JS строит UI поверх нативного -->
<div class="select">
  <select name="country" data-placeholder="Выберите страну…">
    <option value=""></option>
    <option value="ru">Россия</option>
    <option value="kz">Казахстан</option>
  </select>
</div>
```

**Контракт:** JS строит `select__label`, `select__value`, `select__placeholder` (из `data-placeholder`), `select__dropdown` с `select__option` и синхронизирует выбор с нативным `<select>`. Состояния — классами: `select_initialized`, `select_opened`, `select_touched`, `select_disabled`; опции — `select__option_selected|_disabled|_hidden`. Единственный компонент методологии с состояниями на классах — исторический контракт.

## counter — числовой счётчик

**Когда:** количество товара и любые ± поля.
**Требует:** JS по контракту.

```html
<div data-counter>
  <button type="button" data-counter-minus aria-label="Уменьшить">−</button>
  <input type="text" data-counter-input value="1" data-min="1" data-max="10">
  <button type="button" data-counter-plus aria-label="Увеличить">+</button>
</div>
```

**Контракт:** пределы — `data-min`/`data-max`; опционально `data-prefix`/`data-postfix` (текст вокруг числа в поле). JS пишет `data-state="min|max|normal|empty"` на корень — дизейбли кнопки по нему.

## calendar — выбор даты

**Когда:** поля с датой.
**Требует:** vendor flatpickr + JS-обёртка.

```html
<input class="field__input" type="text" name="date" data-calendar placeholder="дд.мм.гггг">
```

**Контракт:** инициализация по `[data-calendar]`; формат и локаль задаются в JS-обёртке, не в разметке.

## autocomplete — автодополнение

**Когда:** поиск с подсказками.
**Требует:** JS по контракту (+ функция запроса данных).

```html
<div class="autocomplete" data-autocomplete>
  <input class="autocomplete__input" type="text" name="city" placeholder="Поиск…">
</div>
```

**Контракт:** JS дебаунсит ввод, зовёт `fetch`-функцию (передаётся опцией при инициализации), рисует список подсказок внутри корня; ставит `data-state="idle|loading"`; выбор эмитит `<префикс>:autocomplete:select` с корня.

---

## tabs — табы

**Когда:** переключаемые панели контента.
**Требует:** JS по контракту.

```html
<div data-tabs>
  <div data-tabs-header>
    <div data-tabs-item data-state="opened" data-hash="specs">
      <button type="button" data-tabs-handler>Характеристики</button>
    </div>
    <div data-tabs-item data-state="closed" data-hash="reviews">
      <button type="button" data-tabs-handler>Отзывы</button>
    </div>
  </div>
  <div data-tabs-body>
    <div data-tabs-item data-state="opened">Панель характеристик</div>
    <div data-tabs-item data-state="closed">Панель отзывов</div>
  </div>
</div>
```

**Контракт:** элементы `header` и `body` синхронизируются по индексу; `data-state="opened|closed"` пишет JS (в разметке — начальное); `data-hash` — опциональная навигация хэшем URL. Показ панелей — `[data-tabs-body] [data-tabs-item][data-state='opened'] { display: block }`. Смена таба эмитит `<префикс>:tabs:change`.

## accordion — аккордеон

**Когда:** раскрывающиеся списки (FAQ).
**Требует:** JS по контракту.

```html
<div data-accordion>
  <div data-accordion-item data-state="opened">
    <button type="button" data-accordion-handler>Вопрос 1</button>
    <div data-accordion-body>Ответ 1</div>
  </div>
  <div data-accordion-item>
    <button type="button" data-accordion-handler>Вопрос 2</button>
    <div data-accordion-body>Ответ 2</div>
  </div>
</div>
```

**Контракт:** состояния элементов независимы (открытых может быть несколько); клик по `handler` переключает `data-state="opened|closed"` своего `item`; без начального `data-state` элемент закрыт. Переключение эмитит `<префикс>:accordion:toggle`.

## spoiler — спойлер

**Когда:** длинный текст, свёрнутый до превью.
**Требует:** JS по контракту.

```html
<div data-spoiler>
  <div data-spoiler-body>
    <p>Длинный текст…</p>
  </div>
</div>
```

**Контракт:** JS сворачивает `body`, добавляет кнопку-переключатель и пишет на корень `data-state="opened|closed"`, `data-mode="text|html"`, `data-initialized`. Подписи кнопки задаются опцией при инициализации.

## toggler — переключатель по id

**Когда:** показать/скрыть произвольный блок (меню, панель поиска).
**Требует:** JS по контракту.

```html
<button type="button" data-toggler="menu">Меню</button>

<div id="menu" data-state="inactive">
  <p>Содержимое меню</p>
  <button type="button" data-toggler-close="menu">Закрыть</button>
</div>
```

**Контракт:** `data-toggler="<id>"` переключает блок с этим id: `data-state="active|inactive"`; открытие одного закрывает остальные тогглеры; `data-toggler-close="<id>"` закрывает. События `<префикс>:toggler:open|close|toggle`. Показ — `#menu[data-state='active'] { … }`.

## drawer — выезжающая панель

**Когда:** мобильное меню, фильтры, корзина.
**Требует:** JS по контракту.

```html
<button class="button" type="button" data-drawer-toggle>Открыть</button>

<div class="drawer" data-drawer>
  <button class="button" type="button" data-drawer-close>Закрыть</button>
  <!-- содержимое -->
</div>
```

**Контракт:** панель фиксирована на весь экран и спрятана трансформом (по умолчанию сверху: `transform: translateY(-100%)`); JS анимирует появление, пишет `data-state="opening|opened|closing|closed"`, блокирует скролл страницы, закрывает по Escape и клику по подложке. События `<префикс>:drawer:open|close`. Размещение — вне `.wrapper`.

## modal — модальное окно

**Когда:** попапы с контентом, видео по ссылке, лайтбокс одного изображения.
**Требует:** JS по контракту.
**Размещение:** вне `.wrapper` (конец body) или в конце секции.

```html
<!-- триггеры -->
<a class="button" href="#feedback_modal" data-modal>Обратная связь</a>
<a class="button" href="https://www.youtube.com/watch?v=XXXX" data-modal-video>Смотреть видео</a>
<a class="button" href="/photo-full.jpg" data-modal-image title="Подпись к фото">Фото</a>

<!-- окно -->
<div class="modal" id="feedback_modal" data-modal data-modal-type="default"
     data-state="closed" role="dialog" aria-modal="true" aria-hidden="true">
  <div class="modal__container">
    <button class="modal__close" type="button" data-modal-close>&times;</button>
    <h2>Заголовок</h2>
    <p>Содержимое.</p>
  </div>
</div>
```

**Контракт:** триггер `data-modal` открывает окно по `href="#id"`; `data-modal-video` (YouTube/Vimeo/Rutube по URL) и `data-modal-image` (`title` → подпись) рисуют свои окна сами — размечать их не нужно. JS ведёт `data-state="opening|opened|closing|closed"` и `aria-hidden`, блокирует скролл, закрывает по `data-modal-close`, Escape и клику по подложке. Вид типов — `[data-modal-type='video']` и т.д. События `<префикс>:modal:beforeOpen|open|afterOpen|beforeClose|close|afterClose`.

## tooltip — подсказка

**Когда:** всплывающие подсказки.
**Требует:** vendor tippy.js + JS-обёртка.

```html
<button class="button" type="button" data-tippy data-tippy-content="Текст подсказки">?</button>
```

**Контракт:** инициализация по `[data-tippy]`; текст — `data-tippy-content`; параметры (placement, ширина) — в JS-обёртке.

## scroll-to — плавный скролл к якорю

**Когда:** якорная навигация.
**Требует:** JS по контракту.

```html
<a href="#contacts" data-scroll-to data-scroll-to-offset="80">Контакты</a>

<section class="section" id="contacts">…</section>
```

**Контракт:** плавный скролл к элементу из `href="#id"` (либо из значения `data-scroll-to="id"`); `data-scroll-to-offset` — отступ сверху в px (высота фиксированной шапки).

## fullheight — высота вьюпорта

**Когда:** первый экран во весь вьюпорт.
**Требует:** JS по контракту.

```html
<section class="section section_hero" data-fullheight data-fullheight-offset="-80">…</section>
```

**Контракт:** JS ставит элементу высоту вьюпорта (честную на мобильных) с учётом `data-fullheight-offset`; CSS `min-height`/`max-height` элемента работают как границы.

## scroll-animation — появление при скролле

**Когда:** элементы появляются с анимацией при входе во вьюпорт.
**Требует:** vendor gsap (ScrollTrigger) + JS-обёртка.

```html
<div class="benefit-card" data-scroll-fx>…</div>
```

**Контракт:** элементы с `data-scroll-fx` стартуют смещёнными и прозрачными (задаёт CSS), при входе во вьюпорт получают класс `.-is-visible` и анимируются пачками со стаггером. Начальное состояние отключай при `prefers-reduced-motion: reduce`.

## loader — прелоадер страницы

**Когда:** экран загрузки до события load.
**Требует:** JS по контракту.

```html
<div class="loader" data-loader>
  <div>Загрузка…</div>
</div>
```

**Контракт:** блокирует скролл до `window load`, затем закрывается с транзишном (`data-state="opened|closing|closed"`) и эмитит `<префикс>:loader:end`. Размещение — первым элементом body.

## drag-scroll — скролл перетаскиванием

**Когда:** горизонтальные ленты карточек, таблицы.
**Требует:** JS по контракту.

```html
<div class="drag-scroll" data-drag-scroll>
  <div class="drag-scroll__content" data-drag-scroll-content>
    <div class="drag-scroll__item">1</div>
    <div class="drag-scroll__item">2</div>
    <div class="drag-scroll__item">3</div>
  </div>
</div>
```

**Контракт:** перетаскивание мышью с инерцией; ось — опцией (`x|y|both`); во время драга на вьюпорте `data-drag-scroll-state="dragging"` (отключай `pointer-events` ссылок по нему). Скроллбар прячь `scroll-hide()`.

## cursor — кастомный курсор

**Когда:** точка + follower вместо системного курсора.
**Требует:** vendor gsap + JS по контракту.
**Размещение:** конец body, один на страницу.

```html
<div data-cursor>
  <div data-cursor-pointer></div>
  <div data-cursor-follower></div>
</div>
```

**Контракт:** pointer следует за мышью, follower — с задержкой; над ссылками и `[data-cursor-hover]` — увеличенное состояние. Показывай только на устройствах с мышью (`device-pointer()`).

---

## video — ленивый embed

**Когда:** YouTube / Vimeo / Rutube.
**Требует:** JS по контракту.

```html
<div data-video data-video-url="https://www.youtube.com/watch?v=XXXX"></div>

<div data-video
     data-video-url="https://vimeo.com/XXXX"
     data-video-poster="/path/to/poster.jpg"
     data-video-alt="Описание видео"></div>
```

**Контракт:** до клика — постер с кнопкой play (для YouTube постер подтягивается сам, для Vimeo/Rutube обязателен `data-video-poster`); по клику вставляется iframe с autoplay, состояние `data-state="idle|playing"`. События `<префикс>:video:beforePlay|play`.

## player — кастомный видеоплеер

**Когда:** прямые видеофайлы (mp4/webm) со своими контролами. Для эмбедов — video.
**Требует:** JS по контракту.

```html
<div data-player data-state="idle">
  <video data-player-video src="/video.mp4" poster="/poster.jpg" preload="metadata" playsinline
         aria-label="Описание видео"></video>
  <div data-player-controls>
    <button data-player-toggle type="button" aria-label="Воспроизвести">
      <span data-player-toggle-icon></span>
    </button>
    <div data-player-track>
      <div data-player-progress data-preview-state="idle" role="slider" tabindex="0"
           aria-valuemin="0" aria-valuemax="100" aria-valuenow="0"
           aria-valuetext="0:00 / 0:00" aria-label="Прогресс видео">
        <div data-player-progress-rail>
          <div data-player-progress-loaded></div>
          <div data-player-progress-played></div>
        </div>
        <div data-player-progress-thumb></div>
        <div data-player-preview aria-hidden="true">
          <video data-player-preview-video muted playsinline preload="metadata"></video>
          <span data-player-preview-time>0:00</span>
        </div>
      </div>
    </div>
    <div data-player-time>
      <span data-player-current>0:00</span>
      <span data-player-time-separator>/</span>
      <span data-player-duration>0:00</span>
    </div>
    <div data-player-volume-control>
      <input data-player-volume type="range" min="0" max="1" step="0.01" value="1"
             aria-label="Громкость">
    </div>
  </div>
</div>
```

**Контракт:** классов нет — всё стилизуется по `data-player-*`. JS ведёт `data-state="idle|playing|paused|ended"` на корне, буфер/прогресс/превью кадра на треке, клавиатурное управление слайдером прогресса (role="slider" + aria-value*), громкость. Превью-видео в `[data-player-preview]` — тот же src.

## gallery — лайтбокс

**Когда:** сетка изображений с полноэкранным просмотром.
**Требует:** vendor PhotoSwipe + JS-обёртка.

```html
<div class="gallery" data-gallery>
  <a class="gallery__item" href="/photo-full.jpg" data-pswp-width="1600" data-pswp-height="1000">
    <img src="/photo-thumb.jpg" width="400" height="280" alt="" loading="lazy">
  </a>
  <!-- … -->
</div>
```

**Контракт:** ссылка ведёт на полноразмер, `data-pswp-width`/`data-pswp-height` — его реальные размеры (обязательны). Сетка миниатюр — grid на `.gallery`.

## slider — слайдер

**Когда:** карусели.
**Требует:** vendor Swiper + JS-обёртка.

```html
<div class="swiper reviews__slider" data-slider>
  <div class="swiper-wrapper">
    <div class="swiper-slide">…</div>
    <div class="swiper-slide">…</div>
  </div>
  <button class="swiper-button-prev" type="button" aria-label="Назад"></button>
  <button class="swiper-button-next" type="button" aria-label="Вперёд"></button>
  <div class="swiper-pagination"></div>
</div>
```

**Контракт:** vendor-классы Swiper (`swiper`, `swiper-wrapper`, `swiper-slide`, кнопки, пагинация) обязательны — единственное допустимое отступление от BEM; свой класс блока добавляется рядом (`reviews__slider`). Параметры — в JS-обёртке по `[data-slider]`.

---

## breadcrumbs — хлебные крошки

**Когда:** путь до текущей страницы.
**Требует:** —.

```html
<ul class="breadcrumbs">
  <li class="breadcrumbs__item"><a class="breadcrumbs__link" href="/">Главная</a></li>
  <li class="breadcrumbs__item"><a class="breadcrumbs__link" href="/catalog">Каталог</a></li>
  <li class="breadcrumbs__item"><span class="breadcrumbs__current">Товар</span></li>
</ul>
```

**Ключевое:** текущая страница — `span.breadcrumbs__current`, без ссылки.

## pagination — пагинация

**Когда:** постраничная навигация.
**Требует:** —.

```html
<ul class="pagination">
  <li class="pagination__item"><a class="pagination__link" href="?page=1">1</a></li>
  <li class="pagination__item" aria-current="page"><a class="pagination__link" href="?page=2">2</a></li>
  <li class="pagination__item"><a class="pagination__link" href="?page=3">3</a></li>
</ul>
```

**Ключевое:** активная страница — `aria-current="page"` на элементе, стилизация по нему: `.pagination__item[aria-current='page'] .pagination__link { … }`.
