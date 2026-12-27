-- Тестовые данные для проверки схемы avz_portal.
-- ВНИМАНИЕ: запускать только на отдельной пустой тестовой БД после миграций 001 и 002.
-- Данные вымышленные; они не относятся к реальным клиентам или сотрудникам организации.

BEGIN;

INSERT INTO role (role_id, role_name, description) VALUES
  (1, 'manager', 'Тестовая роль менеджера'),
  (2, 'support', 'Тестовая роль специалиста поддержки');

INSERT INTO employee
  (employee_id, full_name, role_id, department, email, is_active)
VALUES
  (1, 'Иванов Алексей Сергеевич', 1, 'Продажи', 'manager@example.test', true),
  (2, 'Петрова Мария Андреевна', 2, 'Поддержка', 'support@example.test', true);

INSERT INTO customer
  (customer_id, customer_type, full_name, organization, email, phone, city, consent_pd, consent_date)
VALUES
  (1, 'vet', 'Сидоров Павел Иванович', 'Ветеринарная клиника «Пример»',
   'customer1@example.test', '+70000000001', 'Москва', true, now()),
  (2, 'distributor', 'Кузнецова Анна Олеговна', 'ООО «Тест-Дистрибуция»',
   'customer2@example.test', '+70000000002', 'Казань', false, NULL);

INSERT INTO product_category (category_id, parent_id, name, animal_group) VALUES
  (1, NULL, 'Препараты для домашних животных', 'home'),
  (2, NULL, 'Препараты для сельскохозяйственных животных', 'farm');

INSERT INTO product
  (product_id, sku, name, category_id, dosage_form, registration_no, price, is_published)
VALUES
  (1, 'TEST-001', 'Тестовый ветеринарный препарат', 1, 'Раствор', 'TEST-REG-001', 1250.00, true),
  (2, 'TEST-002', 'Тестовый препарат для сельхозживотных', 2, 'Порошок', 'TEST-REG-002', 890.00, true);

INSERT INTO batch
  (batch_id, product_id, batch_number, produced_on, expiry_date, qc_status)
VALUES
  (1, 1, 'TEST-BATCH-001', DATE '2026-01-10', DATE '2028-01-10', 'released'),
  (2, 2, 'TEST-BATCH-002', DATE '2026-02-01', DATE '2027-08-01', 'quarantine');

INSERT INTO stock_balance
  (balance_id, batch_id, warehouse, quantity, reserved)
VALUES
  (1, 1, 'Основной склад', 100, 10),
  (2, 2, 'Основной склад', 50, 0);

INSERT INTO sales_order
  (order_id, order_no, customer_id, manager_id, status, source, external_id)
VALUES
  (1, 'TEST-ORDER-001', 1, 1, 'new', 'site', 'TEST-EXT-001');

INSERT INTO order_item
  (item_id, order_id, product_id, batch_id, quantity, unit_price)
VALUES
  (1, 1, 1, 1, 2, 1250.00);

INSERT INTO document
  (document_id, doc_type, title, file_path, valid_from, valid_to)
VALUES
  (1, 'instruction', 'Тестовая инструкция к препарату', '/test/instruction-001.pdf',
   DATE '2026-01-01', DATE '2028-01-01');

INSERT INTO product_document (product_id, document_id) VALUES (1, 1);

INSERT INTO support_request
  (request_id, request_no, customer_id, order_id, product_id, assignee_id,
   category, priority, status, channel, subject)
VALUES
  (1, 'TEST-REQ-001', 1, 1, 1, 2, 'product', 2, 'in_work', 'site',
   'Вопрос по тестовому препарату');

INSERT INTO request_event
  (event_id, request_id, employee_id, event_type, comment)
VALUES
  (1, 1, 2, 'status_change', 'Обращение принято в работу в тестовом сценарии');

INSERT INTO sync_log
  (sync_id, entity, direction, status, records, error_text)
VALUES
  (1, 'sales_order', 'db_to_1c', 'ok', 1, NULL);

-- Синхронизация последовательностей после явного задания тестовых ID.
SELECT setval(pg_get_serial_sequence('role', 'role_id'),
              COALESCE((SELECT MAX(role_id) FROM role), 1), true);
SELECT setval(pg_get_serial_sequence('employee', 'employee_id'),
              COALESCE((SELECT MAX(employee_id) FROM employee), 1), true);
SELECT setval(pg_get_serial_sequence('customer', 'customer_id'),
              COALESCE((SELECT MAX(customer_id) FROM customer), 1), true);
SELECT setval(pg_get_serial_sequence('product_category', 'category_id'),
              COALESCE((SELECT MAX(category_id) FROM product_category), 1), true);
SELECT setval(pg_get_serial_sequence('product', 'product_id'),
              COALESCE((SELECT MAX(product_id) FROM product), 1), true);
SELECT setval(pg_get_serial_sequence('batch', 'batch_id'),
              COALESCE((SELECT MAX(batch_id) FROM batch), 1), true);
SELECT setval(pg_get_serial_sequence('stock_balance', 'balance_id'),
              COALESCE((SELECT MAX(balance_id) FROM stock_balance), 1), true);
SELECT setval(pg_get_serial_sequence('sales_order', 'order_id'),
              COALESCE((SELECT MAX(order_id) FROM sales_order), 1), true);
SELECT setval(pg_get_serial_sequence('order_item', 'item_id'),
              COALESCE((SELECT MAX(item_id) FROM order_item), 1), true);
SELECT setval(pg_get_serial_sequence('document', 'document_id'),
              COALESCE((SELECT MAX(document_id) FROM document), 1), true);
SELECT setval(pg_get_serial_sequence('support_request', 'request_id'),
              COALESCE((SELECT MAX(request_id) FROM support_request), 1), true);
SELECT setval(pg_get_serial_sequence('request_event', 'event_id'),
              COALESCE((SELECT MAX(event_id) FROM request_event), 1), true);
SELECT setval(pg_get_serial_sequence('sync_log', 'sync_id'),
              COALESCE((SELECT MAX(sync_id) FROM sync_log), 1), true);

COMMIT;
