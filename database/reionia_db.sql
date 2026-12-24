--
-- PostgreSQL database dump
--


-- Dumped from database version 16.16 (Ubuntu 16.16-0ubuntu0.24.04.1)
-- Dumped by pg_dump version 16.16 (Ubuntu 16.16-0ubuntu0.24.04.1)

SET statement_timeout = 0;
SET lock_timeout = 0;
SET idle_in_transaction_session_timeout = 0;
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
-- Name: addresses; Type: TABLE; Schema: public; Owner: -
--

CREATE EXTENSION IF NOT EXISTS pgcrypto WITH SCHEMA public;

CREATE TABLE public.addresses (
    id bigint NOT NULL,
    user_id bigint NOT NULL,
    nama character varying(100) NOT NULL,
    hp character varying(30) NOT NULL,
    alamat text NOT NULL,
    kota character varying(80) NOT NULL,
    prov character varying(80) NOT NULL,
    pos character varying(10) NOT NULL
);


--
-- Name: addresses_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.addresses_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: addresses_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.addresses_id_seq OWNED BY public.addresses.id;


--
-- Name: categories; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.categories (
    id integer NOT NULL,
    name character varying(60) NOT NULL
);


--
-- Name: categories_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.categories_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: categories_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.categories_id_seq OWNED BY public.categories.id;


--
-- Name: order_items; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.order_items (
    id bigint NOT NULL,
    order_id character varying(20) NOT NULL,
    product_id bigint,
    name character varying(150) NOT NULL,
    price integer NOT NULL,
    size character varying(4) NOT NULL,
    color character varying(40) NOT NULL,
    qty integer NOT NULL,
    CONSTRAINT order_items_qty_check CHECK ((qty > 0))
);


--
-- Name: order_items_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.order_items_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: order_items_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.order_items_id_seq OWNED BY public.order_items.id;


--
-- Name: order_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.order_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: orders; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.orders (
    id character varying(20) NOT NULL,
    user_id bigint NOT NULL,
    order_date date DEFAULT CURRENT_DATE NOT NULL,
    addr_nama character varying(100) NOT NULL,
    addr_hp character varying(30) NOT NULL,
    addr_alamat text NOT NULL,
    addr_kota character varying(80) NOT NULL,
    addr_prov character varying(80) NOT NULL,
    addr_pos character varying(10) NOT NULL,
    kurir character varying(20) NOT NULL,
    bayar character varying(40) NOT NULL,
    ongkir integer DEFAULT 0 NOT NULL,
    total integer NOT NULL,
    status character varying(30) DEFAULT 'Menunggu Pembayaran'::character varying NOT NULL,
    resi character varying(60) DEFAULT ''::character varying NOT NULL,
    proof_name text DEFAULT ''::text NOT NULL,
    proof_data text DEFAULT ''::text NOT NULL,
    CONSTRAINT orders_status_check CHECK (((status)::text = ANY (ARRAY[('Menunggu Pembayaran'::character varying)::text, ('Menunggu Verifikasi'::character varying)::text, ('Diproses'::character varying)::text, ('Dikirim'::character varying)::text, ('Selesai'::character varying)::text, ('Ditolak'::character varying)::text])))
);


--
-- Name: product_colors; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.product_colors (
    product_id bigint NOT NULL,
    color character varying(40) NOT NULL,
    photo text DEFAULT ''::text NOT NULL,
    sort_order smallint DEFAULT 0 NOT NULL
);


--
-- Name: product_stock; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.product_stock (
    product_id bigint NOT NULL,
    color character varying(40) NOT NULL,
    size character varying(4) NOT NULL,
    qty integer DEFAULT 0 NOT NULL,
    CONSTRAINT product_stock_qty_check CHECK ((qty >= 0)),
    CONSTRAINT product_stock_size_check CHECK (((size)::text = ANY (ARRAY[('XS'::character varying)::text, ('S'::character varying)::text, ('M'::character varying)::text, ('L'::character varying)::text, ('XL'::character varying)::text, ('XXL'::character varying)::text])))
);


--
-- Name: products; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.products (
    id bigint NOT NULL,
    name character varying(150) NOT NULL,
    category character varying(60) NOT NULL,
    price integer NOT NULL,
    description text DEFAULT ''::text NOT NULL,
    photo text DEFAULT ''::text NOT NULL,
    active boolean DEFAULT true NOT NULL,
    sold integer DEFAULT 0 NOT NULL,
    CONSTRAINT products_price_check CHECK ((price >= 0))
);


--
-- Name: users; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.users (
    id bigint NOT NULL,
    name character varying(100) NOT NULL,
    email character varying(150) NOT NULL,
    phone character varying(30) DEFAULT ''::character varying NOT NULL,
    password_hash text NOT NULL,
    role character varying(10) DEFAULT 'customer'::character varying NOT NULL,
    created_at timestamp without time zone DEFAULT now() NOT NULL,
    CONSTRAINT users_role_check CHECK (((role)::text = ANY (ARRAY[('admin'::character varying)::text, ('customer'::character varying)::text])))
);


--
-- Name: users_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.users_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: users_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.users_id_seq OWNED BY public.users.id;


--
-- Name: addresses id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.addresses ALTER COLUMN id SET DEFAULT nextval('public.addresses_id_seq'::regclass);


--
-- Name: categories id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.categories ALTER COLUMN id SET DEFAULT nextval('public.categories_id_seq'::regclass);


--
-- Name: order_items id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.order_items ALTER COLUMN id SET DEFAULT nextval('public.order_items_id_seq'::regclass);


--
-- Name: users id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users ALTER COLUMN id SET DEFAULT nextval('public.users_id_seq'::regclass);


--
-- Data for Name: addresses; Type: TABLE DATA; Schema: public; Owner: -
--

INSERT INTO public.addresses VALUES (10, 2, 'Pelanggan Demo', '080000000000', 'Jl. Contoh No. 1', 'Ngawi', 'Jawa Timur', '63211');


--
-- Data for Name: categories; Type: TABLE DATA; Schema: public; Owner: -
--

INSERT INTO public.categories VALUES (1, 'Tees');
INSERT INTO public.categories VALUES (2, 'Hoodie');
INSERT INTO public.categories VALUES (3, 'Pants');
INSERT INTO public.categories VALUES (4, 'Bags');
INSERT INTO public.categories VALUES (23, 'Outerwear');
INSERT INTO public.categories VALUES (25, 'Shorts');
INSERT INTO public.categories VALUES (26, 'Utility');
INSERT INTO public.categories VALUES (28, 'Accessories');


--
-- Data for Name: order_items; Type: TABLE DATA; Schema: public; Owner: -
--

INSERT INTO public.order_items VALUES (1, 'RNA-0001', 3, 'REIONIA Signature Hoodie', 459000, 'XL', 'Red', 1);
INSERT INTO public.order_items VALUES (2, 'RNA-0002', 5, 'REIONIA Utility Bag', 279000, 'M', 'Black', 1);
INSERT INTO public.order_items VALUES (3, 'RNA-0003', 1, 'REIONIA Essential Tee', 189000, 'M', 'Black', 1);


--
-- Data for Name: orders; Type: TABLE DATA; Schema: public; Owner: -
--

INSERT INTO public.orders VALUES ('RNA-0001', 2, '2026-12-06', 'Pelanggan Demo', '080000000000', 'Jl. Contoh No. 1', 'Ngawi', 'Jawa Timur', '63211', 'JNE', 'Transfer Bank (BCA)', 20000, 479000, 'Menunggu Verifikasi', '', 'bukti-contoh.png', 'data:image/png;base64,iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mNkYPhfDwAChwGA60e6kgAAAABJRU5ErkJggg==');
INSERT INTO public.orders VALUES ('RNA-0002', 2, '2026-12-11', 'Pelanggan Demo', '080000000000', 'Jl. Contoh No. 1', 'Ngawi', 'Jawa Timur', '63211', 'JNE', 'Transfer Bank (BCA)', 20000, 299000, 'Ditolak', '', 'bukti-contoh.png', 'data:image/png;base64,iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mNkYPhfDwAChwGA60e6kgAAAABJRU5ErkJggg==');
INSERT INTO public.orders VALUES ('RNA-0003', 2, '2026-12-11', 'Pelanggan Demo', '080000000000', 'Jl. Contoh No. 1', 'Ngawi', 'Jawa Timur', '63211', 'JNE', 'Transfer Bank (BCA)', 20000, 209000, 'Selesai', 'DEMO123456', 'bukti-contoh.png', 'data:image/png;base64,iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mNkYPhfDwAChwGA60e6kgAAAABJRU5ErkJggg==');


--
-- Data for Name: product_colors; Type: TABLE DATA; Schema: public; Owner: -
--

INSERT INTO public.product_colors VALUES (1, 'Black', 'assets/images/products/essential-tee-black.jpg', 0);
INSERT INTO public.product_colors VALUES (1, 'White', 'assets/images/products/essential-tee-white.jpg', 1);
INSERT INTO public.product_colors VALUES (2, 'Black', 'assets/images/products/graphic-tee-black.jpg', 0);
INSERT INTO public.product_colors VALUES (2, 'Charcoal', 'assets/images/products/graphic-tee-charcoal.jpg', 1);
INSERT INTO public.product_colors VALUES (3, 'Black', 'assets/images/products/hoodie-black.jpg', 0);
INSERT INTO public.product_colors VALUES (10, 'White', 'assets/images/products/longsleeve-white.jpg', 0);
INSERT INTO public.product_colors VALUES (11, 'Black', 'assets/images/products/longsleeve-black.jpg', 0);
INSERT INTO public.product_colors VALUES (12, 'Black', 'assets/images/products/zip-hoodie-black.jpg', 0);
INSERT INTO public.product_colors VALUES (13, 'Burgundy', 'assets/images/products/hoodie-burgundy.jpg', 0);
INSERT INTO public.product_colors VALUES (14, 'Charcoal', 'assets/images/products/crewneck-charcoal.jpg', 0);
INSERT INTO public.product_colors VALUES (15, 'Black / Burgundy', 'assets/images/products/varsity-jacket-red-black.jpg', 0);
INSERT INTO public.product_colors VALUES (16, 'Black / Red', 'assets/images/products/track-jacket-black-red.jpg', 0);
INSERT INTO public.product_colors VALUES (17, 'Charcoal', 'assets/images/products/overshirt-charcoal.jpg', 0);
INSERT INTO public.product_colors VALUES (18, 'Black', 'assets/images/products/cargo-pants-black.jpg', 0);
INSERT INTO public.product_colors VALUES (3, 'Red', 'assets/images/products/hoodie-red.jpg', 1);
INSERT INTO public.product_colors VALUES (4, 'Black', 'assets/images/products/cargo-black.jpg', 0);
INSERT INTO public.product_colors VALUES (4, 'Olive', 'assets/images/products/cargo-olive.jpg', 1);
INSERT INTO public.product_colors VALUES (5, 'Black', 'assets/images/products/utility-bag-black.jpg', 0);
INSERT INTO public.product_colors VALUES (6, 'Black', 'assets/images/products/oversized-tee-black.jpg', 0);
INSERT INTO public.product_colors VALUES (7, 'White', 'assets/images/products/oversized-tee-white.jpg', 0);
INSERT INTO public.product_colors VALUES (8, 'Charcoal', 'assets/images/products/washed-tee-charcoal.jpg', 0);
INSERT INTO public.product_colors VALUES (9, 'Black', 'assets/images/products/flame-graphic-tee.jpg', 0);
INSERT INTO public.product_colors VALUES (19, 'Olive', 'assets/images/products/cargo-pants-olive.jpg', 0);
INSERT INTO public.product_colors VALUES (20, 'Charcoal', 'assets/images/products/wide-denim-charcoal.jpg', 0);
INSERT INTO public.product_colors VALUES (21, 'Black / Red', 'assets/images/products/track-pants-black-red.jpg', 0);
INSERT INTO public.product_colors VALUES (22, 'Black', 'assets/images/products/utility-shorts-black.jpg', 0);
INSERT INTO public.product_colors VALUES (23, 'Black', 'assets/images/products/tactical-vest-black.jpg', 0);
INSERT INTO public.product_colors VALUES (24, 'Black', 'assets/images/products/crossbody-bag-black.jpg', 0);
INSERT INTO public.product_colors VALUES (25, 'Black', 'assets/images/products/utility-backpack-black.jpg', 0);
INSERT INTO public.product_colors VALUES (26, 'Black', 'assets/images/products/logo-cap-black.jpg', 0);
INSERT INTO public.product_colors VALUES (27, 'Black', 'assets/images/products/logo-beanie-black.jpg', 0);
INSERT INTO public.product_colors VALUES (28, 'Black', 'assets/images/products/logo-belt-black.jpg', 0);
INSERT INTO public.product_colors VALUES (29, 'Silver', 'assets/images/products/star-pendant-necklace.jpg', 0);


--
-- Data for Name: product_stock; Type: TABLE DATA; Schema: public; Owner: -
--

INSERT INTO public.product_stock VALUES (1, 'Black', 'XS', 3);
INSERT INTO public.product_stock VALUES (1, 'Black', 'S', 6);
INSERT INTO public.product_stock VALUES (1, 'Black', 'M', 7);
INSERT INTO public.product_stock VALUES (1, 'Black', 'L', 5);
INSERT INTO public.product_stock VALUES (1, 'Black', 'XL', 3);
INSERT INTO public.product_stock VALUES (1, 'Black', 'XXL', 1);
INSERT INTO public.product_stock VALUES (1, 'White', 'XS', 2);
INSERT INTO public.product_stock VALUES (1, 'White', 'S', 6);
INSERT INTO public.product_stock VALUES (1, 'White', 'M', 7);
INSERT INTO public.product_stock VALUES (1, 'White', 'L', 5);
INSERT INTO public.product_stock VALUES (1, 'White', 'XL', 3);
INSERT INTO public.product_stock VALUES (1, 'White', 'XXL', 1);
INSERT INTO public.product_stock VALUES (2, 'Black', 'XS', 0);
INSERT INTO public.product_stock VALUES (2, 'Black', 'S', 4);
INSERT INTO public.product_stock VALUES (2, 'Black', 'M', 5);
INSERT INTO public.product_stock VALUES (2, 'Black', 'L', 5);
INSERT INTO public.product_stock VALUES (2, 'Black', 'XL', 2);
INSERT INTO public.product_stock VALUES (2, 'Black', 'XXL', 0);
INSERT INTO public.product_stock VALUES (2, 'Charcoal', 'XS', 0);
INSERT INTO public.product_stock VALUES (2, 'Charcoal', 'S', 4);
INSERT INTO public.product_stock VALUES (2, 'Charcoal', 'M', 5);
INSERT INTO public.product_stock VALUES (2, 'Charcoal', 'L', 5);
INSERT INTO public.product_stock VALUES (2, 'Charcoal', 'XL', 2);
INSERT INTO public.product_stock VALUES (2, 'Charcoal', 'XXL', 0);
INSERT INTO public.product_stock VALUES (3, 'Black', 'XS', 0);
INSERT INTO public.product_stock VALUES (3, 'Black', 'S', 2);
INSERT INTO public.product_stock VALUES (3, 'Black', 'M', 3);
INSERT INTO public.product_stock VALUES (3, 'Black', 'L', 3);
INSERT INTO public.product_stock VALUES (3, 'Black', 'XL', 2);
INSERT INTO public.product_stock VALUES (3, 'Black', 'XXL', 1);
INSERT INTO public.product_stock VALUES (3, 'Red', 'XS', 0);
INSERT INTO public.product_stock VALUES (3, 'Red', 'S', 2);
INSERT INTO public.product_stock VALUES (3, 'Red', 'M', 3);
INSERT INTO public.product_stock VALUES (3, 'Red', 'L', 3);
INSERT INTO public.product_stock VALUES (3, 'Red', 'XL', 0);
INSERT INTO public.product_stock VALUES (3, 'Red', 'XXL', 0);
INSERT INTO public.product_stock VALUES (4, 'Black', 'XS', 0);
INSERT INTO public.product_stock VALUES (4, 'Black', 'S', 3);
INSERT INTO public.product_stock VALUES (4, 'Black', 'M', 4);
INSERT INTO public.product_stock VALUES (4, 'Black', 'L', 4);
INSERT INTO public.product_stock VALUES (4, 'Black', 'XL', 3);
INSERT INTO public.product_stock VALUES (4, 'Black', 'XXL', 0);
INSERT INTO public.product_stock VALUES (4, 'Olive', 'XS', 0);
INSERT INTO public.product_stock VALUES (4, 'Olive', 'S', 2);
INSERT INTO public.product_stock VALUES (4, 'Olive', 'M', 4);
INSERT INTO public.product_stock VALUES (4, 'Olive', 'L', 4);
INSERT INTO public.product_stock VALUES (4, 'Olive', 'XL', 2);
INSERT INTO public.product_stock VALUES (4, 'Olive', 'XXL', 0);
INSERT INTO public.product_stock VALUES (5, 'Black', 'XS', 0);
INSERT INTO public.product_stock VALUES (5, 'Black', 'S', 0);
INSERT INTO public.product_stock VALUES (5, 'Black', 'M', 8);
INSERT INTO public.product_stock VALUES (5, 'Black', 'L', 0);
INSERT INTO public.product_stock VALUES (5, 'Black', 'XL', 0);
INSERT INTO public.product_stock VALUES (5, 'Black', 'XXL', 0);
INSERT INTO public.product_stock VALUES (6, 'Black', 'XS', 2);
INSERT INTO public.product_stock VALUES (6, 'Black', 'S', 5);
INSERT INTO public.product_stock VALUES (6, 'Black', 'M', 8);
INSERT INTO public.product_stock VALUES (6, 'Black', 'L', 8);
INSERT INTO public.product_stock VALUES (6, 'Black', 'XL', 5);
INSERT INTO public.product_stock VALUES (6, 'Black', 'XXL', 2);
INSERT INTO public.product_stock VALUES (7, 'White', 'XS', 2);
INSERT INTO public.product_stock VALUES (7, 'White', 'S', 5);
INSERT INTO public.product_stock VALUES (7, 'White', 'M', 8);
INSERT INTO public.product_stock VALUES (7, 'White', 'L', 8);
INSERT INTO public.product_stock VALUES (7, 'White', 'XL', 5);
INSERT INTO public.product_stock VALUES (7, 'White', 'XXL', 2);
INSERT INTO public.product_stock VALUES (8, 'Charcoal', 'XS', 2);
INSERT INTO public.product_stock VALUES (8, 'Charcoal', 'S', 5);
INSERT INTO public.product_stock VALUES (8, 'Charcoal', 'M', 8);
INSERT INTO public.product_stock VALUES (8, 'Charcoal', 'L', 8);
INSERT INTO public.product_stock VALUES (8, 'Charcoal', 'XL', 5);
INSERT INTO public.product_stock VALUES (8, 'Charcoal', 'XXL', 2);
INSERT INTO public.product_stock VALUES (9, 'Black', 'XS', 2);
INSERT INTO public.product_stock VALUES (9, 'Black', 'S', 5);
INSERT INTO public.product_stock VALUES (9, 'Black', 'M', 8);
INSERT INTO public.product_stock VALUES (9, 'Black', 'L', 8);
INSERT INTO public.product_stock VALUES (9, 'Black', 'XL', 5);
INSERT INTO public.product_stock VALUES (9, 'Black', 'XXL', 2);
INSERT INTO public.product_stock VALUES (10, 'White', 'XS', 2);
INSERT INTO public.product_stock VALUES (10, 'White', 'S', 5);
INSERT INTO public.product_stock VALUES (10, 'White', 'M', 8);
INSERT INTO public.product_stock VALUES (10, 'White', 'L', 8);
INSERT INTO public.product_stock VALUES (10, 'White', 'XL', 5);
INSERT INTO public.product_stock VALUES (10, 'White', 'XXL', 2);
INSERT INTO public.product_stock VALUES (11, 'Black', 'XS', 2);
INSERT INTO public.product_stock VALUES (11, 'Black', 'S', 5);
INSERT INTO public.product_stock VALUES (11, 'Black', 'M', 8);
INSERT INTO public.product_stock VALUES (11, 'Black', 'L', 8);
INSERT INTO public.product_stock VALUES (11, 'Black', 'XL', 5);
INSERT INTO public.product_stock VALUES (11, 'Black', 'XXL', 2);
INSERT INTO public.product_stock VALUES (12, 'Black', 'XS', 2);
INSERT INTO public.product_stock VALUES (12, 'Black', 'S', 5);
INSERT INTO public.product_stock VALUES (12, 'Black', 'M', 8);
INSERT INTO public.product_stock VALUES (12, 'Black', 'L', 8);
INSERT INTO public.product_stock VALUES (12, 'Black', 'XL', 5);
INSERT INTO public.product_stock VALUES (12, 'Black', 'XXL', 2);
INSERT INTO public.product_stock VALUES (13, 'Burgundy', 'XS', 2);
INSERT INTO public.product_stock VALUES (13, 'Burgundy', 'S', 5);
INSERT INTO public.product_stock VALUES (13, 'Burgundy', 'M', 8);
INSERT INTO public.product_stock VALUES (13, 'Burgundy', 'L', 8);
INSERT INTO public.product_stock VALUES (13, 'Burgundy', 'XL', 5);
INSERT INTO public.product_stock VALUES (13, 'Burgundy', 'XXL', 2);
INSERT INTO public.product_stock VALUES (14, 'Charcoal', 'XS', 2);
INSERT INTO public.product_stock VALUES (14, 'Charcoal', 'S', 5);
INSERT INTO public.product_stock VALUES (14, 'Charcoal', 'M', 8);
INSERT INTO public.product_stock VALUES (14, 'Charcoal', 'L', 8);
INSERT INTO public.product_stock VALUES (14, 'Charcoal', 'XL', 5);
INSERT INTO public.product_stock VALUES (14, 'Charcoal', 'XXL', 2);
INSERT INTO public.product_stock VALUES (15, 'Black / Burgundy', 'XS', 2);
INSERT INTO public.product_stock VALUES (15, 'Black / Burgundy', 'S', 5);
INSERT INTO public.product_stock VALUES (15, 'Black / Burgundy', 'M', 8);
INSERT INTO public.product_stock VALUES (15, 'Black / Burgundy', 'L', 8);
INSERT INTO public.product_stock VALUES (15, 'Black / Burgundy', 'XL', 5);
INSERT INTO public.product_stock VALUES (15, 'Black / Burgundy', 'XXL', 2);
INSERT INTO public.product_stock VALUES (16, 'Black / Red', 'XS', 2);
INSERT INTO public.product_stock VALUES (16, 'Black / Red', 'S', 5);
INSERT INTO public.product_stock VALUES (16, 'Black / Red', 'M', 8);
INSERT INTO public.product_stock VALUES (16, 'Black / Red', 'L', 8);
INSERT INTO public.product_stock VALUES (16, 'Black / Red', 'XL', 5);
INSERT INTO public.product_stock VALUES (16, 'Black / Red', 'XXL', 2);
INSERT INTO public.product_stock VALUES (17, 'Charcoal', 'XS', 2);
INSERT INTO public.product_stock VALUES (17, 'Charcoal', 'S', 5);
INSERT INTO public.product_stock VALUES (17, 'Charcoal', 'M', 8);
INSERT INTO public.product_stock VALUES (17, 'Charcoal', 'L', 8);
INSERT INTO public.product_stock VALUES (17, 'Charcoal', 'XL', 5);
INSERT INTO public.product_stock VALUES (17, 'Charcoal', 'XXL', 2);
INSERT INTO public.product_stock VALUES (18, 'Black', 'XS', 2);
INSERT INTO public.product_stock VALUES (18, 'Black', 'S', 5);
INSERT INTO public.product_stock VALUES (18, 'Black', 'M', 8);
INSERT INTO public.product_stock VALUES (18, 'Black', 'L', 8);
INSERT INTO public.product_stock VALUES (18, 'Black', 'XL', 5);
INSERT INTO public.product_stock VALUES (18, 'Black', 'XXL', 2);
INSERT INTO public.product_stock VALUES (19, 'Olive', 'XS', 2);
INSERT INTO public.product_stock VALUES (19, 'Olive', 'S', 5);
INSERT INTO public.product_stock VALUES (19, 'Olive', 'M', 8);
INSERT INTO public.product_stock VALUES (19, 'Olive', 'L', 8);
INSERT INTO public.product_stock VALUES (19, 'Olive', 'XL', 5);
INSERT INTO public.product_stock VALUES (19, 'Olive', 'XXL', 2);
INSERT INTO public.product_stock VALUES (20, 'Charcoal', 'XS', 2);
INSERT INTO public.product_stock VALUES (20, 'Charcoal', 'S', 5);
INSERT INTO public.product_stock VALUES (20, 'Charcoal', 'M', 8);
INSERT INTO public.product_stock VALUES (20, 'Charcoal', 'L', 8);
INSERT INTO public.product_stock VALUES (20, 'Charcoal', 'XL', 5);
INSERT INTO public.product_stock VALUES (20, 'Charcoal', 'XXL', 2);
INSERT INTO public.product_stock VALUES (21, 'Black / Red', 'XS', 2);
INSERT INTO public.product_stock VALUES (21, 'Black / Red', 'S', 5);
INSERT INTO public.product_stock VALUES (21, 'Black / Red', 'M', 8);
INSERT INTO public.product_stock VALUES (21, 'Black / Red', 'L', 8);
INSERT INTO public.product_stock VALUES (21, 'Black / Red', 'XL', 5);
INSERT INTO public.product_stock VALUES (21, 'Black / Red', 'XXL', 2);
INSERT INTO public.product_stock VALUES (22, 'Black', 'XS', 2);
INSERT INTO public.product_stock VALUES (22, 'Black', 'S', 5);
INSERT INTO public.product_stock VALUES (22, 'Black', 'M', 8);
INSERT INTO public.product_stock VALUES (22, 'Black', 'L', 8);
INSERT INTO public.product_stock VALUES (22, 'Black', 'XL', 5);
INSERT INTO public.product_stock VALUES (22, 'Black', 'XXL', 2);
INSERT INTO public.product_stock VALUES (23, 'Black', 'XS', 2);
INSERT INTO public.product_stock VALUES (23, 'Black', 'S', 5);
INSERT INTO public.product_stock VALUES (23, 'Black', 'M', 8);
INSERT INTO public.product_stock VALUES (23, 'Black', 'L', 8);
INSERT INTO public.product_stock VALUES (23, 'Black', 'XL', 5);
INSERT INTO public.product_stock VALUES (23, 'Black', 'XXL', 2);
INSERT INTO public.product_stock VALUES (24, 'Black', 'XS', 0);
INSERT INTO public.product_stock VALUES (24, 'Black', 'S', 0);
INSERT INTO public.product_stock VALUES (24, 'Black', 'M', 12);
INSERT INTO public.product_stock VALUES (24, 'Black', 'L', 0);
INSERT INTO public.product_stock VALUES (24, 'Black', 'XL', 0);
INSERT INTO public.product_stock VALUES (24, 'Black', 'XXL', 0);
INSERT INTO public.product_stock VALUES (25, 'Black', 'XS', 0);
INSERT INTO public.product_stock VALUES (25, 'Black', 'S', 0);
INSERT INTO public.product_stock VALUES (25, 'Black', 'M', 12);
INSERT INTO public.product_stock VALUES (25, 'Black', 'L', 0);
INSERT INTO public.product_stock VALUES (25, 'Black', 'XL', 0);
INSERT INTO public.product_stock VALUES (25, 'Black', 'XXL', 0);
INSERT INTO public.product_stock VALUES (26, 'Black', 'XS', 0);
INSERT INTO public.product_stock VALUES (26, 'Black', 'S', 0);
INSERT INTO public.product_stock VALUES (26, 'Black', 'M', 12);
INSERT INTO public.product_stock VALUES (26, 'Black', 'L', 0);
INSERT INTO public.product_stock VALUES (26, 'Black', 'XL', 0);
INSERT INTO public.product_stock VALUES (26, 'Black', 'XXL', 0);
INSERT INTO public.product_stock VALUES (27, 'Black', 'XS', 0);
INSERT INTO public.product_stock VALUES (27, 'Black', 'S', 0);
INSERT INTO public.product_stock VALUES (27, 'Black', 'M', 12);
INSERT INTO public.product_stock VALUES (27, 'Black', 'L', 0);
INSERT INTO public.product_stock VALUES (27, 'Black', 'XL', 0);
INSERT INTO public.product_stock VALUES (27, 'Black', 'XXL', 0);
INSERT INTO public.product_stock VALUES (28, 'Black', 'XS', 0);
INSERT INTO public.product_stock VALUES (28, 'Black', 'S', 0);
INSERT INTO public.product_stock VALUES (28, 'Black', 'M', 12);
INSERT INTO public.product_stock VALUES (28, 'Black', 'L', 0);
INSERT INTO public.product_stock VALUES (28, 'Black', 'XL', 0);
INSERT INTO public.product_stock VALUES (28, 'Black', 'XXL', 0);
INSERT INTO public.product_stock VALUES (29, 'Silver', 'XS', 0);
INSERT INTO public.product_stock VALUES (29, 'Silver', 'S', 0);
INSERT INTO public.product_stock VALUES (29, 'Silver', 'M', 12);
INSERT INTO public.product_stock VALUES (29, 'Silver', 'L', 0);
INSERT INTO public.product_stock VALUES (29, 'Silver', 'XL', 0);
INSERT INTO public.product_stock VALUES (29, 'Silver', 'XXL', 0);


--
-- Data for Name: products; Type: TABLE DATA; Schema: public; Owner: -
--

INSERT INTO public.products VALUES (1, 'REIONIA Essential Tee', 'Tees', 189000, 'Kaos cotton combed 24s, potongan boxy, sablon rubber minimalis di dada.', '', true, 25);
INSERT INTO public.products VALUES (2, 'REIONIA Oversized Graphic Tee', 'Tees', 229000, 'Oversized fit, cotton 20s heavyweight, grafis eksperimental di bagian punggung.', '', true, 31);
INSERT INTO public.products VALUES (3, 'REIONIA Signature Hoodie', 'Hoodie', 459000, 'Hoodie fleece 320gsm, bordir logo REIONIA, kantong kanguru dan hood dua lapis.', '', true, 19);
INSERT INTO public.products VALUES (4, 'REIONIA Cargo Pants', 'Pants', 389000, 'Celana cargo ripstop dengan enam kantong, pinggang adjustable, potongan relaxed.', '', true, 12);
INSERT INTO public.products VALUES (5, 'REIONIA Utility Bag', 'Bags', 279000, 'Tas selempang utility water-resistant dengan tiga kompartemen dan strap adjustable.', '', true, 21);
INSERT INTO public.products VALUES (6, 'REIONIA Oversized Emblem Tee - Black', 'Tees', 219000, 'Oversized cotton tee dengan emblem REIONIA di bagian dada. Material heavyweight dengan siluet boxy.', 'assets/images/products/oversized-tee-black.jpg', true, 0);
INSERT INTO public.products VALUES (7, 'REIONIA Oversized Emblem Tee - White', 'Tees', 219000, 'Oversized cotton tee warna putih dengan emblem bintang REIONIA yang minimal.', 'assets/images/products/oversized-tee-white.jpg', true, 0);
INSERT INTO public.products VALUES (8, 'REIONIA Washed Graphic Tee', 'Tees', 239000, 'Kaos washed charcoal dengan tekstur vintage dan emblem gelap yang understated.', 'assets/images/products/washed-tee-charcoal.jpg', true, 0);
INSERT INTO public.products VALUES (9, 'REIONIA Flame Graphic Tee', 'Tees', 249000, 'Kaos hitam dengan grafis merah bergaya flame dan emblem REIONIA di dada.', 'assets/images/products/flame-graphic-tee.jpg', true, 0);
INSERT INTO public.products VALUES (10, 'REIONIA Core Long Sleeve - White', 'Tees', 259000, 'Long sleeve putih dengan emblem kecil dan potongan relaxed untuk layering.', 'assets/images/products/longsleeve-white.jpg', true, 0);
INSERT INTO public.products VALUES (11, 'REIONIA Core Long Sleeve - Black', 'Tees', 259000, 'Long sleeve hitam minimal dengan emblem REIONIA di bagian dada.', 'assets/images/products/longsleeve-black.jpg', true, 0);
INSERT INTO public.products VALUES (12, 'REIONIA Utility Zip Hoodie', 'Hoodie', 489000, 'Zip hoodie fleece hitam dengan detail emblem dan kantong depan bergaya utility.', 'assets/images/products/zip-hoodie-black.jpg', true, 0);
INSERT INTO public.products VALUES (13, 'REIONIA Signal Hoodie - Burgundy', 'Hoodie', 469000, 'Hoodie burgundy dengan emblem kontras, fleece tebal, dan fit relaxed.', 'assets/images/products/hoodie-burgundy.jpg', true, 0);
INSERT INTO public.products VALUES (14, 'REIONIA Washed Crewneck', 'Hoodie', 429000, 'Crewneck charcoal washed dengan emblem minimal dan ribbed cuffs.', 'assets/images/products/crewneck-charcoal.jpg', true, 0);
INSERT INTO public.products VALUES (15, 'REIONIA Varsity Jacket', 'Outerwear', 699000, 'Varsity jacket hitam dengan lengan burgundy, aksen merah, dan emblem bordir.', 'assets/images/products/varsity-jacket-red-black.jpg', true, 0);
INSERT INTO public.products VALUES (16, 'REIONIA Track Jacket', 'Outerwear', 549000, 'Track jacket hitam dengan panel merah geometris dan emblem REIONIA.', 'assets/images/products/track-jacket-black-red.jpg', true, 0);
INSERT INTO public.products VALUES (17, 'REIONIA Washed Utility Overshirt', 'Outerwear', 499000, 'Overshirt charcoal dengan tekstur washed, saku dada, dan siluet boxy.', 'assets/images/products/overshirt-charcoal.jpg', true, 0);
INSERT INTO public.products VALUES (18, 'REIONIA Multi-Pocket Cargo', 'Pants', 429000, 'Cargo pants hitam dengan beberapa saku utilitas dan relaxed straight fit.', 'assets/images/products/cargo-pants-black.jpg', true, 0);
INSERT INTO public.products VALUES (19, 'REIONIA Field Cargo Pants', 'Pants', 429000, 'Cargo pants olive dengan detail utilitas, adjustable waist, dan relaxed fit.', 'assets/images/products/cargo-pants-olive.jpg', true, 0);
INSERT INTO public.products VALUES (20, 'REIONIA Wide Denim', 'Pants', 459000, 'Wide-leg denim charcoal dengan washed finish dan siluet loose streetwear.', 'assets/images/products/wide-denim-charcoal.jpg', true, 0);
INSERT INTO public.products VALUES (21, 'REIONIA Side Stripe Track Pants', 'Pants', 389000, 'Track pants hitam dengan side stripe merah dan emblem kecil.', 'assets/images/products/track-pants-black-red.jpg', true, 0);
INSERT INTO public.products VALUES (22, 'REIONIA Utility Shorts', 'Shorts', 289000, 'Utility shorts hitam dengan drawstring waist dan emblem pada bagian bawah.', 'assets/images/products/utility-shorts-black.jpg', true, 0);
INSERT INTO public.products VALUES (23, 'REIONIA Tactical Utility Vest', 'Utility', 399000, 'Vest utilitas hitam dengan multi-pocket layout dan emblem REIONIA.', 'assets/images/products/tactical-vest-black.jpg', true, 0);
INSERT INTO public.products VALUES (24, 'REIONIA Utility Crossbody', 'Bags', 329000, 'Tas crossbody hitam dengan beberapa kompartemen, strap adjustable, dan emblem.', 'assets/images/products/crossbody-bag-black.jpg', true, 0);
INSERT INTO public.products VALUES (25, 'REIONIA Utility Backpack', 'Bags', 449000, 'Backpack hitam dengan detail strap utilitas, kompartemen luas, dan emblem.', 'assets/images/products/utility-backpack-black.jpg', true, 0);
INSERT INTO public.products VALUES (26, 'REIONIA Star Logo Cap', 'Accessories', 189000, 'Cap hitam bergaya classic dengan emblem bintang bordir di bagian depan.', 'assets/images/products/logo-cap-black.jpg', true, 0);
INSERT INTO public.products VALUES (27, 'REIONIA Ribbed Logo Beanie', 'Accessories', 159000, 'Beanie rajut hitam dengan emblem REIONIA pada bagian cuff.', 'assets/images/products/logo-beanie-black.jpg', true, 0);
INSERT INTO public.products VALUES (28, 'REIONIA Emblem Buckle Belt', 'Accessories', 179000, 'Ikat pinggang hitam dengan buckle metal dan detail emblem bintang.', 'assets/images/products/logo-belt-black.jpg', true, 0);
INSERT INTO public.products VALUES (29, 'REIONIA Star Pendant Necklace', 'Accessories', 199000, 'Kalung chain metal dengan pendant emblem bintang REIONIA.', 'assets/images/products/star-pendant-necklace.jpg', true, 0);


--
-- Data for Name: users; Type: TABLE DATA; Schema: public; Owner: -
--

INSERT INTO public.users VALUES (1, 'Admin REIONIA', 'admin@reionia.id', '081200000000', '$2a$06$U9jdHkaMoheU3QBSgCiFROUM/Iy/LFBqyLTmkHD9Ol3ioEXSSr/7e', 'admin', '2026-12-06 10:40:08.653034');
INSERT INTO public.users VALUES (2, 'Pelanggan Demo', 'pelanggan@reionia.id', '080000000000', '$2a$10$Gaefsc.QbIQiwMa/7Nt38.ZAhX3pwSYPI6l1vCPjQbTivBvcE6IDC', 'customer', '2026-12-06 11:22:55.985598');


--
-- Name: addresses_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.addresses_id_seq', 10, true);


--
-- Name: categories_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.categories_id_seq', 44, true);


--
-- Name: order_items_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.order_items_id_seq', 3, true);


--
-- Name: order_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.order_seq', 3, true);


--
-- Name: users_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.users_id_seq', 3, true);


--
-- Name: addresses addresses_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.addresses
    ADD CONSTRAINT addresses_pkey PRIMARY KEY (id);


--
-- Name: categories categories_name_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.categories
    ADD CONSTRAINT categories_name_key UNIQUE (name);


--
-- Name: categories categories_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.categories
    ADD CONSTRAINT categories_pkey PRIMARY KEY (id);


--
-- Name: order_items order_items_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.order_items
    ADD CONSTRAINT order_items_pkey PRIMARY KEY (id);


--
-- Name: orders orders_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_pkey PRIMARY KEY (id);


--
-- Name: product_colors product_colors_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.product_colors
    ADD CONSTRAINT product_colors_pkey PRIMARY KEY (product_id, color);


--
-- Name: product_stock product_stock_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.product_stock
    ADD CONSTRAINT product_stock_pkey PRIMARY KEY (product_id, color, size);


--
-- Name: products products_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_pkey PRIMARY KEY (id);


--
-- Name: users users_email_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_email_key UNIQUE (email);


--
-- Name: users users_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_pkey PRIMARY KEY (id);


--
-- Name: idx_items_order; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_items_order ON public.order_items USING btree (order_id);


--
-- Name: idx_orders_user; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_orders_user ON public.orders USING btree (user_id);


--
-- Name: idx_products_cat; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_products_cat ON public.products USING btree (category);


--
-- Name: addresses addresses_user_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.addresses
    ADD CONSTRAINT addresses_user_id_fkey FOREIGN KEY (user_id) REFERENCES public.users(id) ON DELETE CASCADE;


--
-- Name: order_items order_items_order_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.order_items
    ADD CONSTRAINT order_items_order_id_fkey FOREIGN KEY (order_id) REFERENCES public.orders(id) ON DELETE CASCADE;


--
-- Name: orders orders_user_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_user_id_fkey FOREIGN KEY (user_id) REFERENCES public.users(id);


--
-- Name: product_colors product_colors_product_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.product_colors
    ADD CONSTRAINT product_colors_product_id_fkey FOREIGN KEY (product_id) REFERENCES public.products(id) ON DELETE CASCADE;


--
-- Name: product_stock product_stock_product_id_color_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.product_stock
    ADD CONSTRAINT product_stock_product_id_color_fkey FOREIGN KEY (product_id, color) REFERENCES public.product_colors(product_id, color) ON DELETE CASCADE;


--
-- Name: products products_category_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_category_fkey FOREIGN KEY (category) REFERENCES public.categories(name) ON UPDATE CASCADE;


--
-- PostgreSQL database dump complete
--


