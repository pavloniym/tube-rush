<p align="center">
  <img src="docs/media/cover.png" width="100%" alt="Tube Rush — лисёнок на тюбинге у старта Снежного перевала">
</p>

<p align="center">
  <strong>Три полосы. Три жизни. Один лисёнок на тюбинге.</strong><br>
  Спускайтесь по снежному склону и горной реке, собирайте монеты и ловите трамплины.
</p>

<p align="center">
  <a href="https://github.com/pavloniym/tube-rush/releases/download/v1.0.0/Tube-Rush-macOS.zip"><img src="docs/media/download.png" width="42%" alt="Скачать Tube Rush для macOS"></a>
  &nbsp;
  <a href="#геймплей"><img src="docs/media/watch.png" width="42%" alt="Посмотреть геймплей"></a>
</p>

<p align="center">
  <a href="https://github.com/pavloniym/tube-rush/releases/tag/v1.0.0">v1.0.0</a> · macOS Universal · Apple Silicon и Intel · Godot 4.7.2
</p>

## Две трассы

<table>
  <tr>
    <td width="50%"><a href="docs/media/winter.webp"><img src="docs/media/winter.webp" width="100%" alt="Трамплин между снеговиками на лесном спуске"></a></td>
    <td width="50%"><a href="docs/media/summer.webp"><img src="docs/media/summer.webp" width="100%" alt="Горная река с деревянным мостом и брёвнами"></a></td>
  </tr>
  <tr>
    <td valign="top"><strong>Снежный перевал · 1 260 м</strong><br>Между елями и альпийскими домиками петляет снежная трасса. Объезжайте снеговиков и перепрыгивайте пни.</td>
    <td valign="top"><strong>Горная река · 1 590 м</strong><br>Течение сразу задаёт высокий темп. Ищите проходы между валунами и прыгайте через брёвна на перекатах.</td>
  </tr>
  <tr>
    <td><a href="docs/media/jump.webp"><img src="docs/media/jump.webp" width="100%" alt="Прыжок за монетами над заснеженными пнями"></a></td>
    <td><a href="docs/media/river-air.webp"><img src="docs/media/river-air.webp" width="100%" alt="Разворот в воздухе над горной рекой"></a></td>
  </tr>
</table>

В **«Заезде»** расположение препятствий фиксировано. Можно запомнить повороты и улучшать результат с каждой попыткой. В режиме **«Без конца»** после стартового участка игра собирает новый маршрут. У каждой трассы и каждого режима свой рекорд.

## Геймплей

<p align="center">
  <a href="https://github.com/pavloniym/tube-rush/releases/download/v1.0.0/Tube-Rush-gameplay.mp4"><img src="docs/media/run.webp" width="720" alt="Лисёнок проезжает под перекладиной, разгоняется на трамплине и делает оборот в воздухе"></a><br>
  <a href="https://github.com/pavloniym/tube-rush/releases/download/v1.0.0/Tube-Rush-gameplay.mp4"><strong>Скачать видео с обеими трассами</strong></a> · 31 с · 720p · 60 кадров/с
</p>

Цепочка монет подсказывает траекторию. Если она поднимается над препятствием, пора прыгать. Под полосатой перекладиной нужно пригнуться. Для трюка достаточно попасть на трамплин, и тюбинг сам сделает полный оборот.

Каждый удар отнимает одну жизнь и даёт короткую неуязвимость. Заезд заканчивается на финише или при потере последнего сердца.

| Предмет | Эффект |
| :--- | :--- |
| <img src="docs/media/coin.png" width="32" align="absmiddle" alt=""> **Монета** | +10 очков и монета на покупку расцветок |
| <img src="docs/media/heart.png" width="32" align="absmiddle" alt=""> **Сердце** | +1 жизнь или +100 очков, если все три сердца на месте |
| <img src="docs/media/magnet.png" width="32" align="absmiddle" alt=""> **Магнит** | 9 секунд притягивает монеты со всех полос |
| <img src="docs/media/shield.png" width="32" align="absmiddle" alt=""> **Щит** | Поглощает один удар |
| <img src="docs/media/boost.png" width="32" align="absmiddle" alt=""> **Молния** | На 5 секунд ускоряет тюбинг и защищает от столкновений |

Каждый метр приносит **1 очко**, прыжок через препятствие или проезд под перекладиной — **25**, трамплин — **50**. После заезда монеты попадают в кошелёк. В меню «Тюбинги» можно примерить все пять расцветок.

<p align="center">
  <a href="docs/media/menu.webp"><img src="docs/media/menu.webp" width="49%" alt="Выбор трассы и режима в главном меню"></a>
  <a href="docs/media/shop.webp"><img src="docs/media/shop.webp" width="49%" alt="Примерка фиолетового тюбинга «Аметист»"></a>
</p>

## Как играть

Скачайте [архив для macOS](https://github.com/pavloniym/tube-rush/releases/download/v1.0.0/Tube-Rush-macOS.zip), распакуйте его и откройте **Tube Rush.app**. Godot для запуска готовой игры не требуется.

> [!NOTE]
> Сборка подписана локально (ad hoc) и не прошла нотарификацию Apple. При первом запуске скачанного приложения macOS может показать предупреждение. Игру также можно [запустить из исходников](#запуск-из-исходников).

| Действие | Клавиатура | Геймпад |
| --- | --- | --- |
| Начать или повторить заезд | <kbd>Пробел</kbd> / <kbd>Enter</kbd> | A |
| Сменить полосу | <kbd>←</kbd> <kbd>→</kbd> или <kbd>A</kbd> <kbd>D</kbd> | Крестовина или левый стик |
| Прыгнуть | <kbd>↑</kbd> / <kbd>W</kbd> / <kbd>Пробел</kbd> | Вверх или A |
| Пригнуться или прервать прыжок | <kbd>↓</kbd> / <kbd>S</kbd> | Вниз |
| Пауза или возврат | <kbd>Esc</kbd> / <kbd>P</kbd> | B или Start |
| Начать заново на паузе | <kbd>R</kbd> | — |
| Звук / полный экран | <kbd>M</kbd> / <kbd>F11</kbd> | — |

В меню стрелки влево и вправо меняют трассу, вверх и вниз — режим. Во время заезда работают свайпы в четырёх направлениях и перетаскивание мышью.

## Запуск из исходников

1. Склонируйте репозиторий командой `git clone https://github.com/pavloniym/tube-rush.git`.
2. В Godot **4.7.2** импортируйте [`project.godot`](project.godot).
3. Нажмите <kbd>F5</kbd>. Все модели создаются в движке. Дополнительные плагины и Blender не требуются.

<details>
<summary><strong>Устройство проекта</strong></summary>

| Путь | Назначение |
| --- | --- |
| [`game/main.tscn`](game/main.tscn) и [`game/main.gd`](game/main.gd) | Игровая сцена, обработка ввода и переходы между экранами |
| [`game/run.gd`](game/run.gd) и [`game/course.gd`](game/course.gd) | Движение и столкновения на фиксированном физическом шаге, генерация маршрута |
| [`game/profile.gd`](game/profile.gd) | Рекорды, кошелёк, открытые расцветки и настройки |
| [`world/`](world/) | Камера, освещение, подгрузка рельефа и шейдеры снега, воды и неба |
| [`art/`](art/) | Процедурные модели с вершинной окраской и анимация лисёнка |
| [`ui/`](ui/) | Интерфейс в виртуальном разрешении 1280 × 720 |
| [`audio/`](audio/) | Две музыкальные темы и 14 звуковых эффектов |

Прогресс записывается в `user://progress.cfg`. В macOS это `~/Library/Application Support/Godot/app_userdata/Tube Rush/progress.cfg`.

</details>

<details>
<summary><strong>Сборка для macOS</strong></summary>

Установите шаблоны экспорта Godot 4.7.2. Из корня проекта выполните команды ниже.

```sh
mkdir -p build
touch build/.gdignore
/Applications/Godot.app/Contents/MacOS/Godot --headless --import
/Applications/Godot.app/Contents/MacOS/Godot --headless --export-release macOS "build/Tube Rush.app"
```

Параметры универсальной сборки для Apple Silicon и Intel находятся в [`export_presets.cfg`](export_presets.cfg).

</details>

---

<p align="center">
  <a href="third_party/godot/LICENSE.txt">Godot Engine · MIT</a> &nbsp;·&nbsp;
  <a href="fonts/Nunito-LICENSE.txt">Nunito · OFL</a> &nbsp;·&nbsp;
  <a href="fonts/RubikOne-LICENSE.txt">Rubik One · OFL</a>
</p>
