#!/usr/bin/env python
# coding: utf-8

# In[10]:


import pandas as pd
import numpy as np
import matplotlib.pyplot as plt
import seaborn as sns

from sqlalchemy import create_engine
from getpass import getpass
from sqlalchemy.engine import URL


# In[13]:


password = getpass("Enter MySQL password: ")

url = URL.create(
    "mysql+pymysql",
    username="root",
    password=password,
    host="localhost",
    port=3306,
    database="ecommerce_analytics"
)

engine = create_engine(url)


# In[ ]:


get_ipython().run_line_magic('pip', 'install sqlalchemy pymysql')


# In[14]:


df = pd.read_sql("SHOW TABLES;", engine)
df


# In[19]:


orders = pd.read_sql("SELECT * FROM orders", engine)

order_items = pd.read_sql("SELECT * FROM order_items", engine)

customers = pd.read_sql("SELECT * FROM customers", engine)

products = pd.read_sql("SELECT * FROM products", engine)

reviews = pd.read_sql("SELECT * FROM order_reviews", engine)
reviews


# In[24]:


order_items.info()
order_items.head(10)
order_items.shape


# In[25]:


order_items['price'].describe()


# In[26]:


plt.figure(figsize=(10, 5))

sns.histplot(order_items['price'], bins=50)

plt.title("Product Price Distribution")
plt.xlabel("Product Price (BRL)")
plt.ylabel("Frequency")

plt.show()


# In[27]:


plt.figure(figsize=(10, 4))

sns.boxplot(x=order_items['price'])

plt.title("Product Price Outliers")
plt.xlabel("Product Price (BRL)")

plt.show()


# In[28]:


Q1 = order_items['price'].quantile(0.25)
Q3 = order_items['price'].quantile(0.75)

IQR = Q3 - Q1

print("Q1:", Q1)
print("Q3:", Q3)
print("IQR:", IQR)


# In[29]:


lower_bound = Q1 - 1.5 * IQR
upper_bound = Q3 + 1.5 * IQR

print("Lower bound:", lower_bound)
print("Upper bound:", upper_bound)


# In[30]:


outliers = order_items[
    (order_items['price'] < lower_bound) |
    (order_items['price'] > upper_bound)
]

print("Total outliers:", len(outliers))


# In[31]:


outlier_percentage = len(outliers) / len(order_items) * 100

print(round(outlier_percentage, 2))


# In[33]:


order_items[['price', 'freight_value']].corr()
order_items[['price', 'freight_value']]


# In[34]:


correlation = order_items[['price', 'freight_value']].corr()

plt.figure(figsize=(6, 4))

sns.heatmap(correlation, annot=True,
            cmap='coolwarm', vmin=-1, vmax=1)

plt.title("Price and Freight Correlation")

plt.show()


# In[36]:


orders['order_purchase_timestamp'] = pd.to_datetime(
    orders['order_purchase_timestamp']
)
orders['purchase_hour'] = orders['order_purchase_timestamp'].dt.hour

orders['purchase_day'] = orders['order_purchase_timestamp'].dt.day_name()


# In[37]:


# Count unique orders placed during each hour
# This helps identify when customers are most active

hourly_orders = orders.groupby('purchase_hour')['order_id'].nunique()

hourly_orders


# In[38]:


# Visualise order frequency throughout the day
# Identify peak hours for advertisements and promotions

plt.figure(figsize=(12, 5))

hourly_orders.plot(kind='bar')

plt.title("Orders by Hour of the Day")
plt.xlabel("Purchase Hour")
plt.ylabel("Total Orders")

plt.show()


# In[39]:


# Identify the hour with the highest number of orders

print("Peak shopping hour:", hourly_orders.idxmax())

# Find the number of orders placed during that hour

print("Total orders during peak hour:", hourly_orders.max())


# In[40]:


# Objective: Combine customer, order and product price
# information for RFM customer segmentation

rfm_data = orders.merge(customers, on='customer_id')

rfm_data = rfm_data.merge(order_items, on='order_id')

rfm_data.head()


# In[41]:


# Consider only successfully delivered orders
# for customer purchasing behaviour analysis

rfm_data = rfm_data[
    rfm_data['order_status'] == 'delivered'
]

rfm_data.head()


# In[42]:


# Set the reference date for calculating customer recency
# Use one day after the latest purchase in the dataset

reference_date = orders['order_purchase_timestamp'].max() + pd.Timedelta(days=1)

print(reference_date)


# In[43]:


# Calculate Recency, Frequency and Monetary value
# for each unique customer to understand purchasing behaviour

rfm = rfm_data.groupby('customer_unique_id').agg(
    Recency=('order_purchase_timestamp',
             lambda x: (reference_date - x.max()).days),

    Frequency=('order_id', 'nunique'),

    Monetary=('price', 'sum')
)

rfm.head()


# In[44]:


# Examine the distribution of customer recency,
# purchase frequency and monetary spending

rfm.describe()


# In[45]:


# Assign recency scores from 1 to 5
# Customers who purchased recently receive higher scores

rfm['R_Score'] = pd.qcut(
    rfm['Recency'],
    q=5,
    labels=[5, 4, 3, 2, 1]
).astype(int)

# Assign frequency scores based on repeat purchases

rfm['F_Score'] = rfm['Frequency'].clip(upper=5)

# Assign monetary scores from 1 to 5
# Customers who spend more receive higher scores

rfm['M_Score'] = pd.qcut(
    rfm['Monetary'],
    q=5,
    labels=[1, 2, 3, 4, 5]
).astype(int)

rfm.head()


# In[46]:


# Calculate the combined RFM score
# Higher scores generally indicate more valuable
# and recently active customers

rfm['RFM_Score'] = (
    rfm['R_Score'] +
    rfm['F_Score'] +
    rfm['M_Score']
)

rfm.head()


# In[47]:


# Segment customers based on their purchasing behaviour
# to identify valuable, loyal and inactive customers

def segment_customer(row):

    if row['R_Score'] >= 4 and row['F_Score'] >= 3:
        return 'Loyal Customers'

    elif row['R_Score'] <= 2:
        return 'Inactive Customers'

    elif row['M_Score'] >= 4:
        return 'High-Value Customers'

    elif row['R_Score'] >= 4:
        return 'Potential Loyalists'

    else:
        return 'Regular Customers'


# In[48]:


# Assign a customer segment to every customer
# based on their individual RFM scores

rfm['Segment'] = rfm.apply(segment_customer, axis=1)

rfm.head()


# In[49]:


# Find the number of customers in each segment
# to understand the overall customer base

segment_counts = rfm['Segment'].value_counts()

segment_counts


# In[50]:


# Visualise customer segments to identify
# the largest and smallest customer groups

plt.figure(figsize=(10, 5))

segment_counts.plot(kind='bar', color='steelblue')

plt.title("RFM Customer Segmentation")
plt.xlabel("Customer Segment")
plt.ylabel("Number of Customers")
plt.xticks(rotation=45)

plt.tight_layout()
plt.show()


# In[51]:


# Export customer segmentation results for
# visualisation in the Power BI dashboard

rfm.to_csv('rfm_customer_segmentation.csv', index=True)


# In[ ]:




