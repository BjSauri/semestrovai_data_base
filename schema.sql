CREATE TABLE trading_company (
	trading_company_id INT GENERATED ALWAYS AS IDENTITY,
	name TEXT NOT NULL, 
	inn VARCHAR(12) NOT NULL, 
	email VARCHAR(255) NOT NULL, 

	CONSTRAINT pk_trading_company_id PRIMARY KEY (trading_company_id),
	CONSTRAINT uq_tc_inn UNIQUE (inn),
	CONSTRAINT chk_tc_format_inn CHECK (inn ~ '^[0-9]{10}$|^[0-9]{12}$'),
	CONSTRAINT chk_tc_email CHECK (email ~ '^[a-zA-Z0-9]+@[a-zA-Z0-9]+\.[a-zA-Z]{2,}$')
);

CREATE TABLE client (
	client_id INT GENERATED ALWAYS AS IDENTITY, 
	name TEXT NOT NULL, 
	inn VARCHAR(12) NOT NULL, 
	email VARCHAR(255) NOT NULL, 
	is_blocked BOOLEAN NOT NULL DEFAULT FALSE,

	CONSTRAINT pk_client_id PRIMARY KEY (client_id),
	CONSTRAINT uq_c_inn UNIQUE (inn),
	CONSTRAINT chk_c_format_inn CHECK (inn ~ '^[0-9]{10}$|^[0-9]{12}$'),
	CONSTRAINT chk_c_email CHECK (email ~ '^[a-zA-Z0-9]+@[a-zA-Z0-9]+\.[a-zA-Z]{2,}$')
);

CREATE TABLE supplier (
	supplier_id INT GENERATED ALWAYS AS IDENTITY, 
	name TEXT NOT NULL, 
	inn VARCHAR(12) NOT NULL,
	email VARCHAR(255) NOT NULL,
	type_product VARCHAR(255) NOT NULL, 
	is_blocked BOOLEAN NOT NULL DEFAULT FALSE,

	CONSTRAINT pk_supplier_id PRIMARY KEY (supplier_id),
	CONSTRAINT uq_s_inn UNIQUE (inn),
	CONSTRAINT chk_s_format_inn CHECK (inn ~ '^[0-9]{10}$|^[0-9]{12}$'),
	CONSTRAINT chk_s_email CHECK (email ~ '^[a-zA-Z0-9]+@[a-zA-Z0-9]+\.[a-zA-Z]{2,}$')
);

CREATE TABLE product (
	product_id INT GENERATED ALWAYS AS IDENTITY, 
	name_of_product TEXT NOT NULL, 
	price NUMERIC(12,2) NOT NULL,

	CONSTRAINT pk_product_id PRIMARY KEY(product_id),
	CONSTRAINT chk_price CHECK (price > 0)
);

CREATE TABLE client_order(
	client_order_id INT GENERATED ALWAYS AS IDENTITY, 
	client_id INT NOT NULL,
	trading_company_id INT NOT NULL,  
	name TEXT NOT NULL, 
	status_client_order VARCHAR(255) NOT NULL DEFAULT 'в работе', 
	count INT NOT NULL, 
	order_date DATE NOT NULL, 
	planning_date DATE NOT NULL, 
	actual_delivery_date DATE,

	CONSTRAINT pk_client_order_id PRIMARY KEY (client_order_id),
	CONSTRAINT fk_client_id FOREIGN KEY (client_id) REFERENCES public.client (client_id) ON DELETE RESTRICT ON UPDATE CASCADE,
	CONSTRAINT fk_co_trading_company_id FOREIGN KEY (trading_company_id) REFERENCES public.trading_company (trading_company_id) ON DELETE RESTRICT ON UPDATE CASCADE,
	CONSTRAINT chk_status_client_order CHECK (status_client_order IN ('в работе', 'доставлен', 'подтвержден', 'отменён', 'завершен')),
	CONSTRAINT chk_co_planning_date CHECK (planning_date >= order_date),
	CONSTRAINT chk_co_actual_date CHECK (actual_delivery_date >= order_date),
	CONSTRAINT chk_co_actual_delivery_date CHECK (actual_delivery_date - planning_date <= 30),
	CONSTRAINT chk_co_count CHECK (count > 0)
);

CREATE TABLE order_for_supplier (
	order_for_supplier_id INT GENERATED ALWAYS AS IDENTITY, 
	trading_company_id INT NOT NULL, 
	supplier_id INT NOT NULL, 
	name TEXT NOT NULL, 
	status_supplier_order VARCHAR(255) NOT NULL DEFAULT 'в обработке', 
	count INT NOT NULL, 
	order_date DATE NOT NULL, 
	planning_date DATE NOT NULL, 
	actual_delivery_date DATE,

	CONSTRAINT pk_order_for_supplier PRIMARY KEY (order_for_supplier_id),
	CONSTRAINT fk_ofs_trading_company_id FOREIGN KEY (trading_company_id) REFERENCES public.trading_company (trading_company_id) ON DELETE RESTRICT ON UPDATE CASCADE,
	CONSTRAINT fk_supplier_id FOREIGN KEY (supplier_id) REFERENCES public.supplier (supplier_id) ON DELETE RESTRICT ON UPDATE CASCADE,
	CONSTRAINT chk_ofs_count CHECK (count > 0),
	CONSTRAINT chk_status_supplier_order CHECK (status_supplier_order in ('доставлен', 'отправлен', 'отменён', 'нет в наличии', 'в обработке', 'создан', 'подтвержден', 'завершен')),
	CONSTRAINT chk_ofs_planning_date CHECK (planning_date >= order_date),
	CONSTRAINT chk_ofs_actual_date CHECK (actual_delivery_date >= order_date),
	CONSTRAINT chk_ofs_actual_delivery_date CHECK (actual_delivery_date - planning_date <= 30)
);

CREATE TABLE depot (
	depot_id INT GENERATED ALWAYS AS IDENTITY, 
	trading_company_id INT NOT NULL, 
	capacity INT NOT NULL DEFAULT 1,

	CONSTRAINT pk_depot_id PRIMARY KEY (depot_id),
	CONSTRAINT fk_d_trading_company FOREIGN KEY (trading_company_id) REFERENCES public.trading_company (trading_company_id) ON DELETE RESTRICT ON UPDATE CASCADE,
	CONSTRAINT chk_capacity CHECK (capacity > 0)
);

CREATE TABLE consignment (
	consignment_id INT GENERATED ALWAYS AS IDENTITY, 
	order_for_supplier_id INT NOT NULL, 
	depot_id INT NOT NULL,

	CONSTRAINT pk_consignment_id PRIMARY KEY (consignment_id),
	CONSTRAINT fk_order_for_supplier_id FOREIGN KEY (order_for_supplier_id) REFERENCES public.order_for_supplier (order_for_supplier_id)ON DELETE RESTRICT ON UPDATE CASCADE,
	CONSTRAINT fk_depot_id FOREIGN KEY (depot_id) REFERENCES public.depot (depot_id) ON DELETE RESTRICT ON UPDATE CASCADE
);

CREATE TABLE consignment_product (
	consignment_id INT NOT NULL,
	product_id INT NOT NULL, 
	count INT NOT NULL, 

	CONSTRAINT pk_consignment_product PRIMARY KEY (consignment_id, product_id),
	CONSTRAINT fk_consignment_id FOREIGN KEY (consignment_id) REFERENCES public.consignment (consignment_id) ON DELETE CASCADE ON UPDATE CASCADE,
	CONSTRAINT fk_cp_product_id FOREIGN KEY (product_id) REFERENCES public.product (product_id) ON DELETE RESTRICT ON UPDATE CASCADE,
	CONSTRAINT chk_count CHECK (count > 20)
);

CREATE TABLE client_order_product (
	client_order_id INT NOT NULL, 
	product_id INT NOT NULL, 
	quantity INT NOT NULL,

	CONSTRAINT pk_client_order_product PRIMARY KEY (client_order_id, product_id),
	CONSTRAINT fk_client_order_id FOREIGN KEY (client_order_id) REFERENCES public.client_order (client_order_id) ON DELETE CASCADE ON UPDATE CASCADE,
	CONSTRAINT fk_cop_product_id FOREIGN KEY (product_id) REFERENCES public.product (product_id) ON DELETE RESTRICT ON UPDATE CASCADE, 
	CONSTRAINT chk_quantity CHECK (quantity > 0)
);

