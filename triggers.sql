--1)Триггер, который при INSERT у inn и  email обрезает лишние пробелы по краям.
--(Отдельные триггеры у client, supplier, trading_company)
--ДЛЯ CLIENT
CREATE OR REPLACE FUNCTION client_format_inn_email()
RETURNS TRIGGER 
AS $$
BEGIN
	NEW.inn := btrim(NEW.inn);
	NEW.email := btrim(NEW.email);
	RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE OR REPLACE TRIGGER check_client_format_inn_email
BEFORE INSERT OR UPDATE ON public.client FOR EACH ROW
EXECUTE FUNCTION client_format_inn_email();

--ДЛЯ SUPPLIER
CREATE OR REPLACE FUNCTION supplier_format_inn_email()
RETURNS TRIGGER 
AS $$
BEGIN
	NEW.inn := btrim(NEW.inn);
	NEW.email := btrim(NEW.email);
	RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE OR REPLACE TRIGGER check_supplier_format_inn_email
BEFORE INSERT OR UPDATE ON public.supplier FOR EACH ROW
EXECUTE FUNCTION supplier_format_inn_email();

--ДЛЯ TRADING COMPANY
CREATE OR REPLACE FUNCTION trading_company_format_inn_email()
RETURNS TRIGGER
AS $$
BEGIN
	NEW.inn := btrim(NEW.inn);
	NEW.email := btrim(NEW.email);
	RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE OR REPLACE TRIGGER check_trading_company_inn_email
BEFORE INSERT OR UPDATE ON public.trading_company FOR EACH ROW
EXECUTE FUNCTION trading_company_format_inn_email();

--2)Триггер, записывающий удаленные строки таблицы client_order.
SET search_path TO audit, public;
CREATE TABLE record_deleted_lines (
	recording_id INT GENERATED ALWAYS AS IDENTITY, 
	client_order_id INT NOT NULL,
	name TEXT NOT NULL,
	count INT NOT NULL,
	deleted_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
	deleted_by TEXT NOT NULL DEFAULT current_user, 

	CONSTRAINT pk_recording_id PRIMARY KEY(recording_id)
);

SET search_path TO public;
CREATE OR REPLACE FUNCTION deleted_lines()
RETURNS TRIGGER
AS $$
BEGIN
	INSERT INTO audit.record_deleted_lines(client_order_id, name, count)
	VALUES (OLD.client_order_id, OLD.name, OLD.count);
	RETURN NULL;
END;
$$ LANGUAGE plpgsql;

CREATE OR REPLACE TRIGGER recording_lines
AFTER DELETE ON public.client_order FOR EACH ROW
EXECUTE FUNCTION deleted_lines();

--3)Триггер, записывающий каждое изменение над таблицей order_for_supplier.
SET search_path TO audit, public;
CREATE TABLE history_book (
	recording_id INT GENERATED ALWAYS AS IDENTITY PRIMARY KEY, 
	order_for_supplier_id INT NOT NULL,
	name TEXT NOT NULL,
	status_order VARCHAR(255) NOT NULL,
	count INT NOT NULL,
	changed_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
	changed_by TEXT NOT NULL DEFAULT current_user
);

SET search_path TO public;
CREATE OR REPLACE FUNCTION changed_suppliers_orders()
RETURNS TRIGGER
AS $$
BEGIN
	INSERT INTO audit.history_book(order_for_supplier_id, name, status_order, count)
	VALUES (OLD.order_for_supplier_id, OLD.name, OLD.status_supplier_order, NEW.count);
	RETURN NULL;
END;
$$ LANGUAGE plpgsql;

CREATE OR REPLACE TRIGGER record_suppliers_changes
AFTER UPDATE ON public.order_for_supplier FOR EACH ROW
WHEN(NEW.count IS DISTINCT FROM OLD.count)
EXECUTE FUNCTION  changed_suppliers_orders();