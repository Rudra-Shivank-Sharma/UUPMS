
from pathlib import Path

from flask import Flask, jsonify, render_template, request, session, redirect
from werkzeug.security import check_password_hash
import os


from werkzeug.security import generate_password_hash
import re


from flask import Flask, jsonify, render_template
from mysql.connector import Error

from flask import Flask, jsonify, render_template, request
from decimal import Decimal, InvalidOperation
from uuid import uuid4


from db import get_db_connection


# --------------------------------------------------
# Flask configuration
# --------------------------------------------------

PROJECT_ROOT = Path(__file__).resolve().parent.parent

app = Flask(
    __name__,
    template_folder=str(PROJECT_ROOT / "frontend"),
    static_folder=str(PROJECT_ROOT / "frontend"),
    static_url_path="/static"
)

app.config["SECRET_KEY"] = os.environ.get("UUPMS_SECRET_KEY")

if not app.config["SECRET_KEY"]:
    raise RuntimeError(
        "Set the UUPMS_SECRET_KEY environment variable before starting Flask."
    )

app.config.update(
    SESSION_COOKIE_HTTPONLY=True,
    SESSION_COOKIE_SAMESITE="Lax",
    SESSION_COOKIE_SECURE=False,  # Local HTTP development only
)



# --------------------------------------------------
# Home page: serve the dashboard
# --------------------------------------------------

@app.route("/")
def home():
    return render_template("index.html")


@app.route("/register")
def register_page():
    return render_template("register.html")

@app.route("/login")
def login_page():
    return render_template("login.html")


# --------------------------------------------------
# API 1: Database connection status
# --------------------------------------------------

@app.route("/api/status")
def status():
    connection = get_db_connection()

    if connection is None:
        return jsonify({
            "project": "UUPMS",
            "status": "running",
            "database": "disconnected"
        }), 503

    cursor = None

    try:
        cursor = connection.cursor()
        cursor.execute("SELECT DATABASE(), VERSION()")

        database_name, database_version = cursor.fetchone()

        return jsonify({
            "project": "UUPMS",
            "status": "running",
            "database": "connected",
            "database_name": database_name,
            "database_version": database_version
        })

    except Error:
        app.logger.exception("Database health check failed")

        return jsonify({
            "project": "UUPMS",
            "status": "running",
            "database": "error"
        }), 500

    finally:
        if cursor is not None:
            cursor.close()

        connection.close()



# --------------------------------------------------
# API 2: Fetch bank accounts
# --------------------------------------------------

@app.route("/api/accounts", methods=["GET"])
def accounts():
    # Identify the logged-in user
    user_id = session.get("user_id")

    if not user_id:
        return jsonify({
            "error": "Please log in first."
        }), 401

    connection = get_db_connection()

    if connection is None:
        return jsonify({
            "error": "Database unavailable"
        }), 503

    cursor = None

    try:
        cursor = connection.cursor(dictionary=True)

        cursor.execute("""
            SELECT
                u.user_id,
                u.name AS user_name,
                ba.account_id,
                b.bank_name,
                ba.account_number,
                ba.balance,
                ba.account_type,
                ba.status AS account_status
            FROM Users AS u
            JOIN BankAccounts AS ba
                ON u.user_id = ba.user_id
            JOIN Banks AS b
                ON ba.bank_id = b.bank_id
            WHERE u.user_id = %s
            ORDER BY ba.account_id
        """, (user_id,))

        rows = cursor.fetchall()

        # Mask account numbers
        for row in rows:
            if row["account_number"] is not None:
                number = str(row["account_number"])
                row["account_number"] = (
                    "*" * max(0, len(number) - 4)
                    + number[-4:]
                )

            # Preserve decimal precision
            if row["balance"] is not None:
                row["balance"] = str(row["balance"])

        return jsonify({
            "count": len(rows),
            "accounts": rows
        })

    except Error:
        app.logger.exception("Could not load accounts")

        return jsonify({
            "error": "Could not load accounts"
        }), 500

    finally:
        if cursor is not None:
            cursor.close()

        connection.close()


# --------------------------------------------------
# API: Fetch recipient accounts
# --------------------------------------------------

@app.route("/api/recipient-accounts", methods=["GET"])
def recipient_accounts():
    user_id = session.get("user_id")

    if not user_id:
        return jsonify({
            "error": "Please log in first."
        }), 401

    connection = get_db_connection()

    if connection is None:
        return jsonify({
            "error": "Database unavailable."
        }), 503

    cursor = None

    try:
        cursor = connection.cursor(dictionary=True)

        cursor.execute("""
            SELECT
                u.user_id,
                u.name AS user_name,
                ba.account_id,
                b.bank_name,
                ba.account_number,
                ba.status AS account_status
            FROM BankAccounts AS ba
            JOIN Users AS u
                ON u.user_id = ba.user_id
            JOIN Banks AS b
                ON b.bank_id = ba.bank_id
            WHERE ba.status = 'ACTIVE'
              AND u.user_id <> %s
              AND u.account_status = 'ACTIVE'
            ORDER BY u.name, b.bank_name
        """, (user_id,))

        rows = cursor.fetchall()

        # Mask account numbers before returning them.
        for row in rows:
            if row["account_number"] is not None:
                number = str(row["account_number"])
                row["account_number"] = (
                    "*" * max(0, len(number) - 4)
                    + number[-4:]
                )

        return jsonify({
            "count": len(rows),
            "accounts": rows
        })

    except Error:
        app.logger.exception("Could not load recipient accounts")
        return jsonify({
            "error": "Could not load recipient accounts."
        }), 500

    finally:
        if cursor is not None:
            cursor.close()

        connection.close()



# --------------------------------------------------
# API 3: Fetch transaction history
# --------------------------------------------------


@app.route("/api/transactions", methods=["GET"])
def transactions():
    # Identify the logged-in user
    user_id = session.get("user_id")

    if not user_id:
        return jsonify({
            "error": "Please log in first."
        }), 401

    connection = get_db_connection()

    if connection is None:
        return jsonify({
            "error": "Database unavailable"
        }), 503

    cursor = None

    try:
        cursor = connection.cursor(dictionary=True)

        # Return only transactions involving this user's accounts
        cursor.execute("""
            SELECT th.*
            FROM TransactionHistory AS th
            WHERE EXISTS (
                SELECT 1
                FROM Transactions AS t
                JOIN BankAccounts AS ba
                    ON ba.account_id = t.sender_account
                    OR ba.account_id = t.receiver_account
                WHERE t.transaction_id = th.transaction_id
                  AND ba.user_id = %s
            )
            ORDER BY th.created_at DESC
        """, (user_id,))

        rows = cursor.fetchall()

        # Convert Decimal and datetime values into JSON-safe values
        for row in rows:
            for key, value in row.items():
                if value is None:
                    continue

                if hasattr(value, "isoformat"):
                    row[key] = value.isoformat()

                elif key == "amount":
                    row[key] = str(value)

        return jsonify({
            "count": len(rows),
            "transactions": rows
        })

    except Error:
        app.logger.exception("Could not load transactions")

        return jsonify({
            "error": "Could not load transactions"
        }), 500

    finally:
        if cursor is not None:
            cursor.close()

        connection.close()


# --------------------------------------------------
# API 4: Simulated money transfer
# --------------------------------------------------


@app.route("/api/transfer", methods=["POST"])
def transfer():
    # 1. Verify that the user is logged in
    user_id = session.get("user_id")

    if not user_id:
        return jsonify({
            "error": "Please log in first."
        }), 401

    data = request.get_json(silent=True)

    if not isinstance(data, dict):
        return jsonify({
            "error": "Send a valid JSON request."
        }), 400

    try:
        sender_id = int(data.get("sender_account_id"))
        receiver_id = int(data.get("receiver_account_id"))
        amount = Decimal(str(data.get("amount", "")))
    except (ValueError, TypeError, InvalidOperation):
        return jsonify({
            "error": "Provide valid sender, receiver and amount values."
        }), 400

    remark = str(data.get("remark", "Website transfer")).strip()

    if sender_id <= 0 or receiver_id <= 0:
        return jsonify({
            "error": "Invalid account selection."
        }), 400

    if sender_id == receiver_id:
        return jsonify({
            "error": "Sender and receiver must be different accounts."
        }), 400

    if not amount.is_finite() or amount <= 0:
        return jsonify({
            "error": "Amount must be greater than zero."
        }), 400

    if amount.as_tuple().exponent < -2:
        return jsonify({
            "error": "Amount can have at most two decimal places."
        }), 400

    if len(remark) > 255:
        return jsonify({
            "error": "Remark must be 255 characters or fewer."
        }), 400

    connection = get_db_connection()

    if connection is None:
        return jsonify({
            "error": "Database unavailable."
        }), 503

    cursor = None

    try:
        cursor = connection.cursor()

        # 2. Verify sender account ownership
        cursor.execute("""
            SELECT account_id
            FROM BankAccounts
            WHERE account_id = %s
              AND user_id = %s
              AND status = 'ACTIVE'
        """, (sender_id, user_id))

        sender_account = cursor.fetchone()

        if not sender_account:
            return jsonify({
                "error": "You cannot transfer from this account."
            }), 403

        # 3. Verify that the receiver account exists and is active
        cursor.execute("""
            SELECT account_id
            FROM BankAccounts
            WHERE account_id = %s
              AND status = 'ACTIVE'
        """, (receiver_id,))

        receiver_account = cursor.fetchone()

        if not receiver_account:
            return jsonify({
                "error": "Receiver account not found or inactive."
            }), 400

        # 4. Generate a unique transfer reference
        reference = "UUPMS-WEB-" + uuid4().hex[:16].upper()

        # 5. Use the existing procedure for the actual transfer
        cursor.callproc("SendMoney", [
            sender_id,
            receiver_id,
            amount,
            reference,
            remark or "Website transfer"
        ])

        # Keep the procedure's transaction handling intact.
        # The procedure already manages the transfer transaction.

        return jsonify({
            "message": "Transfer completed successfully.",
            "reference_number": reference,
            "status": "SUCCESS"
        }), 201

    except Error:
        app.logger.exception("Transfer failed")

        return jsonify({
            "error": (
                "Transfer could not be completed. Check the account "
                "IDs, available balance, account status and daily limit."
            )
        }), 400

    finally:
        if cursor is not None:
            cursor.close()

        connection.close()

def get_current_user_role(cursor, user_id):
    cursor.execute(
        """
        SELECT role
        FROM Users
        WHERE user_id = %s
          AND account_status = 'ACTIVE'
        """,
        (user_id,)
    )
    user = cursor.fetchone()
    return user["role"] if user else None



# --------------------------------------------------
# API 5: Retrieve fraud flags for the logged-in user
# --------------------------------------------------


@app.route("/api/fraud-flags", methods=["GET"])
def fraud_flags():
    user_id = session.get("user_id")

    if not user_id:
        return jsonify({"error": "Please log in first."}), 401

    connection = get_db_connection()

    if connection is None:
        return jsonify({"error": "Database unavailable"}), 503

    cursor = None

    try:
        cursor = connection.cursor(dictionary=True)

        # Check the user's current role in the database.
        cursor.execute("""
            SELECT role
            FROM Users
            WHERE user_id = %s
              AND account_status = 'ACTIVE'
        """, (user_id,))

        user = cursor.fetchone()

        if not user:
            session.clear()
            return jsonify({
                "error": "User not found or inactive."
            }), 401

        role = user["role"]

        cursor.execute("""
            SELECT
                f.flag_id,
                f.transaction_id,
                t.reference_number,
                t.amount,
                sender.name AS sender_name,
                receiver.name AS receiver_name,
                f.reason,
                f.severity,
                f.reviewed,
                f.created_at
            FROM FraudFlags AS f
            JOIN Transactions AS t
                ON f.transaction_id = t.transaction_id
            JOIN BankAccounts AS sender_account
                ON t.sender_account = sender_account.account_id
            JOIN Users AS sender
                ON sender_account.user_id = sender.user_id
            JOIN BankAccounts AS receiver_account
                ON t.receiver_account = receiver_account.account_id
            JOIN Users AS receiver
                ON receiver_account.user_id = receiver.user_id
            WHERE (
                %s = 'ADMIN'
                OR EXISTS (
                    SELECT 1
                    FROM BankAccounts AS own_account
                    WHERE own_account.user_id = %s
                      AND own_account.account_id IN (
                          t.sender_account,
                          t.receiver_account
                      )
                )
            )
            ORDER BY
                CASE f.severity
                    WHEN 'HIGH' THEN 1
                    WHEN 'MEDIUM' THEN 2
                    ELSE 3
                END,
                f.created_at DESC
        """, (role, user_id))

        rows = cursor.fetchall()

        for row in rows:
            if row["amount"] is not None:
                row["amount"] = str(row["amount"])

            if row["created_at"] is not None:
                row["created_at"] = row["created_at"].isoformat()

            row["reviewed"] = bool(row["reviewed"])

        return jsonify({
            "count": len(rows),
            "flags": rows
        })

    except Error:
        app.logger.exception("Could not retrieve fraud flags")
        return jsonify({
            "error": "Could not retrieve fraud alerts"
        }), 500

    finally:
        if cursor is not None:
            cursor.close()
        connection.close()

# --------------------------------------------------
# API 6: Fraud detection — admin access required
# --------------------------------------------------


@app.route("/api/fraud-detect", methods=["POST"])
def run_fraud_detection():
    user_id = session.get("user_id")

    # Require login
    if not user_id:
        return jsonify({
            "error": "Please log in first."
        }), 401

    connection = get_db_connection()

    if connection is None:
        return jsonify({
            "error": "Database unavailable."
        }), 503

    cursor = None

    try:
        cursor = connection.cursor(dictionary=True)

        # Always check the current role in MySQL
        cursor.execute("""
            SELECT role
            FROM Users
            WHERE user_id = %s
              AND account_status = 'ACTIVE'
        """, (user_id,))

        user = cursor.fetchone()

        if not user:
            session.clear()
            return jsonify({
                "error": "User not found or inactive."
            }), 401

        # Only admins can run global fraud detection
        if user["role"] != "ADMIN":
            return jsonify({
                "error": "Administrator access required."
            }), 403

        # Run the existing stored procedure
        cursor.callproc("DetectFraud")
        connection.commit()

        return jsonify({
            "message": "Fraud detection completed successfully."
        })

    except Error:
        connection.rollback()
        app.logger.exception("Fraud detection failed")

        return jsonify({
            "error": "Could not run fraud detection."
        }), 500

    finally:
        if cursor is not None:
            cursor.close()
        connection.close()

# --------------------------------------------------
# API 7: Register a new user
# --------------------------------------------------

@app.route("/api/register", methods=["POST"])
def register():
    data = request.get_json(silent=True)

    if not isinstance(data, dict):
        return jsonify({"error": "Send valid JSON data."}), 400

    name = str(data.get("name", "")).strip()
    email = str(data.get("email", "")).strip().lower()
    phone = str(data.get("phone", "")).strip()
    password = data.get("password", "")

    if not name or len(name) > 100:
        return jsonify({"error": "Enter a name (up to 100 characters)."}), 400

    if len(email) > 254 or not re.fullmatch(
        r"[^@\s]+@[^@\s]+\.[^@\s]+", email
    ):
        return jsonify({"error": "Enter a valid email address."}), 400

    if not re.fullmatch(r"[0-9]{10}", phone):
        return jsonify({"error": "Enter a 10-digit phone number."}), 400

    if not isinstance(password, str) or len(password) < 8:
        return jsonify({
            "error": "Password must be at least 8 characters long."
        }), 400

    if len(password) > 128:
        return jsonify({"error": "Password is too long."}), 400

    connection = get_db_connection()
    if connection is None:
        return jsonify({"error": "Database unavailable."}), 503

    cursor = None

    try:
        cursor = connection.cursor()

        # Check for existing email or phone.
        cursor.execute(
            "SELECT user_id FROM Users WHERE email = %s OR phone = %s",
            (email, phone)
        )
        if cursor.fetchone():
            return jsonify({
                "error": "That email or phone number is already registered."
            }), 409

        password_hash = generate_password_hash(password)

        cursor.execute(
            """
            INSERT INTO Users
                (name, email, phone, password_hash, kyc_status, account_status)
            VALUES (%s, %s, %s, %s, %s, %s)
            """,
            (
                name, email, phone, password_hash,
                "PENDING", "ACTIVE"
            )
        )

        user_id = cursor.lastrowid
        connection.commit()

        return jsonify({
            "message": "Registration successful.",
            "user_id": user_id
        }), 201

    except Error as error:
        connection.rollback()
        app.logger.exception("User registration failed")

        # MySQL duplicate-key error, including concurrent registrations.
        if getattr(error, "errno", None) == 1062:
            return jsonify({
                "error": "That email or phone number is already registered."
            }), 409

        return jsonify({"error": "Could not register user."}), 500

    finally:
        if cursor is not None:
            cursor.close()
        connection.close()

# --------------------------------------------------
# API 8: Log in an existing user
# --------------------------------------------------

@app.route("/api/login", methods=["POST"])
def login():
    data = request.get_json(silent=True)

    if not isinstance(data, dict):
        return jsonify({"error": "Send valid JSON data."}), 400

    email = str(data.get("email", "")).strip().lower()
    password = data.get("password", "")

    if not email or not isinstance(password, str) or not password:
        return jsonify({"error": "Enter your email and password."}), 400

    connection = get_db_connection()
    if connection is None:
        return jsonify({"error": "Database unavailable."}), 503

    cursor = None

    try:
        cursor = connection.cursor(dictionary=True)
        cursor.execute(
            """
            SELECT user_id, name, email, password_hash, account_status, role
            FROM Users
            WHERE email = %s
            """,
            (email,)
        )
        user = cursor.fetchone()

        if (
            not user
            or not user["password_hash"]
            or not check_password_hash(user["password_hash"], password)
        ):
            return jsonify({"error": "Invalid email or password."}), 401

        if user["account_status"] != "ACTIVE":
            return jsonify({"error": "This account is not active."}), 403

        # Start a fresh authenticated session.
        session.clear()
        session["user_id"] = user["user_id"]
        session["role"] = user["role"]

        return jsonify({
            "message": "Login successful.",
            "user": {
                "user_id": user["user_id"],
                "name": user["name"],
                "email": user["email"],
                "role": user["role"]
            }
        })

    except Error:
        app.logger.exception("Login failed")
        return jsonify({"error": "Could not log in right now."}), 500

    finally:
        if cursor is not None:
            cursor.close()
        connection.close()


# --------------------------------------------------
# API: Get the currently logged-in user
# --------------------------------------------------


@app.route("/api/me", methods=["GET"])
def me():
    user_id = session.get("user_id")

    if not user_id:
        return jsonify({
            "error": "Please log in first."
        }), 401

    conn = get_db_connection()
    cursor = conn.cursor(dictionary=True)

    try:
        cursor.execute(
            """
            SELECT user_id, name, email, role
            FROM Users
            WHERE user_id = %s
              AND account_status = 'ACTIVE'
            """,
            (user_id,)
        )

        user = cursor.fetchone()

        if not user:
            session.clear()
            return jsonify({
                "error": "User account is inactive or unavailable."
            }), 401

        return jsonify({"user": user}), 200

    except Error:
        return jsonify({
            "error": "Could not retrieve user details."
        }), 500

    finally:
        cursor.close()
        conn.close()

@app.route("/api/admin/stats", methods=["GET"])
def admin_stats():
    user_id = session.get("user_id")

    if not user_id:
        return jsonify({"error": "Please log in first."}), 401

    connection = get_db_connection()
    if connection is None:
        return jsonify({"error": "Database unavailable."}), 503

    cursor = None

    try:
        cursor = connection.cursor(dictionary=True)

        # Verify the current role directly from the database.
        cursor.execute(
            """
            SELECT role, account_status
            FROM Users
            WHERE user_id = %s
            """,
            (user_id,)
        )
        user = cursor.fetchone()

        if not user or user["account_status"] != "ACTIVE":
            session.clear()
            return jsonify({"error": "User unavailable."}), 401

        if user["role"] != "ADMIN":
            return jsonify({
                "error": "Administrator access required."
            }), 403

        cursor.execute(
            """
            SELECT
                (SELECT COUNT(*) FROM Users) AS total_users,
                (
                    SELECT COUNT(*)
                    FROM BankAccounts
                    WHERE status = 'ACTIVE'
                ) AS active_accounts,
                (SELECT COUNT(*) FROM Transactions) AS total_transactions,
                (SELECT COUNT(*) FROM FraudFlags) AS total_fraud_flags
            """
        )

        stats = cursor.fetchone()

        return jsonify({"stats": stats}), 200

    except Error:
        app.logger.exception("Could not retrieve admin statistics")
        return jsonify({
            "error": "Could not retrieve admin statistics."
        }), 500

    finally:
        if cursor is not None:
            cursor.close()
        connection.close()


# --------------------------------------------------
# API 9: Log out
# --------------------------------------------------

@app.route("/api/logout", methods=["POST"])
def logout():
    session.clear()
    return jsonify({"message": "Logged out successfully."})

# --------------------------------------------------
# Start Flask development server
# --------------------------------------------------

if __name__ == "__main__":
    app.run(
        host="127.0.0.1",
        port=5000,
        debug=True
    )
