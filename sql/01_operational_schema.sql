--
-- PostgreSQL database dump
--

\restrict sblyDy09I5Db7wywQmGS7oiOXaNBeJ1vP7zJm8lhKAuOYrOuMp8W4zFThHCLG0f

-- Dumped from database version 18.7
-- Dumped by pg_dump version 19.0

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

--
-- Name: operational; Type: SCHEMA; Schema: -; Owner: -
--

CREATE SCHEMA operational;


SET default_tablespace = '';

SET default_table_access_method = heap;

--
-- Name: customers; Type: TABLE; Schema: operational; Owner: -
--

CREATE TABLE operational.customers (
    customer_id bigint NOT NULL,
    first_name character varying(100) NOT NULL,
    last_name character varying(100) NOT NULL,
    email character varying(255) NOT NULL,
    phone character varying(30),
    city character varying(100),
    province character varying(100),
    country character varying(100),
    created_at timestamp with time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    updated_at timestamp with time zone DEFAULT CURRENT_TIMESTAMP NOT NULL
);


--
-- Name: inventory; Type: TABLE; Schema: operational; Owner: -
--

CREATE TABLE operational.inventory (
    product_id bigint NOT NULL,
    quantity_available integer NOT NULL,
    created_at timestamp with time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    updated_at timestamp with time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    CONSTRAINT inventory_quantity_available_check CHECK ((quantity_available >= 0))
);


--
-- Name: order_items; Type: TABLE; Schema: operational; Owner: -
--

CREATE TABLE operational.order_items (
    order_item_id bigint NOT NULL,
    order_id bigint NOT NULL,
    product_id bigint NOT NULL,
    quantity integer NOT NULL,
    unit_price numeric(12,2) NOT NULL,
    created_at timestamp with time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    updated_at timestamp with time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    CONSTRAINT order_items_quantity_check CHECK ((quantity > 0)),
    CONSTRAINT order_items_unit_price_check CHECK ((unit_price >= (0)::numeric))
);


--
-- Name: orders; Type: TABLE; Schema: operational; Owner: -
--

CREATE TABLE operational.orders (
    order_id bigint NOT NULL,
    customer_id bigint NOT NULL,
    order_status character varying(50) NOT NULL,
    order_date timestamp with time zone NOT NULL,
    total_amount numeric(12,2) NOT NULL,
    created_at timestamp with time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    updated_at timestamp with time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    CONSTRAINT orders_total_amount_check CHECK ((total_amount >= (0)::numeric))
);


--
-- Name: payments; Type: TABLE; Schema: operational; Owner: -
--

CREATE TABLE operational.payments (
    payment_id bigint NOT NULL,
    order_id bigint NOT NULL,
    payment_method character varying(50) NOT NULL,
    payment_status character varying(50) NOT NULL,
    amount numeric(12,2) NOT NULL,
    payment_date timestamp with time zone,
    created_at timestamp with time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    updated_at timestamp with time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    CONSTRAINT payments_amount_check CHECK ((amount >= (0)::numeric))
);


--
-- Name: products; Type: TABLE; Schema: operational; Owner: -
--

CREATE TABLE operational.products (
    product_id bigint NOT NULL,
    product_name character varying(255) NOT NULL,
    category character varying(100),
    price numeric(12,2) NOT NULL,
    is_active boolean DEFAULT true NOT NULL,
    created_at timestamp with time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    updated_at timestamp with time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    CONSTRAINT products_price_check CHECK ((price >= (0)::numeric))
);


--
-- Name: customers customers_email_key; Type: CONSTRAINT; Schema: operational; Owner: -
--

ALTER TABLE ONLY operational.customers
    ADD CONSTRAINT customers_email_key UNIQUE (email);


--
-- Name: customers customers_pkey; Type: CONSTRAINT; Schema: operational; Owner: -
--

ALTER TABLE ONLY operational.customers
    ADD CONSTRAINT customers_pkey PRIMARY KEY (customer_id);


--
-- Name: inventory inventory_pkey; Type: CONSTRAINT; Schema: operational; Owner: -
--

ALTER TABLE ONLY operational.inventory
    ADD CONSTRAINT inventory_pkey PRIMARY KEY (product_id);


--
-- Name: order_items order_items_pkey; Type: CONSTRAINT; Schema: operational; Owner: -
--

ALTER TABLE ONLY operational.order_items
    ADD CONSTRAINT order_items_pkey PRIMARY KEY (order_item_id);


--
-- Name: orders orders_pkey; Type: CONSTRAINT; Schema: operational; Owner: -
--

ALTER TABLE ONLY operational.orders
    ADD CONSTRAINT orders_pkey PRIMARY KEY (order_id);


--
-- Name: payments payments_pkey; Type: CONSTRAINT; Schema: operational; Owner: -
--

ALTER TABLE ONLY operational.payments
    ADD CONSTRAINT payments_pkey PRIMARY KEY (payment_id);


--
-- Name: products products_pkey; Type: CONSTRAINT; Schema: operational; Owner: -
--

ALTER TABLE ONLY operational.products
    ADD CONSTRAINT products_pkey PRIMARY KEY (product_id);


--
-- Name: idx_customers_updated_at; Type: INDEX; Schema: operational; Owner: -
--

CREATE INDEX idx_customers_updated_at ON operational.customers USING btree (updated_at);


--
-- Name: idx_inventory_updated_at; Type: INDEX; Schema: operational; Owner: -
--

CREATE INDEX idx_inventory_updated_at ON operational.inventory USING btree (updated_at);


--
-- Name: idx_order_items_updated_at; Type: INDEX; Schema: operational; Owner: -
--

CREATE INDEX idx_order_items_updated_at ON operational.order_items USING btree (updated_at);


--
-- Name: idx_orders_updated_at; Type: INDEX; Schema: operational; Owner: -
--

CREATE INDEX idx_orders_updated_at ON operational.orders USING btree (updated_at);


--
-- Name: idx_payments_updated_at; Type: INDEX; Schema: operational; Owner: -
--

CREATE INDEX idx_payments_updated_at ON operational.payments USING btree (updated_at);


--
-- Name: idx_products_updated_at; Type: INDEX; Schema: operational; Owner: -
--

CREATE INDEX idx_products_updated_at ON operational.products USING btree (updated_at);


--
-- Name: inventory inventory_product_id_fkey; Type: FK CONSTRAINT; Schema: operational; Owner: -
--

ALTER TABLE ONLY operational.inventory
    ADD CONSTRAINT inventory_product_id_fkey FOREIGN KEY (product_id) REFERENCES operational.products(product_id);


--
-- Name: order_items order_items_order_id_fkey; Type: FK CONSTRAINT; Schema: operational; Owner: -
--

ALTER TABLE ONLY operational.order_items
    ADD CONSTRAINT order_items_order_id_fkey FOREIGN KEY (order_id) REFERENCES operational.orders(order_id);


--
-- Name: order_items order_items_product_id_fkey; Type: FK CONSTRAINT; Schema: operational; Owner: -
--

ALTER TABLE ONLY operational.order_items
    ADD CONSTRAINT order_items_product_id_fkey FOREIGN KEY (product_id) REFERENCES operational.products(product_id);


--
-- Name: orders orders_customer_id_fkey; Type: FK CONSTRAINT; Schema: operational; Owner: -
--

ALTER TABLE ONLY operational.orders
    ADD CONSTRAINT orders_customer_id_fkey FOREIGN KEY (customer_id) REFERENCES operational.customers(customer_id);


--
-- Name: payments payments_order_id_fkey; Type: FK CONSTRAINT; Schema: operational; Owner: -
--

ALTER TABLE ONLY operational.payments
    ADD CONSTRAINT payments_order_id_fkey FOREIGN KEY (order_id) REFERENCES operational.orders(order_id);


--
-- PostgreSQL database dump complete
--

\unrestrict sblyDy09I5Db7wywQmGS7oiOXaNBeJ1vP7zJm8lhKAuOYrOuMp8W4zFThHCLG0f

