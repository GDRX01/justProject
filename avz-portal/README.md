# АВЗ: сайт и база данных

- `site/` — главная страница (HTML, CSS, JS). Откройте `site/index.html`.
- `db/` — база данных PostgreSQL.

## База данных

На пустой тестовой базе выполните по порядку:

    psql -v ON_ERROR_STOP=1 -d avz_test -f db/migrations/001_init_schema.sql
    psql -v ON_ERROR_STOP=1 -d avz_test -f db/migrations/002_add_indexes.sql
    psql -v ON_ERROR_STOP=1 -d avz_test -f db/seed/001_test_data.sql

`db/avz_db.sql` — та же схема одним файлом (вместо двух миграций, не вместе с ними).

## Публикация сайта

Settings → Pages → Source: **GitHub Actions**. Workflow публикует папку `site/`.

## Ограничения

- Формы сайта демонстрационные: данные никуда не отправляются и не попадают в базу.
- Тестовые данные вымышленные. Реальные данные клиентов и пароли в репозиторий не добавляйте.
