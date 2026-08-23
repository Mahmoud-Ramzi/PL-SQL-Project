CREATE USER Restaurant identified BY Restaurant;
GRANT dba TO Restaurant;
connect Restaurant / Restaurant;



-- ----------------------------------------- CREATE TABLES ----------------------------------------------------------------------------------------------------------------



CREATE TABLE JOBS(
	job_id NUMBER(38) CONSTRAINT jobs_job_id_pk PRIMARY KEY,
	job_name VARCHAR2(100) CONSTRAINT jobs_job_name_nn NOT NULL,
	job_description VARCHAR2(1000),
	min_salary NUMBER(6,2)  CONSTRAINT jobs_min_salary_nn NOT NULL,
	max_salary NUMBER(6,2) CONSTRAINT jobs_max_salary_nn NOT NULL
);



CREATE TABLE EMPLOYEES(
	employee_id NUMBER(38) CONSTRAINT employees_employee_id_pk PRIMARY KEY,
	first_name VARCHAR2 (50) CONSTRAINT employees_first_name_nn NOT NULL,
	middle_name VARCHAR2 (50)  CONSTRAINT employees_middle_name_nn NOT NULL,
	last_name VARCHAR2 (50)  CONSTRAINT employees_last_name_nn NOT NULL,
	phone_number NUMBER(15)  CONSTRAINT employees_phone_number_nn NOT NULL,
	hire_date DATE DEFAULT SYSDATE CONSTRAINT employees_hire_date_nn NOT NULL,
	salary NUMBER(6,2) CONSTRAINT employees_salary_nn NOT NULL
);



CREATE TABLE CUSTOMERS(
	customer_id NUMBER(38) CONSTRAINT customers_customer_id_pk PRIMARY KEY,
	customer_name VARCHAR2 (150)
);



CREATE TABLE ORDERS(
	order_id NUMBER(38) CONSTRAINT orders_order_id_pk PRIMARY KEY,
	order_date_time DATE DEFAULT SYSDATE CONSTRAINT orders_order_date_time_nn NOT NULL,
	order_type VARCHAR2 (20) CONSTRAINT orders_order_type_check CHECK ( UPPER(order_type) = 'INTERNAL ORDER' OR UPPER(order_type) = 'EXTERNAL ORDER')
    CONSTRAINT orders_order_type_nn NOT NULL
);



CREATE TABLE MEALS(
	meal_id NUMBER(38) CONSTRAINT meals_meal_id_pk PRIMARY KEY,
	meal_name VARCHAR2 (100) CONSTRAINT meals_meal_name_nn NOT NULL,
	meal_description VARCHAR2 (1000),
	meal_price NUMBER(3) CONSTRAINT meals_meal_price_nn NOT NULL
);



CREATE TABLE MEALS_ORDERS(
	id NUMBER(38) CONSTRAINT meals_orders_id_pk PRIMARY KEY
);



CREATE TABLE INVOICES(
	invoice_id NUMBER(38) CONSTRAINT invoices_invoice_id_pk PRIMARY KEY,
	invoice_amount NUMBER(12) CONSTRAINT invoices_invoice_amount_nn NOT NULL,
	invoice_date_time DATE DEFAULT SYSDATE CONSTRAINT invoices_invoice_date_time NOT NULL,
	pyment_method VARCHAR2 (20) CONSTRAINT invoices_pyment_method_check CHECK ( UPPER(pyment_method) = 'CASH' OR UPPER(pyment_method) = 'ELECTRONIC WALLET' OR
	UPPER(pyment_method) ='CREDIT CARD' OR UPPER(pyment_method) ='CHECK') CONSTRAINT invoices_pyment_method_nn NOT NULL,
	Discount_Amount NUMBER(12)
);



CREATE TABLE TABLES(
	table_id NUMBER(38) CONSTRAINT tables_table_id_pk PRIMARY KEY,
	table_capacity NUMBER(2) CONSTRAINT tables_table_capacity_nn NOT NULL
);



CREATE TABLE INTERNAL_ORDERS(
	internal_order_id NUMBER(38) CONSTRAINT internal_order_id_uk UNIQUE CONSTRAINT internal_order_id_nn NOT NULL
);



CREATE TABLE EXTERNAL_ORDERS(
	external_order_id NUMBER(38) CONSTRAINT external_order_id_uk UNIQUE CONSTRAINT external_order_id_nn NOT NULL,
	customer_name VARCHAR2 (150) CONSTRAINT ex_or_customer_name_nn NOT NULL,
	customer_address VARCHAR2 (500) CONSTRAINT ex_or_customer_address_nn NOT NULL,
	customer_phone_number NUMBER(15) CONSTRAINT ex_or_customer_phone_number_nn NOT NULL
);



CREATE TABLE CASHES(
	cash_id NUMBER(38) CONSTRAINT cashes_cash_id_uk UNIQUE CONSTRAINT cashes_cash_id_nn NOT NULL,
	paid_amount NUMBER(12) CONSTRAINT cashes_paid_amount_nn NOT NULL,
	remainder_amount NUMBER(12)
);



CREATE TABLE ELECTRONIC_WALLETS(
	electronic_wallet_id NUMBER(38) CONSTRAINT celectronic_wallet_id_uk UNIQUE CONSTRAINT celectronic_wallet_id_nn NOT NULL,
	electronic_wallet_type VARCHAR2 (100) CONSTRAINT electronic_wallet_type_nn NOT NULL,
	electronic_wallet_number NUMBER(30) CONSTRAINT electronic_wallet_number_nn NOT NULL
);



CREATE TABLE CREDIT_CARDS(
	credit_card_id NUMBER(38) CONSTRAINT credit_card_id_uk UNIQUE CONSTRAINT credit_card_id_nn NOT NULL,
	card_number NUMBER(30) CONSTRAINT credit_cards_card_number_nn NOT NULL,
	bank_name VARCHAR2 (500) CONSTRAINT credit_cards_bank_name_nn NOT NULL
);



CREATE TABLE CHECKS(
	check_id NUMBER(38) CONSTRAINT checks_check_id_uk UNIQUE CONSTRAINT checks_check_id_nn NOT NULL,
	account_number 	NUMBER(30) CONSTRAINT checks_account_number_nn NOT NULL,
	bank_name VARCHAR2 (500) CONSTRAINT checks_bank_name_nn NOT NULL
);



-- ----------------------------------------- CREATE RELATIONSHIPS BETWEEN TABLES BY 'ALTER TABLES' ----------------------------------------------------------------------------



ALTER TABLE EMPLOYEES ADD job_id NUMBER(38) CONSTRAINT employees_job_id_fk REFERENCES JOBS (job_id) ON DELETE SET NULL;
ALTER TABLE EMPLOYEES ADD manager_id NUMBER(38) CONSTRAINT employees_manager_id_fk REFERENCES EMPLOYEES (employee_id) ON DELETE SET NULL;


ALTER TABLE INVOICES ADD customer_id NUMBER(38) CONSTRAINT  invoices_customer_id_fk REFERENCES CUSTOMERS (customer_id) ON DELETE SET NULL;
ALTER TABLE INVOICES ADD cashier_id NUMBER(38) CONSTRAINT  invoices_cashier_id_fk REFERENCES EMPLOYEES (employee_id) ON DELETE SET NULL;


ALTER TABLE ORDERS ADD cashier_id NUMBER(38) CONSTRAINT orders_cashier_id_fk REFERENCES EMPLOYEES (employee_id) ON DELETE SET NULL;
ALTER TABLE ORDERS ADD chif_id NUMBER(38) CONSTRAINT orders_chif_id_fk REFERENCES EMPLOYEES (employee_id) ON DELETE SET NULL;
ALTER TABLE ORDERS ADD customer_id NUMBER(38) CONSTRAINT orders_customer_id_fk REFERENCES CUSTOMERS (customer_id) ON DELETE SET NULL;


ALTER TABLE MEALS_ORDERS ADD order_id NUMBER(38) CONSTRAINT meals_orders_order_id_fk REFERENCES ORDERS (order_id) ON DELETE SET NULL;
ALTER TABLE MEALS_ORDERS ADD meal_id NUMBER(38) CONSTRAINT meals_orders_meal_id_fk REFERENCES MEALS (meal_id) ON DELETE SET NULL;


ALTER TABLE CASHES ADD invoice_id NUMBER(38) CONSTRAINT cashes_invoice_id_fk REFERENCES INVOICES (invoice_id) ON DELETE CASCADE CONSTRAINT cashes_invoice_id_pk PRIMARY KEY;


ALTER TABLE ELECTRONIC_WALLETS ADD invoice_id NUMBER(38) CONSTRAINT el_wa_invoice_id_fk REFERENCES INVOICES (invoice_id) ON DELETE CASCADE CONSTRAINT el_wa_invoice_id_pk PRIMARY KEY;


ALTER TABLE CREDIT_CARDS ADD invoice_id NUMBER(38) CONSTRAINT credit_cards_invoice_id_fk REFERENCES INVOICES (invoice_id) ON DELETE CASCADE CONSTRAINT credit_cards_invoice_id_pk PRIMARY KEY;


ALTER TABLE CHECKS ADD invoice_id NUMBER(38) CONSTRAINT checks_invoice_id_fk REFERENCES INVOICES (invoice_id) ON DELETE CASCADE CONSTRAINT checks_invoice_id_pk PRIMARY KEY;


ALTER TABLE INTERNAL_ORDERS ADD order_id NUMBER(38) CONSTRAINT internal_orders_order_id_fk REFERENCES ORDERS (order_id) ON DELETE CASCADE CONSTRAINT internal_orders_order_id_pk PRIMARY KEY;
ALTER TABLE INTERNAL_ORDERS ADD waiter_id NUMBER(38) CONSTRAINT internal_orders_waiter_id_fk REFERENCES EMPLOYEES (employee_id) ON DELETE SET NULL;
ALTER TABLE INTERNAL_ORDERS ADD table_id NUMBER(38) CONSTRAINT internal_orders_table_id_fk REFERENCES TABLES (table_id) ON DELETE SET NULL;


ALTER TABLE EXTERNAL_ORDERS ADD order_id NUMBER(38) CONSTRAINT external_orders_order_id_fk REFERENCES ORDERS (order_id) ON DELETE CASCADE CONSTRAINT external_orders_order_id_pk PRIMARY KEY;
ALTER TABLE EXTERNAL_ORDERS ADD delivery_id NUMBER(38) CONSTRAINT external_orders_delivery_id_fk REFERENCES EMPLOYEES (employee_id) ON DELETE SET NULL;



-- ---------------------------------------------------------------------- CREATE SEQUENCES ----------------------------------------------------------------------------------------------------------------



CREATE SEQUENCE job_id_sequence
START WITH 1
INCREMENT BY 1
MINVALUE 1
NOCACHE;



CREATE SEQUENCE employee_id_sequence
START WITH 1
INCREMENT BY 1
MINVALUE 1
NOCACHE;



CREATE SEQUENCE customer_id_sequence
START WITH 1
INCREMENT BY 1
MINVALUE 1
NOCACHE;



CREATE SEQUENCE order_id_sequence
START WITH 1
INCREMENT BY 1
MINVALUE 1
NOCACHE;



CREATE SEQUENCE meal_id_sequence
START WITH 1
INCREMENT BY 1
MINVALUE 1
NOCACHE;



CREATE SEQUENCE meal_order_id_sequence
START WITH 1
INCREMENT BY 1
MINVALUE 1
NOCACHE;



CREATE SEQUENCE invoice_id_sequence
START WITH 1
INCREMENT BY 1
MINVALUE 1
NOCACHE;



CREATE SEQUENCE table_id_sequence
START WITH 1
INCREMENT BY 1
MINVALUE 1
NOCACHE;



CREATE SEQUENCE internal_order_id_sequence
START WITH 1
INCREMENT BY 1
MINVALUE 1
NOCACHE;



CREATE SEQUENCE external_order_id_sequence
START WITH 1
INCREMENT BY 1
MINVALUE 1
NOCACHE;



CREATE SEQUENCE cash_id_sequence
START WITH 1
INCREMENT BY 1
MINVALUE 1
NOCACHE;



CREATE SEQUENCE electronic_wallet_id_sequence
START WITH 1
INCREMENT BY 1
MINVALUE 1
NOCACHE;



CREATE SEQUENCE credit_card_id_sequence
START WITH 1
INCREMENT BY 1
MINVALUE 1
NOCACHE;



CREATE SEQUENCE check_id_sequence
START WITH 1
INCREMENT BY 1
MINVALUE 1
NOCACHE;



-- ----------------------------------------- INSERT RECORDS ---------------------------------------------------------------



INSERT INTO JOBS (job_id, job_name, job_description, min_salary, max_salary)
VALUES (job_id_sequence.NEXTVAL , 'Chif' , 'He cooks meals and prepares orders', 1000 , 1500);
INSERT INTO JOBS (job_id, job_name, job_description, min_salary, max_salary)
VALUES (job_id_sequence.NEXTVAL , 'Delivery' , 'It delivers external orders to the customers address', 700 , 1000);
INSERT INTO JOBS (job_id, job_name, job_description, min_salary, max_salary)
VALUES (job_id_sequence.NEXTVAL , 'Cashier' , 'He enters all data and requests and is the one who deals with the database, entry and issuing invoices.' , 1500, 2000);
INSERT INTO JOBS (job_id, job_name, job_description, min_salary, max_salary)
VALUES (job_id_sequence.NEXTVAL , 'Waiter' , 'He takes orders from the restaurant tables, deals with internal orders, and delivers all data to the cashier.' , 700, 1000);
INSERT INTO JOBS (job_id, job_name, min_salary, max_salary)
VALUES (job_id_sequence.NEXTVAL , 'Manager' , 2000 , 2500);



INSERT INTO EMPLOYEES VALUES (employee_id_sequence.NEXTVAL, 'Rami', 'Moner', 'Ali', 0591234517, TO_DATE('02/05/20' , 'dd/mm/yyyy') , 2300, 5, NULL);
INSERT INTO EMPLOYEES VALUES (employee_id_sequence.NEXTVAL, 'Mohamed', 'Sager', 'Mosa', 0591288577, TO_DATE('18/09/2019' , 'dd/mm/yyyy') , 1500, 1, 1);
INSERT INTO EMPLOYEES VALUES (employee_id_sequence.NEXTVAL, 'Samer', 'Saleh', 'Ahmed', 0591158562, TO_DATE('22/12/2020' , 'dd/mm/yyyy') , 800, 2, 1);
INSERT INTO EMPLOYEES VALUES (employee_id_sequence.NEXTVAL, 'Rajab', 'Mostafa', 'Khalid', 0591146267, TO_DATE('13/06/2017' , 'dd/mm/yyyy') , 1800, 3, 1);
INSERT INTO EMPLOYEES VALUES (employee_id_sequence.NEXTVAL, 'Salah', 'Sami', 'Khader', 0591275433, TO_DATE('15/08/2021' , 'dd/mm/yyyy') ,  900, 4, 1);
INSERT INTO EMPLOYEES VALUES (employee_id_sequence.NEXTVAL, 'Omar', 'Ghazi', 'Ahmed', 0591248196, DEFAULT,  800, 4, 1);



INSERT INTO MEALS (meal_id, meal_name, meal_description, meal_price)
VALUES (meal_id_sequence.NEXTVAL, 'Grilled Chicken', 'Charcoal grilled chicken with Iraqi seasoning', 25);
INSERT INTO MEALS (meal_id, meal_name, meal_description, meal_price)
VALUES (meal_id_sequence.NEXTVAL, 'Kabsa Rice', NULL, 15);
INSERT INTO MEALS (meal_id, meal_name, meal_description, meal_price)
VALUES (meal_id_sequence.NEXTVAL, 'Mandi Sheep', 'Mandi lamb with hot spices and stuffed with Omani rice', 250);



INSERT INTO TABLES (table_id, table_capacity) VALUES (table_id_sequence.NEXTVAL, 5);
INSERT INTO TABLES (table_id, table_capacity) VALUES (table_id_sequence.NEXTVAL, 4);
INSERT INTO TABLES (table_id, table_capacity) VALUES (table_id_sequence.NEXTVAL, 4);
INSERT INTO TABLES (table_id, table_capacity) VALUES (table_id_sequence.NEXTVAL, 8);



INSERT INTO CUSTOMERS (customer_id, customer_name) VALUES (customer_id_sequence.NEXTVAL,'Ahmed');
INSERT INTO CUSTOMERS (customer_id, customer_name) VALUES (customer_id_sequence.NEXTVAL, NULL);
INSERT INTO CUSTOMERS (customer_id, customer_name) VALUES (customer_id_sequence.NEXTVAL, NULL);
INSERT INTO CUSTOMERS (customer_id, customer_name) VALUES (customer_id_sequence.NEXTVAL, 'Samer');



INSERT INTO ORDERS (order_id, order_date_time, order_type, cashier_id, chif_id, customer_id)
VALUES (order_id_sequence.NEXTVAL, TO_DATE('13/10/2021 13:17:56', 'dd/mm/yyyy hh24:mi:ss'), 'INTERNAL ORDER', 4 , 2, 2);
INSERT INTO ORDERS (order_id, order_date_time, order_type, cashier_id, chif_id, customer_id)
VALUES (order_id_sequence.NEXTVAL, TO_DATE('01/01/2022 00:30:35', 'dd/mm/yyyy hh24:mi:ss'), 'EXTERNAL ORDER', 4, 2, 4);
INSERT INTO ORDERS (order_id, order_date_time, order_type, cashier_id, chif_id, customer_id)
VALUES (order_id_sequence.NEXTVAL, DEFAULT, 'INTERNAL ORDER', 4, 2, 3);
INSERT INTO ORDERS (order_id, order_date_time, order_type, cashier_id, chif_id, customer_id)
VALUES (order_id_sequence.NEXTVAL, DEFAULT, 'EXTERNAL ORDER', 4, 2, 1);



INSERT INTO MEALS_ORDERS (id, order_id, meal_id) VALUES (meal_order_id_sequence.NEXTVAL, 1 , 2);
INSERT INTO MEALS_ORDERS (id, order_id, meal_id) VALUES (meal_order_id_sequence.NEXTVAL, 1 , 3);
INSERT INTO MEALS_ORDERS (id, order_id, meal_id) VALUES (meal_order_id_sequence.NEXTVAL, 1 , 1);
INSERT INTO MEALS_ORDERS (id, order_id, meal_id) VALUES (meal_order_id_sequence.NEXTVAL, 2 , 2);
INSERT INTO MEALS_ORDERS (id, order_id, meal_id) VALUES (meal_order_id_sequence.NEXTVAL, 2 , 3);
INSERT INTO MEALS_ORDERS (id, order_id, meal_id) VALUES (meal_order_id_sequence.NEXTVAL, 4 , 1);	
INSERT INTO MEALS_ORDERS (id, order_id, meal_id) VALUES (meal_order_id_sequence.NEXTVAL, 4 , 1);
INSERT INTO MEALS_ORDERS (id, order_id, meal_id) VALUES (meal_order_id_sequence.NEXTVAL, 4 , 1);
INSERT INTO MEALS_ORDERS (id, order_id, meal_id) VALUES (meal_order_id_sequence.NEXTVAL, 3 , 3);



INSERT INTO INTERNAL_ORDERS (internal_order_id, order_id, waiter_id, table_id) VALUES (internal_order_id_sequence.NEXTVAL, 1, 5, 4);
INSERT INTO INTERNAL_ORDERS (internal_order_id, order_id, waiter_id, table_id) VALUES (internal_order_id_sequence.NEXTVAL, 3, 5, 2);



INSERT INTO EXTERNAL_ORDERS (external_order_id, customer_name, customer_address, customer_phone_number, order_id, delivery_id)
VALUES (external_order_id_sequence.NEXTVAL, 'Samer', 'GAZA', 0591234567, 2, 3);
INSERT INTO EXTERNAL_ORDERS (external_order_id, customer_name, customer_address, customer_phone_number, order_id, delivery_id)
VALUES (external_order_id_sequence.NEXTVAL, 'Ahmed', 'RAFAH', 0591235568, 4, 3);

INSERT INTO INVOICES (invoice_id, invoice_amount, invoice_date_time, pyment_method, Discount_Amount, customer_id, cashier_id)
VALUES (invoice_id_sequence.NEXTVAL, 75, DEFAULT, 'CASH', 0, 1, 4);
INSERT INTO INVOICES (invoice_id, invoice_amount, invoice_date_time, pyment_method, Discount_Amount, customer_id, cashier_id)
VALUES (invoice_id_sequence.NEXTVAL, 290, TO_DATE('13/10/2021 13:58:17', 'dd/mm/yyyy hh24:mi:ss'), 'Credit Card', 0, 2, 4);
INSERT INTO INVOICES (invoice_id, invoice_amount, invoice_date_time, pyment_method, Discount_Amount, customer_id, cashier_id)
VALUES (invoice_id_sequence.NEXTVAL, 250, DEFAULT, 'electronic wallet', 0, 3, 4);
INSERT INTO INVOICES (invoice_id, invoice_amount, invoice_date_time, pyment_method, Discount_Amount, customer_id, cashier_id)
VALUES (invoice_id_sequence.NEXTVAL, 265, TO_DATE('01/01/2022 01:12:53', 'dd/mm/yyyy hh24:mi:ss'), 'CHECK', 0, 4, 4);



INSERT INTO CASHES (cash_id, paid_amount, remainder_amount, invoice_id) VALUES (cash_id_sequence.NEXTVAL, 100, 25, 1);

INSERT INTO CREDIT_CARDS (credit_card_id, card_number, bank_name, invoice_id) VALUES (credit_card_id_sequence.NEXTVAL, 566625482255, 'BANK GAZA', 2);

INSERT INTO ELECTRONIC_WALLETS (electronic_wallet_id, electronic_wallet_type, electronic_wallet_number, invoice_id)
VALUES (electronic_wallet_id_sequence.NEXTVAL, 'JAWWAL PAY', 206567814, 3);

INSERT INTO CHECKS (check_id, account_number, bank_name, invoice_id) VALUES (check_id_sequence.NEXTVAL, 256847165, 'BANK PALESTINE', 4);



-- ----------------------------------------- INSERT RECORDS FROM USER ---------------------------------------------------------------



-- INSERT INTO JOBS (job_id, job_name, job_description, min_salary, max_salary)
-- VALUES (job_id_sequence.NEXTVAL , &job_name , &job_description , &min_salary , &max_salary);


-- INSERT INTO EMPLOYEES VALUES (employee_id_sequence.NEXTVAL, &first_name, &middle_name, &last_name, &phone_number, TO_DATE(&hire_date , 'dd/mm/yyyy') , &salary, &job_id, &manager_id);


-- INSERT INTO MEALS (meal_id, meal_name, meal_description, meal_price)
-- VALUES (meal_id_sequence.NEXTVAL, &meal_name, &meal_description, &meal_price);


-- INSERT INTO TABLES (table_id, table_capacity) VALUES (table_id_sequence.NEXTVAL, &table_capacity);


-- INSERT INTO CUSTOMERS (customer_id, customer_name) VALUES (customer_id_sequence.NEXTVAL, &customer_name);


-- INSERT INTO ORDERS (order_id, order_date_time, order_type, cashier_id, chif_id, customer_id)
-- VALUES (order_id_sequence.NEXTVAL, TO_DATE( &order_date_time, 'dd/mm/yyyy hh24:mi:ss'), &order_type, &cashier_id , &chif_id, &customer_id);


-- INSERT INTO MEALS_ORDERS (id, order_id, meal_id) VALUES (meal_order_id_sequence.NEXTVAL, &order_id , &meal_id);


-- INSERT INTO INTERNAL_ORDERS (internal_order_id, order_id, waiter_id, table_id) VALUES (internal_order_id_sequence.NEXTVAL, &order_id, &waiter_id, &table_id);


-- INSERT INTO EXTERNAL_ORDERS (external_order_id, customer_name, customer_address, customer_phone_number, order_id, delivery_id)
-- VALUES (external_order_id_sequence.NEXTVAL, &customer_name, &customer_address, &customer_phone_number, &order_id, &delivery_id);


-- INSERT INTO INVOICES (invoice_id, invoice_amount, invoice_date_time, pyment_method, Discount_Amount, customer_id, cashier_id)
-- VALUES (invoice_id_sequence.NEXTVAL, &invoice_amount, TO_DATE( &invoice_date_time, 'dd/mm/yyyy hh24:mi:ss'), &pyment_method, &Discount_Amount, &customer_id, &cashier_id);


-- INSERT INTO CASHES (cash_id, paid_amount, remainder_amount, invoice_id) VALUES (cash_id_sequence.NEXTVAL, &paid_amount, &remainder_amount, &invoice_id);


-- INSERT INTO CREDIT_CARDS (credit_card_id, card_number, bank_name, invoice_id) VALUES (credit_card_id_sequence.NEXTVAL, &card_number,  &bank_name, &invoice_id);


-- INSERT INTO ELECTRONIC_WALLETS (electronic_wallet_id, electronic_wallet_type, electronic_wallet_number, invoice_id)
-- VALUES (electronic_wallet_id_sequence.NEXTVAL,  &electronic_wallet_type, &electronic_wallet_number, &invoice_id);


-- INSERT INTO CHECKS (check_id, account_number, bank_name, invoice_id) VALUES (check_id_sequence.NEXTVAL, &account_number, &bank_name, &invoice_id);



-- ----------------------------------------- CREATE VIEWS ---------------------------------------------------------------


CREATE VIEW invoice_view AS
SELECT invoice_id AS "Invoice ID", to_char(invoice_date_time, 'dd/mm/yyyy') AS "Date", to_char(invoice_date_time, 'hh24:mi:ss') AS "Time",
customer_id AS "Customer ID", meal_name AS "Meal Name", meal_price AS "Meal Price"
FROM INVOICES NATURAL JOIN CUSTOMERS NATURAL JOIN ORDERS NATURAL JOIN MEALS_ORDERS NATURAL JOIN MEALS;



CREATE VIEW employee_view AS
SELECT employee_id AS "Employee ID", first_name || ' ' || middle_name || ' ' || last_name AS "Employee Name", job_name AS "Job Title", salary AS "Salary"
FROM EMPLOYEES NATURAL JOIN JOBS;


CREATE VIEW order_view AS
SELECT customer_id AS "Customer ID", customer_name AS "Customer Name", order_id AS "Order ID", order_type AS "Type Of Order", meal_name AS "Meal Name", meal_price AS "Meal Price"
FROM CUSTOMERS NATURAL JOIN ORDERS NATURAL JOIN MEALS_ORDERS NATURAL JOIN MEALS;



-- ----------------------------------------- SELECT STATEMENT ---------------------------------------------------------------


-- SELECT e.order_id AS "Order ID", e.customer_name AS "Customer Name", e.delivery_id AS "Delivery ID",
-- d.first_name || ' ' || d.middle_name || ' ' || d.last_name AS "Delivery Name"
-- FROM EXTERNAL_ORDERS e JOIN EMPLOYEES d
-- ON (e.delivery_id = d.employee_id)
-- WHERE  e.order_id = &Order_ID;


-- SELECT i.order_id AS "Order ID", table_id AS "Table ID", i.waiter_id AS "Waiter ID", w.first_name || ' ' || w.middle_name || ' ' || w.last_name AS "Waiter Name"
-- FROM INTERNAL_ORDERS i JOIN EMPLOYEES w
-- ON (i.waiter_id = w.employee_id)
-- WHERE  i.order_id = &Order_ID;


-- SELECT o.order_id AS "Order ID", o.cashier_id AS "Cashier ID", e.first_name || ' ' || e.middle_name || ' ' || e.last_name AS "Cashier Name"
-- FROM ORDERS o JOIN EMPLOYEES e
-- ON (o.cashier_id = e.employee_id)
-- WHERE o.order_id = ANY (SELECT order_id from ORDERS WHERE customer_id = &Customer_ID);



-- SELECT o.order_id AS "Order ID", o.chif_id AS "Chif ID", e.first_name || ' ' || e.middle_name || ' ' || e.last_name AS "Chif Name"
-- FROM ORDERS o JOIN EMPLOYEES e
-- ON (o.chif_id = e.employee_id)
-- WHERE o.order_id = ANY (SELECT order_id from ORDERS WHERE customer_id = &Customer_ID);



-- SELECT i.invoice_id AS "Invoice ID", i.cashier_id AS "Cashier ID", e.first_name || ' ' || e.middle_name || ' ' || e.last_name AS "Cashier Name"
-- FROM INVOICES i JOIN EMPLOYEES e
-- ON (i.cashier_id = e.employee_id)
-- WHERE i.invoice_id = ANY (SELECT invoice_id from INVOICES WHERE customer_id = &Customer_ID);


-- ------------------------------ create table for login the system and insert -----------------------------------

CREATE TABLE login (
  user_id INTEGER PRIMARY KEY,
  username VARCHAR(255) NOT NULL,
  password VARCHAR(255) NOT NULL,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

INSERT INTO login (user_id, username, password, created_at)
VALUES (1, 'username', 'password', DEFAULT);


-- ------------------------------ create table for login the system and insert to it -----------------------------------

CREATE TABLE current_shift(
	shift_id NUMBER(38) CONSTRAINT current_shift_shift_id_pk PRIMARY KEY,
	Cashier_number NUMBER(38) CONSTRAINT current_shift_Cashier_num_nn NOT NULL,
	Chif_number  NUMBER(38) CONSTRAINT current_shift_Chif_num_nn NOT NULL,
	Waiter_number NUMBER(38) CONSTRAINT current_shift_Waiter_num_nn NOT NULL,
	Delivery_number  NUMBER(38) CONSTRAINT current_shift_Delivery_num_nn NOT NULL
);

INSERT INTO current_shift (shift_id, Cashier_number, Chif_number, Waiter_number, Delivery_number)
VALUES (1, 4, 2, 5, 3);


-- ----------------------------------------------------------------------------------------------------------------


-- --------------------------------------------------- PL\SQL Code --------------------------------------------------- --

CREATE OR REPLACE FUNCTION verify_login (user_name VARCHAR, pass VARCHAR)
RETURN NUMBER
IS
	result NUMBER := 0;
BEGIN
  	SELECT COUNT(*) INTO result
  	FROM login 
  	WHERE username = user_name AND password = pass;
	IF result > 0 THEN
		RETURN result;
	ELSE
		RETURN 0;
	END IF;

	EXCEPTION
		WHEN OTHERS THEN
			RETURN -1;
END verify_login;
/

-- -----------------------------------------------------------------

CREATE OR REPLACE PROCEDURE insert_internal_order(cus_name IN VARCHAR2, table_num IN NUMBER)
IS
	null_constraint  EXCEPTION;
	PRAGMA EXCEPTION_INIT(null_constraint,-1451);
	cashier NUMBER(38);
	chif NUMBER(38);
	waiter NUMBER(38);
BEGIN
	SELECT Cashier_number, Chif_number, Waiter_number INTO cashier, chif, waiter FROM current_shift WHERE shift_id = 1;
	-- insert new customer to CUSTOMERS table
	INSERT INTO CUSTOMERS(customer_id, customer_name) VALUES (customer_id_sequence.NEXTVAL,cus_name);
	-- insert new order to ORDERS table
	INSERT INTO ORDERS (order_id, order_date_time, order_type, cashier_id, chif_id, customer_id)
	VALUES (order_id_sequence.NEXTVAL, DEFAULT, 'INTERNAL ORDER', cashier, chif, customer_id_sequence.CURRVAL);
	-- insert new Internal order to INTERNAL_ORDER
	INSERT INTO INTERNAL_ORDERS (internal_order_id, order_id, waiter_id, table_id)
	VALUES (internal_order_id_sequence.NEXTVAL, order_id_sequence.CURRVAL, waiter, table_num);
	COMMIT;
	EXCEPTION
		WHEN null_constraint THEN
			DBMS_OUTPUT.PUT_LINE('The column cannot be NULL');
		WHEN TOO_MANY_ROWS THEN
        DBMS_OUTPUT.PUT_LINE('Multiple retrieved!');
		WHEN OTHERS THEN
			DBMS_OUTPUT.PUT_LINE('Error => Something went wrong!');
	
END insert_internal_order;
/

-- -----------------------------------------------------------------

CREATE OR REPLACE PROCEDURE add_meals_to_order(meal IN NUMBER)
IS
	null_constraint  EXCEPTION;
	PRAGMA EXCEPTION_INIT(null_constraint,-1451);
BEGIN
	INSERT INTO MEALS_ORDERS (id, order_id, meal_id)
	VALUES (meal_order_id_sequence.NEXTVAL, order_id_sequence.CURRVAL, meal);
	COMMIT;
	EXCEPTION
		WHEN null_constraint THEN
			DBMS_OUTPUT.PUT_LINE('The column cannot be NULL');
		WHEN OTHERS THEN
			DBMS_OUTPUT.PUT_LINE('Error => Something went wrong!');	

END add_meals_to_order;
/

-- -----------------------------------------------------------------


CREATE OR REPLACE PROCEDURE insert_external_order(cus_name IN VARCHAR2, cus_address IN VARCHAR2, cus_phone_Num IN NUMBER)
IS
	null_constraint  EXCEPTION;
	PRAGMA EXCEPTION_INIT(null_constraint,-1451);
	cashier NUMBER(38);
	chif NUMBER(38);
	delivery NUMBER(38);
BEGIN
	SELECT Cashier_number, Chif_number, Delivery_number INTO cashier, chif, delivery FROM current_shift WHERE shift_id = 1;
	-- insert new customer to CUSTOMERS table
	INSERT INTO CUSTOMERS(customer_id, customer_name) VALUES (customer_id_sequence.NEXTVAL,cus_name);
	-- insert new order to ORDERS table
	INSERT INTO ORDERS (order_id, order_date_time, order_type, cashier_id, chif_id, customer_id)
	VALUES (order_id_sequence.NEXTVAL, DEFAULT, 'EXTERNAL ORDER', cashier, chif, customer_id_sequence.CURRVAL);
	-- insert new Internal order to EXTERNAL_ORDERS
	INSERT INTO EXTERNAL_ORDERS (external_order_id, order_id, delivery_id, customer_name, customer_address, customer_phone_number)
	VALUES (external_order_id_sequence.NEXTVAL, order_id_sequence.CURRVAL, delivery, cus_name, cus_address, cus_phone_Num);
	COMMIT;
	EXCEPTION
		WHEN null_constraint THEN
			DBMS_OUTPUT.PUT_LINE('The column cannot be NULL');
		WHEN TOO_MANY_ROWS THEN
        DBMS_OUTPUT.PUT_LINE('Multiple retrieved!');
		WHEN OTHERS THEN
			DBMS_OUTPUT.PUT_LINE('Error => Something went wrong!');

END insert_external_order;
/

-- -----------------------------------------------------------------


CREATE OR REPLACE FUNCTION Returns_the_total_invoice(order_num NUMBER)
RETURN NUMBER
IS
	bill NUMBER;
	total NUMBER := 0;
	CURSOR cur_meals_id(ord_id NUMBER) IS
	SELECT meal_id FROM MEALS_ORDERS
	WHERE order_id = ord_id;
BEGIN
	FOR meal IN cur_meals_id(order_num) LOOP
		SELECT meal_price INTO bill
		from MEALS
		WHERE meal_id = meal.meal_id;
		total := total + bill;
	END LOOP;
	RETURN total;
END Returns_the_total_invoice;
/


-- -----------------------------------------------------------------


CREATE OR REPLACE PROCEDURE delete_order(order_num IN NUMBER)
IS
BEGIN
	DELETE FROM MEALS_ORDERS WHERE order_id = order_num;
	DELETE FROM ORDERS WHERE order_id = order_num;
	DELETE FROM EXTERNAL_ORDERS WHERE order_id = order_num;
	DELETE FROM INTERNAL_ORDERS WHERE order_id = order_num;
	COMMIT;
END delete_order;
/

-- -------------------------------------------------------------




CREATE OR REPLACE PROCEDURE update_shift_info(cashier_num IN NUMBER, chif_num IN NUMBER, waiter_num IN NUMBER, delivry_num IN NUMBER)
IS
BEGIN
	UPDATE current_shift SET
	Cashier_number = cashier_num,
	Chif_number = chif_num,
	Waiter_number = waiter_num,
	Delivery_number = delivry_num
	WHERE shift_id = 1;
	COMMIT;
END update_shift_info;
/
