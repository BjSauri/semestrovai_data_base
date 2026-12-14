--Тесты 
--1)Триггер, который при INSERT у inn и  email обрезает лишние пробелы по краям.
--(Отдельные триггеры у client, supplier, trading_company)
--ДЛЯ CLIENT
INSERT INTO public.client(name, inn, email) VALUES ('ООО АРБУЗЫ И ДЫНИ', '4829173056','melonwatermelon@mail.com');
SELECT client_id, name, inn, email FROM client WHERE client_id = 48;
INSERT INTO public.client(name, inn, email) VALUES ('ООО КЛУБНИЧКА', '  9301847265   ','    strawberry@gmail.com  ');
SELECT client_id, name, inn, email FROM client WHERE client_id = 49;

--ДЛЯ SUPPLIER
INSERT INTO public.supplier(name, inn, email, type_product) VALUES ('ООО КОРЗИНЫ И ЛУКОШКИ', '5710284936','backet@yandex.ru', 'Корзины');
SELECT supplier_id, name, inn, email FROM supplier WHERE supplier_id = 46;
INSERT INTO public.supplier(name, inn, email, type_product) VALUES ('ООО ЯБЛОЧКИ', '  2048591730   ','    apples@gmail.com  ', 'Яблоки');
SELECT supplier_id, name, inn, email FROM supplier WHERE supplier_id = 47;

--ДЛЯ TRADING COMPANY
INSERT INTO public.trading_company(name, inn, email) VALUES ('ООО Грузо-перевозки', '7683910425','freighttransport@mail.com');
SELECT trading_company_id, name, inn, email FROM trading_company WHERE trading_company_id = 12;
INSERT INTO public.trading_company(name, inn, email) VALUES ('ООО Доставка Быстро', '  3159702846   ','    fastdelivery@gmail.com  ');
SELECT trading_company_id, name, inn, email FROM trading_company WHERE trading_company_id = 13

--2)Триггер, записывающий удаленные строки таблицы client_order.
DELETE FROM client_order_product WHERE client_order_id = 241;
DELETE FROM client_orderWHERE client_order_id = 241;
SELECT * FROM audit.record_deleted_lines;


--3)Триггер, записывающий каждое изменение над таблицей order_for_supplier.
UPDATE public.order_for_supplier SET count = 40 WHERE order_for_supplier_id = 272;
SELECT * FROM audit.history_book;

UPDATE public.order_for_supplier SET count = 3 WHERE order_for_supplier_id = 273;