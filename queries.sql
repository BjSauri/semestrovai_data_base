--1) Запрос с выборкой: Показать id заказа клиента, название, кол-во и фактическую дату доставки,
-- у 20 заказов клиентов, у которых статус доставлен.
SELECT client_order_id, name, count, actual_delivery_date
FROM client_order
WHERE status_client_order = 'доставлен'
ORDER BY count
LIMIT 20;

--2) Показать название и цену 10 самых дорогих продуктов.
SELECT name_of_product, price
FROM product
ORDER BY price DESC
LIMIT 10;

--3) Вывести список всех заказов клиентов, указав имя клиента и название торговой компании, 
--через которую оформлен заказ.
SELECT co.client_order_id, c.name, co.name, co.count, tc.name, co.status_client_order
FROM client c JOIN client_order co ON c.client_id = co.client_id 
JOIN trading_company tc ON co.trading_company_id = tc.trading_company_id;

--4) Посчитать общую стоимость каждого заказа для незаблокированных клиентов и вывести топ-10 самых дорогих заказов.
SELECT co.client_order_id, c.client_id, c.name, SUM(cop.quantity * p.price) AS total_amount_of_order 
FROM client c JOIN client_order co ON c.client_id = co.client_id
JOIN client_order_product cop ON co.client_order_id = cop.client_order_id
JOIN product p ON cop.product_id = p.product_id
WHERE c.is_blocked = FALSE
GROUP BY co.client_order_id, c.client_id
ORDER BY total_amount_of_order DESC
LIMIT 10;

--5) Вывести список незаблокированных поставщиков, количество заказанных у них товаров (count) и ID складов, 
--на которые распределены эти поставки.
SELECT s.supplier_id, s.name, d.depot_id, SUM(os.count) AS total_count
FROM supplier s JOIN order_for_supplier os ON s.supplier_id = os.supplier_id
JOIN consignment con ON os.order_for_supplier_id = con.order_for_supplier_id
JOIN depot d ON con.depot_id = d.depot_id
WHERE s.is_blocked = FALSE
GROUP BY s.supplier_id, d.depot_id;

--6) Найти клиентов, у которых нет ни одного оформленного заказа,
--и вывести имя клиента и его ИНН.
SELECT c.name, c.inn
FROM client c LEFT JOIN client_order co ON co.client_id = c.client_id
WHERE co.client_order_id IS NULL;

--7) Найти клиентов, у которых кол-во заказов больше 3 
--и сумма за все эти заказы больше 10000, отсортировать по возрастанию.
SELECT c.client_id, c.name, COUNT(DISTINCT co.client_order_id) AS count_orders, 
SUM(cop.quantity * p.price) AS total_amount
FROM client c JOIN client_order co ON c.client_id = co.client_id
JOIN client_order_product cop ON co.client_order_id = cop.client_order_id
JOIN product p ON cop.product_id = p.product_id
GROUP BY c.client_id
HAVING COUNT(DISTINCT co.client_order_id) > 3 AND SUM(cop.quantity * p.price) > 10000
ORDER BY total_amount;

--8) Найти партии заказов в которых кол-во товара больше 3,
--а сумма за партию больше 50000, отсортировать по убыванию.
SELECT con.consignment_id, COUNT(conpr.product_id) AS cnt_products_in_consignment,
SUM(conpr.count * p.price) AS total_amount_of_consignment
FROM consignment con JOIN consignment_product conpr ON con.consignment_id = conpr.consignment_id
JOIN product p ON conpr.product_id = p.product_id
GROUP BY con.consignment_id
HAVING COUNT(conpr.product_id) > 3 AND SUM(conpr.count * p.price) > 50000
ORDER BY total_amount_of_consignment DESC;

--9) Найти клиентов у которых в заказе кол-во разных позиций меньше максимума, 
--но больше минимума, вывести название их комапнии, id, и кол-во заказов.
SELECT c.client_id, c.name, co.count
FROM client c JOIN client_order co ON c.client_id = co.client_id
WHERE co.count > (SELECT MIN(count) FROM client_order) AND co.count < (SELECT MAX(count) FROM client_order)
GROUP BY c.client_id, co.count;

--10) Показать id и кол-во товара у партий, где кол-во товара больше минимального.
SELECT con.consignment_id, conpr.count
FROM consignment con JOIN consignment_product conpr ON con.consignment_id = conpr.consignment_id
WHERE conpr.count > (SELECT MIN(count) FROM consignment_product)
GROUP BY con.consignment_id, conpr.count;

--11) Найти клиентов с суммой заказа выше среднего, 
--указать название и id компании, email, сумму заказа и среднюю стоимость заказов.
WITH client_totals AS (
	SELECT c.client_id, c.name, c.email, SUM(cop.quantity * p.price) AS order_price 
	FROM client c JOIN client_order co ON c.client_id = co.client_id
	JOIN client_order_product cop ON co.client_order_id = cop.client_order_id
	JOIN product p ON cop.product_id = p.product_id
	GROUP BY c.client_id
)
SELECT client_id, name, email, order_price, (SELECT AVG(order_price) FROM client_totals)
FROM client_totals
WHERE order_price > (SELECT AVG(order_price) FROM client_totals)

--12) Для торговый компании с id=6 вывести её заказы поставщикам (дату заказа и общую стоимость заказа).
--Добавить колонку с накопительной суммой этих заказов.
WITH order_costs AS (
    SELECT 
        ofs.order_for_supplier_id,
        ofs.order_date,
        SUM(cp.count * p.price) AS order_cost
    FROM order_for_supplier ofs
    JOIN consignment con ON ofs.order_for_supplier_id = con.order_for_supplier_id
    JOIN consignment_product cp ON con.consignment_id = cp.consignment_id
    JOIN product p ON cp.product_id = p.product_id
    WHERE ofs.trading_company_id = 6
    GROUP BY ofs.order_for_supplier_id, ofs.order_date
)
SELECT 
    order_date,
    order_cost,
    SUM(order_cost) OVER (ORDER BY order_date) AS running_total
FROM order_costs;

--13) Найти id и названия товаров, которые есть на складах, 
--но которые ещё ни разу не заказывали клиенты.
--Вывести id товара и его название.
SELECT p.product_id, p.name_of_product
FROM product p JOIN consignment_product cp ON p.product_id = cp.product_id
EXCEPT
SELECT p.product_id, p.name_of_product
FROM product p JOIN client_order_product cop ON p.product_id = cop.product_id;

--14) Сформировать отчет по заказам поставщиков. 
--Для каждого заказа вывести тип товара и в какой день недели он был заказан, 
--а также статус поставщика.
SELECT 
    CONCAT('Поставщик: ', s.name, ', Тип товара: ', s.type_product, ',') AS supplier_info,
    EXTRACT(ISODOW FROM ofs.order_date) AS week_day,
    CASE 
        WHEN s.is_blocked = TRUE THEN 'ЗАБЛОКИРОВАН'
        ELSE 'НЕЗАБЛОКИРОВАН'
    END AS status
FROM supplier s
JOIN order_for_supplier ofs ON s.supplier_id = ofs.supplier_id
ORDER BY s.supplier_id;

--15) Создать виртуальное представление view_consignment_analytics. 
--В нём необходимо объединить данные о партиях, складах и товарах.
CREATE VIEW view_consignment_analytics AS
SELECT con.consignment_id, con.order_for_supplier_id,
tc.name AS trading_company_name, SUM(cp.count * p.price) AS total_consignment_sum,SUM(cp.count) AS total_items_count
FROM consignment con JOIN depot d ON con.depot_id = d.depot_id
JOIN trading_company tc ON d.trading_company_id = tc.trading_company_id
JOIN consignment_product cp ON con.consignment_id = cp.consignment_id
JOIN product p ON cp.product_id = p.product_id
GROUP BY con.consignment_id, con.order_for_supplier_id,tc.name;

SELECT * FROM view_consignment_analytics;