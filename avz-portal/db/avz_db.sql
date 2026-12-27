-- Схема БД «avz_portal»: данные сайта, заказов, серий продукции и обращений
CREATE TABLE role (
  role_id      smallserial PRIMARY KEY,
  role_name    varchar(50)  NOT NULL UNIQUE,
  description  varchar(200)
);
CREATE TABLE employee (
  employee_id  serial PRIMARY KEY,
  full_name    varchar(120) NOT NULL,
  role_id      smallint NOT NULL REFERENCES role(role_id),
  department   varchar(80)  NOT NULL,
  email        varchar(120) NOT NULL UNIQUE,
  is_active    boolean NOT NULL DEFAULT true
);
CREATE TABLE customer (
  customer_id    serial PRIMARY KEY,
  customer_type  varchar(20) NOT NULL
    CHECK (customer_type IN ('vet','breeder','farm','distributor','owner')),
  full_name      varchar(120) NOT NULL,
  organization   varchar(150),
  email          varchar(120) NOT NULL UNIQUE,
  phone          varchar(20),
  city           varchar(80),
  consent_pd     boolean NOT NULL DEFAULT false,
  consent_date   timestamptz,
  created_at     timestamptz NOT NULL DEFAULT now(),
  CHECK (NOT consent_pd OR consent_date IS NOT NULL)
);
CREATE TABLE product_category (
  category_id  serial PRIMARY KEY,
  parent_id    integer REFERENCES product_category(category_id),
  name         varchar(100) NOT NULL,
  animal_group varchar(20) NOT NULL CHECK (animal_group IN ('home','farm'))
);
CREATE TABLE product (
  product_id     serial PRIMARY KEY,
  sku            varchar(30) NOT NULL UNIQUE,
  name           varchar(200) NOT NULL,
  category_id    integer NOT NULL REFERENCES product_category(category_id),
  dosage_form    varchar(60),
  registration_no varchar(50),
  price          numeric(12,2) NOT NULL CHECK (price >= 0),
  is_published   boolean NOT NULL DEFAULT true
);
CREATE TABLE batch (
  batch_id       serial PRIMARY KEY,
  product_id     integer NOT NULL REFERENCES product(product_id),
  batch_number   varchar(30) NOT NULL,
  produced_on    date NOT NULL,
  expiry_date    date NOT NULL,
  qc_status      varchar(15) NOT NULL DEFAULT 'quarantine'
    CHECK (qc_status IN ('quarantine','released','rejected')),
  UNIQUE (product_id, batch_number),
  CHECK (expiry_date > produced_on)
);
CREATE TABLE stock_balance (
  balance_id   serial PRIMARY KEY,
  batch_id     integer NOT NULL REFERENCES batch(batch_id),
  warehouse    varchar(40) NOT NULL,
  quantity     integer NOT NULL CHECK (quantity >= 0),
  reserved     integer NOT NULL DEFAULT 0 CHECK (reserved >= 0),
  updated_at   timestamptz NOT NULL DEFAULT now(),
  UNIQUE (batch_id, warehouse),
  CHECK (reserved <= quantity)
);
CREATE TABLE sales_order (
  order_id     serial PRIMARY KEY,
  order_no     varchar(20) NOT NULL UNIQUE,
  customer_id  integer NOT NULL REFERENCES customer(customer_id),
  manager_id   integer REFERENCES employee(employee_id),
  status       varchar(15) NOT NULL DEFAULT 'new'
    CHECK (status IN ('new','confirmed','shipped','closed','cancelled')),
  source       varchar(10) NOT NULL DEFAULT 'site' CHECK (source IN ('site','phone','1c')),
  created_at   timestamptz NOT NULL DEFAULT now(),
  external_id  varchar(36)
);
CREATE TABLE order_item (
  item_id     serial PRIMARY KEY,
  order_id    integer NOT NULL REFERENCES sales_order(order_id) ON DELETE CASCADE,
  product_id  integer NOT NULL REFERENCES product(product_id),
  batch_id    integer REFERENCES batch(batch_id),
  quantity    integer NOT NULL CHECK (quantity > 0),
  unit_price  numeric(12,2) NOT NULL CHECK (unit_price >= 0)
);
CREATE TABLE document (
  document_id  serial PRIMARY KEY,
  doc_type     varchar(30) NOT NULL
    CHECK (doc_type IN ('instruction','registration','certificate','sds')),
  title        varchar(200) NOT NULL,
  file_path    varchar(300) NOT NULL,
  valid_from   date NOT NULL,
  valid_to     date
);
CREATE TABLE product_document (
  product_id   integer NOT NULL REFERENCES product(product_id) ON DELETE CASCADE,
  document_id  integer NOT NULL REFERENCES document(document_id) ON DELETE CASCADE,
  PRIMARY KEY (product_id, document_id)
);
CREATE TABLE support_request (
  request_id   serial PRIMARY KEY,
  request_no   varchar(20) NOT NULL UNIQUE,
  customer_id  integer NOT NULL REFERENCES customer(customer_id),
  order_id     integer REFERENCES sales_order(order_id),
  product_id   integer REFERENCES product(product_id),
  assignee_id  integer REFERENCES employee(employee_id),
  category     varchar(20) NOT NULL
    CHECK (category IN ('order','account','data','content','product','site')),
  priority     smallint NOT NULL DEFAULT 2 CHECK (priority BETWEEN 1 AND 3),
  status       varchar(15) NOT NULL DEFAULT 'new'
    CHECK (status IN ('new','in_work','waiting','escalated','solved','closed')),
  channel      varchar(10) NOT NULL CHECK (channel IN ('site','phone','email','social')),
  subject      varchar(200) NOT NULL,
  created_at   timestamptz NOT NULL DEFAULT now(),
  closed_at    timestamptz
);
CREATE TABLE request_event (
  event_id     bigserial PRIMARY KEY,
  request_id   integer NOT NULL REFERENCES support_request(request_id) ON DELETE CASCADE,
  employee_id  integer REFERENCES employee(employee_id),
  event_type   varchar(20) NOT NULL,
  comment      text,
  created_at   timestamptz NOT NULL DEFAULT now()
);
CREATE TABLE sync_log (
  sync_id      bigserial PRIMARY KEY,
  entity       varchar(30) NOT NULL,
  direction    varchar(8)  NOT NULL CHECK (direction IN ('1c_to_db','db_to_1c')),
  status       varchar(10) NOT NULL CHECK (status IN ('ok','error')),
  records      integer NOT NULL DEFAULT 0,
  error_text   text,
  started_at   timestamptz NOT NULL DEFAULT now()
);
-- индексы
CREATE INDEX idx_product_category ON product(category_id);
CREATE INDEX idx_batch_expiry ON batch(expiry_date) WHERE qc_status = 'released';
CREATE INDEX idx_order_customer ON sales_order(customer_id, created_at DESC);
CREATE INDEX idx_item_order ON order_item(order_id);
CREATE INDEX idx_request_status ON support_request(status, priority);
CREATE INDEX idx_request_customer ON support_request(customer_id);
CREATE INDEX idx_event_request ON request_event(request_id, created_at);
