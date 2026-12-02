
from db import get_db_connection

connection = get_db_connection()

if connection:
    print("SUCCESS: Connected to UUPMS MySQL database!")

    cursor = connection.cursor()
    cursor.execute("SELECT DATABASE(), VERSION()")
    print(cursor.fetchone())

    cursor.close()
    connection.close()
else:
    print("Connection failed. Check your MySQL credentials and server.")
