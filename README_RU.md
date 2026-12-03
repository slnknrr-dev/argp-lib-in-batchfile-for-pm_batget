# argp

Разбор аргументов для команд banix: стили опций GNU и Windows, захват сырых аргументов, обработчики как метки.

| field | value |
|---|---|
| kind | lib |
| version | 0.1.1 |
| category | lib |
| lib | `argp` |
| license | MIT |

Команда объявляет опции метками, например `:arg[-o][--output]`, и начинается с `@goto .argp.parse`. argp захватывает каждый сырой аргумент без изменений (кавычки, `&`, `^`, `%`), разбирает связки (`-ab`), `--`, значения (`-o x`, `-ox`, `--out x`) и опции Windows (`/O:x`, `/?`) и вызывает метку-обработчик каждой опции. Позиционные слова попадают в `argc`, `argv[n]` и `argk[n]` (вид слова).

Локальные блоки в конце `argp.cmd` (начиная с `:.argp.parse`) копируются в каждую команду, остальное вызывается как библиотека. Как команда, `argp file args...` показывает, как `file` разобрал бы `args`.

Пакет [banix](https://github.com/slnknrr-dev/banix-system-in-batchfile-for-sysadmin) — Unix-подобного окружения для Windows на batch.

## Установка

```bat
batget install argp
```

## Состояние

Работает. Код следует второму соглашению о вызове banix; вывод и коды выхода совпадают с первой версией.

## Лицензия

MIT, см. [LICENSE.md](LICENSE.md). English: [README.md](README.md).
