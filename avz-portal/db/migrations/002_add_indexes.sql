-- Миграция 002: создание индексов для часто используемых выборок
-- Выполнять после 001_init_schema.sql.

BEGIN;

CREATE INDEX idx_product_category ON product(category_id);
CREATE INDEX idx_batch_expiry ON batch(expiry_date) WHERE qc_status = 'released';
CREATE INDEX idx_order_customer ON sales_order(customer_id, created_at DESC);
CREATE INDEX idx_item_order ON order_item(order_id);
CREATE INDEX idx_request_status ON support_request(status, priority);
CREATE INDEX idx_request_customer ON support_request(customer_id);
CREATE INDEX idx_event_request ON request_event(request_id, created_at);

COMMIT;
