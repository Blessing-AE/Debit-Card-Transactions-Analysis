CREATE TABLE debit_cards (
	card_token VARCHAR(100) PRIMARY KEY,
    card_produced_time VARCHAR(30),
    profile_owner_id INT,
    card_status VARCHAR(50),
    profile_owner_card_status VARCHAR(50),
    profile_address_country VARCHAR(50),
    customer_age INT,
    age_groups VARCHAR (25),
    customer_email VARCHAR(100),
    card_delivery_country VARCHAR(50),
    is_domestic BOOLEAN
);

SET GLOBAL local_infile = 1;

SHOW VARIABLES LIKE 'local_infile';
LOAD DATA LOCAL INFILE 'C:/Users/ekweb/Desktop/Portfolio/debit_cards.csv'
INTO TABLE debit_cards
FIELDS TERMINATED BY ',' 
ENCLOSED BY '"'
LINES TERMINATED BY '\r\n'
IGNORE 1 ROWS;

CREATE TABLE transactions (
    transaction_id INT PRIMARY KEY,
    transaction_date VARCHAR(30),
    transaction_time VARCHAR(30),
    card_token VARCHAR(100),
    merchant_address_country VARCHAR(50),
    transaction_type VARCHAR(50),
    transaction_payment_method VARCHAR(20),
    transaction_status VARCHAR(30),
    decline_reason VARCHAR(100),
    profile_address_country VARCHAR(50),
    customer_age INT,
    is_cross_border BOOLEAN
);

LOAD DATA LOCAL INFILE 'C:/Users/ekweb/Desktop/Portfolio/transactions.csv'
INTO TABLE transactions
FIELDS TERMINATED BY ',' 
ENCLOSED BY '"'
LINES TERMINATED BY '\r\n'
IGNORE 1 ROWS;

CREATE TABLE transaction_details (
    transaction_id INT PRIMARY KEY,
    billing_amount_value DECIMAL(10,2),
    billing_amount_currency VARCHAR(3),
    amount_value DECIMAL(10,2),
    amount_currency VARCHAR(3),
    interchange_fee DECIMAL(5,3),
    total_amount_paid DECIMAL(10,2),
    amount_paid_currency VARCHAR(3),
    merchant_category VARCHAR(50),
    currency_conversion_applied BOOLEAN,
    FOREIGN KEY (transaction_id) REFERENCES transactions(transaction_id)
);

LOAD DATA LOCAL INFILE 'C:/Users/ekweb/Desktop/Portfolio/transaction_details.csv'
INTO TABLE transaction_details
FIELDS TERMINATED BY ',' 
ENCLOSED BY '"'
LINES TERMINATED BY '\r\n'
IGNORE 1 ROWS;