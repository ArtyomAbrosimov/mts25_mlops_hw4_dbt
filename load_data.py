from clickhouse_driver import Client
import pandas as pd
import os

client = Client(
    host=os.getenv('CLICKHOUSE_HOST', 'localhost'),
    port=9000,
    user='click',
    password='click'
)
client.execute('CREATE DATABASE IF NOT EXISTS transactions_db')
df = pd.read_csv('/app/data/train.csv')

df['transaction_time'] = pd.to_datetime(df['transaction_time'])
df['amount'] = df['amount'].astype(float)
df['lat'] = df['lat'].astype(float)
df['lon'] = df['lon'].astype(float)
df['merchant_lat'] = df['merchant_lat'].astype(float)
df['merchant_lon'] = df['merchant_lon'].astype(float)
df['population_city'] = df['population_city'].astype(int)
df['target'] = df['target'].astype(int)

string_columns = ['merch', 'cat_id', 'name_1', 'name_2', 'gender', 'street', 'one_city', 'us_state', 'post_code',
                  'jobs']

for col in string_columns:
    df[col] = df[col].astype(str)
    # df[col] = df[col].fillna('')

print("Загрузка данных...")

data = []
for row in df.itertuples(index=False):
    row_data = (
        row.transaction_time,
        str(row.merch),
        str(row.cat_id),
        float(row.amount),
        str(row.name_1),
        str(row.name_2),
        str(row.gender),
        str(row.street),
        str(row.one_city),
        str(row.us_state),
        str(row.post_code),
        float(row.lat),
        float(row.lon),
        int(row.population_city),
        str(row.jobs),
        float(row.merchant_lat),
        float(row.merchant_lon),
        int(row.target)
    )
    data.append(row_data)

client.execute(
    """INSERT INTO transactions_db.transactions (
        transaction_time, merch, cat_id, amount, name_1, name_2, gender,
        street, one_city, us_state, post_code, lat, lon, population_city,
        jobs, merchant_lat, merchant_lon, target
    ) VALUES""",
    data
)

print(f"Загружено {len(df)} строк")
