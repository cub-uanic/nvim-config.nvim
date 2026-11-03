# 💤 LazyVim

A starter template for [LazyVim](https://github.com/LazyVim/LazyVim).

## Install

0) !!! CLEAN UP !!! - only for clean install, or if you 100% sure
rm -rf ~/.local/share/nvim ~/.local/state/nvim

1) Codeium Auth
- log into https://windsurf.com/vim-show-auth-token?redirect_uri=vim-show-auth-token
- copy token into nvim


3) :MasonUpdate and give time to compile everything
- in case of compile errors: sudo chown -R cub:staff ~/.npm

## Update

:Lazy sync
:MasonUpdate
:Mason -> U
:TSUpdate
:checkhealth

## If errors

### Стратегия 1: Мягкий откат к заведомо рабочей версии (без удаления файлов)

Если после обновления плагинов на новом хосте что-то сломалось из-за несовместимости свежих версий:

1. Верните lazy-lock.json к стабильному состоянию из Git:
  cd ~/.config/nvim && git checkout lazy-lock.json

2. В Neovim выполните:
  :Lazy restore
Lazy установит в точности те коммиты плагинов, которые были зафиксированы в lock-файле на основном хосте.

### Стратегия 2: Пересборка конкретно сломавшихся компонентов

• Если сломался синтаксис/подсветка: выполните принудительную перекомпиляцию всех парсеров:
  :TSUpdate!

• Если сломался конкретный LSP/линтер в Mason: откройте :Mason, найдите пакет, нажмите X (удалить), затем i (установить заново).

### Стратегия 3: Полный сброс и установка «с чистого листа»

Если кэш или плагины повредились и требуется начать установку сначала:

1. Удалите кэш и установленные плагины/инструменты:
  # Кэш Lua-байткода и плагинов
  rm -rf ~/.cache/nvim

  # Установленные плагины, деревья Treesitter и бинарники Mason
  rm -rf ~/.local/share/nvim


│ Warning
│ Не удаляйте целиком ~/.local/state/nvim !
│ В вашем README.md предложено rm -rf ~/.local/state/nvim. Однако в вашем текущем конфиге там хранятся:
│
│ • undo/ — история отмен файлов;
│ • backup/ — резервные копии;
│ • autosave/ — автосохранённые черновики;
│ • trust — список разрешённых проектных конфигов.
│
│ Если нужно очистить временное состояние lazy/логов, удаляйте точечно:
│
│   rm -rf ~/.local/state/nvim/lazy ~/.local/state/nvim/*.log

2. Запустите Neovim:
  nvim
Благодаря коду bootstrap в lazy.lua, Neovim сам клонирует lazy.nvim, установит все плагины из lazy-lock.json, а LazyVim и Mason автоматически фоном доустановят все необходимые LSP-серверы.

3. После окончания фоновой загрузки выполните:
  :TSUpdate
  :checkhealth

### Напоминание по зависимостям на новом хосте:

• Для парсеров Treesitter на хосте должен быть компилятор C (clang или gcc).
• Для Mason-инструментов (Prettier, ESLint, TypeScript и др.) необходимы node, npm (если npm выдает EACCES при установке глобальных пакетов: sudo chown -R $(whoami) ~/.npm).
• Для Codeium: авторизоваться через токен (ссылка в вашем README.md).
