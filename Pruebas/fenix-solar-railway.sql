-- Fénix Solar. Ejecutar en una base PostgreSQL sin el esquema "fenix-solar".
-- Estructura e historial de migraciones para una instalación nueva.
BEGIN;

CREATE SCHEMA "fenix-solar";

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

ALTER TABLE "fenix-solar".alertas ALTER COLUMN id ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME "fenix-solar".alertas_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);

CREATE TABLE "fenix-solar".cache (
    key character varying(255) NOT NULL,
    value text NOT NULL,
    expiration integer NOT NULL
);

CREATE TABLE "fenix-solar".cache_locks (
    key character varying(255) NOT NULL,
    owner character varying(255) NOT NULL,
    expiration integer NOT NULL
);

CREATE TABLE "fenix-solar".configuraciones (
    id bigint NOT NULL,
    clave character varying(60) NOT NULL,
    valor text NOT NULL,
    created_at timestamp(0) without time zone,
    updated_at timestamp(0) without time zone
);

CREATE SEQUENCE "fenix-solar".configuraciones_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;

ALTER SEQUENCE "fenix-solar".configuraciones_id_seq OWNED BY "fenix-solar".configuraciones.id;

CREATE TABLE "fenix-solar".dispositivos (
    id bigint NOT NULL,
    nombre character varying(100) NOT NULL,
    codigo character varying(50) NOT NULL,
    ubicacion character varying(150),
    estado character varying(20) DEFAULT 'activo'::character varying NOT NULL,
    creado_en timestamp with time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    CONSTRAINT dispositivos_estado_check CHECK (((estado)::text = ANY ((ARRAY['activo'::character varying, 'inactivo'::character varying, 'mantenimiento'::character varying])::text[])))
);

ALTER TABLE "fenix-solar".dispositivos ALTER COLUMN id ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME "fenix-solar".dispositivos_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);

CREATE TABLE "fenix-solar".failed_jobs (
    id bigint NOT NULL,
    uuid character varying(255) NOT NULL,
    connection text NOT NULL,
    queue text NOT NULL,
    payload text NOT NULL,
    exception text NOT NULL,
    failed_at timestamp(0) without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL
);

CREATE SEQUENCE "fenix-solar".failed_jobs_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;

ALTER SEQUENCE "fenix-solar".failed_jobs_id_seq OWNED BY "fenix-solar".failed_jobs.id;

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

CREATE TABLE "fenix-solar".jobs (
    id bigint NOT NULL,
    queue character varying(255) NOT NULL,
    payload text NOT NULL,
    attempts smallint NOT NULL,
    reserved_at integer,
    available_at integer NOT NULL,
    created_at integer NOT NULL
);

CREATE SEQUENCE "fenix-solar".jobs_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;

ALTER SEQUENCE "fenix-solar".jobs_id_seq OWNED BY "fenix-solar".jobs.id;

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

ALTER TABLE "fenix-solar".mediciones ALTER COLUMN id ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME "fenix-solar".mediciones_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);

CREATE TABLE "fenix-solar".migrations (
    id integer NOT NULL,
    migration character varying(255) NOT NULL,
    batch integer NOT NULL
);

CREATE SEQUENCE "fenix-solar".migrations_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;

ALTER SEQUENCE "fenix-solar".migrations_id_seq OWNED BY "fenix-solar".migrations.id;

CREATE TABLE "fenix-solar".password_reset_tokens (
    email character varying(255) NOT NULL,
    token character varying(255) NOT NULL,
    created_at timestamp(0) without time zone
);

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

CREATE SEQUENCE "fenix-solar".personal_access_tokens_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;

ALTER SEQUENCE "fenix-solar".personal_access_tokens_id_seq OWNED BY "fenix-solar".personal_access_tokens.id;

CREATE TABLE "fenix-solar".sessions (
    id character varying(255) NOT NULL,
    user_id bigint,
    ip_address character varying(45),
    user_agent text,
    payload text NOT NULL,
    last_activity integer NOT NULL
);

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

CREATE SEQUENCE "fenix-solar".users_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;

ALTER SEQUENCE "fenix-solar".users_id_seq OWNED BY "fenix-solar".users.id;

ALTER TABLE ONLY "fenix-solar".configuraciones ALTER COLUMN id SET DEFAULT nextval('"fenix-solar".configuraciones_id_seq'::regclass);

ALTER TABLE ONLY "fenix-solar".failed_jobs ALTER COLUMN id SET DEFAULT nextval('"fenix-solar".failed_jobs_id_seq'::regclass);

ALTER TABLE ONLY "fenix-solar".jobs ALTER COLUMN id SET DEFAULT nextval('"fenix-solar".jobs_id_seq'::regclass);

ALTER TABLE ONLY "fenix-solar".migrations ALTER COLUMN id SET DEFAULT nextval('"fenix-solar".migrations_id_seq'::regclass);

ALTER TABLE ONLY "fenix-solar".personal_access_tokens ALTER COLUMN id SET DEFAULT nextval('"fenix-solar".personal_access_tokens_id_seq'::regclass);

ALTER TABLE ONLY "fenix-solar".users ALTER COLUMN id SET DEFAULT nextval('"fenix-solar".users_id_seq'::regclass);

ALTER TABLE ONLY "fenix-solar".alertas
    ADD CONSTRAINT alertas_pkey PRIMARY KEY (id);

ALTER TABLE ONLY "fenix-solar".cache_locks
    ADD CONSTRAINT cache_locks_pkey PRIMARY KEY (key);

ALTER TABLE ONLY "fenix-solar".cache
    ADD CONSTRAINT cache_pkey PRIMARY KEY (key);

ALTER TABLE ONLY "fenix-solar".configuraciones
    ADD CONSTRAINT configuraciones_clave_unique UNIQUE (clave);

ALTER TABLE ONLY "fenix-solar".configuraciones
    ADD CONSTRAINT configuraciones_pkey PRIMARY KEY (id);

ALTER TABLE ONLY "fenix-solar".dispositivos
    ADD CONSTRAINT dispositivos_codigo_key UNIQUE (codigo);

ALTER TABLE ONLY "fenix-solar".dispositivos
    ADD CONSTRAINT dispositivos_pkey PRIMARY KEY (id);

ALTER TABLE ONLY "fenix-solar".failed_jobs
    ADD CONSTRAINT failed_jobs_pkey PRIMARY KEY (id);

ALTER TABLE ONLY "fenix-solar".failed_jobs
    ADD CONSTRAINT failed_jobs_uuid_unique UNIQUE (uuid);

ALTER TABLE ONLY "fenix-solar".job_batches
    ADD CONSTRAINT job_batches_pkey PRIMARY KEY (id);

ALTER TABLE ONLY "fenix-solar".jobs
    ADD CONSTRAINT jobs_pkey PRIMARY KEY (id);

ALTER TABLE ONLY "fenix-solar".mediciones
    ADD CONSTRAINT mediciones_pkey PRIMARY KEY (id);

ALTER TABLE ONLY "fenix-solar".migrations
    ADD CONSTRAINT migrations_pkey PRIMARY KEY (id);

ALTER TABLE ONLY "fenix-solar".password_reset_tokens
    ADD CONSTRAINT password_reset_tokens_pkey PRIMARY KEY (email);

ALTER TABLE ONLY "fenix-solar".personal_access_tokens
    ADD CONSTRAINT personal_access_tokens_pkey PRIMARY KEY (id);

ALTER TABLE ONLY "fenix-solar".personal_access_tokens
    ADD CONSTRAINT personal_access_tokens_token_unique UNIQUE (token);

ALTER TABLE ONLY "fenix-solar".sessions
    ADD CONSTRAINT sessions_pkey PRIMARY KEY (id);

ALTER TABLE ONLY "fenix-solar".users
    ADD CONSTRAINT users_email_unique UNIQUE (email);

ALTER TABLE ONLY "fenix-solar".users
    ADD CONSTRAINT users_pkey PRIMARY KEY (id);

CREATE INDEX cache_expiration_index ON "fenix-solar".cache USING btree (expiration);

CREATE INDEX cache_locks_expiration_index ON "fenix-solar".cache_locks USING btree (expiration);

CREATE INDEX idx_alertas_dispositivo_fecha ON "fenix-solar".alertas USING btree (dispositivo_id, creada_en DESC);

CREATE INDEX idx_alertas_estado ON "fenix-solar".alertas USING btree (estado);

CREATE INDEX idx_mediciones_dispositivo_fecha ON "fenix-solar".mediciones USING btree (dispositivo_id, registrada_en DESC);

CREATE INDEX jobs_queue_index ON "fenix-solar".jobs USING btree (queue);

CREATE INDEX personal_access_tokens_expires_at_index ON "fenix-solar".personal_access_tokens USING btree (expires_at);

CREATE INDEX personal_access_tokens_tokenable_type_tokenable_id_index ON "fenix-solar".personal_access_tokens USING btree (tokenable_type, tokenable_id);

CREATE INDEX sessions_last_activity_index ON "fenix-solar".sessions USING btree (last_activity);

CREATE INDEX sessions_user_id_index ON "fenix-solar".sessions USING btree (user_id);

ALTER TABLE ONLY "fenix-solar".alertas
    ADD CONSTRAINT alertas_dispositivo_id_fkey FOREIGN KEY (dispositivo_id) REFERENCES "fenix-solar".dispositivos(id) ON DELETE RESTRICT;

ALTER TABLE ONLY "fenix-solar".alertas
    ADD CONSTRAINT alertas_medicion_id_fkey FOREIGN KEY (medicion_id) REFERENCES "fenix-solar".mediciones(id) ON DELETE SET NULL;

ALTER TABLE ONLY "fenix-solar".mediciones
    ADD CONSTRAINT mediciones_dispositivo_id_fkey FOREIGN KEY (dispositivo_id) REFERENCES "fenix-solar".dispositivos(id) ON DELETE RESTRICT;

INSERT INTO "fenix-solar".migrations (migration, batch) VALUES
    ('0001_01_01_000000_create_users_table', 1),
    ('0001_01_01_000001_create_cache_table', 1),
    ('0001_01_01_000002_create_jobs_table', 1),
    ('2026_11_02_232356_create_personal_access_tokens_table', 1),
    ('2026_11_02_232357_create_fenix_settings_table', 1),
    ('2026_11_23_232000_add_gas_and_fire_sensor_columns_to_measurements_table', 1);

COMMIT;
