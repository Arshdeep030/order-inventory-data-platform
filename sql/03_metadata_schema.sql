--
-- PostgreSQL database dump
--

\restrict wtc9n5yZaIC2S2BntarspsU4Di7d3i1xkrBaZCr5xT4FDZXvg5eVaOJdnzYLgHR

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
-- Name: metadata; Type: SCHEMA; Schema: -; Owner: -
--

CREATE SCHEMA metadata;


SET default_tablespace = '';

SET default_table_access_method = heap;

--
-- Name: watermark_control; Type: TABLE; Schema: metadata; Owner: -
--

CREATE TABLE metadata.watermark_control (
    pipeline_name character varying(100) NOT NULL,
    last_change_id bigint NOT NULL,
    updated_at timestamp with time zone DEFAULT now()
);


--
-- Name: watermark_control watermark_control_pkey; Type: CONSTRAINT; Schema: metadata; Owner: -
--

ALTER TABLE ONLY metadata.watermark_control
    ADD CONSTRAINT watermark_control_pkey PRIMARY KEY (pipeline_name);


--
-- PostgreSQL database dump complete
--

\unrestrict wtc9n5yZaIC2S2BntarspsU4Di7d3i1xkrBaZCr5xT4FDZXvg5eVaOJdnzYLgHR

