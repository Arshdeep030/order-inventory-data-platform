import random
from datetime import datetime, timedelta, timezone
from decimal import Decimal
from getpass import getpass

import psycopg


# ------------------------------------
# Configuration
# ------------------------------------

NUM_CUSTOMERS = 10_000
NUM_PRODUCTS = 500
NUM_ORDERS = 50_000

DB_CONFIG = {
    "host": "psql-order-inventory-de.postgres.database.azure.com",
    "dbname": "order_inventory_db",
    "user": "arsh",
    "port": 5432,
    "sslmode": "require"
}


# ------------------------------------
# Bulk load helper
# ------------------------------------

def copy_rows(cursor, table, columns, rows):

    column_list = ", ".join(columns)

    with cursor.copy(
        f"COPY operational.{table} ({column_list}) FROM STDIN"
    ) as copy:

        for row in rows:
            copy.write_row(row)


# ------------------------------------
# Generate synthetic data
# ------------------------------------

def generate_data():

    rng = random.Random(42)

    customers = [
        (
            customer_id,
            f"First{customer_id}",
            f"Last{customer_id}",
            f"customer{customer_id}@example.com",
            "604-555-0100",
            rng.choice(["Surrey", "Burnaby", "Vancouver"]),
            "BC",
            "Canada"
        )
        for customer_id in range(1, NUM_CUSTOMERS + 1)
    ]

    categories = [
        "Electronics",
        "Clothing",
        "Home",
        "Sports",
        "Books"
    ]

    products = []
    product_prices = {}

    for product_id in range(1, NUM_PRODUCTS + 1):

        price = Decimal(
            rng.randint(1000, 100000)
        ) / 100

        product_prices[product_id] = price

        products.append((
            product_id,
            f"Product {product_id}",
            rng.choice(categories),
            price,
            True
        ))

    orders = []
    order_items = []
    payments = []

    order_item_id = 1
    now = datetime.now(timezone.utc)

    for order_id in range(1, NUM_ORDERS + 1):

        customer_id = rng.randint(1, NUM_CUSTOMERS)

        order_date = now - timedelta(
            days=rng.randint(0, 180),
            hours=rng.randint(0, 23)
        )

        selected_products = rng.sample(
            range(1, NUM_PRODUCTS + 1),
            2
        )

        total_amount = Decimal("0.00")

        for product_id in selected_products:

            quantity = rng.randint(1, 3)

            unit_price = product_prices[product_id]

            total_amount += quantity * unit_price

            order_items.append((
                order_item_id,
                order_id,
                product_id,
                quantity,
                unit_price
            ))

            order_item_id += 1

        orders.append((
            order_id,
            customer_id,
            "COMPLETED",
            order_date,
            total_amount
        ))

        payments.append((
            order_id,
            order_id,
            rng.choice([
                "CREDIT_CARD",
                "DEBIT_CARD",
                "PAYPAL"
            ]),
            "SUCCESS",
            total_amount,
            order_date
        ))

    inventory = [
        (
            product_id,
            rng.randint(100, 1000)
        )
        for product_id in range(1, NUM_PRODUCTS + 1)
    ]

    return (
        customers,
        products,
        orders,
        order_items,
        inventory,
        payments
    )


# ------------------------------------
# Load data into PostgreSQL
# ------------------------------------

def main():

    password = getpass(
        "Enter PostgreSQL password: "
    )

    print("Connecting to Azure PostgreSQL...")

    with psycopg.connect(
        **DB_CONFIG,
        password=password
    ) as conn:

        with conn.cursor() as cursor:

            # Prevent duplicate initial loads
            for table in [
                "customers",
                "products",
                "orders",
                "order_items",
                "inventory",
                "payments"
            ]:

                cursor.execute(
                    f"SELECT EXISTS "
                    f"(SELECT 1 FROM operational.{table})"
                )

                if cursor.fetchone()[0]:

                    raise RuntimeError(
                        f"{table} already contains data. "
                        "Initial load cancelled."
                    )

            print("Generating synthetic data...")

            (
                customers,
                products,
                orders,
                order_items,
                inventory,
                payments
            ) = generate_data()

            print("Loading customers...")

            copy_rows(
                cursor,
                "customers",
                [
                    "customer_id",
                    "first_name",
                    "last_name",
                    "email",
                    "phone",
                    "city",
                    "province",
                    "country"
                ],
                customers
            )

            print("Loading products...")

            copy_rows(
                cursor,
                "products",
                [
                    "product_id",
                    "product_name",
                    "category",
                    "price",
                    "is_active"
                ],
                products
            )

            print("Loading orders...")

            copy_rows(
                cursor,
                "orders",
                [
                    "order_id",
                    "customer_id",
                    "order_status",
                    "order_date",
                    "total_amount"
                ],
                orders
            )

            print("Loading order items...")

            copy_rows(
                cursor,
                "order_items",
                [
                    "order_item_id",
                    "order_id",
                    "product_id",
                    "quantity",
                    "unit_price"
                ],
                order_items
            )

            print("Loading inventory...")

            copy_rows(
                cursor,
                "inventory",
                [
                    "product_id",
                    "quantity_available"
                ],
                inventory
            )

            print("Loading payments...")

            copy_rows(
                cursor,
                "payments",
                [
                    "payment_id",
                    "order_id",
                    "payment_method",
                    "payment_status",
                    "amount",
                    "payment_date"
                ],
                payments
            )

        conn.commit()

    print("Initial data load completed successfully!")
    print("Total records loaded: 211,000")


if __name__ == "__main__":
    main()