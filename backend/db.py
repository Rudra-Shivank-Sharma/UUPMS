
import mysql.connector
from mysql.connector import Error


def get_db_connection():
    try:
        connection = mysql.connector.connect(
            host="localhost",
            user="root",
            password="Rudra@Lazar192580",
            database="uupms_db",
            port=3306
        )
        return connection

    except Error as error:
        print(f"MySQL connection error: {error}")
        return None
