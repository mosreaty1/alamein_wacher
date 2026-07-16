import { initializeApp } from "https://www.gstatic.com/firebasejs/12.16.0/firebase-app.js";
import {
  getAuth,
  GoogleAuthProvider,
  signInWithPopup,
  signOut,
  onAuthStateChanged,
} from "https://www.gstatic.com/firebasejs/12.16.0/firebase-auth.js";
import {
  getFirestore,
  collection,
  doc,
  getDoc,
  onSnapshot,
  query,
  orderBy,
  updateDoc,
  deleteDoc,
} from "https://www.gstatic.com/firebasejs/12.16.0/firebase-firestore.js";
import { firebaseConfig } from "./firebase-config.js";

const app = initializeApp(firebaseConfig);
const auth = getAuth(app);
const db = getFirestore(app);

const ITEM_LABELS = {
  shirt: "Shirt",
  tshirt: "T-Shirt",
  pants: "Pants / Trousers",
  dress: "Dress",
  thobeAbaya: "Thobe / Abaya",
  jacket: "Jacket / Coat",
  bedsheet: "Bedsheet",
  towel: "Towel",
  suit: "Suit (2-piece)",
  blanket: "Blanket",
  other: "Other Item",
};

const STATUS_LABELS = {
  pending: "Pending Pickup",
  inProgress: "In Progress",
  ready: "Ready for Delivery",
  delivered: "Delivered",
};

const STATUS_ORDER = ["pending", "inProgress", "ready", "delivered"];

// ---------- DOM refs ----------
const screens = {
  login: document.getElementById("login-screen"),
  denied: document.getElementById("denied-screen"),
  dashboard: document.getElementById("dashboard-screen"),
};

const googleSignInBtn = document.getElementById("google-signin-btn");
const loginError = document.getElementById("login-error");
const deniedEmail = document.getElementById("denied-email");
const deniedSignOutBtn = document.getElementById("denied-signout-btn");
const signOutBtn = document.getElementById("signout-btn");
const userEmailEl = document.getElementById("user-email");

const searchInput = document.getElementById("search-input");
const statusFilter = document.getElementById("status-filter");
const ordersTbody = document.getElementById("orders-tbody");
const ordersEmpty = document.getElementById("orders-empty");
const ordersLoading = document.getElementById("orders-loading");

const modalBackdrop = document.getElementById("order-modal");
const modalCloseBtn = document.getElementById("modal-close-btn");
const modalOrderId = document.getElementById("modal-order-id");
const modalBody = document.getElementById("modal-body");

// ---------- State ----------
let allOrders = [];
let unsubscribeOrders = null;

// ---------- Screen switching ----------
function showScreen(name) {
  for (const key of Object.keys(screens)) {
    screens[key].classList.toggle("hidden", key !== name);
  }
}

// ---------- Auth ----------
googleSignInBtn.addEventListener("click", async () => {
  loginError.classList.add("hidden");
  try {
    await signInWithPopup(auth, new GoogleAuthProvider());
  } catch (error) {
    loginError.textContent = describeAuthError(error);
    loginError.classList.remove("hidden");
  }
});

deniedSignOutBtn.addEventListener("click", () => signOut(auth));
signOutBtn.addEventListener("click", () => signOut(auth));

function describeAuthError(error) {
  if (error && error.code === "auth/popup-closed-by-user") {
    return "Sign-in was cancelled.";
  }
  return `Sign-in failed: ${error && error.message ? error.message : error}`;
}

async function isAdminUser(user) {
  const adminDoc = await getDoc(doc(db, "admins", user.email.toLowerCase()));
  return adminDoc.exists();
}

onAuthStateChanged(auth, async (user) => {
  if (unsubscribeOrders) {
    unsubscribeOrders();
    unsubscribeOrders = null;
  }

  if (!user) {
    showScreen("login");
    return;
  }

  let admin = false;
  try {
    admin = await isAdminUser(user);
  } catch (error) {
    loginError.textContent = `Couldn't verify admin access: ${error.message}`;
    loginError.classList.remove("hidden");
    showScreen("login");
    await signOut(auth);
    return;
  }

  if (!admin) {
    deniedEmail.textContent = user.email;
    showScreen("denied");
    return;
  }

  userEmailEl.textContent = user.email;
  showScreen("dashboard");
  subscribeOrders();
});

// ---------- Orders subscription ----------
function subscribeOrders() {
  ordersLoading.classList.remove("hidden");
  ordersEmpty.classList.add("hidden");

  const ordersQuery = query(collection(db, "orders"), orderBy("createdAt", "desc"));
  unsubscribeOrders = onSnapshot(
    ordersQuery,
    (snapshot) => {
      allOrders = snapshot.docs.map((d) => ({ id: d.id, ...d.data() }));
      ordersLoading.classList.add("hidden");
      renderStats(allOrders);
      renderTable();
    },
    (error) => {
      ordersLoading.classList.add("hidden");
      ordersTbody.innerHTML = "";
      ordersEmpty.textContent = `Failed to load orders: ${error.message}`;
      ordersEmpty.classList.remove("hidden");
    }
  );
}

// ---------- Stats ----------
function renderStats(orders) {
  const counts = { pending: 0, inProgress: 0, ready: 0, delivered: 0 };
  let revenue = 0;
  for (const order of orders) {
    if (counts[order.status] !== undefined) counts[order.status]++;
    revenue += Number(order.total) || 0;
  }
  document.getElementById("stat-total").textContent = orders.length;
  document.getElementById("stat-pending").textContent = counts.pending;
  document.getElementById("stat-inProgress").textContent = counts.inProgress;
  document.getElementById("stat-ready").textContent = counts.ready;
  document.getElementById("stat-delivered").textContent = counts.delivered;
  document.getElementById("stat-revenue").textContent = `${formatNumber(revenue)} EGP`;
}

// ---------- Table ----------
function getFilteredOrders() {
  const term = searchInput.value.trim().toLowerCase();
  const status = statusFilter.value;

  return allOrders.filter((order) => {
    if (status !== "all" && order.status !== status) return false;
    if (!term) return true;
    const pickup = order.pickupDetails || {};
    const haystack = [order.id, pickup.fullName, pickup.phone]
      .filter(Boolean)
      .join(" ")
      .toLowerCase();
    return haystack.includes(term);
  });
}

function renderTable() {
  const filtered = getFilteredOrders();
  ordersTbody.innerHTML = "";

  if (filtered.length === 0) {
    ordersEmpty.textContent = "No orders found.";
    ordersEmpty.classList.remove("hidden");
    return;
  }
  ordersEmpty.classList.add("hidden");

  for (const order of filtered) {
    ordersTbody.appendChild(buildOrderRow(order));
  }
}

function buildOrderRow(order) {
  const pickup = order.pickupDetails || {};
  const tr = document.createElement("tr");

  const itemCount = (order.items || []).reduce((sum, i) => sum + (i.quantity || 0), 0);

  tr.innerHTML = `
    <td class="order-id-cell">#${escapeHtml(order.id)}</td>
    <td>${escapeHtml(pickup.fullName || "—")}</td>
    <td>${escapeHtml(pickup.phone || "—")}</td>
    <td>${itemCount} item${itemCount === 1 ? "" : "s"}</td>
    <td>${formatNumber(order.total)} EGP</td>
    <td>${escapeHtml(formatPickup(pickup))}</td>
    <td>${escapeHtml(formatDate(order.createdAt))}</td>
    <td></td>
    <td></td>
  `;

  const statusCell = tr.children[7];
  statusCell.appendChild(buildStatusSelect(order));

  const actionsCell = tr.children[8];
  const viewBtn = document.createElement("button");
  viewBtn.className = "view-btn";
  viewBtn.textContent = "View";
  viewBtn.addEventListener("click", () => openOrderModal(order));
  actionsCell.appendChild(viewBtn);

  return tr;
}

function buildStatusSelect(order) {
  const select = document.createElement("select");
  select.className = `status-select status-${order.status}`;
  for (const status of STATUS_ORDER) {
    const option = document.createElement("option");
    option.value = status;
    option.textContent = STATUS_LABELS[status];
    if (status === order.status) option.selected = true;
    select.appendChild(option);
  }
  select.addEventListener("change", async () => {
    const newStatus = select.value;
    select.disabled = true;
    try {
      await updateDoc(doc(db, "orders", order.id), { status: newStatus });
    } catch (error) {
      alert(`Failed to update status: ${error.message}`);
      select.value = order.status;
    } finally {
      select.disabled = false;
      select.className = `status-select status-${select.value}`;
    }
  });
  return select;
}

// ---------- Order detail modal ----------
function openOrderModal(order) {
  const pickup = order.pickupDetails || {};
  modalOrderId.textContent = `#${order.id}`;

  const itemsHtml = (order.items || [])
    .map(
      (item) => `
      <div class="item-row">
        <div>
          <span class="item-name">${escapeHtml(ITEM_LABELS[item.type] || item.type)} ×${item.quantity}</span>
          ${item.ironRequested ? '<span class="item-iron-badge">Add ironing</span>' : ""}
        </div>
        <div>${formatNumber(lineTotal(item))} EGP</div>
      </div>`
    )
    .join("");

  modalBody.innerHTML = `
    <div class="modal-section">
      <p class="modal-section-title">Items</p>
      ${itemsHtml || '<p class="empty-state">No items</p>'}
    </div>

    <div class="modal-section">
      <p class="modal-section-title">Pickup information</p>
      <div class="info-line"><span class="icon">👤</span><span>${escapeHtml(pickup.fullName || "—")}</span></div>
      <div class="info-line"><span class="icon">📞</span><span>${escapeHtml(pickup.phone || "—")}</span></div>
      <div class="info-line"><span class="icon">📍</span><span>${escapeHtml(pickup.address || "—")}, ${escapeHtml(pickup.city || "—")}</span></div>
      <div class="info-line"><span class="icon">📅</span><span>${escapeHtml(formatPickup(pickup))}</span></div>
      ${pickup.notes ? `<div class="info-line"><span class="icon">📝</span><span>${escapeHtml(pickup.notes)}</span></div>` : ""}
    </div>

    <div class="modal-section">
      <p class="modal-section-title">Pricing</p>
      <div class="price-row"><span>Subtotal</span><span>${formatNumber(order.subtotal)} EGP</span></div>
      <div class="price-row"><span>Delivery Fee</span><span>${formatNumber(order.deliveryFee)} EGP</span></div>
      <div class="price-row total"><span>Total</span><span>${formatNumber(order.total)} EGP</span></div>
    </div>

    <div class="modal-footer-actions">
      <button class="danger-link" id="modal-delete-btn">Delete order</button>
      <span style="font-size:12px;color:var(--text-muted)">Placed ${escapeHtml(formatDate(order.createdAt))}</span>
    </div>
  `;

  document.getElementById("modal-delete-btn").addEventListener("click", async () => {
    if (!confirm(`Delete order #${order.id}? This can't be undone.`)) return;
    try {
      await deleteDoc(doc(db, "orders", order.id));
      closeModal();
    } catch (error) {
      alert(`Failed to delete order: ${error.message}`);
    }
  });

  modalBackdrop.classList.remove("hidden");
}

function closeModal() {
  modalBackdrop.classList.add("hidden");
  modalBody.innerHTML = "";
}

modalCloseBtn.addEventListener("click", closeModal);
modalBackdrop.addEventListener("click", (e) => {
  if (e.target === modalBackdrop) closeModal();
});

// ---------- Filters ----------
searchInput.addEventListener("input", renderTable);
statusFilter.addEventListener("change", renderTable);

// ---------- Helpers ----------
function lineTotal(item) {
  const wash = (item.washPrice || 0) * (item.quantity || 0);
  const iron = item.ironRequested ? (item.ironPrice || 0) * (item.quantity || 0) : 0;
  return wash + iron;
}

function formatNumber(value) {
  const n = Number(value) || 0;
  return n.toLocaleString(undefined, { maximumFractionDigits: 0 });
}

function formatDate(isoString) {
  if (!isoString) return "—";
  const d = new Date(isoString);
  if (Number.isNaN(d.getTime())) return "—";
  return d.toLocaleString(undefined, {
    year: "numeric",
    month: "short",
    day: "numeric",
    hour: "numeric",
    minute: "2-digit",
  });
}

function formatPickup(pickup) {
  if (!pickup.date) return "—";
  const d = new Date(pickup.date);
  const dateStr = Number.isNaN(d.getTime())
    ? pickup.date
    : d.toLocaleDateString(undefined, { year: "numeric", month: "short", day: "numeric" });
  return pickup.timeSlot ? `${dateStr} · ${pickup.timeSlot}` : dateStr;
}

function escapeHtml(value) {
  const div = document.createElement("div");
  div.textContent = value ?? "";
  return div.innerHTML;
}
