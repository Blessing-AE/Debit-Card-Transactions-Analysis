## 📊 Project Overview
This project analyzes debit card transactions data to understand customer spending, transaction success rates and decline patterns. The analysis uses synthetically generated data which spans a period of two years (2024-2025).
The dataset consists of various attributes related to customer and merchant demography, card status, transaction types and payment methods, and merchant categories.
The choice of analysis type stems from a background of customer support in Fintech and my interest in using SQL and python for data analysis.

## 👩‍💻 Tools and Technology
1. **Python (Jupyter Notebook)**: For the synthetic data generation using Python (Pandas/NumPy).
2. **Excel:** Here I refined column headers and performed minimal data cleaning and validation.
3. **MySQL:** My chosen database management system. I used MySQL workbench to build the schema and import the data. I then connected to Jupyter Notebook for the SQL-based exploratory data analysis.
4. **Git/GitHub:** Essential for version control, sharing, collaboration and tracking of the project.

## 📈Dataset Overview
The dataset consists of three tables: debit_cards, transactions and transaction_details. The entire datset is made of 5000 cards and 50,000 transactions distributed as follows:
•	Card statuses: active, pre-active, blocked, expired, suspended
•	Transaction types: POS, cash withdrawals, online_purchase, recurring_payment, refund
•	Payment methods: contactless, chip/PIN, mobile wallet, magstripe, ecom
•	Geographic distribution: EU focus with international merchants
•	Payment decline reasons
•	Altered Boolean columns
o	is_domestic: 1 signifies it was international card delivery and 0 signifies it was domestic delivery.
o	currency_conversion_applied: 1 for the cases where merchant currency differed from the customer's currency, hence a conversion was applied, and vice versa for 0.
o	transaction_status: 1 signified successful transaction and 0 for a failed transaction
o	is_cross_border: 1 signifies it was cross_border and 0 signifies it was domestic payment

## 📁 How to use the files
1. Run the SQL script in `/SQL files` to build the database.
2. Open the Notebooks to see the analysis.

## 🎯 Business Questions Addressed
1. **Transaction Volume**: What is the overall transaction volume and success rate?
2. **Transaction types**: What are the most common transaction types and their success rates?
3. **Payment methods**: Which payment methods are most popular and successful?
4. **Transaction failures**: What are the primary reasons for transaction failures?
5. **Domestic VS Cross-border payments**: How do cross-border transactions compare to domestic transactions?
6. **Merchant categories**: What are the spending patterns across merchant categories?

## 📊 Key Insights
**Summary from debit_cards table**
-	3276 Active Cards
-	The Netherlands has the most customers
-	4246 of the cards were delivered to the same country as customers' registered addresses
**Summary from transactions table**
-	Customers pay services more to Chinese based merchants.
-	Most customers purchase items using the POS - in-store purchase and using contactless payment methods.
-	Most transaction attempts were successful but the unsuccessful transactions were mostly due to inactive cards.
-	Of all transactions, we had more cross-border payments compared to domestic payments (customers either paid to merchants out of their country or likely travelled to those countries at the time of payments.



The analysis using the above questions is as follows:
1. **Transaction Volume**
The overall success rate for the transactions was 71.99%. 
```sql
SELECT 
    COUNT(*) AS total_transactions,
    ROUND(AVG(transaction_status) * 100, 2) as success_rate_pct
FROM debit_card_transactions_analysis.transactions
```
2. **Transaction types**
The most common transaction type is the POS purchase with a success rate of 43.39%. However, the highest success rate was found to be with online purchases.
```sql
SELECT 
    transaction_type, 
    COUNT(transaction_type) as total_transactions,
    ROUND(100.0 * SUM(transaction_status) / SUM(SUM(transaction_status)) OVER(), 2) as pct_of_all_successes,
    ROUND(100.0 * SUM(transaction_status) / COUNT(*), 2) as success_rate_pct
FROM debit_card_transactions_analysis.transactions
GROUP BY transaction_type	
ORDER BY total_transactions DESC;
```
3. **Payment methods**
Most customers preferred using the contactless payment methods (35.08%) and the highest success rates for the transactions was seen with contactless
```sql
SELECT 
    transaction_payment_method,
    COUNT(*) as total_transactions,
    SUM(transaction_status) as successful_transactions,
    ROUND(100.0 * SUM(transaction_status) / SUM(SUM(transaction_status)) OVER(), 2) as pct_of_all_successes,
    ROUND(100.0 * SUM(transaction_status) / COUNT(*), 2) as success_rate_pct
FROM debit_card_transactions_analysis.transactions
GROUP BY transaction_payment_method
ORDER BY pct_of_all_successes DESC;
```
4. **Transaction failures**
This guides on understanding the reasons why customers may have failed transactions. The query is below
```sql
SELECT 
    decline_reason, 
    COUNT(decline_reason) as unique_decline_reasons,
    ROUND(COUNT(decline_reason) * 100 / SUM(COUNT(decline_reason)) OVER (), 2) AS pct_declines
FROM debit_card_transactions_analysis.transactions
WHERE decline_reason != ''
GROUP BY decline_reason	
ORDER BY unique_decline_reasons DESC;
```

| decline_reason | unique_decline_reasons | pct_declines |
| :--- | :--- | :--- |
| CARD_INACTIVE | 6058 | 43.26% |
| INSUFFICIENT_FUNDS | 2190 | 15.64% |
| EXPIRED_CARD | 1639 | 11.70% |
| PAYMENT_METHOD_TRANSACTION_LIMIT_EXCEEDED | 1017 | 7.26% |
| INCORRECT_CVV | 871 | 6.22% |
| INCORRECT_PIN | 700 | 5.00% |
| PAYMENT_METHOD_DAILY_LIMIT_EXCEEDED | 589 | 4.21% |
| FRAUD_SUSPECTED | 492 | 3.51% |
| PAYMENT_METHOD_MONTHLY_LIMIT_EXCEEDED | 449 | 3.21% |
*Table showing the different decline reasons and by how much declines in percentages.*
5. **Domestic VS Cross-border payments**
Most payments were cross-border and the success rates were consistent amongst both - 71.98% for cross-border payments and 72.26% for domestic (same currency) payments.
```sql
SELECT 
    is_cross_border, 
    COUNT(is_cross_border) as dom_vs_inter,
    round(avg(td.total_amount_paid), 2) as avg_spent,
    ROUND(AVG(transaction_status) * 100, 2) as success_rate_pct
FROM debit_card_transactions_analysis.transactions t
INNER JOIN debit_card_transactions_analysis.transaction_details td
    ON t.transaction_id = td.transaction_id
GROUP BY is_cross_border;
```
6. **Merchant categories**
There are 16 merchant categories with grocery stores taking the lead in customer spending. Query below
```sql
SELECT 
    merchant_category, 
    COUNT(merchant_category) AS num_trx_per_merchant
FROM debit_card_transactions_analysis.transaction_details
GROUP BY merchant_category
ORDER BY num_trx_per_merchant DESC;
```
To understand the amount spent per currency, in this case, I used the following query:
```sql
SELECT 
    merchant_category,
    COUNT(merchant_category) AS num_trx_per_merchant,
    round(sum(total_amount_paid), 2) as total_spent,
    round(avg(total_amount_paid), 2) as avg_spent,
    amount_paid_currency
FROM debit_card_transactions_analysis.transaction_details
GROUP BY merchant_category, amount_paid_currency
ORDER BY num_trx_per_merchant DESC;
```
## 🔑 Key Takeaways from the Project
This project was instrumental in refining my SQL skills and abilities in effective database manipulation. I was also able to do some python practice while generating the dataset. 
The project significantly improved my critical and analytical thinking when working with complex data, and using my fintech knowledge in creating a dataset from scratch.

## 🔮 Future Enhancements
To take this project a step further, these are the tasks I have set to do with the dataset and analysis:
•	Build an interactive dashboard using tableau
•	Include time-based analysis (hourly, weekly and monthly)
•	Add customer churn predictions
•	Implement machine learning for fraud detection

## 📝 Conclusion
This analysis provides a comprehensive insight to debit card transaction patterns, customer behaviour and operational metrics. The synthetic dataset simulates real-world transaction patterns, allowing for meaningful business insights. 
🙅‍♀️ This dataset should not be used to make business conclusions about a typical financial institution. It was synthetically generated using my knowledge from fintech and interacting with customers daily at my job. No real customer data was extracted from any financial institution. 
## 👩‍💻 Analyst
Blessing Ambang Ekwebe
[![LinkedIn](https://img.shields.io)](www.linkedin.com/in/blessing-ambang-ekwebe-6995a428b)