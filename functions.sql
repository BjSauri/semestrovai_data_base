--1) Узнать стоимость заказа по его номеру, вводим номер(id)
--заказа и выдается его стоимость.
CREATE OR REPLACE FUNCTION cost_of_order(p_client_order_id int)
RETURNS NUMERIC
AS $$
DECLARE v_order_price NUMERIC;
BEGIN 
	SELECT SUM(cop.quantity::numeric * p.price) INTO v_order_price
	FROM client_order co JOIN client_order_product cop ON co.client_order_id = cop.client_order_id
	JOIN product p ON cop.product_id = p.product_id
	WHERE co.client_order_id = p_client_order_id; 

	IF v_order_price IS NULL THEN
		RETURN NULL;
	END IF;

	RETURN v_order_price;
END;
$$ LANGUAGE plpgsql;

SELECT * FROM cost_of_order(351);

--2) Посмотреть состав заказа и также вывести стоимость каждого его продукта.
--Аналогично вводим номер заказа.
CREATE OR REPLACE FUNCTION consist_and_price_of_order(p_client_order_id int)
RETURNS TABLE (client_order_id int, product_id int, name_of_product text, cost_of_one_product numeric,  quantity int)
AS $$
BEGIN
	RETURN QUERY
		SELECT co.client_order_id, p.product_id, p.name_of_product, p.price, cop.quantity
		FROM client_order co JOIN client_order_product cop ON co.client_order_id = cop.client_order_id
		JOIN product p ON cop.product_id = p.product_id
		WHERE p_client_order_id = co.client_order_id;
	RETURN;
END;
$$ LANGUAGE plpgsql;
SELECT * FROM consist_and_price_of_order(272);

--3) Создать функцию change_order_status, которая меняет статус заказа.
CREATE OR REPLACE FUNCTION change_order_status(p_client_order_id int, p_new_status_client_order varchar)
RETURNS TEXT
AS $$
DECLARE v_current_client_order_status varchar;
BEGIN
	SELECT status_client_order INTO v_current_client_order_status
	FROM client_order
	WHERE p_client_order_id = client_order_id;

	IF v_current_client_order_status IS NULL THEN
		RAISE EXCEPTION 'Заказ не найден';
	END IF;

	UPDATE client_order
	SET status_client_order = p_new_status_client_order
	WHERE p_client_order_id = client_order_id;

	RETURN 'Статус заказа c id: ' || p_client_order_id || ' изменен на ' || p_new_status_client_order;
END;
$$ LANGUAGE plpgsql;