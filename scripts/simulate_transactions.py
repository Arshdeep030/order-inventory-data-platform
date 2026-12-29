from getpass import getpass

import psycopg
from psycopg.types.json import Jsonb


# ------------------------------------
# Configuration
# ------------------------------------

DB_CONFIG = {
    "host": "psql-order-inventory-de.postgres.database.azure.com",
    "dbname": "order_inventory_db",
    "user": "arsh",
    "port": 5432,
    "sslmode": "require"
}

NUM_NEW_ORDERS = 10

ID_COLUMNS = {
    "orders": "order_id",
    "order_items": "order_item_id",
    "inventory": "product_id",
    "payments": "payment_id"
}


# ------------------------------------
# Capture changes in CDC table
# ------------------------------------

def log_change(cursor, table, record_id, operation):

    id_column = ID_COLUMNS[table]

    cursor.execute(
        f"""
        SELECT to_jsonb(t)
        FROM operational.{table} AS t
        WHERE t.{id_column} = %s
        """,
        (record_id,)
    )

    result = cursor.fetchone()

    if result is None:
        raise RuntimeError(
            f"Record not found in {table}: {record_id}"
        )

    record_data = result[0]

    cursor.execute(
        """
        INSERT INTO cdc.change_log (
            table_name,
            record_id,
            operation,
            record_data
        )
        VALUES (%s, %s, %s, %s)
        """,
        (
            table,
            record_id,
            operation,
            Jsonb(record_data)
        )
    )


# ------------------------------------
# Simulate new business transactions
# ------------------------------------

def main():

    password = getpass("Enter PostgreSQL password: ")

    print("Connecting to Azure PostgreSQL...")

    with psycopg.connect(
        **DB_CONFIG,
        password=password
    ) as conn:

        with conn.cursor() as cursor:

            # Prevent concurrent simulators from
            # generating duplicate IDs.
            cursor.execute("""
                LOCK TABLE
                    operational.orders,
                    operational.order_items,
                    operational.inventory,
                    operational.payments
                IN EXCLUSIVE MODE
            """)

            # Determine the next available IDs.
            cursor.execute("""
                SELECT COALESCE(MAX(order_id), 0) + 1
                FROM operational.orders
            """)

            next_order_id = cursor.fetchone()[0]

            cursor.execute("""
                SELECT COALESCE(MAX(order_item_id), 0) + 1
                FROM operational.order_items
            """)

            next_item_id = cursor.fetchone()[0]

            cursor.execute("""
                SELECT COALESCE(MAX(payment_id), 0) + 1
                FROM operational.payments
            """)

            next_payment_id = cursor.fetchone()[0]

            print(
                f"Simulating {NUM_NEW_ORDERS} new orders..."
            )

            for _ in range(NUM_NEW_ORDERS):

                # Select an existing customer.
                cursor.execute("""
                    SELECT customer_id
                    FROM operational.customers
                    ORDER BY random()
                    LIMIT 1
                """)

                customer = cursor.fetchone()

                if customer is None:
                    raise RuntimeError("No customers found")

                customer_id = customer[0]

                # Select an available product.
                cursor.execute("""
                    SELECT
                        p.product_id,
                        p.price
                    FROM operational.products p
                    JOIN operational.inventory i
                        ON p.product_id = i.product_id
                    WHERE i.quantity_available > 0
                    ORDER BY random()
                    LIMIT 1
                """)

                product = cursor.fetchone()

                if product is None:
                    raise RuntimeError(
                        "No products with available inventory"
                    )

                product_id, price = product

                quantity = 1
                total_amount = price * quantity

                # 1. Insert a new order.
                cursor.execute(
                    """
                    INSERT INTO operational.orders (
                        order_id,
                        customer_id,
                        order_status,
                        order_date,
                        total_amount
                    )
                    VALUES (
                        %s, %s, 'COMPLETED', NOW(), %s
                    )
                    """,
                    (
                        next_order_id,
                        customer_id,
                        total_amount
                    )
                )

                log_change(
                    cursor,
                    "orders",
                    next_order_id,
                    "INSERT"
                )

                # 2. Insert the order item.
                cursor.execute(
                    """
                    INSERT INTO operational.order_items (
                        order_item_id,
                        order_id,
                        product_id,
                        quantity,
                        unit_price
                    )
                    VALUES (%s, %s, %s, %s, %s)
                    """,
                    (
                        next_item_id,
                        next_order_id,
                        product_id,
                        quantity,
                        price
                    )
                )

                log_change(
                    cursor,
                    "order_items",
                    next_item_id,
                    "INSERT"
                )

                # 3. Reduce available inventory.
                cursor.execute(
                    """
                    UPDATE operational.inventory
                    SET quantity_available =
                            quantity_available - %s,
                        updated_at = NOW()
                    WHERE product_id = %s
                      AND quantity_available >= %s
                    """,
                    (
                        quantity,
                        product_id,
                        quantity
                    )
                )

                if cursor.rowcount != 1:
                    raise RuntimeError(
                        "Insufficient inventory"
                    )

                log_change(
                    cursor,
                    "inventory",
                    product_id,
                    "UPDATE"
                )

                # 4. Insert the successful payment.
                cursor.execute(
                    """
                    INSERT INTO operational.payments (
                        payment_id,
                        order_id,
                        payment_method,
                        payment_status,
                        amount,
                        payment_date
                    )
                    VALUES (
                        %s,
                        %s,
                        'CREDIT_CARD',
                        'SUCCESS',
                        %s,
                        NOW()
                    )
                    """,
                    (
                        next_payment_id,
                        next_order_id,
                        total_amount
                    )
                )

                log_change(
                    cursor,
                    "payments",
                    next_payment_id,
                    "INSERT"
                )

                print(
                    f"Order {next_order_id} created "
                    f"for customer {customer_id} | "
                    f"Product {product_id} | "
                    f"Amount: ${total_amount}"
                )

                next_order_id += 1
                next_item_id += 1
                next_payment_id += 1

        # Commit business data and CDC records together.
        conn.commit()

    print()
    print("Transaction simulation completed successfully!")
    print(f"New orders: {NUM_NEW_ORDERS}")
    print(f"CDC events: {NUM_NEW_ORDERS * 4}")


if __name__ == "__main__":
    main()