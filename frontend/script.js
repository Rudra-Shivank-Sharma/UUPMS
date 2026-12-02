
"use strict";

// --------------------------------------------------
// API CONFIGURATION
// --------------------------------------------------

const API = {
    status: "/api/status",
    accounts: "/api/accounts",
    recipientAccounts: "/api/recipient-accounts",
    transactions: "/api/transactions",
    transfer: "/api/transfer",
    fraudFlags: "/api/fraud-flags",
    fraudDetect: "/api/fraud-detect"
};

const $ = id => document.getElementById(id);

// --------------------------------------------------
// FORMATTING AND UTILITIES
// --------------------------------------------------

const money = value =>
    new Intl.NumberFormat("en-IN", {
        style: "currency",
        currency: "INR",
        minimumFractionDigits: 2,
        maximumFractionDigits: 2
    }).format(Number(value) || 0);

const escapeHTML = value =>
    String(value ?? "").replace(/[&<>"']/g, char => ({
        "&": "&amp;",
        "<": "&lt;",
        ">": "&gt;",
        '"': "&quot;",
        "'": "&#39;"
    })[char]);

async function fetchJSON(url, options = {}) {
    const response = await fetch(url, {
        credentials: "same-origin",
        ...options
    });

    const result = await response.json().catch(() => ({}));

    if (!response.ok) {
        throw new Error(
            result.error || `Request failed (${response.status}).`
        );
    }

    return result;
}

function formatDate(value) {
    if (!value) return { date: "—", time: "" };

    const date = new Date(value);

    if (Number.isNaN(date.getTime())) {
        return { date: String(value), time: "" };
    }

    return {
        date: date.toLocaleDateString("en-IN", {
            day: "2-digit",
            month: "short",
            year: "numeric"
        }),
        time: date.toLocaleTimeString("en-IN", {
            hour: "2-digit",
            minute: "2-digit"
        })
    };
}

// --------------------------------------------------
// DATABASE CONNECTION STATUS
// --------------------------------------------------

function setConnection(connected, message) {
    const text = $("connectionText");

    if (text) {
        text.textContent = message;

        const dot = text.parentElement?.querySelector(".status-dot");

        if (dot) {
            dot.style.backgroundColor =
                connected ? "#16a34a" : "#dc2626";
        }
    }

    console.log(message);
}

// --------------------------------------------------
// RENDER BANK ACCOUNTS
// --------------------------------------------------

function renderAccounts(accounts) {
    const grid = $("accountsGrid");
    if (!grid) return;

    if ($("accountCount")) {
        $("accountCount").textContent = accounts.length;
    }

    const total = accounts.reduce(
        (sum, account) => sum + Number(account.balance || 0),
        0
    );

    if ($("totalBalance")) {
        $("totalBalance").textContent = money(total);
    }

    if (!accounts.length) {
        grid.innerHTML =
            '<div class="empty-state">No bank accounts found.</div>';
        return;
    }

    grid.innerHTML = accounts.map(account => {
        const bank = String(account.bank_name || "Bank");

        const initials = bank
            .split(/\s+/)
            .filter(Boolean)
            .slice(0, 2)
            .map(word => word[0])
            .join("")
            .toUpperCase();

        const active =
            String(account.account_status || "").toUpperCase() === "ACTIVE";

        return `
            <article class="account-card">
                <div class="bank-top">
                    <div class="bank-logo">${escapeHTML(initials)}</div>
                    <div>
                        <div class="bank-name">${escapeHTML(bank)}</div>
                        <div class="account-type">
                            ${escapeHTML(account.account_type || "Bank account")}
                        </div>
                    </div>
                </div>

                <span class="status-pill ${active ? "" : "failed"}">
                    ${escapeHTML(account.account_status || "UNKNOWN")}
                </span>

                <div class="account-number">
                    ${escapeHTML(account.account_number || "Unavailable")}
                </div>

                <div class="account-balance-label">AVAILABLE BALANCE</div>
                <div class="account-balance">${money(account.balance)}</div>

                <div class="muted">
                    ${escapeHTML(account.user_name || "")}
                </div>
            </article>
        `;
    }).join("");
}

// --------------------------------------------------
// RENDER TRANSACTION HISTORY
// --------------------------------------------------

function renderTransactions(transactions) {
    const body = $("transactionsBody");
    if (!body) return;

    if ($("transactionCount")) {
        $("transactionCount").textContent = transactions.length;
    }

    if ($("transactionLabel")) {
        $("transactionLabel").textContent =
            `${transactions.length} record${transactions.length === 1 ? "" : "s"}`;
    }

    if (!transactions.length) {
        body.innerHTML =
            '<tr><td colspan="6" class="empty-state">No transactions found.</td></tr>';
        return;
    }

    body.innerHTML = transactions.map(transaction => {
        const date = formatDate(transaction.created_at);
        const status = String(transaction.status || "UNKNOWN").toUpperCase();

        const statusClass = status === "SUCCESS"
            ? ""
            : status === "PENDING" ? "pending" : "failed";

        return `
            <tr>
                <td>
                    <div class="transaction-id">
                        #${escapeHTML(transaction.transaction_id)}
                    </div>
                    <div class="transaction-ref">
                        ${escapeHTML(transaction.reference_number || "No reference")}
                    </div>
                </td>

                <td>${escapeHTML(transaction.sender_name || "Unknown sender")}</td>
                <td>${escapeHTML(transaction.receiver_name || "Unknown receiver")}</td>
                <td class="amount-cell">${money(transaction.amount)}</td>

                <td>
                    <span class="status-pill table-status ${statusClass}">
                        ${escapeHTML(status)}
                    </span>
                </td>

                <td class="date-cell">
                    ${escapeHTML(date.date)} ${escapeHTML(date.time)}
                </td>
            </tr>
        `;
    }).join("");
}

// --------------------------------------------------
// POPULATE TRANSFER ACCOUNT DROPDOWNS
// --------------------------------------------------

async function populateTransferAccounts() {
    const senderSelect = $("senderAccount");
    const receiverSelect = $("receiverAccount");

    if (!senderSelect || !receiverSelect) return;

    senderSelect.disabled = true;
    receiverSelect.disabled = true;

    try {
        // Sender accounts: only accounts owned by the logged-in user.
        const senderData = await fetchJSON(API.accounts);

        const senders = (senderData.accounts || []).filter(
            account =>
                String(account.account_status || "").toUpperCase() === "ACTIVE"
        );

        if (senders.length === 0) {
            senderSelect.innerHTML =
                '<option value="">No active account found</option>';
        } else {
            senderSelect.innerHTML =
                '<option value="">Select sender</option>' +
                senders.map(account => {
                    const label =
                        `${account.bank_name} (${account.account_number}) — ` +
                        money(account.balance);

                    return `
                        <option value="${Number(account.account_id)}">
                            ${escapeHTML(label)}
                        </option>
                    `;
                }).join("");
        }

        // Recipient accounts: loaded from a separate restricted endpoint.
        receiverSelect.innerHTML =
            '<option value="">Loading recipients...</option>';

        const recipientData = await fetchJSON(API.recipientAccounts);

        const recipients = (recipientData.accounts || []).filter(
            account =>
                String(account.account_status || "").toUpperCase() === "ACTIVE"
        );

        if (recipients.length === 0) {
            receiverSelect.innerHTML =
                '<option value="">No eligible recipients found</option>';
        } else {
            receiverSelect.innerHTML =
                '<option value="">Select receiver</option>' +
                recipients.map(account => {
                    const label =
                        `${account.user_name} — ${account.bank_name} ` +
                        `(${account.account_number})`;

                    return `
                        <option value="${Number(account.account_id)}">
                            ${escapeHTML(label)}
                        </option>
                    `;
                }).join("");
        }

    } catch (error) {
        senderSelect.innerHTML =
            '<option value="">Could not load accounts</option>';

        receiverSelect.innerHTML =
            '<option value="">Could not load recipients</option>';

        console.error("Could not load transfer accounts:", error);

        showTransferMessage(
            `Could not load transfer accounts: ${error.message}`,
            "error"
        );
    } finally {
        senderSelect.disabled = false;
        receiverSelect.disabled = false;
    }
}

async function loadAuthInfo() {
    try {
        const data = await fetchJSON("/api/me");
        const user = data.user;

        const authLinks = $("authLinks");
        const userInfo = $("userInfo");

        if (authLinks) authLinks.style.display = "none";
        if (userInfo) userInfo.style.display = "block";

        if ($("loggedInName")) {
            $("loggedInName").textContent = user.name;
        }

        if ($("loggedInRole")) {
            $("loggedInRole").textContent =
                user.role === "ADMIN" ? "Administrator" : "Standard User";
        }

    } catch (error) {
        const authLinks = $("authLinks");
        const userInfo = $("userInfo");

        if (authLinks) authLinks.style.display = "block";
        if (userInfo) userInfo.style.display = "none";
    }
}

const logoutButton = $("logoutButton");

if (logoutButton) {
    logoutButton.addEventListener("click", async () => {
        logoutButton.disabled = true;
        logoutButton.textContent = "Logging out...";

        try {
            await fetchJSON("/api/logout", {
                method: "POST"
            });

            window.location.href = "/login";
        } catch (error) {
            alert(error.message || "Could not log out. Please try again.");
            logoutButton.disabled = false;
            logoutButton.textContent = "Logout";
        }
    });
}


// --------------------------------------------------
// LOAD DASHBOARD
// --------------------------------------------------


async function loadDashboard() {
    const button = $("refreshButton");

    if (button) {
        button.disabled = true;
        button.textContent = "Loading...";
    }

    try {
        const [status, accountData, transactionData, meData] =
            await Promise.all([
                fetchJSON(API.status),
                fetchJSON(API.accounts),
                fetchJSON(API.transactions),
                fetchJSON("/api/me")
            ]);

        const connected = status.database === "connected";

        setConnection(
            connected,
            connected ? "Database connected" : "Database unavailable"
        );

        const user = meData.user;
        const isAdmin = user && user.role === "ADMIN";

const adminStatsGrid = $("adminStatsGrid");

if (adminStatsGrid) {
    adminStatsGrid.style.display = isAdmin ? "grid" : "none";
}

if (isAdmin) {
    try {
        const response = await fetchJSON("/api/admin/stats");
        const stats = response.stats;

        $("adminTotalUsers").textContent = stats.total_users;
        $("adminActiveAccounts").textContent = stats.active_accounts;
        $("adminTotalTransactions").textContent = stats.total_transactions;
        $("adminFraudFlags").textContent = stats.total_fraud_flags;
    } catch (error) {
        console.error("Could not load admin statistics:", error);

        [
            "adminTotalUsers",
            "adminActiveAccounts",
            "adminTotalTransactions",
            "adminFraudFlags"
        ].forEach(id => {
            const element = $(id);
            if (element) element.textContent = "Unavailable";
        });
    }
}

        // Show the fraud monitoring section only to admins.
const fraudSection = $("fraud");
if (fraudSection) {
    fraudSection.style.display = isAdmin ? "" : "none";
}

// Show the fraud navigation link only to admins.
document.querySelectorAll('.sidebar-nav a[href="#fraud"]')
    .forEach(link => {
        link.style.display = isAdmin ? "" : "none";
    });

// Admins don't need the personal money-transfer interface.
["accounts", "send-money", "transactions"].forEach(id => {
    const section = $(id);
    if (section) {
        section.style.display = isAdmin ? "none" : "";
    }
});

document.querySelectorAll(
    '.sidebar-nav a[href="#accounts"], ' +
    '.sidebar-nav a[href="#send-money"], ' +
    '.sidebar-nav a[href="#transactions"]'
).forEach(link => {
    link.style.display = isAdmin ? "none" : "";
});

// Change the overview heading for the current role.
const overviewHeading = document.querySelector("#overview h2");
if (overviewHeading) {
    overviewHeading.textContent = isAdmin
        ? "System Overview"
        : "Financial Summary";
}

// Hide personal financial statistics from admins.
const overview = $("overview");
if (overview) {
    overview.style.display = "";
}

const balanceCard = $("totalBalance")?.closest(".stat-card");
const accountsCard = $("accountCount")?.closest(".stat-card");
const transactionsCard = $("transactionCount")?.closest(".stat-card");

[balanceCard, accountsCard, transactionsCard].forEach(card => {
    if (card) {
        card.style.display = isAdmin ? "none" : "";
    }
});
const detectButton = $("detectFraudButton");
if (detectButton) {
    detectButton.style.display = isAdmin ? "" : "none";
}

        // Store the current user's role for dashboard rendering.
        window.currentUserRole = user ? user.role : "USER";

        // Update the page heading if the element exists.
        const heading = document.querySelector("h1");
        if (heading) {
            heading.textContent = isAdmin
                ? "Admin Dashboard"
                : "User Dashboard";
        }

        // Keep existing account and transaction rendering for now.
        renderAccounts(accountData.accounts || []);
        renderTransactions(transactionData.transactions || []);
        if (isAdmin) {
    await loadFraudFlags();
}

        if ($("tableFooter")) {
            $("tableFooter").textContent =
                `Connected to ${status.database_name || "database"} · Refresh to fetch the latest records.`;
        }

        console.log(
            `Dashboard loaded for ${user.name} (${user.role})`
        );

    } catch (error) {
        console.error("Dashboard loading error:", error);

        setConnection(false, "Connection error");

        if ($("accountsGrid")) {
            $("accountsGrid").innerHTML =
                '<div class="empty-state">Could not load accounts. Check your login and Flask server.</div>';
        }

        if ($("transactionsBody")) {
            $("transactionsBody").innerHTML =
                '<tr><td colspan="6" class="empty-state">Could not load transactions. Try Refresh.</td></tr>';
        }

        if ($("totalBalance")) {
            $("totalBalance").textContent = "Unavailable";
        }

        if ($("accountCount")) {
            $("accountCount").textContent = "—";
        }

        if ($("transactionCount")) {
            $("transactionCount").textContent = "—";
        }

        if ($("tableFooter")) {
            $("tableFooter").textContent =
                "Dashboard data could not be refreshed.";
        }

    } finally {
        if (button) {
            button.disabled = false;
            button.textContent = "↻ Refresh";
        }
    }
}

// --------------------------------------------------
// TRANSFER MESSAGES
// --------------------------------------------------

function showTransferMessage(message, type) {
    const element = $("transferMessage");
    if (!element) return;

    element.textContent = message;
    element.className = `message ${type}`;
}

// --------------------------------------------------
// HANDLE MONEY TRANSFERS
// --------------------------------------------------

const transferForm = $("transferForm");

if (transferForm) {
    transferForm.addEventListener("submit", async event => {
        event.preventDefault();

        const sender = $("senderAccount")?.value;
        const receiver = $("receiverAccount")?.value;
        const amountInput = $("transferAmount");
        const amount = amountInput?.value;
        const remark = $("transferRemark")?.value.trim() || "";
        const button = $("transferButton");

        if (!sender || !receiver) {
            showTransferMessage(
                "Please select both accounts.",
                "error"
            );
            return;
        }

        if (sender === receiver) {
            showTransferMessage(
                "Choose two different accounts.",
                "error"
            );
            return;
        }

        if (!amountInput?.validity.valid || Number(amount) <= 0) {
            showTransferMessage(
                "Enter a valid positive amount.",
                "error"
            );
            return;
        }

        if (button) {
            button.disabled = true;
            button.textContent = "Processing...";
        }

        try {
            const result = await fetchJSON(API.transfer, {
                method: "POST",
                headers: {
                    "Content-Type": "application/json"
                },
                body: JSON.stringify({
                    sender_account_id: Number(sender),
                    receiver_account_id: Number(receiver),
                    amount,
                    remark
                })
            });

            showTransferMessage(
                `${result.message} Reference: ${result.reference_number}`,
                "success"
            );

            transferForm.reset();

            await loadDashboard();
            await populateTransferAccounts();

        } catch (error) {
            showTransferMessage(error.message, "error");

        } finally {
            if (button) {
                button.disabled = false;
                button.textContent = "Send Money";
            }
        }
    });
}

// --------------------------------------------------
// LOAD FRAUD ALERTS
// --------------------------------------------------

async function loadFraudFlags() {
    const body = $("fraudTableBody");
    const label = $("fraudLabel");

    if (!body) return;

    try {
        const data = await fetchJSON(API.fraudFlags);
        const flags = data.flags || [];

        if ($("fraudTotal")) {
            $("fraudTotal").textContent = flags.length;
        }

        if ($("fraudHigh")) {
            $("fraudHigh").textContent = flags.filter(
                flag => String(flag.severity).toUpperCase() === "HIGH"
            ).length;
        }

        if ($("fraudPending")) {
            $("fraudPending").textContent =
                flags.filter(flag => !flag.reviewed).length;
        }

        if (label) {
            label.textContent =
                `${flags.length} alert${flags.length === 1 ? "" : "s"}`;
        }

        if (!flags.length) {
            body.innerHTML =
                '<tr><td colspan="7" class="empty-state">No fraud flags found.</td></tr>';
            return;
        }

        body.innerHTML = flags.map(flag => {
            const severity = String(flag.severity || "LOW").toUpperCase();

            const severityClass = ["HIGH", "MEDIUM", "LOW"].includes(severity)
                ? severity.toLowerCase()
                : "low";

            const reviewed = Boolean(flag.reviewed);
            const date = formatDate(flag.created_at);

            return `
                <tr>
                    <td>
                        <div class="transaction-id">
                            #${escapeHTML(flag.transaction_id)}
                        </div>
                        <div class="transaction-ref">
                            ${escapeHTML(flag.reference_number || "No reference")}
                        </div>
                    </td>

                    <td>${escapeHTML(flag.sender_name || "Unknown")}</td>
                    <td>${escapeHTML(flag.receiver_name || "Unknown")}</td>
                    <td class="amount-cell">${money(flag.amount)}</td>
                    <td>${escapeHTML(flag.reason || "Rule match")}</td>

                    <td>
                        <span class="severity-pill ${severityClass}">
                            ${escapeHTML(severity)}
                        </span>
                    </td>

                    <td>
                        <span class="review-status ${reviewed ? "reviewed" : "pending"}">
                            ${reviewed ? "Reviewed" : "Pending review"}
                        </span>
                    </td>
                </tr>
            `;
        }).join("");

    } catch (error) {
        console.error("Could not load fraud alerts:", error);

        if (label) {
            label.textContent = "Unable to load";
        }

        body.innerHTML =
            '<tr><td colspan="7" class="empty-state">Could not load fraud alerts. Check the Flask terminal and API route.</td></tr>';
    }
}

// --------------------------------------------------
// RUN FRAUD DETECTION
// --------------------------------------------------

const detectFraudButton = $("detectFraudButton");

if (detectFraudButton) {
    detectFraudButton.addEventListener("click", async () => {
        const message = $("fraudMessage");

        detectFraudButton.disabled = true;
        detectFraudButton.textContent = "Checking...";

        if (message) {
            message.textContent = "";
            message.className = "message";
        }

        try {
            const result = await fetchJSON(API.fraudDetect, {
                method: "POST"
            });

            if (message) {
                message.textContent =
                    result.message || "Fraud detection completed.";
                message.className = "message success";
            }

            await loadFraudFlags();

        } catch (error) {
            if (message) {
                message.textContent = error.message;
                message.className = "message error";
            }

        } finally {
            detectFraudButton.disabled = false;
            detectFraudButton.textContent = "Run Detection";
        }
    });
}

// --------------------------------------------------
// REFRESH BUTTON
// --------------------------------------------------

const refreshButton = $("refreshButton");

if (refreshButton) {
    refreshButton.addEventListener("click", async () => {
        await loadDashboard();
        await populateTransferAccounts();
        await loadFraudFlags();
    });
}

// --------------------------------------------------
// INITIAL LOAD
// --------------------------------------------------

loadDashboard();
loadAuthInfo();
populateTransferAccounts();
loadFraudFlags();
