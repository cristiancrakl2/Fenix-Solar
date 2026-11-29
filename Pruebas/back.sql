--
-- PostgreSQL database cluster dump
--

-- Started on 2026-11-24 07:20:07

\restrict PcVvfSAJgfNVM7cbjSmkf4LaEczn9Hne2QXPVeEfyXr8RRTGNI1OqT96KHtmwsO

SET default_transaction_read_only = off;

SET client_encoding = 'UTF8';
SET standard_conforming_strings = on;

--
-- Roles
--

CREATE ROLE postgres;
ALTER ROLE postgres WITH SUPERUSER INHERIT CREATEROLE CREATEDB LOGIN REPLICATION BYPASSRLS PASSWORD 'SCRAM-SHA-256$4096:Q23hV6w08wRLSoGcPQWTJw==$jBCYF1tgIN2hJ0Hlosog7hcJsc28MxghdvpsElwofvc=:pNs3wqDkRx1BncjdRES8lFWGtpJ5aUJ38zhRwNSkSsg=';

--
-- User Configurations
--








\unrestrict PcVvfSAJgfNVM7cbjSmkf4LaEczn9Hne2QXPVeEfyXr8RRTGNI1OqT96KHtmwsO

--
-- Databases
--

--
-- Database "template1" dump
--

\connect template1

--
-- PostgreSQL database dump
--

\restrict zRhHgjrIa1iINSiROqvRvNm0XxGd6dpXyqnWYHnDPexiAHUyBnhxWQNkoTy9HW6

-- Dumped from database version 18.6
-- Dumped by pg_dump version 18.6

-- Started on 2026-11-24 07:20:07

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

-- Completed on 2026-11-24 07:20:07

--
-- PostgreSQL database dump complete
--

\unrestrict zRhHgjrIa1iINSiROqvRvNm0XxGd6dpXyqnWYHnDPexiAHUyBnhxWQNkoTy9HW6

--
-- Database "postgres" dump
--

\connect postgres

--
-- PostgreSQL database dump
--

\restrict hMoAJApognfQe6JvaLjZeabAd7Tqu0ewJDhnccAbWq6RKCLbQRvW2D9zQD7vpsu

-- Dumped from database version 18.6
-- Dumped by pg_dump version 18.6

-- Started on 2026-11-24 07:20:07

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
-- TOC entry 6 (class 2615 OID 16388)
-- Name: fenix-solar; Type: SCHEMA; Schema: -; Owner: postgres
--

CREATE SCHEMA "fenix-solar";


ALTER SCHEMA "fenix-solar" OWNER TO postgres;

SET default_tablespace = '';

SET default_table_access_method = heap;

--
-- TOC entry 225 (class 1259 OID 16426)
-- Name: alertas; Type: TABLE; Schema: fenix-solar; Owner: postgres
--

CREATE TABLE "fenix-solar".alertas (
    id bigint NOT NULL,
    dispositivo_id bigint NOT NULL,
    medicion_id bigint,
    tipo character varying(40) NOT NULL,
    nivel character varying(20) NOT NULL,
    mensaje text NOT NULL,
    estado character varying(20) DEFAULT 'activa'::character varying NOT NULL,
    creada_en timestamp with time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    resuelta_en timestamp with time zone,
    CONSTRAINT alertas_estado_check CHECK (((estado)::text = ANY ((ARRAY['activa'::character varying, 'revisada'::character varying, 'resuelta'::character varying])::text[]))),
    CONSTRAINT alertas_nivel_check CHECK (((nivel)::text = ANY ((ARRAY['informativa'::character varying, 'advertencia'::character varying, 'critica'::character varying])::text[])))
);


ALTER TABLE "fenix-solar".alertas OWNER TO postgres;

--
-- TOC entry 224 (class 1259 OID 16425)
-- Name: alertas_id_seq; Type: SEQUENCE; Schema: fenix-solar; Owner: postgres
--

ALTER TABLE "fenix-solar".alertas ALTER COLUMN id ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME "fenix-solar".alertas_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- TOC entry 232 (class 1259 OID 16503)
-- Name: cache; Type: TABLE; Schema: fenix-solar; Owner: postgres
--

CREATE TABLE "fenix-solar".cache (
    key character varying(255) NOT NULL,
    value text NOT NULL,
    expiration integer NOT NULL
);


ALTER TABLE "fenix-solar".cache OWNER TO postgres;

--
-- TOC entry 233 (class 1259 OID 16514)
-- Name: cache_locks; Type: TABLE; Schema: fenix-solar; Owner: postgres
--

CREATE TABLE "fenix-solar".cache_locks (
    key character varying(255) NOT NULL,
    owner character varying(255) NOT NULL,
    expiration integer NOT NULL
);


ALTER TABLE "fenix-solar".cache_locks OWNER TO postgres;

--
-- TOC entry 242 (class 1259 OID 16593)
-- Name: configuraciones; Type: TABLE; Schema: fenix-solar; Owner: postgres
--

CREATE TABLE "fenix-solar".configuraciones (
    id bigint NOT NULL,
    clave character varying(60) NOT NULL,
    valor text NOT NULL,
    created_at timestamp(0) without time zone,
    updated_at timestamp(0) without time zone
);


ALTER TABLE "fenix-solar".configuraciones OWNER TO postgres;

--
-- TOC entry 241 (class 1259 OID 16592)
-- Name: configuraciones_id_seq; Type: SEQUENCE; Schema: fenix-solar; Owner: postgres
--

CREATE SEQUENCE "fenix-solar".configuraciones_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE "fenix-solar".configuraciones_id_seq OWNER TO postgres;

--
-- TOC entry 5061 (class 0 OID 0)
-- Dependencies: 241
-- Name: configuraciones_id_seq; Type: SEQUENCE OWNED BY; Schema: fenix-solar; Owner: postgres
--

ALTER SEQUENCE "fenix-solar".configuraciones_id_seq OWNED BY "fenix-solar".configuraciones.id;


--
-- TOC entry 221 (class 1259 OID 16390)
-- Name: dispositivos; Type: TABLE; Schema: fenix-solar; Owner: postgres
--

CREATE TABLE "fenix-solar".dispositivos (
    id bigint NOT NULL,
    nombre character varying(100) NOT NULL,
    codigo character varying(50) NOT NULL,
    ubicacion character varying(150),
    estado character varying(20) DEFAULT 'activo'::character varying NOT NULL,
    creado_en timestamp with time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    CONSTRAINT dispositivos_estado_check CHECK (((estado)::text = ANY ((ARRAY['activo'::character varying, 'inactivo'::character varying, 'mantenimiento'::character varying])::text[])))
);


ALTER TABLE "fenix-solar".dispositivos OWNER TO postgres;

--
-- TOC entry 220 (class 1259 OID 16389)
-- Name: dispositivos_id_seq; Type: SEQUENCE; Schema: fenix-solar; Owner: postgres
--

ALTER TABLE "fenix-solar".dispositivos ALTER COLUMN id ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME "fenix-solar".dispositivos_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- TOC entry 238 (class 1259 OID 16556)
-- Name: failed_jobs; Type: TABLE; Schema: fenix-solar; Owner: postgres
--

CREATE TABLE "fenix-solar".failed_jobs (
    id bigint NOT NULL,
    uuid character varying(255) NOT NULL,
    connection text NOT NULL,
    queue text NOT NULL,
    payload text NOT NULL,
    exception text NOT NULL,
    failed_at timestamp(0) without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL
);


ALTER TABLE "fenix-solar".failed_jobs OWNER TO postgres;

--
-- TOC entry 237 (class 1259 OID 16555)
-- Name: failed_jobs_id_seq; Type: SEQUENCE; Schema: fenix-solar; Owner: postgres
--

CREATE SEQUENCE "fenix-solar".failed_jobs_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE "fenix-solar".failed_jobs_id_seq OWNER TO postgres;

--
-- TOC entry 5062 (class 0 OID 0)
-- Dependencies: 237
-- Name: failed_jobs_id_seq; Type: SEQUENCE OWNED BY; Schema: fenix-solar; Owner: postgres
--

ALTER SEQUENCE "fenix-solar".failed_jobs_id_seq OWNED BY "fenix-solar".failed_jobs.id;


--
-- TOC entry 236 (class 1259 OID 16541)
-- Name: job_batches; Type: TABLE; Schema: fenix-solar; Owner: postgres
--

CREATE TABLE "fenix-solar".job_batches (
    id character varying(255) NOT NULL,
    name character varying(255) NOT NULL,
    total_jobs integer NOT NULL,
    pending_jobs integer NOT NULL,
    failed_jobs integer NOT NULL,
    failed_job_ids text NOT NULL,
    options text,
    cancelled_at integer,
    created_at integer NOT NULL,
    finished_at integer
);


ALTER TABLE "fenix-solar".job_batches OWNER TO postgres;

--
-- TOC entry 235 (class 1259 OID 16526)
-- Name: jobs; Type: TABLE; Schema: fenix-solar; Owner: postgres
--

CREATE TABLE "fenix-solar".jobs (
    id bigint NOT NULL,
    queue character varying(255) NOT NULL,
    payload text NOT NULL,
    attempts smallint NOT NULL,
    reserved_at integer,
    available_at integer NOT NULL,
    created_at integer NOT NULL
);


ALTER TABLE "fenix-solar".jobs OWNER TO postgres;

--
-- TOC entry 234 (class 1259 OID 16525)
-- Name: jobs_id_seq; Type: SEQUENCE; Schema: fenix-solar; Owner: postgres
--

CREATE SEQUENCE "fenix-solar".jobs_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE "fenix-solar".jobs_id_seq OWNER TO postgres;

--
-- TOC entry 5063 (class 0 OID 0)
-- Dependencies: 234
-- Name: jobs_id_seq; Type: SEQUENCE OWNED BY; Schema: fenix-solar; Owner: postgres
--

ALTER SEQUENCE "fenix-solar".jobs_id_seq OWNED BY "fenix-solar".jobs.id;


--
-- TOC entry 223 (class 1259 OID 16406)
-- Name: mediciones; Type: TABLE; Schema: fenix-solar; Owner: postgres
--

CREATE TABLE "fenix-solar".mediciones (
    id bigint NOT NULL,
    dispositivo_id bigint NOT NULL,
    temperatura_c numeric(5,2),
    humedad_pct numeric(5,2),
    humo_valor integer,
    origen character varying(30) DEFAULT 'arduino'::character varying NOT NULL,
    registrada_en timestamp with time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    mq4_analogico smallint,
    mq4_digital smallint,
    gas_detectado boolean,
    fuego_analogico smallint,
    fuego_digital smallint,
    fuego_detectado boolean,
    CONSTRAINT mediciones_humedad_pct_check CHECK (((humedad_pct IS NULL) OR ((humedad_pct >= (0)::numeric) AND (humedad_pct <= (100)::numeric)))),
    CONSTRAINT mediciones_humo_valor_check CHECK (((humo_valor IS NULL) OR (humo_valor >= 0))),
    CONSTRAINT mediciones_temperatura_c_check CHECK (((temperatura_c IS NULL) OR ((temperatura_c >= ('-50'::integer)::numeric) AND (temperatura_c <= (150)::numeric))))
);


ALTER TABLE "fenix-solar".mediciones OWNER TO postgres;

--
-- TOC entry 222 (class 1259 OID 16405)
-- Name: mediciones_id_seq; Type: SEQUENCE; Schema: fenix-solar; Owner: postgres
--

ALTER TABLE "fenix-solar".mediciones ALTER COLUMN id ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME "fenix-solar".mediciones_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- TOC entry 227 (class 1259 OID 16458)
-- Name: migrations; Type: TABLE; Schema: fenix-solar; Owner: postgres
--

CREATE TABLE "fenix-solar".migrations (
    id integer NOT NULL,
    migration character varying(255) NOT NULL,
    batch integer NOT NULL
);


ALTER TABLE "fenix-solar".migrations OWNER TO postgres;

--
-- TOC entry 226 (class 1259 OID 16457)
-- Name: migrations_id_seq; Type: SEQUENCE; Schema: fenix-solar; Owner: postgres
--

CREATE SEQUENCE "fenix-solar".migrations_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE "fenix-solar".migrations_id_seq OWNER TO postgres;

--
-- TOC entry 5064 (class 0 OID 0)
-- Dependencies: 226
-- Name: migrations_id_seq; Type: SEQUENCE OWNED BY; Schema: fenix-solar; Owner: postgres
--

ALTER SEQUENCE "fenix-solar".migrations_id_seq OWNED BY "fenix-solar".migrations.id;


--
-- TOC entry 230 (class 1259 OID 16482)
-- Name: password_reset_tokens; Type: TABLE; Schema: fenix-solar; Owner: postgres
--

CREATE TABLE "fenix-solar".password_reset_tokens (
    email character varying(255) NOT NULL,
    token character varying(255) NOT NULL,
    created_at timestamp(0) without time zone
);


ALTER TABLE "fenix-solar".password_reset_tokens OWNER TO postgres;

--
-- TOC entry 240 (class 1259 OID 16575)
-- Name: personal_access_tokens; Type: TABLE; Schema: fenix-solar; Owner: postgres
--

CREATE TABLE "fenix-solar".personal_access_tokens (
    id bigint NOT NULL,
    tokenable_type character varying(255) NOT NULL,
    tokenable_id bigint NOT NULL,
    name text NOT NULL,
    token character varying(64) NOT NULL,
    abilities text,
    last_used_at timestamp(0) without time zone,
    expires_at timestamp(0) without time zone,
    created_at timestamp(0) without time zone,
    updated_at timestamp(0) without time zone
);


ALTER TABLE "fenix-solar".personal_access_tokens OWNER TO postgres;

--
-- TOC entry 239 (class 1259 OID 16574)
-- Name: personal_access_tokens_id_seq; Type: SEQUENCE; Schema: fenix-solar; Owner: postgres
--

CREATE SEQUENCE "fenix-solar".personal_access_tokens_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE "fenix-solar".personal_access_tokens_id_seq OWNER TO postgres;

--
-- TOC entry 5065 (class 0 OID 0)
-- Dependencies: 239
-- Name: personal_access_tokens_id_seq; Type: SEQUENCE OWNED BY; Schema: fenix-solar; Owner: postgres
--

ALTER SEQUENCE "fenix-solar".personal_access_tokens_id_seq OWNED BY "fenix-solar".personal_access_tokens.id;


--
-- TOC entry 231 (class 1259 OID 16491)
-- Name: sessions; Type: TABLE; Schema: fenix-solar; Owner: postgres
--

CREATE TABLE "fenix-solar".sessions (
    id character varying(255) NOT NULL,
    user_id bigint,
    ip_address character varying(45),
    user_agent text,
    payload text NOT NULL,
    last_activity integer NOT NULL
);


ALTER TABLE "fenix-solar".sessions OWNER TO postgres;

--
-- TOC entry 229 (class 1259 OID 16468)
-- Name: users; Type: TABLE; Schema: fenix-solar; Owner: postgres
--

CREATE TABLE "fenix-solar".users (
    id bigint NOT NULL,
    name character varying(255) NOT NULL,
    email character varying(255) NOT NULL,
    email_verified_at timestamp(0) without time zone,
    password character varying(255) NOT NULL,
    remember_token character varying(100),
    created_at timestamp(0) without time zone,
    updated_at timestamp(0) without time zone
);


ALTER TABLE "fenix-solar".users OWNER TO postgres;

--
-- TOC entry 228 (class 1259 OID 16467)
-- Name: users_id_seq; Type: SEQUENCE; Schema: fenix-solar; Owner: postgres
--

CREATE SEQUENCE "fenix-solar".users_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE "fenix-solar".users_id_seq OWNER TO postgres;

--
-- TOC entry 5066 (class 0 OID 0)
-- Dependencies: 228
-- Name: users_id_seq; Type: SEQUENCE OWNED BY; Schema: fenix-solar; Owner: postgres
--

ALTER SEQUENCE "fenix-solar".users_id_seq OWNED BY "fenix-solar".users.id;


--
-- TOC entry 4828 (class 2604 OID 16596)
-- Name: configuraciones id; Type: DEFAULT; Schema: fenix-solar; Owner: postgres
--

ALTER TABLE ONLY "fenix-solar".configuraciones ALTER COLUMN id SET DEFAULT nextval('"fenix-solar".configuraciones_id_seq'::regclass);


--
-- TOC entry 4825 (class 2604 OID 16559)
-- Name: failed_jobs id; Type: DEFAULT; Schema: fenix-solar; Owner: postgres
--

ALTER TABLE ONLY "fenix-solar".failed_jobs ALTER COLUMN id SET DEFAULT nextval('"fenix-solar".failed_jobs_id_seq'::regclass);


--
-- TOC entry 4824 (class 2604 OID 16529)
-- Name: jobs id; Type: DEFAULT; Schema: fenix-solar; Owner: postgres
--

ALTER TABLE ONLY "fenix-solar".jobs ALTER COLUMN id SET DEFAULT nextval('"fenix-solar".jobs_id_seq'::regclass);


--
-- TOC entry 4822 (class 2604 OID 16461)
-- Name: migrations id; Type: DEFAULT; Schema: fenix-solar; Owner: postgres
--

ALTER TABLE ONLY "fenix-solar".migrations ALTER COLUMN id SET DEFAULT nextval('"fenix-solar".migrations_id_seq'::regclass);


--
-- TOC entry 4827 (class 2604 OID 16578)
-- Name: personal_access_tokens id; Type: DEFAULT; Schema: fenix-solar; Owner: postgres
--

ALTER TABLE ONLY "fenix-solar".personal_access_tokens ALTER COLUMN id SET DEFAULT nextval('"fenix-solar".personal_access_tokens_id_seq'::regclass);


--
-- TOC entry 4823 (class 2604 OID 16471)
-- Name: users id; Type: DEFAULT; Schema: fenix-solar; Owner: postgres
--

ALTER TABLE ONLY "fenix-solar".users ALTER COLUMN id SET DEFAULT nextval('"fenix-solar".users_id_seq'::regclass);


--
-- TOC entry 5038 (class 0 OID 16426)
-- Dependencies: 225
-- Data for Name: alertas; Type: TABLE DATA; Schema: fenix-solar; Owner: postgres
--

COPY "fenix-solar".alertas (id, dispositivo_id, medicion_id, tipo, nivel, mensaje, estado, creada_en, resuelta_en) FROM stdin;
1	1	102	humedad	advertencia	Humedad de 0 % fuera del rango académico configurado.	resuelta	2026-11-23 23:46:32-05	2026-11-23 23:46:34-05
2	1	215	gas_metano	critica	El módulo MQ-4 indicó detección de gas; verifica el entorno y el módulo.	resuelta	2026-11-23 23:55:52-05	2026-11-23 23:55:52-05
5	1	248	gas_metano	critica	El módulo MQ-4 indicó detección de gas; verifica el entorno y el módulo.	resuelta	2026-11-23 23:56:32-05	2026-11-23 23:56:49-05
3	1	336	fuego_infrarrojo	critica	El sensor infrarrojo indicó una posible llama; verifica el entorno y el módulo.	activa	2026-11-23 23:55:52-05	\N
6	1	251	gas_metano	critica	El módulo MQ-4 indicó detección de gas; verifica el entorno y el módulo.	resuelta	2026-11-23 23:56:51-05	2026-11-23 23:56:55-05
9	1	307	gas_metano	critica	El módulo MQ-4 indicó detección de gas; verifica el entorno y el módulo.	resuelta	2026-11-23 23:58:50-05	2026-11-23 23:58:54-05
7	1	254	gas_metano	critica	El módulo MQ-4 indicó detección de gas; verifica el entorno y el módulo.	resuelta	2026-11-23 23:56:59-05	2026-11-23 23:57:01-05
4	1	239	gas_metano	critica	El módulo MQ-4 indicó detección de gas; verifica el entorno y el módulo.	resuelta	2026-11-23 23:56:27-05	2026-11-23 23:56:29-05
8	1	257	gas_metano	critica	El módulo MQ-4 indicó detección de gas; verifica el entorno y el módulo.	resuelta	2026-11-23 23:57:04-05	2026-11-23 23:57:08-05
\.


--
-- TOC entry 5045 (class 0 OID 16503)
-- Dependencies: 232
-- Data for Name: cache; Type: TABLE DATA; Schema: fenix-solar; Owner: postgres
--

COPY "fenix-solar".cache (key, value, expiration) FROM stdin;
laravel-cache-5c785c036466adea360111aa28563bfd556b5fba:timer	i:1795496418;	1795496418
laravel-cache-5c785c036466adea360111aa28563bfd556b5fba	i:2;	1795496418
\.


--
-- TOC entry 5046 (class 0 OID 16514)
-- Dependencies: 233
-- Data for Name: cache_locks; Type: TABLE DATA; Schema: fenix-solar; Owner: postgres
--

COPY "fenix-solar".cache_locks (key, owner, expiration) FROM stdin;
\.


--
-- TOC entry 5055 (class 0 OID 16593)
-- Dependencies: 242
-- Data for Name: configuraciones; Type: TABLE DATA; Schema: fenix-solar; Owner: postgres
--

COPY "fenix-solar".configuraciones (id, clave, valor, created_at, updated_at) FROM stdin;
\.


--
-- TOC entry 5034 (class 0 OID 16390)
-- Dependencies: 221
-- Data for Name: dispositivos; Type: TABLE DATA; Schema: fenix-solar; Owner: postgres
--

COPY "fenix-solar".dispositivos (id, nombre, codigo, ubicacion, estado, creado_en) FROM stdin;
1	Arduino Fenix Solar	FENIX-001	Zona de monitoreo	activo	2026-11-23 23:42:52-05
\.


--
-- TOC entry 5051 (class 0 OID 16556)
-- Dependencies: 238
-- Data for Name: failed_jobs; Type: TABLE DATA; Schema: fenix-solar; Owner: postgres
--

COPY "fenix-solar".failed_jobs (id, uuid, connection, queue, payload, exception, failed_at) FROM stdin;
\.


--
-- TOC entry 5049 (class 0 OID 16541)
-- Dependencies: 236
-- Data for Name: job_batches; Type: TABLE DATA; Schema: fenix-solar; Owner: postgres
--

COPY "fenix-solar".job_batches (id, name, total_jobs, pending_jobs, failed_jobs, failed_job_ids, options, cancelled_at, created_at, finished_at) FROM stdin;
\.


--
-- TOC entry 5048 (class 0 OID 16526)
-- Dependencies: 235
-- Data for Name: jobs; Type: TABLE DATA; Schema: fenix-solar; Owner: postgres
--

COPY "fenix-solar".jobs (id, queue, payload, attempts, reserved_at, available_at, created_at) FROM stdin;
\.


--
-- TOC entry 5036 (class 0 OID 16406)
-- Dependencies: 223
-- Data for Name: mediciones; Type: TABLE DATA; Schema: fenix-solar; Owner: postgres
--

COPY "fenix-solar".mediciones (id, dispositivo_id, temperatura_c, humedad_pct, humo_valor, origen, registrada_en, mq4_analogico, mq4_digital, gas_detectado, fuego_analogico, fuego_digital, fuego_detectado) FROM stdin;
1	1	29.10	59.00	\N	arduino	2026-11-23 23:42:53-05	248	1	f	220	1	f
2	1	29.10	59.00	\N	arduino	2026-11-23 23:42:55-05	265	1	f	234	1	f
3	1	29.10	59.00	\N	arduino	2026-11-23 23:42:57-05	247	1	f	219	1	f
4	1	29.10	59.00	\N	arduino	2026-11-23 23:43:00-05	256	1	f	227	1	f
5	1	29.10	59.00	\N	arduino	2026-11-23 23:43:02-05	255	1	f	226	1	f
6	1	29.00	59.00	\N	arduino	2026-11-23 23:43:04-05	258	1	f	230	1	f
7	1	29.00	59.00	\N	arduino	2026-11-23 23:43:06-05	274	1	f	242	1	f
8	1	29.00	59.00	\N	arduino	2026-11-23 23:43:08-05	254	1	f	229	1	f
9	1	29.00	59.00	\N	arduino	2026-11-23 23:43:10-05	347	1	f	335	1	f
10	1	29.00	59.00	\N	arduino	2026-11-23 23:43:12-05	532	1	f	558	1	f
11	1	29.00	59.00	\N	arduino	2026-11-23 23:43:14-05	615	1	f	649	1	f
12	1	29.00	59.00	\N	arduino	2026-11-23 23:43:17-05	652	1	f	699	1	f
13	1	29.00	59.00	\N	arduino	2026-11-23 23:43:19-05	627	1	f	671	1	f
14	1	29.00	59.00	\N	arduino	2026-11-23 23:43:21-05	650	1	f	692	1	f
15	1	29.00	59.00	\N	arduino	2026-11-23 23:43:23-05	671	1	f	718	1	f
16	1	29.00	59.00	\N	arduino	2026-11-23 23:43:25-05	665	1	f	708	1	f
17	1	29.00	59.00	\N	arduino	2026-11-23 23:43:27-05	674	1	f	720	1	f
18	1	29.00	59.00	\N	arduino	2026-11-23 23:43:29-05	616	1	f	648	1	f
19	1	29.00	59.00	\N	arduino	2026-11-23 23:43:32-05	724	1	f	776	1	f
20	1	29.00	59.00	\N	arduino	2026-11-23 23:43:34-05	611	1	f	649	1	f
21	1	29.00	59.00	\N	arduino	2026-11-23 23:43:36-05	638	1	f	675	1	f
22	1	29.00	59.00	\N	arduino	2026-11-23 23:43:38-05	644	1	f	689	1	f
23	1	29.00	59.00	\N	arduino	2026-11-23 23:43:40-05	639	1	f	672	1	f
24	1	29.00	59.00	\N	arduino	2026-11-23 23:43:42-05	657	1	f	704	1	f
25	1	29.00	59.00	\N	arduino	2026-11-23 23:43:44-05	650	1	f	682	1	f
26	1	29.00	59.00	\N	arduino	2026-11-23 23:43:46-05	658	1	f	703	1	f
27	1	29.00	59.00	\N	arduino	2026-11-23 23:43:48-05	690	1	f	737	1	f
28	1	29.00	59.00	\N	arduino	2026-11-23 23:43:51-05	656	1	f	700	1	f
29	1	29.00	59.00	\N	arduino	2026-11-23 23:43:53-05	681	1	f	728	1	f
30	1	29.00	59.00	\N	arduino	2026-11-23 23:43:55-05	687	1	f	737	1	f
31	1	29.00	59.00	\N	arduino	2026-11-23 23:43:57-05	639	1	f	682	1	f
32	1	29.00	59.00	\N	arduino	2026-11-23 23:43:59-05	523	1	f	536	1	f
33	1	29.00	59.00	\N	arduino	2026-11-23 23:44:01-05	380	1	f	374	1	f
34	1	28.90	59.00	\N	arduino	2026-11-23 23:44:03-05	325	1	f	307	1	f
35	1	29.00	59.00	\N	arduino	2026-11-23 23:44:05-05	281	1	f	256	1	f
36	1	29.00	59.00	\N	arduino	2026-11-23 23:44:08-05	271	1	f	246	1	f
37	1	29.00	59.00	\N	arduino	2026-11-23 23:44:10-05	268	1	f	241	1	f
38	1	29.00	59.00	\N	arduino	2026-11-23 23:44:12-05	257	1	f	230	1	f
39	1	29.00	59.00	\N	arduino	2026-11-23 23:44:14-05	263	1	f	234	1	f
40	1	29.00	59.00	\N	arduino	2026-11-23 23:44:16-05	252	1	f	224	1	f
41	1	29.00	59.00	\N	arduino	2026-11-23 23:44:18-05	258	1	f	229	1	f
42	1	29.00	59.00	\N	arduino	2026-11-23 23:44:20-05	250	1	f	223	1	f
43	1	29.00	59.00	\N	arduino	2026-11-23 23:44:22-05	256	1	f	227	1	f
44	1	29.00	59.00	\N	arduino	2026-11-23 23:44:25-05	252	1	f	224	1	f
45	1	29.00	59.00	\N	arduino	2026-11-23 23:44:27-05	257	1	f	228	1	f
46	1	29.00	59.00	\N	arduino	2026-11-23 23:44:29-05	251	1	f	222	1	f
47	1	28.90	59.00	\N	arduino	2026-11-23 23:44:31-05	254	1	f	225	1	f
48	1	29.00	59.00	\N	arduino	2026-11-23 23:44:33-05	251	1	f	223	1	f
49	1	29.00	59.00	\N	arduino	2026-11-23 23:44:35-05	254	1	f	225	1	f
50	1	29.00	59.00	\N	arduino	2026-11-23 23:44:37-05	251	1	f	222	1	f
51	1	29.00	59.00	\N	arduino	2026-11-23 23:44:39-05	253	1	f	224	1	f
52	1	29.00	59.00	\N	arduino	2026-11-23 23:44:42-05	250	1	f	221	1	f
53	1	29.00	59.00	\N	arduino	2026-11-23 23:44:44-05	257	1	f	227	1	f
54	1	29.00	59.00	\N	arduino	2026-11-23 23:44:46-05	251	1	f	222	1	f
55	1	29.00	59.00	\N	arduino	2026-11-23 23:44:48-05	254	1	f	225	1	f
56	1	29.00	59.00	\N	arduino	2026-11-23 23:44:50-05	252	1	f	223	1	f
57	1	29.00	59.00	\N	arduino	2026-11-23 23:44:52-05	246	1	f	218	1	f
58	1	29.00	59.00	\N	arduino	2026-11-23 23:44:54-05	262	1	f	231	1	f
59	1	28.90	59.00	\N	arduino	2026-11-23 23:44:56-05	246	1	f	218	1	f
60	1	29.00	59.00	\N	arduino	2026-11-23 23:44:59-05	259	1	f	229	1	f
61	1	28.90	59.00	\N	arduino	2026-11-23 23:45:01-05	250	1	f	221	1	f
62	1	28.90	59.00	\N	arduino	2026-11-23 23:45:03-05	251	1	f	222	1	f
63	1	29.00	59.00	\N	arduino	2026-11-23 23:45:05-05	254	1	f	225	1	f
64	1	28.90	59.00	\N	arduino	2026-11-23 23:45:07-05	248	1	f	219	1	f
65	1	28.90	59.00	\N	arduino	2026-11-23 23:45:09-05	266	1	f	235	1	f
66	1	\N	\N	\N	arduino	2026-11-23 23:45:11-05	258	1	f	228	1	f
67	1	\N	\N	\N	arduino	2026-11-23 23:45:14-05	262	1	f	231	1	f
68	1	\N	\N	\N	arduino	2026-11-23 23:45:16-05	247	1	f	218	1	f
69	1	\N	\N	\N	arduino	2026-11-23 23:45:18-05	257	1	f	226	1	f
70	1	\N	\N	\N	arduino	2026-11-23 23:45:20-05	252	1	f	223	1	f
71	1	\N	\N	\N	arduino	2026-11-23 23:45:22-05	253	1	f	224	1	f
72	1	\N	\N	\N	arduino	2026-11-23 23:45:24-05	253	1	f	224	1	f
73	1	\N	\N	\N	arduino	2026-11-23 23:45:27-05	245	1	f	216	1	f
74	1	\N	\N	\N	arduino	2026-11-23 23:45:29-05	256	1	f	225	1	f
75	1	\N	\N	\N	arduino	2026-11-23 23:45:31-05	253	1	f	225	1	f
76	1	\N	\N	\N	arduino	2026-11-23 23:45:33-05	242	1	f	214	1	f
77	1	\N	\N	\N	arduino	2026-11-23 23:45:35-05	251	1	f	221	1	f
78	1	\N	\N	\N	arduino	2026-11-23 23:45:38-05	245	1	f	216	1	f
79	1	\N	\N	\N	arduino	2026-11-23 23:45:40-05	247	1	f	219	1	f
80	1	\N	\N	\N	arduino	2026-11-23 23:45:42-05	263	1	f	232	1	f
81	1	\N	\N	\N	arduino	2026-11-23 23:45:44-05	241	1	f	213	1	f
82	1	\N	\N	\N	arduino	2026-11-23 23:45:46-05	279	1	f	251	1	f
83	1	\N	\N	\N	arduino	2026-11-23 23:45:48-05	264	1	f	234	1	f
84	1	\N	\N	\N	arduino	2026-11-23 23:45:51-05	243	1	f	215	1	f
85	1	\N	\N	\N	arduino	2026-11-23 23:45:54-05	244	1	f	216	1	f
86	1	\N	\N	\N	arduino	2026-11-23 23:45:56-05	258	1	f	227	1	f
87	1	\N	\N	\N	arduino	2026-11-23 23:45:58-05	250	1	f	224	1	f
88	1	\N	\N	\N	arduino	2026-11-23 23:46:00-05	247	1	f	219	1	f
89	1	\N	\N	\N	arduino	2026-11-23 23:46:02-05	295	1	f	257	1	f
90	1	\N	\N	\N	arduino	2026-11-23 23:46:05-05	254	1	f	228	1	f
91	1	\N	\N	\N	arduino	2026-11-23 23:46:07-05	259	1	f	230	1	f
92	1	\N	\N	\N	arduino	2026-11-23 23:46:09-05	256	1	f	226	1	f
93	1	\N	\N	\N	arduino	2026-11-23 23:46:12-05	246	1	f	217	1	f
94	1	\N	\N	\N	arduino	2026-11-23 23:46:14-05	265	1	f	233	1	f
95	1	\N	\N	\N	arduino	2026-11-23 23:46:17-05	265	1	f	234	1	f
96	1	\N	\N	\N	arduino	2026-11-23 23:46:19-05	271	1	f	241	1	f
97	1	\N	\N	\N	arduino	2026-11-23 23:46:21-05	252	1	f	225	1	f
98	1	\N	\N	\N	arduino	2026-11-23 23:46:23-05	339	1	f	330	1	f
99	1	\N	\N	\N	arduino	2026-11-23 23:46:25-05	286	1	f	260	1	f
100	1	29.30	62.00	\N	arduino	2026-11-23 23:46:27-05	401	1	f	404	1	f
101	1	\N	\N	\N	arduino	2026-11-23 23:46:30-05	292	1	f	266	1	f
102	1	0.00	0.00	\N	arduino	2026-11-23 23:46:32-05	256	1	f	229	1	f
103	1	29.30	62.00	\N	arduino	2026-11-23 23:46:34-05	260	1	f	231	1	f
104	1	\N	\N	\N	arduino	2026-11-23 23:46:36-05	253	1	f	225	1	f
105	1	\N	\N	\N	arduino	2026-11-23 23:46:38-05	260	1	f	230	1	f
106	1	\N	\N	\N	arduino	2026-11-23 23:46:40-05	267	1	f	244	1	f
107	1	\N	\N	\N	arduino	2026-11-23 23:46:43-05	279	1	f	253	1	f
108	1	\N	\N	\N	arduino	2026-11-23 23:46:45-05	263	1	f	235	1	f
109	1	29.30	60.00	\N	arduino	2026-11-23 23:46:47-05	264	1	f	239	1	f
110	1	\N	\N	\N	arduino	2026-11-23 23:46:49-05	272	1	f	245	1	f
111	1	\N	\N	\N	arduino	2026-11-23 23:46:51-05	255	1	f	227	1	f
112	1	29.30	60.00	\N	arduino	2026-11-23 23:46:53-05	275	1	f	247	1	f
113	1	29.30	60.00	\N	arduino	2026-11-23 23:46:55-05	251	1	f	223	1	f
114	1	29.30	60.00	\N	arduino	2026-11-23 23:46:58-05	268	1	f	240	1	f
115	1	29.30	60.00	\N	arduino	2026-11-23 23:47:00-05	270	1	f	241	1	f
116	1	29.30	60.00	\N	arduino	2026-11-23 23:47:02-05	240	1	f	215	1	f
117	1	29.30	59.00	\N	arduino	2026-11-23 23:47:04-05	332	1	f	311	1	f
118	1	29.30	59.00	\N	arduino	2026-11-23 23:47:06-05	311	1	f	296	1	f
119	1	29.30	59.00	\N	arduino	2026-11-23 23:47:08-05	289	1	f	261	1	f
120	1	29.30	59.00	\N	arduino	2026-11-23 23:47:10-05	273	1	f	250	1	f
121	1	29.30	60.00	\N	arduino	2026-11-23 23:47:13-05	304	1	f	283	1	f
122	1	29.30	60.00	\N	arduino	2026-11-23 23:47:15-05	294	1	f	275	1	f
123	1	29.30	60.00	\N	arduino	2026-11-23 23:47:17-05	277	1	f	251	1	f
124	1	29.30	60.00	\N	arduino	2026-11-23 23:47:19-05	284	1	f	263	1	f
125	1	29.30	60.00	\N	arduino	2026-11-23 23:47:21-05	481	1	f	504	1	f
126	1	29.30	60.00	\N	arduino	2026-11-23 23:47:23-05	753	1	f	813	1	f
127	1	29.30	60.00	\N	arduino	2026-11-23 23:47:25-05	759	1	f	823	1	f
128	1	29.30	60.00	\N	arduino	2026-11-23 23:47:27-05	738	1	f	793	1	f
129	1	29.30	60.00	\N	arduino	2026-11-23 23:47:29-05	513	1	f	533	1	f
130	1	29.30	60.00	\N	arduino	2026-11-23 23:47:32-05	714	1	f	765	1	f
131	1	29.30	60.00	\N	arduino	2026-11-23 23:47:34-05	856	1	f	933	1	f
132	1	29.30	60.00	\N	arduino	2026-11-23 23:47:36-05	901	1	f	965	1	f
133	1	29.30	60.00	\N	arduino	2026-11-23 23:47:38-05	499	1	f	515	1	f
134	1	29.30	60.00	\N	arduino	2026-11-23 23:47:40-05	585	1	f	605	1	f
135	1	29.30	60.00	\N	arduino	2026-11-23 23:47:42-05	870	1	f	947	1	f
136	1	29.30	60.00	\N	arduino	2026-11-23 23:47:44-05	892	1	f	962	1	f
137	1	29.30	60.00	\N	arduino	2026-11-23 23:47:46-05	360	1	f	347	1	f
138	1	29.30	60.00	\N	arduino	2026-11-23 23:47:49-05	914	1	f	976	1	f
139	1	29.30	60.00	\N	arduino	2026-11-23 23:47:51-05	910	1	f	972	1	f
140	1	29.30	60.00	\N	arduino	2026-11-23 23:47:53-05	961	1	f	1003	1	f
141	1	29.30	60.00	\N	arduino	2026-11-23 23:47:55-05	918	1	f	978	1	f
142	1	29.30	60.00	\N	arduino	2026-11-23 23:47:57-05	949	1	f	995	1	f
143	1	29.30	60.00	\N	arduino	2026-11-23 23:47:59-05	908	1	f	971	1	f
144	1	29.30	59.00	\N	arduino	2026-11-23 23:48:01-05	956	1	f	1000	1	f
145	1	29.30	59.00	\N	arduino	2026-11-23 23:48:04-05	642	1	f	674	1	f
146	1	29.30	59.00	\N	arduino	2026-11-23 23:48:06-05	437	1	f	436	1	f
147	1	29.30	59.00	\N	arduino	2026-11-23 23:48:08-05	362	1	f	352	1	f
148	1	29.30	59.00	\N	arduino	2026-11-23 23:48:10-05	817	1	f	907	1	f
149	1	29.30	59.00	\N	arduino	2026-11-23 23:48:12-05	625	1	f	648	1	f
150	1	29.30	59.00	\N	arduino	2026-11-23 23:48:14-05	348	1	f	333	1	f
151	1	29.30	59.00	\N	arduino	2026-11-23 23:48:16-05	313	1	f	293	1	f
152	1	29.30	59.00	\N	arduino	2026-11-23 23:48:18-05	295	1	f	273	1	f
153	1	29.30	60.00	\N	arduino	2026-11-23 23:48:20-05	468	1	f	467	1	f
154	1	29.30	60.00	\N	arduino	2026-11-23 23:48:23-05	357	1	f	346	1	f
155	1	29.30	60.00	\N	arduino	2026-11-23 23:48:25-05	891	1	f	965	1	f
156	1	29.30	60.00	\N	arduino	2026-11-23 23:48:27-05	896	1	f	964	1	f
157	1	29.30	60.00	\N	arduino	2026-11-23 23:48:29-05	939	1	f	990	1	f
158	1	29.30	60.00	\N	arduino	2026-11-23 23:48:31-05	908	1	f	971	1	f
159	1	29.30	60.00	\N	arduino	2026-11-23 23:48:33-05	783	1	f	833	1	f
160	1	29.30	59.00	\N	arduino	2026-11-23 23:48:35-05	873	1	f	945	1	f
161	1	29.30	59.00	\N	arduino	2026-11-23 23:48:37-05	913	1	f	975	1	f
162	1	29.30	59.00	\N	arduino	2026-11-23 23:48:40-05	892	1	f	962	1	f
163	1	29.30	59.00	\N	arduino	2026-11-23 23:48:42-05	839	1	f	899	1	f
164	1	29.30	59.00	\N	arduino	2026-11-23 23:48:44-05	530	1	f	545	1	f
165	1	29.30	59.00	\N	arduino	2026-11-23 23:48:46-05	437	1	f	438	1	f
166	1	29.30	59.00	\N	arduino	2026-11-23 23:48:48-05	429	1	f	427	1	f
167	1	29.30	59.00	\N	arduino	2026-11-23 23:48:50-05	404	1	f	403	1	f
168	1	29.30	59.00	\N	arduino	2026-11-23 23:48:52-05	454	1	f	454	1	f
169	1	29.30	59.00	\N	arduino	2026-11-23 23:48:54-05	526	1	f	544	1	f
170	1	29.30	59.00	\N	arduino	2026-11-23 23:48:57-05	399	1	f	393	1	f
171	1	29.30	59.00	\N	arduino	2026-11-23 23:48:59-05	387	1	f	379	1	f
172	1	29.30	59.00	\N	arduino	2026-11-23 23:49:01-05	893	1	f	962	1	f
173	1	29.30	59.00	\N	arduino	2026-11-23 23:49:03-05	938	1	f	990	1	f
174	1	29.30	59.00	\N	arduino	2026-11-23 23:49:05-05	743	1	f	792	1	f
175	1	29.30	59.00	\N	arduino	2026-11-23 23:49:07-05	492	1	f	497	1	f
176	1	29.30	59.00	\N	arduino	2026-11-23 23:49:09-05	416	1	f	416	1	f
177	1	29.30	59.00	\N	arduino	2026-11-23 23:49:11-05	844	1	f	920	1	f
178	1	29.30	59.00	\N	arduino	2026-11-23 23:49:14-05	913	1	f	974	1	f
179	1	29.30	59.00	\N	arduino	2026-11-23 23:49:16-05	887	1	f	956	1	f
180	1	\N	\N	\N	arduino	2026-11-23 23:49:18-05	916	1	f	974	1	f
181	1	\N	\N	\N	arduino	2026-11-23 23:49:20-05	954	1	f	997	1	f
182	1	\N	\N	\N	arduino	2026-11-23 23:49:22-05	925	1	f	983	1	f
183	1	\N	\N	\N	arduino	2026-11-23 23:49:25-05	896	1	f	964	1	f
184	1	\N	\N	\N	arduino	2026-11-23 23:49:27-05	901	1	f	963	1	f
185	1	\N	\N	\N	arduino	2026-11-23 23:49:29-05	918	1	f	975	1	f
186	1	\N	\N	\N	arduino	2026-11-23 23:49:31-05	917	1	f	978	1	f
187	1	\N	\N	\N	arduino	2026-11-23 23:49:33-05	884	1	f	957	1	f
188	1	\N	\N	\N	arduino	2026-11-23 23:49:35-05	874	1	f	946	1	f
189	1	\N	\N	\N	arduino	2026-11-23 23:49:38-05	919	1	f	976	1	f
190	1	\N	\N	\N	arduino	2026-11-23 23:49:40-05	918	1	f	977	1	f
191	1	29.30	60.00	\N	arduino	2026-11-23 23:49:42-05	750	1	f	804	1	f
192	1	29.30	60.00	\N	arduino	2026-11-23 23:49:44-05	929	1	f	982	1	f
193	1	29.30	60.00	\N	arduino	2026-11-23 23:49:46-05	891	1	f	962	1	f
194	1	29.30	60.00	\N	arduino	2026-11-23 23:49:48-05	911	1	f	969	1	f
195	1	29.30	60.00	\N	arduino	2026-11-23 23:49:50-05	747	1	f	800	1	f
196	1	29.30	60.00	\N	arduino	2026-11-23 23:49:52-05	898	1	f	964	1	f
197	1	29.30	60.00	\N	arduino	2026-11-23 23:49:55-05	922	1	f	981	1	f
198	1	29.30	60.00	\N	arduino	2026-11-23 23:49:57-05	913	1	f	974	1	f
199	1	29.30	60.00	\N	arduino	2026-11-23 23:49:59-05	948	1	f	998	1	f
200	1	29.30	60.00	\N	arduino	2026-11-23 23:50:01-05	917	1	f	975	1	f
201	1	29.30	60.00	\N	arduino	2026-11-23 23:50:03-05	863	1	f	918	1	f
202	1	29.30	59.00	\N	arduino	2026-11-23 23:50:05-05	900	1	f	963	1	f
203	1	29.30	60.00	\N	arduino	2026-11-23 23:50:07-05	908	1	f	972	1	f
204	1	29.30	60.00	\N	arduino	2026-11-23 23:50:10-05	872	1	f	944	1	f
205	1	29.30	59.00	\N	arduino	2026-11-23 23:50:12-05	844	1	f	927	1	f
206	1	29.30	59.00	\N	arduino	2026-11-23 23:50:14-05	904	1	f	966	1	f
207	1	29.30	59.00	\N	arduino	2026-11-23 23:50:16-05	844	1	f	911	1	f
208	1	29.30	59.00	\N	arduino	2026-11-23 23:50:18-05	861	1	f	933	1	f
209	1	29.30	59.00	\N	arduino	2026-11-23 23:50:20-05	921	1	f	980	1	f
210	1	29.30	59.00	\N	arduino	2026-11-23 23:50:22-05	730	1	f	776	1	f
211	1	\N	\N	\N	arduino	2026-11-23 23:50:24-05	438	1	f	424	1	f
212	1	\N	\N	\N	arduino	2026-11-23 23:50:27-05	331	1	f	310	1	f
213	1	29.30	59.00	\N	arduino	2026-11-23 23:50:29-05	330	1	f	310	1	f
214	1	28.90	62.00	\N	arduino	2026-11-23 23:55:52-05	606	0	t	1014	0	t
215	1	28.90	61.00	\N	arduino	2026-11-23 23:55:52-05	533	0	t	1009	0	t
216	1	28.90	61.00	\N	arduino	2026-11-23 23:55:52-05	484	1	f	1023	0	t
217	1	28.90	61.00	\N	arduino	2026-11-23 23:55:52-05	441	1	f	996	0	t
218	1	28.90	61.00	\N	arduino	2026-11-23 23:55:52-05	412	1	f	985	0	t
219	1	28.90	61.00	\N	arduino	2026-11-23 23:55:52-05	399	1	f	992	0	t
220	1	28.90	61.00	\N	arduino	2026-11-23 23:55:52-05	390	1	f	995	0	t
221	1	28.90	61.00	\N	arduino	2026-11-23 23:55:52-05	381	1	f	994	0	t
222	1	28.90	61.00	\N	arduino	2026-11-23 23:55:52-05	374	1	f	997	0	t
223	1	28.90	61.00	\N	arduino	2026-11-23 23:55:53-05	371	1	f	1007	0	t
224	1	28.90	61.00	\N	arduino	2026-11-23 23:55:56-05	366	1	f	1003	0	t
225	1	28.90	61.00	\N	arduino	2026-11-23 23:55:58-05	361	1	f	1004	0	t
226	1	28.90	61.00	\N	arduino	2026-11-23 23:56:00-05	357	1	f	1006	0	t
227	1	28.90	61.00	\N	arduino	2026-11-23 23:56:02-05	350	1	f	1008	0	t
228	1	28.90	61.00	\N	arduino	2026-11-23 23:56:04-05	336	1	f	967	0	t
229	1	28.90	61.00	\N	arduino	2026-11-23 23:56:06-05	341	1	f	998	0	t
230	1	28.90	61.00	\N	arduino	2026-11-23 23:56:08-05	339	1	f	997	0	t
231	1	28.90	61.00	\N	arduino	2026-11-23 23:56:10-05	338	1	f	999	0	t
232	1	28.90	61.00	\N	arduino	2026-11-23 23:56:12-05	336	1	f	1000	0	t
233	1	28.90	61.00	\N	arduino	2026-11-23 23:56:15-05	333	1	f	1000	0	t
234	1	28.90	61.00	\N	arduino	2026-11-23 23:56:17-05	332	1	f	1001	0	t
235	1	28.90	61.00	\N	arduino	2026-11-23 23:56:19-05	330	1	f	1000	0	t
236	1	28.90	61.00	\N	arduino	2026-11-23 23:56:21-05	327	1	f	1006	0	t
237	1	28.90	61.00	\N	arduino	2026-11-23 23:56:23-05	325	1	f	1004	0	t
238	1	28.90	61.00	\N	arduino	2026-11-23 23:56:25-05	323	1	f	1002	0	t
239	1	28.90	60.00	\N	arduino	2026-11-23 23:56:27-05	0	0	t	0	0	t
240	1	28.90	61.00	\N	arduino	2026-11-23 23:56:29-05	280	1	f	997	0	t
241	1	28.90	61.00	\N	arduino	2026-11-23 23:56:32-05	817	0	t	1018	0	t
242	1	28.90	61.00	\N	arduino	2026-11-23 23:56:34-05	0	0	t	0	0	t
243	1	28.90	61.00	\N	arduino	2026-11-23 23:56:36-05	0	0	t	0	0	t
244	1	28.90	61.00	\N	arduino	2026-11-23 23:56:38-05	0	0	t	0	0	t
245	1	28.90	60.00	\N	arduino	2026-11-23 23:56:40-05	0	0	t	0	0	t
246	1	28.90	61.00	\N	arduino	2026-11-23 23:56:42-05	0	0	t	2	0	t
247	1	28.90	61.00	\N	arduino	2026-11-23 23:56:44-05	0	0	t	0	0	t
248	1	28.90	62.00	\N	arduino	2026-11-23 23:56:46-05	0	0	t	1	0	t
249	1	28.90	62.00	\N	arduino	2026-11-23 23:56:49-05	225	1	f	1016	0	t
250	1	28.90	62.00	\N	arduino	2026-11-23 23:56:51-05	0	0	t	0	0	t
251	1	28.90	62.00	\N	arduino	2026-11-23 23:56:53-05	0	0	t	0	0	t
252	1	28.90	62.00	\N	arduino	2026-11-23 23:56:55-05	281	1	f	1022	0	t
253	1	28.90	62.00	\N	arduino	2026-11-23 23:56:57-05	335	1	f	1016	0	t
254	1	28.90	62.00	\N	arduino	2026-11-23 23:56:59-05	0	0	t	0	0	t
255	1	28.90	61.00	\N	arduino	2026-11-23 23:57:01-05	320	1	f	1011	0	t
256	1	28.90	61.00	\N	arduino	2026-11-23 23:57:04-05	0	0	t	7	0	t
257	1	28.90	61.00	\N	arduino	2026-11-23 23:57:06-05	0	0	t	0	0	t
258	1	28.90	61.00	\N	arduino	2026-11-23 23:57:08-05	281	1	f	1023	0	t
259	1	28.90	61.00	\N	arduino	2026-11-23 23:57:10-05	317	1	f	1023	0	t
260	1	28.90	61.00	\N	arduino	2026-11-23 23:57:12-05	314	1	f	1023	0	t
261	1	28.90	61.00	\N	arduino	2026-11-23 23:57:14-05	296	1	f	1023	0	t
262	1	28.90	61.00	\N	arduino	2026-11-23 23:57:16-05	277	1	f	1023	0	t
263	1	28.90	61.00	\N	arduino	2026-11-23 23:57:18-05	261	1	f	1023	0	t
264	1	28.90	61.00	\N	arduino	2026-11-23 23:57:21-05	249	1	f	1009	0	t
265	1	28.90	61.00	\N	arduino	2026-11-23 23:57:22-05	241	1	f	1023	0	t
266	1	28.90	61.00	\N	arduino	2026-11-23 23:57:25-05	234	1	f	1023	0	t
267	1	28.90	61.00	\N	arduino	2026-11-23 23:57:27-05	230	1	f	1023	0	t
268	1	28.90	61.00	\N	arduino	2026-11-23 23:57:29-05	227	1	f	1023	0	t
269	1	28.90	61.00	\N	arduino	2026-11-23 23:57:31-05	224	1	f	1023	0	t
270	1	28.90	61.00	\N	arduino	2026-11-23 23:57:33-05	223	1	f	1023	0	t
271	1	28.90	61.00	\N	arduino	2026-11-23 23:57:35-05	221	1	f	1023	0	t
272	1	28.90	61.00	\N	arduino	2026-11-23 23:57:37-05	222	1	f	1023	0	t
273	1	28.90	61.00	\N	arduino	2026-11-23 23:57:40-05	218	1	f	1022	0	t
274	1	28.90	61.00	\N	arduino	2026-11-23 23:57:42-05	220	1	f	1023	0	t
275	1	28.90	61.00	\N	arduino	2026-11-23 23:57:44-05	220	1	f	1022	0	t
276	1	28.90	61.00	\N	arduino	2026-11-23 23:57:46-05	217	1	f	1019	0	t
277	1	28.90	61.00	\N	arduino	2026-11-23 23:57:48-05	216	1	f	1023	0	t
278	1	28.90	61.00	\N	arduino	2026-11-23 23:57:50-05	215	1	f	1023	0	t
279	1	28.90	61.00	\N	arduino	2026-11-23 23:57:52-05	214	1	f	1023	0	t
280	1	28.90	61.00	\N	arduino	2026-11-23 23:57:55-05	213	1	f	1022	0	t
281	1	28.90	61.00	\N	arduino	2026-11-23 23:57:56-05	212	1	f	1022	0	t
282	1	28.90	61.00	\N	arduino	2026-11-23 23:57:59-05	212	1	f	1023	0	t
283	1	28.90	61.00	\N	arduino	2026-11-23 23:58:01-05	211	1	f	1023	0	t
284	1	28.90	61.00	\N	arduino	2026-11-23 23:58:03-05	210	1	f	1023	0	t
285	1	28.90	61.00	\N	arduino	2026-11-23 23:58:05-05	210	1	f	1023	0	t
286	1	28.90	61.00	\N	arduino	2026-11-23 23:58:07-05	210	1	f	1023	0	t
287	1	28.90	61.00	\N	arduino	2026-11-23 23:58:09-05	209	1	f	1020	0	t
288	1	28.90	61.00	\N	arduino	2026-11-23 23:58:11-05	210	1	f	1023	0	t
289	1	28.90	61.00	\N	arduino	2026-11-23 23:58:13-05	209	1	f	1022	0	t
290	1	28.90	61.00	\N	arduino	2026-11-23 23:58:16-05	208	1	f	1023	0	t
291	1	28.90	61.00	\N	arduino	2026-11-23 23:58:18-05	208	1	f	1016	0	t
292	1	28.90	61.00	\N	arduino	2026-11-23 23:58:20-05	210	1	f	1021	0	t
293	1	28.90	61.00	\N	arduino	2026-11-23 23:58:22-05	612	1	f	1023	0	t
294	1	28.90	61.00	\N	arduino	2026-11-23 23:58:24-05	729	1	f	1023	0	t
295	1	28.90	61.00	\N	arduino	2026-11-23 23:58:26-05	892	1	f	1023	0	t
296	1	28.90	61.00	\N	arduino	2026-11-23 23:58:29-05	755	1	f	1023	0	t
297	1	28.90	61.00	\N	arduino	2026-11-23 23:58:31-05	982	1	f	1023	0	t
298	1	28.90	61.00	\N	arduino	2026-11-23 23:58:33-05	571	1	f	1023	0	t
299	1	28.90	61.00	\N	arduino	2026-11-23 23:58:35-05	1023	1	f	1023	0	t
300	1	28.90	61.00	\N	arduino	2026-11-23 23:58:37-05	97	1	f	1020	0	t
301	1	28.90	61.00	\N	arduino	2026-11-23 23:58:39-05	151	1	f	1015	0	t
302	1	28.90	61.00	\N	arduino	2026-11-23 23:58:41-05	191	1	f	1013	0	t
303	1	28.90	61.00	\N	arduino	2026-11-23 23:58:43-05	210	1	f	1011	0	t
304	1	28.90	61.00	\N	arduino	2026-11-23 23:58:45-05	217	1	f	1014	0	t
305	1	28.90	61.00	\N	arduino	2026-11-23 23:58:48-05	219	1	f	1007	0	t
306	1	28.90	61.00	\N	arduino	2026-11-23 23:58:50-05	0	0	t	2	0	t
307	1	28.90	61.00	\N	arduino	2026-11-23 23:58:52-05	750	0	t	1009	0	t
308	1	28.90	61.00	\N	arduino	2026-11-23 23:58:54-05	432	1	f	1014	0	t
309	1	28.90	61.00	\N	arduino	2026-11-23 23:58:56-05	348	1	f	1022	0	t
310	1	28.90	62.00	\N	arduino	2026-11-23 23:58:58-05	285	1	f	1005	0	t
311	1	28.90	61.00	\N	arduino	2026-11-23 23:59:00-05	251	1	f	1005	0	t
312	1	28.90	61.00	\N	arduino	2026-11-23 23:59:02-05	229	1	f	1005	0	t
313	1	28.90	61.00	\N	arduino	2026-11-23 23:59:05-05	216	1	f	1005	0	t
314	1	28.90	61.00	\N	arduino	2026-11-23 23:59:07-05	207	1	f	1004	0	t
315	1	28.90	61.00	\N	arduino	2026-11-23 23:59:09-05	202	1	f	1006	0	t
316	1	28.90	61.00	\N	arduino	2026-11-23 23:59:11-05	201	1	f	1007	0	t
317	1	28.90	61.00	\N	arduino	2026-11-23 23:59:13-05	199	1	f	1006	0	t
318	1	28.90	61.00	\N	arduino	2026-11-23 23:59:15-05	197	1	f	1006	0	t
319	1	28.90	61.00	\N	arduino	2026-11-23 23:59:17-05	195	1	f	1007	0	t
320	1	28.90	61.00	\N	arduino	2026-11-23 23:59:19-05	194	1	f	1006	0	t
321	1	28.90	61.00	\N	arduino	2026-11-23 23:59:21-05	193	1	f	1005	0	t
322	1	28.90	61.00	\N	arduino	2026-11-23 23:59:24-05	192	1	f	1004	0	t
323	1	28.90	61.00	\N	arduino	2026-11-23 23:59:26-05	191	1	f	1005	0	t
324	1	28.90	61.00	\N	arduino	2026-11-23 23:59:28-05	191	1	f	1006	0	t
325	1	28.90	61.00	\N	arduino	2026-11-23 23:59:30-05	190	1	f	1005	0	t
326	1	28.90	61.00	\N	arduino	2026-11-23 23:59:32-05	190	1	f	1004	0	t
327	1	28.90	61.00	\N	arduino	2026-11-23 23:59:34-05	189	1	f	1005	0	t
328	1	28.90	61.00	\N	arduino	2026-11-23 23:59:36-05	189	1	f	1004	0	t
329	1	28.90	61.00	\N	arduino	2026-11-23 23:59:39-05	188	1	f	1006	0	t
330	1	28.90	61.00	\N	arduino	2026-11-23 23:59:41-05	188	1	f	1003	0	t
331	1	28.90	61.00	\N	arduino	2026-11-23 23:59:43-05	187	1	f	1006	0	t
332	1	28.90	61.00	\N	arduino	2026-11-23 23:59:45-05	187	1	f	1006	0	t
333	1	28.90	61.00	\N	arduino	2026-11-23 23:59:47-05	187	1	f	1005	0	t
334	1	28.90	61.00	\N	arduino	2026-11-23 23:59:49-05	186	1	f	1007	0	t
335	1	28.90	61.00	\N	arduino	2026-11-23 23:59:51-05	186	1	f	1006	0	t
336	1	28.90	61.00	\N	arduino	2026-11-23 23:59:53-05	183	1	f	988	0	t
\.


--
-- TOC entry 5040 (class 0 OID 16458)
-- Dependencies: 227
-- Data for Name: migrations; Type: TABLE DATA; Schema: fenix-solar; Owner: postgres
--

COPY "fenix-solar".migrations (id, migration, batch) FROM stdin;
1	0001_01_01_000000_create_users_table	1
2	0001_01_01_000001_create_cache_table	1
3	0001_01_01_000002_create_jobs_table	1
4	2026_11_02_232356_create_personal_access_tokens_table	1
5	2026_11_02_232357_create_fenix_settings_table	1
6	2026_11_23_232000_add_gas_and_fire_sensor_columns_to_measurements_table	2
\.


--
-- TOC entry 5043 (class 0 OID 16482)
-- Dependencies: 230
-- Data for Name: password_reset_tokens; Type: TABLE DATA; Schema: fenix-solar; Owner: postgres
--

COPY "fenix-solar".password_reset_tokens (email, token, created_at) FROM stdin;
\.


--
-- TOC entry 5053 (class 0 OID 16575)
-- Dependencies: 240
-- Data for Name: personal_access_tokens; Type: TABLE DATA; Schema: fenix-solar; Owner: postgres
--

COPY "fenix-solar".personal_access_tokens (id, tokenable_type, tokenable_id, name, token, abilities, last_used_at, expires_at, created_at, updated_at) FROM stdin;
\.


--
-- TOC entry 5044 (class 0 OID 16491)
-- Dependencies: 231
-- Data for Name: sessions; Type: TABLE DATA; Schema: fenix-solar; Owner: postgres
--

COPY "fenix-solar".sessions (id, user_id, ip_address, user_agent, payload, last_activity) FROM stdin;
vGRyIa2yNqmWmWwLDgCplDhk1tDzfXJ9ytXvPKr7	\N	127.0.0.1	Mozilla/5.0 (Windows NT; Windows NT 10.0; es-CO) WindowsPowerShell/5.1.19041.6456	YTozOntzOjY6Il90b2tlbiI7czo0MDoiZ3ZBU0pCSW9hbktCbWJRUTg4eDFJczRGRE9rWXRPMmQxYmVMb2hHaSI7czo5OiJfcHJldmlvdXMiO2E6Mjp7czozOiJ1cmwiO3M6Mjc6Imh0dHA6Ly8xMjcuMC4wLjE6ODAxMi9sb2dpbiI7czo1OiJyb3V0ZSI7czo1OiJsb2dpbiI7fXM6NjoiX2ZsYXNoIjthOjI6e3M6Mzoib2xkIjthOjA6e31zOjM6Im5ldyI7YTowOnt9fX0=	1795494974
wimWq2wgJOhoLOm8Zv8thEigGl721kxdHnsrd9OL	1	127.0.0.1	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/158.0.0.0 Safari/537.36 Edg/158.0.0.0	YTo2OntzOjY6Il90b2tlbiI7czo0MDoicnhxeUJ6b3p0d0diY3hTZk8zYklzRGNaclNqQ3ZpOEFPMWw4M0x5USI7czozOiJ1cmwiO2E6MDp7fXM6OToiX3ByZXZpb3VzIjthOjI6e3M6MzoidXJsIjtzOjYwOiJodHRwOi8vMTI3LjAuMC4xOjgwMDAvZGFzaGJvYXJkL2NoYXJ0P2RldmljZV9pZD0xJnBlcmlvZD0yNGgiO3M6NToicm91dGUiO3M6MTU6ImRhc2hib2FyZC5jaGFydCI7fXM6NjoiX2ZsYXNoIjthOjI6e3M6Mzoib2xkIjthOjA6e31zOjM6Im5ldyI7YTowOnt9fXM6NTA6ImxvZ2luX3dlYl81OWJhMzZhZGRjMmIyZjk0MDE1ODBmMDE0YzdmNThlYTRlMzA5ODlkIjtpOjE7czoxNzoicGFzc3dvcmRfaGFzaF93ZWIiO3M6NjQ6ImUxODZiNjZhOWViMmJkYmE3YzIwMGNkMTkwZDM0ZDEyZmY0MDM5MjliM2VmODEyNDUxZmM1NDE1MzhkOTg4ZjIiO30=	1795496416
wAf82D7YUeyHpprtug8EDCqYLoCx7qc8dYB5wZqQ	1	127.0.0.1	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Code/1.147.0 Chrome/150.0.7871.250 Electron/43.8.9 Safari/537.36	YTo2OntzOjY6Il90b2tlbiI7czo0MDoiZDRkcnY1blFlSXpoVzVjenh1bjVTYnFYZFVlUjdYTzJycm9maVpGUCI7czozOiJ1cmwiO2E6MDp7fXM6OToiX3ByZXZpb3VzIjthOjI6e3M6MzoidXJsIjtzOjQ4OiJodHRwOi8vMTI3LjAuMC4xOjgwMDAvZGFzaGJvYXJkL2NoYXJ0P3BlcmlvZD0yNGgiO3M6NToicm91dGUiO3M6MTU6ImRhc2hib2FyZC5jaGFydCI7fXM6NjoiX2ZsYXNoIjthOjI6e3M6Mzoib2xkIjthOjA6e31zOjM6Im5ldyI7YTowOnt9fXM6NTA6ImxvZ2luX3dlYl81OWJhMzZhZGRjMmIyZjk0MDE1ODBmMDE0YzdmNThlYTRlMzA5ODlkIjtpOjE7czoxNzoicGFzc3dvcmRfaGFzaF93ZWIiO3M6NjQ6ImUxODZiNjZhOWViMmJkYmE3YzIwMGNkMTkwZDM0ZDEyZmY0MDM5MjliM2VmODEyNDUxZmM1NDE1MzhkOTg4ZjIiO30=	1795496408
\.


--
-- TOC entry 5042 (class 0 OID 16468)
-- Dependencies: 229
-- Data for Name: users; Type: TABLE DATA; Schema: fenix-solar; Owner: postgres
--

COPY "fenix-solar".users (id, name, email, email_verified_at, password, remember_token, created_at, updated_at) FROM stdin;
1	cristian morales	morales@gmail.com	\N	$2y$12$cn7Gy/RPQKhiMMFTePs6GuiEWxngOxgB23p9pd89AyODAgXX0cgTu	\N	2026-11-23 23:26:11	2026-11-23 23:26:11
\.


--
-- TOC entry 5067 (class 0 OID 0)
-- Dependencies: 224
-- Name: alertas_id_seq; Type: SEQUENCE SET; Schema: fenix-solar; Owner: postgres
--

SELECT pg_catalog.setval('"fenix-solar".alertas_id_seq', 9, true);


--
-- TOC entry 5068 (class 0 OID 0)
-- Dependencies: 241
-- Name: configuraciones_id_seq; Type: SEQUENCE SET; Schema: fenix-solar; Owner: postgres
--

SELECT pg_catalog.setval('"fenix-solar".configuraciones_id_seq', 1, false);


--
-- TOC entry 5069 (class 0 OID 0)
-- Dependencies: 220
-- Name: dispositivos_id_seq; Type: SEQUENCE SET; Schema: fenix-solar; Owner: postgres
--

SELECT pg_catalog.setval('"fenix-solar".dispositivos_id_seq', 1, true);


--
-- TOC entry 5070 (class 0 OID 0)
-- Dependencies: 237
-- Name: failed_jobs_id_seq; Type: SEQUENCE SET; Schema: fenix-solar; Owner: postgres
--

SELECT pg_catalog.setval('"fenix-solar".failed_jobs_id_seq', 1, false);


--
-- TOC entry 5071 (class 0 OID 0)
-- Dependencies: 234
-- Name: jobs_id_seq; Type: SEQUENCE SET; Schema: fenix-solar; Owner: postgres
--

SELECT pg_catalog.setval('"fenix-solar".jobs_id_seq', 1, false);


--
-- TOC entry 5072 (class 0 OID 0)
-- Dependencies: 222
-- Name: mediciones_id_seq; Type: SEQUENCE SET; Schema: fenix-solar; Owner: postgres
--

SELECT pg_catalog.setval('"fenix-solar".mediciones_id_seq', 336, true);


--
-- TOC entry 5073 (class 0 OID 0)
-- Dependencies: 226
-- Name: migrations_id_seq; Type: SEQUENCE SET; Schema: fenix-solar; Owner: postgres
--

SELECT pg_catalog.setval('"fenix-solar".migrations_id_seq', 6, true);


--
-- TOC entry 5074 (class 0 OID 0)
-- Dependencies: 239
-- Name: personal_access_tokens_id_seq; Type: SEQUENCE SET; Schema: fenix-solar; Owner: postgres
--

SELECT pg_catalog.setval('"fenix-solar".personal_access_tokens_id_seq', 1, false);


--
-- TOC entry 5075 (class 0 OID 0)
-- Dependencies: 228
-- Name: users_id_seq; Type: SEQUENCE SET; Schema: fenix-solar; Owner: postgres
--

SELECT pg_catalog.setval('"fenix-solar".users_id_seq', 1, true);


--
-- TOC entry 4843 (class 2606 OID 16443)
-- Name: alertas alertas_pkey; Type: CONSTRAINT; Schema: fenix-solar; Owner: postgres
--

ALTER TABLE ONLY "fenix-solar".alertas
    ADD CONSTRAINT alertas_pkey PRIMARY KEY (id);


--
-- TOC entry 4863 (class 2606 OID 16523)
-- Name: cache_locks cache_locks_pkey; Type: CONSTRAINT; Schema: fenix-solar; Owner: postgres
--

ALTER TABLE ONLY "fenix-solar".cache_locks
    ADD CONSTRAINT cache_locks_pkey PRIMARY KEY (key);


--
-- TOC entry 4860 (class 2606 OID 16512)
-- Name: cache cache_pkey; Type: CONSTRAINT; Schema: fenix-solar; Owner: postgres
--

ALTER TABLE ONLY "fenix-solar".cache
    ADD CONSTRAINT cache_pkey PRIMARY KEY (key);


--
-- TOC entry 4880 (class 2606 OID 16605)
-- Name: configuraciones configuraciones_clave_unique; Type: CONSTRAINT; Schema: fenix-solar; Owner: postgres
--

ALTER TABLE ONLY "fenix-solar".configuraciones
    ADD CONSTRAINT configuraciones_clave_unique UNIQUE (clave);


--
-- TOC entry 4882 (class 2606 OID 16603)
-- Name: configuraciones configuraciones_pkey; Type: CONSTRAINT; Schema: fenix-solar; Owner: postgres
--

ALTER TABLE ONLY "fenix-solar".configuraciones
    ADD CONSTRAINT configuraciones_pkey PRIMARY KEY (id);


--
-- TOC entry 4836 (class 2606 OID 16404)
-- Name: dispositivos dispositivos_codigo_key; Type: CONSTRAINT; Schema: fenix-solar; Owner: postgres
--

ALTER TABLE ONLY "fenix-solar".dispositivos
    ADD CONSTRAINT dispositivos_codigo_key UNIQUE (codigo);


--
-- TOC entry 4838 (class 2606 OID 16402)
-- Name: dispositivos dispositivos_pkey; Type: CONSTRAINT; Schema: fenix-solar; Owner: postgres
--

ALTER TABLE ONLY "fenix-solar".dispositivos
    ADD CONSTRAINT dispositivos_pkey PRIMARY KEY (id);


--
-- TOC entry 4870 (class 2606 OID 16571)
-- Name: failed_jobs failed_jobs_pkey; Type: CONSTRAINT; Schema: fenix-solar; Owner: postgres
--

ALTER TABLE ONLY "fenix-solar".failed_jobs
    ADD CONSTRAINT failed_jobs_pkey PRIMARY KEY (id);


--
-- TOC entry 4872 (class 2606 OID 16573)
-- Name: failed_jobs failed_jobs_uuid_unique; Type: CONSTRAINT; Schema: fenix-solar; Owner: postgres
--

ALTER TABLE ONLY "fenix-solar".failed_jobs
    ADD CONSTRAINT failed_jobs_uuid_unique UNIQUE (uuid);


--
-- TOC entry 4868 (class 2606 OID 16554)
-- Name: job_batches job_batches_pkey; Type: CONSTRAINT; Schema: fenix-solar; Owner: postgres
--

ALTER TABLE ONLY "fenix-solar".job_batches
    ADD CONSTRAINT job_batches_pkey PRIMARY KEY (id);


--
-- TOC entry 4865 (class 2606 OID 16539)
-- Name: jobs jobs_pkey; Type: CONSTRAINT; Schema: fenix-solar; Owner: postgres
--

ALTER TABLE ONLY "fenix-solar".jobs
    ADD CONSTRAINT jobs_pkey PRIMARY KEY (id);


--
-- TOC entry 4841 (class 2606 OID 16419)
-- Name: mediciones mediciones_pkey; Type: CONSTRAINT; Schema: fenix-solar; Owner: postgres
--

ALTER TABLE ONLY "fenix-solar".mediciones
    ADD CONSTRAINT mediciones_pkey PRIMARY KEY (id);


--
-- TOC entry 4847 (class 2606 OID 16466)
-- Name: migrations migrations_pkey; Type: CONSTRAINT; Schema: fenix-solar; Owner: postgres
--

ALTER TABLE ONLY "fenix-solar".migrations
    ADD CONSTRAINT migrations_pkey PRIMARY KEY (id);


--
-- TOC entry 4853 (class 2606 OID 16490)
-- Name: password_reset_tokens password_reset_tokens_pkey; Type: CONSTRAINT; Schema: fenix-solar; Owner: postgres
--

ALTER TABLE ONLY "fenix-solar".password_reset_tokens
    ADD CONSTRAINT password_reset_tokens_pkey PRIMARY KEY (email);


--
-- TOC entry 4875 (class 2606 OID 16587)
-- Name: personal_access_tokens personal_access_tokens_pkey; Type: CONSTRAINT; Schema: fenix-solar; Owner: postgres
--

ALTER TABLE ONLY "fenix-solar".personal_access_tokens
    ADD CONSTRAINT personal_access_tokens_pkey PRIMARY KEY (id);


--
-- TOC entry 4877 (class 2606 OID 16590)
-- Name: personal_access_tokens personal_access_tokens_token_unique; Type: CONSTRAINT; Schema: fenix-solar; Owner: postgres
--

ALTER TABLE ONLY "fenix-solar".personal_access_tokens
    ADD CONSTRAINT personal_access_tokens_token_unique UNIQUE (token);


--
-- TOC entry 4856 (class 2606 OID 16500)
-- Name: sessions sessions_pkey; Type: CONSTRAINT; Schema: fenix-solar; Owner: postgres
--

ALTER TABLE ONLY "fenix-solar".sessions
    ADD CONSTRAINT sessions_pkey PRIMARY KEY (id);


--
-- TOC entry 4849 (class 2606 OID 16481)
-- Name: users users_email_unique; Type: CONSTRAINT; Schema: fenix-solar; Owner: postgres
--

ALTER TABLE ONLY "fenix-solar".users
    ADD CONSTRAINT users_email_unique UNIQUE (email);


--
-- TOC entry 4851 (class 2606 OID 16479)
-- Name: users users_pkey; Type: CONSTRAINT; Schema: fenix-solar; Owner: postgres
--

ALTER TABLE ONLY "fenix-solar".users
    ADD CONSTRAINT users_pkey PRIMARY KEY (id);


--
-- TOC entry 4858 (class 1259 OID 16513)
-- Name: cache_expiration_index; Type: INDEX; Schema: fenix-solar; Owner: postgres
--

CREATE INDEX cache_expiration_index ON "fenix-solar".cache USING btree (expiration);


--
-- TOC entry 4861 (class 1259 OID 16524)
-- Name: cache_locks_expiration_index; Type: INDEX; Schema: fenix-solar; Owner: postgres
--

CREATE INDEX cache_locks_expiration_index ON "fenix-solar".cache_locks USING btree (expiration);


--
-- TOC entry 4844 (class 1259 OID 16455)
-- Name: idx_alertas_dispositivo_fecha; Type: INDEX; Schema: fenix-solar; Owner: postgres
--

CREATE INDEX idx_alertas_dispositivo_fecha ON "fenix-solar".alertas USING btree (dispositivo_id, creada_en DESC);


--
-- TOC entry 4845 (class 1259 OID 16456)
-- Name: idx_alertas_estado; Type: INDEX; Schema: fenix-solar; Owner: postgres
--

CREATE INDEX idx_alertas_estado ON "fenix-solar".alertas USING btree (estado);


--
-- TOC entry 4839 (class 1259 OID 16454)
-- Name: idx_mediciones_dispositivo_fecha; Type: INDEX; Schema: fenix-solar; Owner: postgres
--

CREATE INDEX idx_mediciones_dispositivo_fecha ON "fenix-solar".mediciones USING btree (dispositivo_id, registrada_en DESC);


--
-- TOC entry 4866 (class 1259 OID 16540)
-- Name: jobs_queue_index; Type: INDEX; Schema: fenix-solar; Owner: postgres
--

CREATE INDEX jobs_queue_index ON "fenix-solar".jobs USING btree (queue);


--
-- TOC entry 4873 (class 1259 OID 16591)
-- Name: personal_access_tokens_expires_at_index; Type: INDEX; Schema: fenix-solar; Owner: postgres
--

CREATE INDEX personal_access_tokens_expires_at_index ON "fenix-solar".personal_access_tokens USING btree (expires_at);


--
-- TOC entry 4878 (class 1259 OID 16588)
-- Name: personal_access_tokens_tokenable_type_tokenable_id_index; Type: INDEX; Schema: fenix-solar; Owner: postgres
--

CREATE INDEX personal_access_tokens_tokenable_type_tokenable_id_index ON "fenix-solar".personal_access_tokens USING btree (tokenable_type, tokenable_id);


--
-- TOC entry 4854 (class 1259 OID 16502)
-- Name: sessions_last_activity_index; Type: INDEX; Schema: fenix-solar; Owner: postgres
--

CREATE INDEX sessions_last_activity_index ON "fenix-solar".sessions USING btree (last_activity);


--
-- TOC entry 4857 (class 1259 OID 16501)
-- Name: sessions_user_id_index; Type: INDEX; Schema: fenix-solar; Owner: postgres
--

CREATE INDEX sessions_user_id_index ON "fenix-solar".sessions USING btree (user_id);


--
-- TOC entry 4884 (class 2606 OID 16444)
-- Name: alertas alertas_dispositivo_id_fkey; Type: FK CONSTRAINT; Schema: fenix-solar; Owner: postgres
--

ALTER TABLE ONLY "fenix-solar".alertas
    ADD CONSTRAINT alertas_dispositivo_id_fkey FOREIGN KEY (dispositivo_id) REFERENCES "fenix-solar".dispositivos(id) ON DELETE RESTRICT;


--
-- TOC entry 4885 (class 2606 OID 16449)
-- Name: alertas alertas_medicion_id_fkey; Type: FK CONSTRAINT; Schema: fenix-solar; Owner: postgres
--

ALTER TABLE ONLY "fenix-solar".alertas
    ADD CONSTRAINT alertas_medicion_id_fkey FOREIGN KEY (medicion_id) REFERENCES "fenix-solar".mediciones(id) ON DELETE SET NULL;


--
-- TOC entry 4883 (class 2606 OID 16420)
-- Name: mediciones mediciones_dispositivo_id_fkey; Type: FK CONSTRAINT; Schema: fenix-solar; Owner: postgres
--

ALTER TABLE ONLY "fenix-solar".mediciones
    ADD CONSTRAINT mediciones_dispositivo_id_fkey FOREIGN KEY (dispositivo_id) REFERENCES "fenix-solar".dispositivos(id) ON DELETE RESTRICT;


-- Completed on 2026-11-24 07:20:08

--
-- PostgreSQL database dump complete
--

\unrestrict hMoAJApognfQe6JvaLjZeabAd7Tqu0ewJDhnccAbWq6RKCLbQRvW2D9zQD7vpsu

-- Completed on 2026-11-24 07:20:08

--
-- PostgreSQL database cluster dump complete
--

