Индивидуальный проект по разработке базы данных на тему: “Оптовая торговая компания”.
Структура репозитория:
- фаил с отчетом по пунктам report_project.docx
- фаил создания таблиц schema.sql
- фаил с заполнением данных data.sql
- фаил с запросами queries.sql
- фаил с функциями functions.sql
- фаил с триггерами triggers.sql
- фаил с тестами триггеров tests.sql

Инструкция по запуску:
Требования:
- PostgreSQL 14+.
- psql или pgAdmin.
Порядок запуска
Создайте базу:
-1 способ через git bash
createdb -U postgres wholesale_company
Выполните файлы строго по порядку:
psql -U postgres -d wholesale_company -f schema.sql
psql -U postgres -d wholesale_company -f data.sql
psql -U postgres -d wholesale_company -f functions.sql
psql -U postgres -d wholesale_company -f triggers.sql
psql -U postgres -d wholesale_company -f tests.sql
psql -U postgres -d wholesale_company -f queries.sql
(psql -f выполняет команды из указанного файла)
-2 способ через pgAdmin
Создайте базу wholesale_company.
Откройте Query Tool.
По очереди откройте и выполните: schema.sql, data.sql, functions.sql, triggers.sql, tests.sql, queries.sql.
