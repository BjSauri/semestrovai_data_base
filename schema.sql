--
-- PostgreSQL database dump
--

\restrict qI9PgvsaJxBqv3DlKF90k8b7f5QZyXohjw7I5yte0j9KcFuwmwYbRS4EAsT1aFy

-- Dumped from database version 18.6
-- Dumped by pg_dump version 18.6

-- Started on 2026-12-03 17:47:28

SET statement_timeout = 0;
SET lock_timeout = 0;
SET idle_in_transaction_session_timeout = 0;
SET transaction_timeout = 0;
SET client_encoding = 'UTF8';
SET standard_conforming_strings = on;
SELECT pg_catalog.set_config('search_path', '', false);
SET check_function_bodies = false;
SET xmloption = content;
SET client_min_messages = warning;
SET row_security = off;

SET default_tablespace = '';

SET default_table_access_method = heap;

--
-- TOC entry 222 (class 1259 OID 17443)
-- Name: client; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.client (
    client_id integer NOT NULL,
    name text NOT NULL,
    inn character varying(12) NOT NULL,
    email character varying(255) NOT NULL,
    is_blocked boolean DEFAULT false NOT NULL,
    CONSTRAINT chk_c_email CHECK (((email)::text ~ '^[a-zA-Z0-9]+@[a-zA-Z0-9]+\.[a-zA-Z]{2,}$'::text)),
    CONSTRAINT chk_c_format_inn CHECK (((inn)::text ~ '^[0-9]{10}$|^[0-9]{12}$'::text))
);


ALTER TABLE public.client OWNER TO postgres;

--
-- TOC entry 221 (class 1259 OID 17442)
-- Name: client_client_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

ALTER TABLE public.client ALTER COLUMN client_id ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME public.client_client_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- TOC entry 228 (class 1259 OID 17492)
-- Name: client_order; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.client_order (
    client_order_id integer NOT NULL,
    client_id integer NOT NULL,
    trading_company_id integer NOT NULL,
    name text NOT NULL,
    status_client_order character varying(255) DEFAULT 'в работе'::character varying NOT NULL,
    count integer NOT NULL,
    order_date date NOT NULL,
    planning_date date NOT NULL,
    actual_delivery_date date,
    CONSTRAINT chk_co_actual_date CHECK ((actual_delivery_date >= order_date)),
    CONSTRAINT chk_co_actual_delivery_date CHECK (((actual_delivery_date - planning_date) <= 30)),
    CONSTRAINT chk_co_count CHECK ((count > 0)),
    CONSTRAINT chk_co_planning_date CHECK ((planning_date >= order_date)),
    CONSTRAINT chk_status_client_order CHECK (((status_client_order)::text = ANY ((ARRAY['в работе'::character varying, 'доставлен'::character varying, 'подтвержден'::character varying, 'отменён'::character varying, 'завершен'::character varying])::text[])))
);


ALTER TABLE public.client_order OWNER TO postgres;

--
-- TOC entry 227 (class 1259 OID 17491)
-- Name: client_order_client_order_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

ALTER TABLE public.client_order ALTER COLUMN client_order_id ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME public.client_order_client_order_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- TOC entry 236 (class 1259 OID 17609)
-- Name: client_order_product; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.client_order_product (
    client_order_id integer NOT NULL,
    product_id integer NOT NULL,
    quantity integer NOT NULL,
    CONSTRAINT chk_quantity CHECK ((quantity > 0))
);


ALTER TABLE public.client_order_product OWNER TO postgres;

--
-- TOC entry 234 (class 1259 OID 17572)
-- Name: consignment; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.consignment (
    consignment_id integer NOT NULL,
    order_for_supplier_id integer NOT NULL,
    depot_id integer NOT NULL
);


ALTER TABLE public.consignment OWNER TO postgres;

--
-- TOC entry 233 (class 1259 OID 17571)
-- Name: consignment_consignment_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

ALTER TABLE public.consignment ALTER COLUMN consignment_id ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME public.consignment_consignment_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- TOC entry 235 (class 1259 OID 17590)
-- Name: consignment_product; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.consignment_product (
    consignment_id integer NOT NULL,
    product_id integer NOT NULL,
    count integer NOT NULL,
    CONSTRAINT chk_count CHECK ((count > 20))
);


ALTER TABLE public.consignment_product OWNER TO postgres;

--
-- TOC entry 232 (class 1259 OID 17556)
-- Name: depot; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.depot (
    depot_id integer NOT NULL,
    trading_company_id integer NOT NULL,
    capacity integer DEFAULT 1 NOT NULL,
    CONSTRAINT chk_capacity CHECK ((capacity > 0))
);


ALTER TABLE public.depot OWNER TO postgres;

--
-- TOC entry 231 (class 1259 OID 17555)
-- Name: depot_depot_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

ALTER TABLE public.depot ALTER COLUMN depot_id ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME public.depot_depot_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- TOC entry 230 (class 1259 OID 17524)
-- Name: order_for_supplier; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.order_for_supplier (
    order_for_supplier_id integer NOT NULL,
    trading_company_id integer NOT NULL,
    supplier_id integer NOT NULL,
    name text NOT NULL,
    status_supplier_order character varying(255) DEFAULT 'в обработке'::character varying NOT NULL,
    count integer NOT NULL,
    order_date date NOT NULL,
    planning_date date NOT NULL,
    actual_delivery_date date,
    CONSTRAINT chk_ofs_actual_date CHECK ((actual_delivery_date >= order_date)),
    CONSTRAINT chk_ofs_actual_delivery_date CHECK (((actual_delivery_date - planning_date) <= 30)),
    CONSTRAINT chk_ofs_count CHECK ((count > 0)),
    CONSTRAINT chk_ofs_planning_date CHECK ((planning_date >= order_date)),
    CONSTRAINT chk_status_supplier_order CHECK (((status_supplier_order)::text = ANY ((ARRAY['доставлен'::character varying, 'отправлен'::character varying, 'отменён'::character varying, 'нет в наличии'::character varying, 'в обработке'::character varying, 'создан'::character varying, 'подтвержден'::character varying, 'завершен'::character varying])::text[])))
);


ALTER TABLE public.order_for_supplier OWNER TO postgres;

--
-- TOC entry 229 (class 1259 OID 17523)
-- Name: order_for_supplier_order_for_supplier_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

ALTER TABLE public.order_for_supplier ALTER COLUMN order_for_supplier_id ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME public.order_for_supplier_order_for_supplier_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- TOC entry 226 (class 1259 OID 17480)
-- Name: product; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.product (
    product_id integer NOT NULL,
    name_of_product text NOT NULL,
    price numeric(12,2) NOT NULL,
    CONSTRAINT chk_price CHECK ((price > (0)::numeric))
);


ALTER TABLE public.product OWNER TO postgres;

--
-- TOC entry 225 (class 1259 OID 17479)
-- Name: product_product_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

ALTER TABLE public.product ALTER COLUMN product_id ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME public.product_product_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- TOC entry 224 (class 1259 OID 17461)
-- Name: supplier; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.supplier (
    supplier_id integer NOT NULL,
    name text NOT NULL,
    inn character varying(12) NOT NULL,
    email character varying(255) NOT NULL,
    type_product character varying(255) NOT NULL,
    is_blocked boolean DEFAULT false NOT NULL,
    CONSTRAINT chk_s_email CHECK (((email)::text ~ '^[a-zA-Z0-9]+@[a-zA-Z0-9]+\.[a-zA-Z]{2,}$'::text)),
    CONSTRAINT chk_s_format_inn CHECK (((inn)::text ~ '^[0-9]{10}$|^[0-9]{12}$'::text))
);


ALTER TABLE public.supplier OWNER TO postgres;

--
-- TOC entry 223 (class 1259 OID 17460)
-- Name: supplier_supplier_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

ALTER TABLE public.supplier ALTER COLUMN supplier_id ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME public.supplier_supplier_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- TOC entry 220 (class 1259 OID 17427)
-- Name: trading_company; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.trading_company (
    trading_company_id integer NOT NULL,
    name text NOT NULL,
    inn character varying(12) NOT NULL,
    email character varying(255) NOT NULL,
    CONSTRAINT chk_tc_email CHECK (((email)::text ~ '^[a-zA-Z0-9]+@[a-zA-Z0-9]+\.[a-zA-Z]{2,}$'::text)),
    CONSTRAINT chk_tc_format_inn CHECK (((inn)::text ~ '^[0-9]{10}$|^[0-9]{12}$'::text))
);


ALTER TABLE public.trading_company OWNER TO postgres;

--
-- TOC entry 219 (class 1259 OID 17426)
-- Name: trading_company_trading_company_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

ALTER TABLE public.trading_company ALTER COLUMN trading_company_id ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME public.trading_company_trading_company_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- TOC entry 4929 (class 2606 OID 17457)
-- Name: client pk_client_id; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.client
    ADD CONSTRAINT pk_client_id PRIMARY KEY (client_id);


--
-- TOC entry 4939 (class 2606 OID 17512)
-- Name: client_order pk_client_order_id; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.client_order
    ADD CONSTRAINT pk_client_order_id PRIMARY KEY (client_order_id);


--
-- TOC entry 4949 (class 2606 OID 17617)
-- Name: client_order_product pk_client_order_product; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.client_order_product
    ADD CONSTRAINT pk_client_order_product PRIMARY KEY (client_order_id, product_id);


--
-- TOC entry 4945 (class 2606 OID 17579)
-- Name: consignment pk_consignment_id; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.consignment
    ADD CONSTRAINT pk_consignment_id PRIMARY KEY (consignment_id);


--
-- TOC entry 4947 (class 2606 OID 17598)
-- Name: consignment_product pk_consignment_product; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.consignment_product
    ADD CONSTRAINT pk_consignment_product PRIMARY KEY (consignment_id, product_id);


--
-- TOC entry 4943 (class 2606 OID 17565)
-- Name: depot pk_depot_id; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.depot
    ADD CONSTRAINT pk_depot_id PRIMARY KEY (depot_id);


--
-- TOC entry 4941 (class 2606 OID 17544)
-- Name: order_for_supplier pk_order_for_supplier; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.order_for_supplier
    ADD CONSTRAINT pk_order_for_supplier PRIMARY KEY (order_for_supplier_id);


--
-- TOC entry 4937 (class 2606 OID 17490)
-- Name: product pk_product_id; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.product
    ADD CONSTRAINT pk_product_id PRIMARY KEY (product_id);


--
-- TOC entry 4933 (class 2606 OID 17476)
-- Name: supplier pk_supplier_id; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.supplier
    ADD CONSTRAINT pk_supplier_id PRIMARY KEY (supplier_id);


--
-- TOC entry 4925 (class 2606 OID 17439)
-- Name: trading_company pk_trading_company_id; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.trading_company
    ADD CONSTRAINT pk_trading_company_id PRIMARY KEY (trading_company_id);


--
-- TOC entry 4931 (class 2606 OID 17459)
-- Name: client uq_c_inn; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.client
    ADD CONSTRAINT uq_c_inn UNIQUE (inn);


--
-- TOC entry 4935 (class 2606 OID 17478)
-- Name: supplier uq_s_inn; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.supplier
    ADD CONSTRAINT uq_s_inn UNIQUE (inn);


--
-- TOC entry 4927 (class 2606 OID 17441)
-- Name: trading_company uq_tc_inn; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.trading_company
    ADD CONSTRAINT uq_tc_inn UNIQUE (inn);


--
-- TOC entry 4950 (class 2606 OID 17513)
-- Name: client_order fk_client_id; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.client_order
    ADD CONSTRAINT fk_client_id FOREIGN KEY (client_id) REFERENCES public.client(client_id) ON UPDATE CASCADE ON DELETE RESTRICT;


--
-- TOC entry 4959 (class 2606 OID 17618)
-- Name: client_order_product fk_client_order_id; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.client_order_product
    ADD CONSTRAINT fk_client_order_id FOREIGN KEY (client_order_id) REFERENCES public.client_order(client_order_id) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- TOC entry 4951 (class 2606 OID 17518)
-- Name: client_order fk_co_trading_company_id; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.client_order
    ADD CONSTRAINT fk_co_trading_company_id FOREIGN KEY (trading_company_id) REFERENCES public.trading_company(trading_company_id) ON UPDATE CASCADE ON DELETE RESTRICT;


--
-- TOC entry 4957 (class 2606 OID 17599)
-- Name: consignment_product fk_consignment_id; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.consignment_product
    ADD CONSTRAINT fk_consignment_id FOREIGN KEY (consignment_id) REFERENCES public.consignment(consignment_id) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- TOC entry 4960 (class 2606 OID 17623)
-- Name: client_order_product fk_cop_product_id; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.client_order_product
    ADD CONSTRAINT fk_cop_product_id FOREIGN KEY (product_id) REFERENCES public.product(product_id) ON UPDATE CASCADE ON DELETE RESTRICT;


--
-- TOC entry 4958 (class 2606 OID 17604)
-- Name: consignment_product fk_cp_product_id; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.consignment_product
    ADD CONSTRAINT fk_cp_product_id FOREIGN KEY (product_id) REFERENCES public.product(product_id) ON UPDATE CASCADE ON DELETE RESTRICT;


--
-- TOC entry 4954 (class 2606 OID 17566)
-- Name: depot fk_d_trading_company; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.depot
    ADD CONSTRAINT fk_d_trading_company FOREIGN KEY (trading_company_id) REFERENCES public.trading_company(trading_company_id) ON UPDATE CASCADE ON DELETE RESTRICT;


--
-- TOC entry 4955 (class 2606 OID 17585)
-- Name: consignment fk_depot_id; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.consignment
    ADD CONSTRAINT fk_depot_id FOREIGN KEY (depot_id) REFERENCES public.depot(depot_id) ON UPDATE CASCADE ON DELETE RESTRICT;


--
-- TOC entry 4952 (class 2606 OID 17545)
-- Name: order_for_supplier fk_ofs_trading_company_id; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.order_for_supplier
    ADD CONSTRAINT fk_ofs_trading_company_id FOREIGN KEY (trading_company_id) REFERENCES public.trading_company(trading_company_id) ON UPDATE CASCADE ON DELETE RESTRICT;


--
-- TOC entry 4956 (class 2606 OID 17580)
-- Name: consignment fk_order_for_supplier_id; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.consignment
    ADD CONSTRAINT fk_order_for_supplier_id FOREIGN KEY (order_for_supplier_id) REFERENCES public.order_for_supplier(order_for_supplier_id) ON UPDATE CASCADE ON DELETE RESTRICT;


--
-- TOC entry 4953 (class 2606 OID 17550)
-- Name: order_for_supplier fk_supplier_id; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.order_for_supplier
    ADD CONSTRAINT fk_supplier_id FOREIGN KEY (supplier_id) REFERENCES public.supplier(supplier_id) ON UPDATE CASCADE ON DELETE RESTRICT;


-- Completed on 2026-12-03 17:47:29

--
-- PostgreSQL database dump complete
--

\unrestrict qI9PgvsaJxBqv3DlKF90k8b7f5QZyXohjw7I5yte0j9KcFuwmwYbRS4EAsT1aFy

