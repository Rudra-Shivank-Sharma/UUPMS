# UUPMS – Unified UPI Payment Management System

**A Database-Driven UPI Payment Management System with Rule-Based Fraud Detection**

## About the Project

UUPMS (Unified UPI Payment Management System) is an academic project developed to demonstrate how a digital payment management system can manage users, bank accounts, UPI IDs, transactions, payment requests, and basic fraud detection.

The system uses a Python Flask backend, a MySQL database, and an HTML, CSS, and JavaScript frontend.

It also demonstrates database concepts such as stored procedures, triggers, views, transaction management, and rule-based fraud monitoring.

## Key Features

- User and bank account management
- UPI ID management
- Send money functionality
- Beneficiary management
- Payment request creation and handling
- Transaction history
- Daily transaction limit management
- Rule-based fraud detection
- Account balance audit tracking
- MySQL stored procedures, triggers, and views

## Technology Stack

| Component | Technology |
|---|---|
| Frontend | HTML, CSS, JavaScript |
| Backend | Python Flask |
| Database | MySQL |
| Database Programming | SQL |
| Development Environment | Visual Studio Code |
| Version Control | Git and GitHub |

## Project Structure

```text
UUPMS/
│
├── backend/       # Flask backend application
├── database/      # MySQL database scripts
├── docs/          # Project documentation
├── frontend/      # HTML, CSS and JavaScript files
├── .gitignore
└── README.md
```

## Database Design

The project uses MySQL with 13 tables:

1. Users
2. Banks
3. BankAccounts
4. UPI_IDs
5. Devices
6. Beneficiaries
7. DailyLimits
8. DailyLimitUsage
9. Transactions
10. QRCodes
11. PaymentRequests
12. FraudFlags
13. AccountAudit

### Database Components

- **Stored Procedures:** SendMoney, DetectFraud, AcceptPaymentRequest, RejectPaymentRequest
- **Trigger:** trg_account_balance_audit
- **View:** TransactionHistory

## Fraud Detection

The system demonstrates rule-based fraud monitoring using predefined conditions.

- **Medium Risk:** Three or more successful transactions from the same sender within 10 minutes.
- **High Risk:** Transaction amount greater than or equal to ₹10,000.

These rules are intended for academic demonstration and do not represent a production banking fraud detection system.

## Installation and Setup

### Prerequisites

- Python 3
- MySQL Server
- Git
- Visual Studio Code (recommended)

### 1. Clone the Repository

```bash
git clone https://github.com/Rudra-Shivank-Sharma/UUPMS.git
cd UUPMS
```

### 2. Create a Virtual Environment

```bash
python -m venv .venv
```

Activate it on Windows:

```bash
.venv\Scripts\activate
```

### 3. Install Dependencies

If a `requirements.txt` file is available:

```bash
pip install -r requirements.txt
```

### 4. Configure MySQL

- Start your MySQL server.
- Create the database named `uupms_db`.
- Import the SQL scripts provided in the `database/` folder.
- Configure your database connection settings in the backend.

### 5. Run the Backend

Navigate to the backend folder and run the Flask application using its configured entry-point file.

Refer to the backend files for the exact startup command and configuration.

### 6. Open the Frontend

Open the frontend entry-point HTML file in your browser and ensure the Flask backend is running.

## Project Objective

The main objective of UUPMS is to demonstrate the design and implementation of a database-driven payment management system while applying DBMS concepts to transaction processing, account management, auditing, and basic fraud detection.

## Future Scope

- Integration with authorized payment gateway APIs
- Advanced machine-learning-based fraud detection
- Improved authentication and authorization
- Enhanced security and data encryption
- Real-time transaction notifications
- Mobile application support
- Improved analytics and reporting

## Important Disclaimer

**UUPMS is an academic prototype developed for educational and demonstration purposes. It is not connected to live UPI infrastructure, NPCI, or actual banking payment networks. It does not perform real-world bank settlements or process actual UPI payments.**

## Contributors

This project was developed collaboratively by:

- Rudra Sharma
- Shams Baig
- Prem Shelke
- Abhishek Shelar
- Shaurya Shrivastava

## Acknowledgement

We thank our faculty members and institution for their guidance and support throughout the development of this project.

---

**UUPMS – Unified UPI Payment Management System**  
*Academic Project | Database Management System*