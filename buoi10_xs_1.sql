CREATE DATABASE buoi10_xs_1;

CREATE TABLE customers
(
    id      SERIAL PRIMARY KEY,
    name    VARCHAR(100),
    email   VARCHAR(150),
    phone   VARCHAR(20),
    address TEXT
);

-- Sinh viên tự tạo bảng customers_log
CREATE TABLE customers_log
(
    id          SERIAL PRIMARY KEY,
    customer_id INT,
    operation   VARCHAR(10),
    old_data    JSONB,
    new_data    JSONB,
    changed_by  VARCHAR(100),
    change_time TIMESTAMP DEFAULT NOW()
);

-- Viết Function Trigger bằng PL/pgSQL
CREATE OR REPLACE FUNCTION trigger_after_cud()
    RETURNS TRIGGER
    LANGUAGE plpgsql
AS
$$

BEGIN

    IF TG_OP = 'INSERT' THEN
        INSERT INTO customers_log(customer_id,
                                  operation,
                                  old_data,
                                  new_data,
                                  changed_by)
        VALUES (NEW.id,
                'INSERT',
                NULL,
                row_to_json(NEW),
                current_user);
        RETURN NEW;
    ELSIF TG_OP = 'UPDATE' THEN
        INSERT INTO customers_log(customer_id,
                                  operation,
                                  old_data,
                                  new_data,
                                  changed_by)
        VALUES (NEW.id,
                'UPDATE',
                row_to_json(OLD),
                row_to_json(NEW),
                current_user);
        RETURN NEW;
    ELSIF TG_OP = 'DELETE' THEN
        INSERT INTO customers_log(customer_id,
                                  operation,
                                  old_data,
                                  new_data,
                                  changed_by)
        VALUES (OLD.id,
                'DELETE',
                row_to_json(OLD),
                NULL,
                current_user);
        RETURN OLD;
    END IF;

END;
$$
;
CREATE TRIGGER after_trigger_cud
    AFTER  INSERT OR UPDATE OR DELETE
    ON customers FOR EACH ROW
    EXECUTE FUNCTION trigger_after_cud();


INSERT INTO customers(name,email,phone,address)
VALUES
    (
        'Nguyen Van A',
        'a@gmail.com',
        '0123456789',
        'Ha Noi'
    );

SELECT * FROM customers_log;

UPDATE customers
SET phone='0999999999'
WHERE id=1;


DELETE FROM customers
WHERE id=1;