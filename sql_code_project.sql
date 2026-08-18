
-- Retail Banking Transaction Analysis
-- Sprint 2.1  |  Database & Table Creation 

DROP DATABASE  IF EXISTS retail_banking;
CREATE DATABASE  retail_banking;
USE retail_banking;

SET GLOBAL local_infile = ON;

SHOW GLOBAL VARIABLES LIKE 'local_infile';
-- 1. BRANCHES  

CREATE TABLE branches (
    branch_id       VARCHAR(10)   NOT NULL,
    branch_name     VARCHAR(100)  NOT NULL,
    city            VARCHAR(50)   NOT NULL,
    state           VARCHAR(30)   NOT NULL,
    region          VARCHAR(30)   NOT NULL,
    opening_date    DATE          NOT NULL,
    employee_count  INT           NOT NULL DEFAULT 0,
    PRIMARY KEY (branch_id)
);

----
-- 2. CUSTOMERS  

CREATE TABLE customers (
    customer_id     VARCHAR(20)    NOT NULL,
    first_name      VARCHAR(50)    NOT NULL,
    last_name       VARCHAR(50)    NOT NULL,
    date_of_birth   DATE           NOT NULL,
    gender          VARCHAR(20)    NOT NULL,
    city            VARCHAR(50)    NOT NULL,
    state           VARCHAR(30)    NOT NULL,
    customer_since  DATE           NOT NULL,
    kyc_status      VARCHAR(20)    NOT NULL,
    segment         VARCHAR(30)    NOT NULL,
    annual_income   DECIMAL(12,2)  NOT NULL DEFAULT 0,
    credit_score    INT            NOT NULL,
    is_active       VARCHAR(3)     NOT NULL DEFAULT 'Yes',
    PRIMARY KEY (customer_id)
);


-- 3. ACCOUNTS  

CREATE TABLE accounts (
    account_id       VARCHAR(20)    NOT NULL,
    customer_id      VARCHAR(20)    NOT NULL,
    branch_id        VARCHAR(10)    NOT NULL,
    account_type     VARCHAR(30)    NOT NULL,
    open_date        DATE           NOT NULL,
    close_date       DATE           NULL,
    current_balance  DECIMAL(15,2)  NOT NULL DEFAULT 0,
    interest_rate    DECIMAL(5,2)   NOT NULL DEFAULT 0,
    overdraft_limit  DECIMAL(12,2)  NOT NULL DEFAULT 0,
    status           VARCHAR(20)    NOT NULL DEFAULT 'Active',
    PRIMARY KEY (account_id),
    CONSTRAINT fk_accounts_customer FOREIGN KEY (customer_id) REFERENCES customers (customer_id),
    CONSTRAINT fk_accounts_branch   FOREIGN KEY (branch_id)   REFERENCES branches (branch_id)
);


-- 4. CARDS 

CREATE TABLE cards (
    card_id              VARCHAR(20)    NOT NULL,
    account_id           VARCHAR(20)    NOT NULL,
    card_type            VARCHAR(20)    NOT NULL,
    issue_date           DATE           NOT NULL,
    expiry_date          DATE           NOT NULL,
    credit_limit         DECIMAL(12,2)  NOT NULL DEFAULT 0,
    outstanding_balance  DECIMAL(12,2)  NOT NULL DEFAULT 0,
    reward_points        INT            NOT NULL DEFAULT 0,
    is_active            VARCHAR(3)     NOT NULL DEFAULT 'Yes',
    network               VARCHAR(20)    NOT NULL,
    PRIMARY KEY (card_id),
    CONSTRAINT fk_cards_account FOREIGN KEY (account_id) REFERENCES accounts (account_id)
);


-- 5. LOANS  

CREATE TABLE loans (
    loan_id              VARCHAR(20)    NOT NULL,
    customer_id          VARCHAR(20)    NOT NULL,
    branch_id            VARCHAR(10)    NOT NULL,
    loan_type            VARCHAR(30)    NOT NULL,
    principal_amount     DECIMAL(15,2)  NOT NULL,
    interest_rate        DECIMAL(5,2)   NOT NULL,
    tenure_months        INT            NOT NULL,
    disbursement_date    DATE           NOT NULL,
    maturity_date        DATE           NOT NULL,
    emi_amount           DECIMAL(12,2)  NOT NULL,
    outstanding_balance  DECIMAL(15,2)  NOT NULL DEFAULT 0,
    loan_status          VARCHAR(30)    NOT NULL,
    purpose              VARCHAR(50)    NOT NULL,
    PRIMARY KEY (loan_id),
    CONSTRAINT fk_loans_customer FOREIGN KEY (customer_id) REFERENCES customers (customer_id),
    CONSTRAINT fk_loans_branch   FOREIGN KEY (branch_id)   REFERENCES branches (branch_id)
);


-- 6. LOAN_PAYMENTS  

CREATE TABLE loan_payments (
    payment_id        VARCHAR(20)    NOT NULL,
    loan_id           VARCHAR(20)    NOT NULL,
    payment_date      DATE           NOT NULL,
    scheduled_amount  DECIMAL(12,2)  NOT NULL,
    paid_amount       DECIMAL(12,2)  NOT NULL DEFAULT 0,
    principal_paid    DECIMAL(12,2)  NOT NULL DEFAULT 0,
    interest_paid     DECIMAL(12,2)  NOT NULL DEFAULT 0,
    penalty           DECIMAL(12,2)  NOT NULL DEFAULT 0,
    days_late         INT            NOT NULL DEFAULT 0,
    payment_method    VARCHAR(30)    NOT NULL,
    status             VARCHAR(20)    NOT NULL,
    PRIMARY KEY (payment_id),
    CONSTRAINT fk_payments_loan FOREIGN KEY (loan_id) REFERENCES loans (loan_id)
);


-- 7. TRANSACTIONS  

CREATE TABLE transactions (
    transaction_id    VARCHAR(20)    NOT NULL,
    account_id        VARCHAR(20)    NOT NULL,
    transaction_date  DATE           NOT NULL,
    transaction_time  TIME           NOT NULL,
    transaction_type  VARCHAR(30)    NOT NULL,
    amount            DECIMAL(15,2)  NOT NULL,
    channel           VARCHAR(30)    NOT NULL,
    description       VARCHAR(50)    NOT NULL,
    balance_after     DECIMAL(15,2)  NOT NULL,
    status            VARCHAR(20)    NOT NULL,
    PRIMARY KEY (transaction_id),
    CONSTRAINT fk_transactions_account FOREIGN KEY (account_id) REFERENCES accounts (account_id)
);
SET GLOBAL local_infile = 1;


-- Sprint 2.2  |  Data Import
LOAD DATA LOCAL INFILE 'branches.csv'      INTO TABLE branches      FIELDS TERMINATED BY ',' ENCLOSED BY '"' LINES TERMINATED BY '\n' IGNORE 1 ROWS;
LOAD DATA LOCAL INFILE 'customers-2.csv'   INTO TABLE customers     FIELDS TERMINATED BY ',' ENCLOSED BY '"' LINES TERMINATED BY '\n' IGNORE 1 ROWS;
LOAD DATA LOCAL INFILE 'accounts.csv'      INTO TABLE accounts      FIELDS TERMINATED BY ',' ENCLOSED BY '"' LINES TERMINATED BY '\n' IGNORE 1 ROWS
  (account_id, customer_id, branch_id, account_type, open_date, @close_date, current_balance, interest_rate, overdraft_limit, status)
  SET close_date = NULLIF(@close_date, '');
LOAD DATA LOCAL INFILE 'cards.csv'         INTO TABLE cards         FIELDS TERMINATED BY ',' ENCLOSED BY '"' LINES TERMINATED BY '\n' IGNORE 1 ROWS;
LOAD DATA LOCAL INFILE 'loans.csv'         INTO TABLE loans         FIELDS TERMINATED BY ',' ENCLOSED BY '"' LINES TERMINATED BY '\n' IGNORE 1 ROWS;
LOAD DATA LOCAL INFILE 'loan_payments.csv' INTO TABLE loan_payments FIELDS TERMINATED BY ',' ENCLOSED BY '"' LINES TERMINATED BY '\n' IGNORE 1 ROWS;
LOAD DATA LOCAL INFILE 'transactions-2.csv' INTO TABLE transactions FIELDS TERMINATED BY ',' ENCLOSED BY '"' LINES TERMINATED BY '\n' IGNORE 1 ROWS;
-- Verification
SELECT 'branches' AS tbl, COUNT(*) AS row_count FROM branches
UNION ALL SELECT 'customers', COUNT(*) FROM customers
UNION ALL SELECT 'accounts', COUNT(*) FROM accounts
UNION ALL SELECT 'cards', COUNT(*) FROM cards
UNION ALL SELECT 'loans', COUNT(*) FROM loans
UNION ALL SELECT 'loan_payments', COUNT(*) FROM loan_payments
UNION ALL SELECT 'transactions', COUNT(*) FROM transactions;




-- Sprint 3: Basic Analysis / Data Exploration


USE retail_banking;

-- Q11. Total number of customers
SELECT COUNT(*) AS total_customers FROM customers;

-- Q12. Total number of accounts
SELECT COUNT(*) AS total_accounts FROM accounts;

-- Q13. Different account types available
SELECT DISTINCT account_type FROM accounts;

-- Q14. How many customers are currently active
SELECT COUNT(*) AS active_customers FROM customers WHERE is_active = 'Yes';

-- Q15. Different transaction types available
SELECT DISTINCT transaction_type FROM transactions;

-- Q16. Total amount of completed transactions
SELECT SUM(amount) AS total_completed_amount FROM transactions WHERE status = 'Completed';

-- Q17. Different loan types available
SELECT DISTINCT loan_type FROM loans;

-- Q18. Total number of loans
SELECT COUNT(*) AS total_loans FROM loans;

-- Q19. Different card types available
SELECT DISTINCT card_type FROM cards;

-- Q20. Total outstanding loan balance
SELECT SUM(outstanding_balance) AS total_outstanding_loan_balance FROM loans;



-- Sprint 4: Objective-Based Analysis



-- 4.1  Understand Customer Profile and Segmentation


-- 4.1a. How is the customer base distributed across segments, and how do income/credit score differ?
SELECT segment, COUNT(*) AS num_customers,
       ROUND(AVG(annual_income),0) AS avg_income,
       ROUND(AVG(credit_score),0)  AS avg_credit_score
FROM customers
GROUP BY segment
ORDER BY num_customers DESC;

-- 4.1b. Which states contribute the most customers? (Top 10)
SELECT state, COUNT(*) AS num_customers
FROM customers
GROUP BY state
ORDER BY num_customers DESC
LIMIT 10;

-- 4.1c. Does KYC status relate to income or credit score?
SELECT kyc_status, COUNT(*) AS num_customers,
       ROUND(AVG(annual_income),0) AS avg_income,
       ROUND(AVG(credit_score),0)  AS avg_credit_score
FROM customers
GROUP BY kyc_status;

-- 4.1d. What share of customers are active vs inactive?
SELECT is_active, COUNT(*) AS num_customers
FROM customers
GROUP BY is_active;

-- 4.1e. What is the average customer tenure (years) by segment?
SELECT segment,
       ROUND(AVG(DATEDIFF('2025-02-22', customer_since)) / 365.25, 1) AS avg_tenure_years
FROM customers
GROUP BY segment
ORDER BY avg_tenure_years DESC;

-- 4.1f. What is the gender distribution of the customer base?
SELECT gender, COUNT(*) AS num_customers FROM customers GROUP BY gender;



-- 4.2  Understand Account Usage and Branch Activity


-- 4.2a. How does balance and interest rate differ by account type?
SELECT account_type, COUNT(*) AS num_accounts,
       ROUND(AVG(current_balance),2) AS avg_balance,
       ROUND(AVG(interest_rate),2)   AS avg_interest_rate
FROM accounts
GROUP BY account_type
ORDER BY num_accounts DESC;

-- 4.2b. How do active accounts compare with closed accounts?
SELECT status, COUNT(*) AS num_accounts, ROUND(AVG(current_balance),2) AS avg_balance
FROM accounts
GROUP BY status;

-- 4.2c. Which customers hold more than one account, and how many customers is this?
SELECT customer_id, COUNT(*) AS num_accounts
FROM accounts
GROUP BY customer_id
HAVING COUNT(*) > 1
ORDER BY num_accounts DESC;

SELECT COUNT(*) AS customers_with_multiple_accounts
FROM (SELECT customer_id FROM accounts GROUP BY customer_id HAVING COUNT(*) > 1) t;

-- 4.2d. Which branches hold the most accounts and account balances? (Top 10)
SELECT b.branch_name, b.city, b.state,
       COUNT(a.account_id) AS num_accounts,
       ROUND(SUM(a.current_balance),2) AS total_balance
FROM accounts a
JOIN branches b ON a.branch_id = b.branch_id
GROUP BY b.branch_id, b.branch_name, b.city, b.state
ORDER BY num_accounts DESC
LIMIT 10;

-- 4.2e. Which account types make use of overdraft facilities?
SELECT account_type,
       ROUND(AVG(overdraft_limit),2) AS avg_overdraft_limit,
       SUM(CASE WHEN overdraft_limit > 0 THEN 1 ELSE 0 END) AS accounts_with_overdraft
FROM accounts
GROUP BY account_type;



-- 4.3  Analyze Transaction Patterns


-- 4.3a. Which transaction types are most frequent and what value do they carry?
SELECT transaction_type, COUNT(*) AS num_txns,
       ROUND(SUM(amount),2) AS total_amount,
       ROUND(AVG(amount),2) AS avg_amount
FROM transactions
GROUP BY transaction_type
ORDER BY num_txns DESC;

-- 4.3b. Which channels are customers using most?
SELECT channel, COUNT(*) AS num_txns, ROUND(SUM(amount),2) AS total_amount
FROM transactions
GROUP BY channel
ORDER BY num_txns DESC;

-- 4.3c. What proportion of transactions complete successfully?
SELECT status, COUNT(*) AS num_txns, ROUND(SUM(amount),2) AS total_amount
FROM transactions
GROUP BY status;

-- 4.3d. What are the most common transaction descriptions/purposes?
SELECT description, COUNT(*) AS num_txns
FROM transactions
GROUP BY description
ORDER BY num_txns DESC;

-- 4.3e. How does monthly transaction volume trend over time?
SELECT DATE_FORMAT(transaction_date, '%Y-%m') AS txn_month,
       COUNT(*) AS num_txns, ROUND(SUM(amount),2) AS total_amount
FROM transactions
GROUP BY txn_month
ORDER BY txn_month;

-- 4.3f. Does average transaction value vary by type and channel combined?
SELECT transaction_type, channel,
       ROUND(AVG(amount),2) AS avg_amount, COUNT(*) AS num_txns
FROM transactions
GROUP BY transaction_type, channel
ORDER BY transaction_type, num_txns DESC;

-- 4.3g. Which accounts are the most active (Top 10 by transaction count)?
SELECT account_id, COUNT(*) AS num_txns, ROUND(SUM(amount),2) AS total_amount
FROM transactions
GROUP BY account_id
ORDER BY num_txns DESC
LIMIT 10;



-- 4.4  Evaluate Loan Performance and Repayment Behaviour


-- 4.4a. How is the loan book split by loan type, and how large is exposure?
SELECT loan_type, COUNT(*) AS num_loans,
       ROUND(SUM(principal_amount),2) AS total_principal,
       ROUND(SUM(outstanding_balance),2) AS total_outstanding,
       ROUND(AVG(interest_rate),2) AS avg_interest_rate
FROM loans
GROUP BY loan_type
ORDER BY num_loans DESC;

-- 4.4b. What purposes are customers borrowing for?
SELECT purpose, COUNT(*) AS num_loans, ROUND(SUM(principal_amount),2) AS total_principal
FROM loans
GROUP BY purpose
ORDER BY num_loans DESC;

-- 4.4c. How healthy is the loan book by status (Active/Closed/In Arrears/Defaulted)?
SELECT loan_status, COUNT(*) AS num_loans,
       ROUND(SUM(outstanding_balance),2) AS total_outstanding,
       ROUND(AVG(outstanding_balance / principal_amount) * 100, 2) AS avg_pct_outstanding
FROM loans
GROUP BY loan_status
ORDER BY num_loans DESC;

-- 4.4d. How many payments are Paid / Late / Missed / Pending, and what penalties accrue?
SELECT status, COUNT(*) AS num_payments,
       ROUND(AVG(days_late),1) AS avg_days_late,
       ROUND(SUM(penalty),2) AS total_penalty
FROM loan_payments
GROUP BY status
ORDER BY num_payments DESC;

-- 4.4e. Which payment methods do customers prefer for EMI payments?
SELECT payment_method, COUNT(*) AS num_payments, ROUND(SUM(paid_amount),2) AS total_paid
FROM loan_payments
GROUP BY payment_method
ORDER BY num_payments DESC;

-- 4.4f. Which branches carry the largest outstanding loan exposure? (Top 10)
SELECT b.branch_name, b.city, COUNT(l.loan_id) AS num_loans,
       ROUND(SUM(l.outstanding_balance),2) AS total_outstanding
FROM loans l
JOIN branches b ON l.branch_id = b.branch_id
GROUP BY b.branch_id, b.branch_name, b.city
ORDER BY total_outstanding DESC
LIMIT 10;

-- 4.4g. Which loan types have the highest default / arrears counts?
SELECT loan_type, loan_status, COUNT(*) AS num_loans
FROM loans
WHERE loan_status IN ('Defaulted','In Arrears')
GROUP BY loan_type, loan_status
ORDER BY loan_type;

-- 4.4h. Which loan types see the latest payments and highest penalties?
SELECT l.loan_type,
       ROUND(AVG(lp.days_late),1) AS avg_days_late,
       ROUND(SUM(lp.penalty),2) AS total_penalty
FROM loan_payments lp
JOIN loans l ON lp.loan_id = l.loan_id
GROUP BY l.loan_type
ORDER BY avg_days_late DESC;



-- 4.5  Understand Card Usage and Product Engagement


-- 4.5a. How do credit and debit cards compare on limit, balance and rewards?
SELECT card_type, COUNT(*) AS num_cards,
       ROUND(AVG(credit_limit),2) AS avg_credit_limit,
       ROUND(AVG(outstanding_balance),2) AS avg_outstanding,
       ROUND(AVG(reward_points),0) AS avg_reward_points
FROM cards
GROUP BY card_type;

-- 4.5b. How many cards are currently active vs inactive?
SELECT is_active, COUNT(*) AS num_cards, ROUND(AVG(outstanding_balance),2) AS avg_outstanding
FROM cards
GROUP BY is_active;

-- 4.5c. How is card issuance spread across networks?
SELECT network, COUNT(*) AS num_cards, ROUND(AVG(credit_limit),2) AS avg_credit_limit
FROM cards
GROUP BY network
ORDER BY num_cards DESC;

-- 4.5d. What is the average credit-utilisation ratio on credit cards?
SELECT card_type,
       ROUND(AVG(outstanding_balance / NULLIF(credit_limit,0)) * 100, 2) AS avg_utilisation_pct
FROM cards
WHERE card_type = 'Credit'
GROUP BY card_type;

-- 4.5e. How many customers use all three product lines (account + card + loan)?
SELECT COUNT(*) AS customers_with_all_3_products
FROM (
    SELECT c.customer_id
    FROM customers c
    WHERE EXISTS (SELECT 1 FROM accounts a WHERE a.customer_id = c.customer_id)
      AND EXISTS (SELECT 1 FROM loans l WHERE l.customer_id = c.customer_id)
      AND EXISTS (SELECT 1 FROM cards cd
                    JOIN accounts a2 ON cd.account_id = a2.account_id
                   WHERE a2.customer_id = c.customer_id)
) t;

-- 4.5f. Which customers hold the most cards? (Top 10)
SELECT a.customer_id, COUNT(cd.card_id) AS num_cards
FROM accounts a
JOIN cards cd ON a.account_id = cd.account_id
GROUP BY a.customer_id
ORDER BY num_cards DESC
LIMIT 10;

-- 4.5g. Does reward-point accumulation differ by card type and active status?
SELECT card_type, is_active,
       ROUND(AVG(reward_points),0) AS avg_reward_points, COUNT(*) AS num_cards
FROM cards
GROUP BY card_type, is_active;
