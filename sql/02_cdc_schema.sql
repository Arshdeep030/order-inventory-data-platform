--
-- PostgreSQL database dump
--

\restrict Jnji7oKZfnbPUganhYWkawmZHFxOahCHcQ76b2HlB21wh2wUtPG8BSmsrQB3pd8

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
-- Name: cdc; Type: SCHEMA; Schema: -; Owner: -
--

CREATE SCHEMA cdc;


SET default_tablespace = '';

SET default_table_access_method = heap;

--
-- Name: change_log; Type: TABLE; Schema: cdc; Owner: -
--

CREATE TABLE cdc.change_log (
    change_id bigint NOT NULL,
    table_name character varying(100) NOT NULL,
    record_id bigint NOT NULL,
    operation character varying(10) NOT NULL,
    change_timestamp timestamp with time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    record_data jsonb,
    CONSTRAINT change_log_operation_check CHECK (((operation)::text = ANY ((ARRAY['INSERT'::character varying, 'UPDATE'::character varying, 'DELETE'::character varying])::text[])))
);


--
-- Name: change_log_change_id_seq; Type: SEQUENCE; Schema: cdc; Owner: -
--

ALTER TABLE cdc.change_log ALTER COLUMN change_id ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME cdc.change_log_change_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- Name: change_log change_log_pkey; Type: CONSTRAINT; Schema: cdc; Owner: -
--

ALTER TABLE ONLY cdc.change_log
    ADD CONSTRAINT change_log_pkey PRIMARY KEY (change_id);


--
-- Name: idx_change_log_timestamp; Type: INDEX; Schema: cdc; Owner: -
--

CREATE INDEX idx_change_log_timestamp ON cdc.change_log USING btree (change_timestamp);


--
-- PostgreSQL database dump complete
--

\unrestrict Jnji7oKZfnbPUganhYWkawmZHFxOahCHcQ76b2HlB21wh2wUtPG8BSmsrQB3pd8

