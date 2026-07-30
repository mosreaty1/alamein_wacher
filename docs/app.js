import { initializeApp } from "https://www.gstatic.com/firebasejs/12.16.0/firebase-app.js";
import {
  getAuth,
  signInWithEmailAndPassword,
  signOut,
  onAuthStateChanged,
} from "https://www.gstatic.com/firebasejs/12.16.0/firebase-auth.js";
import {
  getFirestore,
  collection,
  doc,
  getDoc,
  addDoc,
  setDoc,
  onSnapshot,
  query,
  orderBy,
  updateDoc,
  deleteDoc,
  serverTimestamp,
} from "https://www.gstatic.com/firebasejs/12.16.0/firebase-firestore.js";
import {
  getStorage,
  ref,
  uploadBytes,
  getDownloadURL,
} from "https://www.gstatic.com/firebasejs/12.16.0/firebase-storage.js";
import { firebaseConfig } from "./firebase-config.js";

const app = initializeApp(firebaseConfig);
const auth = getAuth(app);
const db = getFirestore(app);
const storage = getStorage(app);

// Fallback labels for legacy orders placed before items carried their own
// nameEn/nameAr snapshot.
const LEGACY_ITEM_LABELS = {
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

const STATUS_LABELS_AR = {
  pending: "بانتظار الاستلام",
  inProgress: "قيد التنفيذ",
  ready: "جاهز للتوصيل",
  delivered: "تم التوصيل",
};

const STATUS_ORDER = ["pending", "inProgress", "ready", "delivered"];

// ---------- DOM refs ----------
const screens = {
  login: document.getElementById("login-screen"),
  denied: document.getElementById("denied-screen"),
  dashboard: document.getElementById("dashboard-screen"),
};

const loginForm = document.getElementById("login-form");
const loginEmailInput = document.getElementById("login-email");
const loginPasswordInput = document.getElementById("login-password");
const loginSubmitBtn = document.getElementById("login-submit-btn");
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

const tabButtons = document.querySelectorAll(".tab-btn");
const tabPanels = {
  orders: document.getElementById("tab-orders"),
  catalog: document.getElementById("tab-catalog"),
  notifications: document.getElementById("tab-notifications"),
  settings: document.getElementById("tab-settings"),
};

const catalogGrid = document.getElementById("catalog-grid");
const catalogLoading = document.getElementById("catalog-loading");
const catalogEmpty = document.getElementById("catalog-empty");
const addItemBtn = document.getElementById("add-item-btn");

const notificationForm = document.getElementById("notification-form");
const notificationTitleInput = document.getElementById("notification-title");
const notificationBodyInput = document.getElementById("notification-body");
const notificationLinkInput = document.getElementById("notification-link");
const notificationImageInput = document.getElementById("notification-image-input");
const notificationImagePreview = document.getElementById("notification-image-preview");
const notificationSendBtn = document.getElementById("notification-send-btn");
const notificationFormError = document.getElementById("notification-form-error");
const notificationFormSuccess = document.getElementById("notification-form-success");
const notifSaJsonInput = document.getElementById("notif-sa-json");
const notifSaSaveBtn = document.getElementById("notif-sa-save-btn");
const notifSaClearBtn = document.getElementById("notif-sa-clear-btn");
const notifSaStatus = document.getElementById("notif-sa-status");

const settingsForm = document.getElementById("settings-form");
const settingsLoading = document.getElementById("settings-loading");
const settingsDeliveryFeeInput = document.getElementById("settings-delivery-fee");
const settingsExpressFeeInput = document.getElementById("settings-express-fee");
const popupEnabledInput = document.getElementById("popup-enabled");
const popupTextInput = document.getElementById("popup-text");
const popupButtonTextInput = document.getElementById("popup-button-text");
const popupButtonLinkInput = document.getElementById("popup-button-link");
const settingsSupportWhatsappInput = document.getElementById("settings-support-whatsapp");
const settingsSupportCallInput = document.getElementById("settings-support-call");
const settingsSupportFacebookInput = document.getElementById("settings-support-facebook");
const timeSlotsList = document.getElementById("time-slots-list");
const addTimeSlotBtn = document.getElementById("add-time-slot-btn");
const settingsSaveBtn = document.getElementById("settings-save-btn");
const settingsFormError = document.getElementById("settings-form-error");
const settingsFormSuccess = document.getElementById("settings-form-success");

const itemModalBackdrop = document.getElementById("item-modal");
const itemModalCloseBtn = document.getElementById("item-modal-close-btn");
const itemModalTitle = document.getElementById("item-modal-title");
const itemForm = document.getElementById("item-form");
const itemFormError = document.getElementById("item-form-error");
const itemImageInput = document.getElementById("item-image-input");
const itemImagePreview = document.getElementById("item-image-preview");
const itemImagePlaceholder = document.getElementById("item-image-placeholder");
const itemNameEnInput = document.getElementById("item-name-en");
const itemNameArInput = document.getElementById("item-name-ar");
const itemWashPriceInput = document.getElementById("item-wash-price");
const itemIronPriceInput = document.getElementById("item-iron-price");
const itemSortOrderInput = document.getElementById("item-sort-order");
const itemActiveInput = document.getElementById("item-active");
const itemDeleteBtn = document.getElementById("item-delete-btn");
const itemSaveBtn = document.getElementById("item-save-btn");

// ---------- State ----------
let allOrders = [];
let allCatalogItems = [];
let unsubscribeOrders = null;
let unsubscribeCatalog = null;
let unsubscribeSettings = null;
let editingItemId = null;
let pendingImageFile = null;
let pendingNotificationImageFile = null;

// ---------- Screen switching ----------
function showScreen(name) {
  for (const key of Object.keys(screens)) {
    screens[key].classList.toggle("hidden", key !== name);
  }
}

// ---------- Tabs ----------
tabButtons.forEach((btn) => {
  btn.addEventListener("click", () => {
    const tab = btn.dataset.tab;
    tabButtons.forEach((b) => b.classList.toggle("active", b === btn));
    for (const key of Object.keys(tabPanels)) {
      tabPanels[key].classList.toggle("hidden", key !== tab);
    }
  });
});

// ---------- Auth ----------
loginForm.addEventListener("submit", async (e) => {
  e.preventDefault();
  loginError.classList.add("hidden");
  loginSubmitBtn.disabled = true;
  try {
    await signInWithEmailAndPassword(
      auth,
      loginEmailInput.value.trim(),
      loginPasswordInput.value
    );
  } catch (error) {
    loginError.textContent = describeAuthError(error);
    loginError.classList.remove("hidden");
  } finally {
    loginSubmitBtn.disabled = false;
  }
});

deniedSignOutBtn.addEventListener("click", () => signOut(auth));
signOutBtn.addEventListener("click", () => signOut(auth));

function describeAuthError(error) {
  const code = error && error.code;
  if (code === "auth/invalid-credential" || code === "auth/wrong-password" || code === "auth/user-not-found") {
    return "Incorrect email or password.";
  }
  if (code === "auth/invalid-email") {
    return "Enter a valid email address.";
  }
  if (code === "auth/too-many-requests") {
    return "Too many attempts. Try again later.";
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
  if (unsubscribeCatalog) {
    unsubscribeCatalog();
    unsubscribeCatalog = null;
  }
  if (unsubscribeSettings) {
    unsubscribeSettings();
    unsubscribeSettings = null;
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
  subscribeCatalog();
  subscribeSettings();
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
    <td>${formatNumber(order.total)} EGP${order.isExpress ? ' <span title="Express delivery">⚡</span>' : ""}</td>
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
      sendStatusChangeNotification(order, newStatus).catch((error) => {
        console.warn(`Status push notification not sent for order ${order.id}:`, error.message);
      });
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

// Best-effort: notify the customer who placed this order that its status
// changed. Silently does nothing if no service account is configured in
// this browser yet, or the customer's device has no saved push token —
// the status change itself already succeeded either way.
async function sendStatusChangeNotification(order, newStatus) {
  const sa = loadServiceAccount();
  if (!isValidServiceAccount(sa) || !order.userId) return;

  const userSnap = await getDoc(doc(db, "users", order.userId));
  const token = userSnap.exists() ? userSnap.data().fcmToken : null;
  if (!token) return;

  const title = `Order #${order.id}`;
  const body = `${STATUS_LABELS[newStatus]} / ${STATUS_LABELS_AR[newStatus]}`;

  const accessToken = await getOAuthToken(sa);
  await sendFCMv1(sa, accessToken, { token }, { title, body });
}

function itemDisplayName(item) {
  return (
    item.nameEn ||
    LEGACY_ITEM_LABELS[item.itemId] ||
    LEGACY_ITEM_LABELS[item.type] ||
    item.itemId ||
    item.type ||
    "Item"
  );
}

// ---------- Order detail modal ----------
function openOrderModal(order) {
  const pickup = order.pickupDetails || {};
  modalOrderId.textContent = `#${order.id}`;

  const itemsHtml = (order.items || [])
    .map((item) => {
      const photoUrls = Array.isArray(item.photoUrls)
        ? item.photoUrls
        : item.photoUrl
        ? [item.photoUrl]
        : [];
      const photosHtml = photoUrls.length
        ? `<div style="display:flex;gap:6px;flex-wrap:wrap;margin-top:6px;">${photoUrls
            .map((url) =>
              url
                ? `<img src="${escapeHtml(url)}" alt="" style="width:36px;height:36px;border-radius:8px;object-fit:cover;" />`
                : `<span style="width:36px;height:36px;border-radius:8px;background:var(--bg);display:flex;align-items:center;justify-content:center;">❔</span>`
            )
            .join("")}</div>`
        : `<div style="display:flex;gap:6px;margin-top:6px;"><span style="width:36px;height:36px;border-radius:8px;background:var(--bg);display:flex;align-items:center;justify-content:center;">🧺</span></div>`;
      return `
      <div class="item-row" style="align-items:flex-start;">
        <div>
          <span class="item-name">${escapeHtml(itemDisplayName(item))} ×${item.quantity}</span>
          ${item.ironRequested ? '<span class="item-iron-badge">Add ironing</span>' : ""}
          ${photosHtml}
        </div>
        <div>${formatNumber(lineTotal(item))} EGP</div>
      </div>`;
    })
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
      ${order.userEmail ? `<div class="info-line"><span class="icon">✉️</span><span>${escapeHtml(order.userEmail)}</span></div>` : ""}
      <div class="info-line"><span class="icon">${order.isExpress ? "⚡" : "🕑"}</span><span>${order.isExpress ? "Express — arrives within 12 hours" : "Standard — arrives within 24 hours"}</span></div>
    </div>

    <div class="modal-section">
      <p class="modal-section-title">Pricing</p>
      <div class="price-row"><span>Subtotal</span><span>${formatNumber(order.subtotal)} EGP</span></div>
      <div class="price-row"><span>Delivery Fee</span><span>${formatNumber(order.deliveryFee)} EGP</span></div>
      ${order.isExpress ? `<div class="price-row"><span>Express Fee</span><span>${formatNumber(order.expressFee)} EGP</span></div>` : ""}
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

// ---------- Catalog subscription ----------
function subscribeCatalog() {
  catalogLoading.classList.remove("hidden");
  catalogEmpty.classList.add("hidden");

  const catalogQuery = query(collection(db, "catalog_items"), orderBy("sortOrder"));
  unsubscribeCatalog = onSnapshot(
    catalogQuery,
    (snapshot) => {
      allCatalogItems = snapshot.docs.map((d) => ({ id: d.id, ...d.data() }));
      catalogLoading.classList.add("hidden");
      renderCatalog();
    },
    (error) => {
      catalogLoading.classList.add("hidden");
      catalogGrid.innerHTML = "";
      catalogEmpty.textContent = `Failed to load catalog: ${error.message}`;
      catalogEmpty.classList.remove("hidden");
    }
  );
}

function renderCatalog() {
  catalogGrid.innerHTML = "";
  if (allCatalogItems.length === 0) {
    catalogEmpty.classList.remove("hidden");
    catalogEmpty.querySelector("p").textContent =
      'No catalog items yet. Click "+ Add Item" above to add your first one.';
    return;
  }
  catalogEmpty.classList.add("hidden");
  for (const item of allCatalogItems) {
    catalogGrid.appendChild(buildCatalogCard(item));
  }
}

function buildCatalogCard(item) {
  const card = document.createElement("div");
  card.className = `catalog-card${item.active === false ? " catalog-card-inactive" : ""}`;
  card.innerHTML = `
    ${
      item.imageUrl
        ? `<img class="catalog-card-image" src="${escapeHtml(item.imageUrl)}" alt="" />`
        : `<div class="catalog-card-image-placeholder">🧺</div>`
    }
    <div class="catalog-card-body">
      <p class="catalog-card-name">${escapeHtml(item.nameEn || item.id)}</p>
      <p class="catalog-card-name-ar">${escapeHtml(item.nameAr || "")}</p>
      <div class="catalog-card-prices">
        <span>Wash ${formatNumber(item.washPrice)} EGP</span>
        <span>·</span>
        <span>Iron ${formatNumber(item.ironPrice)} EGP</span>
      </div>
      ${item.active === false ? '<span class="catalog-card-badge">Inactive</span>' : ""}
    </div>
  `;
  card.addEventListener("click", () => openItemModal(item));
  return card;
}

addItemBtn.addEventListener("click", () => openItemModal(null));

// ---------- Item add/edit modal ----------
function openItemModal(item) {
  editingItemId = item ? item.id : null;
  pendingImageFile = null;
  itemFormError.classList.add("hidden");
  itemModalTitle.textContent = item ? "Edit Item" : "Add Item";
  itemNameEnInput.value = item?.nameEn || "";
  itemNameArInput.value = item?.nameAr || "";
  itemWashPriceInput.value = item?.washPrice ?? "";
  itemIronPriceInput.value = item?.ironPrice ?? "";
  itemSortOrderInput.value = item?.sortOrder ?? allCatalogItems.length;
  itemActiveInput.checked = item?.active !== false;
  itemDeleteBtn.classList.toggle("hidden", !item);
  itemImageInput.value = "";

  if (item?.imageUrl) {
    itemImagePreview.src = item.imageUrl;
    itemImagePreview.classList.remove("hidden");
    itemImagePlaceholder.classList.add("hidden");
  } else {
    itemImagePreview.classList.add("hidden");
    itemImagePlaceholder.classList.remove("hidden");
  }

  itemModalBackdrop.classList.remove("hidden");
}

function closeItemModal() {
  itemModalBackdrop.classList.add("hidden");
  editingItemId = null;
  pendingImageFile = null;
}

itemModalCloseBtn.addEventListener("click", closeItemModal);
itemModalBackdrop.addEventListener("click", (e) => {
  if (e.target === itemModalBackdrop) closeItemModal();
});

itemImageInput.addEventListener("change", () => {
  const file = itemImageInput.files && itemImageInput.files[0];
  if (!file) return;
  pendingImageFile = file;
  const reader = new FileReader();
  reader.onload = () => {
    itemImagePreview.src = reader.result;
    itemImagePreview.classList.remove("hidden");
    itemImagePlaceholder.classList.add("hidden");
  };
  reader.readAsDataURL(file);
});

itemDeleteBtn.addEventListener("click", async () => {
  if (!editingItemId) return;
  if (!confirm("Delete this catalog item? Existing orders that reference it keep their own copy of the name/price.")) return;
  itemDeleteBtn.disabled = true;
  try {
    await deleteDoc(doc(db, "catalog_items", editingItemId));
    closeItemModal();
  } catch (error) {
    itemFormError.textContent = `Failed to delete: ${error.message}`;
    itemFormError.classList.remove("hidden");
  } finally {
    itemDeleteBtn.disabled = false;
  }
});

itemForm.addEventListener("submit", async (e) => {
  e.preventDefault();
  itemFormError.classList.add("hidden");
  itemSaveBtn.disabled = true;
  const originalLabel = itemSaveBtn.textContent;
  itemSaveBtn.textContent = "Saving…";

  try {
    const data = {
      nameEn: itemNameEnInput.value.trim(),
      nameAr: itemNameArInput.value.trim(),
      washPrice: Number(itemWashPriceInput.value) || 0,
      ironPrice: Number(itemIronPriceInput.value) || 0,
      sortOrder: Number(itemSortOrderInput.value) || 0,
      active: itemActiveInput.checked,
    };

    if (!data.nameEn) {
      throw new Error("English name is required.");
    }

    let docRef;
    if (editingItemId) {
      docRef = doc(db, "catalog_items", editingItemId);
      await updateDoc(docRef, data);
    } else {
      docRef = await addDoc(collection(db, "catalog_items"), {
        ...data,
        imageUrl: null,
        createdAt: serverTimestamp(),
      });
    }

    if (pendingImageFile) {
      const imageRef = ref(storage, `catalog/${docRef.id}.jpg`);
      await uploadBytes(imageRef, pendingImageFile, {
        contentType: pendingImageFile.type || "image/jpeg",
      });
      const url = await getDownloadURL(imageRef);
      await updateDoc(docRef, { imageUrl: url });
    }

    closeItemModal();
  } catch (error) {
    itemFormError.textContent = error.message;
    itemFormError.classList.remove("hidden");
  } finally {
    itemSaveBtn.disabled = false;
    itemSaveBtn.textContent = originalLabel;
  }
});

// ---------- Settings tab ----------
function subscribeSettings() {
  settingsLoading.classList.remove("hidden");
  settingsForm.classList.add("hidden");

  unsubscribeSettings = onSnapshot(
    doc(db, "settings", "app"),
    (snapshot) => {
      settingsLoading.classList.add("hidden");
      settingsForm.classList.remove("hidden");
      const data = snapshot.exists() ? snapshot.data() : {};
      settingsDeliveryFeeInput.value = data.deliveryFee ?? "";
      settingsExpressFeeInput.value = data.expressFee ?? "";
      popupEnabledInput.checked = Boolean(data.popupEnabled);
      popupTextInput.value = data.popupText ?? "";
      popupButtonTextInput.value = data.popupButtonText ?? "";
      popupButtonLinkInput.value = data.popupButtonLink ?? "";
      settingsSupportWhatsappInput.value = data.supportWhatsapp ?? "";
      settingsSupportCallInput.value = data.supportCallNumber ?? "";
      settingsSupportFacebookInput.value = data.supportFacebookUrl ?? "";
      renderTimeSlotRows(Array.isArray(data.timeSlots) ? data.timeSlots : []);
    },
    (error) => {
      settingsLoading.textContent = `Failed to load settings: ${error.message}`;
    }
  );
}

function renderTimeSlotRows(slots) {
  timeSlotsList.innerHTML = "";
  const list = slots.length > 0 ? slots : [""];
  for (const slot of list) {
    timeSlotsList.appendChild(buildTimeSlotRow(slot));
  }
}

function buildTimeSlotRow(value) {
  const row = document.createElement("div");
  row.className = "time-slot-row";
  row.innerHTML = `
    <input type="text" placeholder="e.g. 09:00 - 12:00" value="${escapeHtml(value)}" />
    <button type="button" class="time-slot-remove-btn" aria-label="Remove">✕</button>
  `;
  row.querySelector(".time-slot-remove-btn").addEventListener("click", () => {
    row.remove();
    if (timeSlotsList.children.length === 0) {
      timeSlotsList.appendChild(buildTimeSlotRow(""));
    }
  });
  return row;
}

addTimeSlotBtn.addEventListener("click", () => {
  timeSlotsList.appendChild(buildTimeSlotRow(""));
});

settingsForm.addEventListener("submit", async (e) => {
  e.preventDefault();
  settingsFormError.classList.add("hidden");
  settingsFormSuccess.classList.add("hidden");
  settingsSaveBtn.disabled = true;
  const originalLabel = settingsSaveBtn.textContent;
  settingsSaveBtn.textContent = "Saving…";

  try {
    const deliveryFee = Number(settingsDeliveryFeeInput.value);
    if (Number.isNaN(deliveryFee) || deliveryFee < 0) {
      throw new Error("Enter a valid delivery fee.");
    }
    const expressFee = Number(settingsExpressFeeInput.value);
    if (Number.isNaN(expressFee) || expressFee < 0) {
      throw new Error("Enter a valid express delivery surcharge.");
    }
    const timeSlots = Array.from(timeSlotsList.querySelectorAll("input[type='text']"))
      .map((input) => input.value.trim())
      .filter((v) => v.length > 0);

    const popupEnabled = popupEnabledInput.checked;
    const popupText = popupTextInput.value.trim();
    const popupButtonText = popupButtonTextInput.value.trim();
    const popupButtonLink = popupButtonLinkInput.value.trim();
    if (popupButtonLink && !/^https?:\/\//i.test(popupButtonLink)) {
      throw new Error("Popup button link must start with http:// or https://");
    }

    const supportWhatsapp = settingsSupportWhatsappInput.value.trim();
    const supportCallNumber = settingsSupportCallInput.value.trim();
    const supportFacebookUrl = settingsSupportFacebookInput.value.trim();
    if (supportFacebookUrl && !/^https?:\/\//i.test(supportFacebookUrl)) {
      throw new Error("Facebook page link must start with http:// or https://");
    }

    await setDoc(doc(db, "settings", "app"), {
      deliveryFee,
      expressFee,
      timeSlots,
      popupEnabled,
      popupText,
      popupButtonText,
      popupButtonLink,
      supportWhatsapp,
      supportCallNumber,
      supportFacebookUrl,
    });
    settingsFormSuccess.classList.remove("hidden");
  } catch (error) {
    settingsFormError.textContent = error.message;
    settingsFormError.classList.remove("hidden");
  } finally {
    settingsSaveBtn.disabled = false;
    settingsSaveBtn.textContent = originalLabel;
  }
});

// ---------- Notifications tab ----------
// The service account JSON lives only in this browser's localStorage —
// never sent anywhere except directly to Google's own OAuth/FCM endpoints
// from this page. See the warning in the Notifications tab: it's a
// full-access admin credential, not a scoped push-only key.
const NOTIF_SA_STORAGE_KEY = "wacher_admin_fcm_service_account";

function loadServiceAccount() {
  const raw = localStorage.getItem(NOTIF_SA_STORAGE_KEY);
  if (!raw) return null;
  try {
    return JSON.parse(raw);
  } catch {
    return null;
  }
}

function isValidServiceAccount(sa) {
  return Boolean(sa && sa.private_key && sa.client_email && sa.project_id);
}

function refreshNotificationSendAvailability() {
  const configured = isValidServiceAccount(loadServiceAccount());
  notificationForm.classList.toggle("hidden", !configured);
}

const existingSa = localStorage.getItem(NOTIF_SA_STORAGE_KEY);
if (existingSa) {
  notifSaJsonInput.value = existingSa;
  notifSaStatus.textContent = isValidServiceAccount(loadServiceAccount())
    ? "Loaded from this browser."
    : "Saved value isn't valid JSON — re-paste it.";
  notifSaStatus.className = "success-text";
}
refreshNotificationSendAvailability();

notifSaSaveBtn.addEventListener("click", () => {
  const raw = notifSaJsonInput.value.trim();
  try {
    const parsed = JSON.parse(raw);
    if (!isValidServiceAccount(parsed)) {
      throw new Error("Missing private_key, client_email, or project_id.");
    }
    localStorage.setItem(NOTIF_SA_STORAGE_KEY, raw);
    notifSaStatus.textContent = "Saved to this browser.";
    notifSaStatus.className = "success-text";
  } catch (error) {
    notifSaStatus.textContent = `Invalid JSON: ${error.message}`;
    notifSaStatus.className = "error-text";
  }
  refreshNotificationSendAvailability();
});

notifSaClearBtn.addEventListener("click", () => {
  localStorage.removeItem(NOTIF_SA_STORAGE_KEY);
  notifSaJsonInput.value = "";
  notifSaStatus.textContent = "Removed from this browser.";
  notifSaStatus.className = "";
  refreshNotificationSendAvailability();
});

// ── JWT / OAuth2 helpers for FCM v1 (runs entirely in this browser) ──
function pemToArrayBuffer(pem) {
  const b64 = pem.replace(/-----[^-]+-----/g, "").replace(/\s+/g, "");
  const binary = atob(b64);
  const buf = new ArrayBuffer(binary.length);
  const view = new Uint8Array(buf);
  for (let i = 0; i < binary.length; i++) view[i] = binary.charCodeAt(i);
  return buf;
}

function toB64url(input) {
  let bstr = "";
  if (input instanceof ArrayBuffer) {
    const bytes = new Uint8Array(input);
    for (let i = 0; i < bytes.length; i++) bstr += String.fromCharCode(bytes[i]);
  } else {
    bstr = input;
  }
  return btoa(bstr).replace(/\+/g, "-").replace(/\//g, "_").replace(/=+$/, "");
}

async function getOAuthToken(sa) {
  const now = Math.floor(Date.now() / 1000);
  const header = toB64url(JSON.stringify({ alg: "RS256", typ: "JWT" }));
  const payload = toB64url(
    JSON.stringify({
      iss: sa.client_email,
      sub: sa.client_email,
      aud: "https://oauth2.googleapis.com/token",
      iat: now,
      exp: now + 3600,
      scope: "https://www.googleapis.com/auth/firebase.messaging",
    })
  );
  const unsigned = `${header}.${payload}`;
  const key = await crypto.subtle.importKey(
    "pkcs8",
    pemToArrayBuffer(sa.private_key),
    { name: "RSASSA-PKCS1-v1_5", hash: "SHA-256" },
    false,
    ["sign"]
  );
  const sig = await crypto.subtle.sign("RSASSA-PKCS1-v1_5", key, new TextEncoder().encode(unsigned));
  const jwt = `${unsigned}.${toB64url(sig)}`;

  const resp = await fetch("https://oauth2.googleapis.com/token", {
    method: "POST",
    headers: { "Content-Type": "application/x-www-form-urlencoded" },
    body: `grant_type=urn%3Aietf%3Aparams%3Aoauth%3Agrant-type%3Ajwt-bearer&assertion=${jwt}`,
  });
  if (!resp.ok) throw new Error(`OAuth token error: ${await resp.text()}`);
  return (await resp.json()).access_token;
}

async function sendFCMv1(sa, accessToken, target, { title, body, link, imageUrl } = {}) {
  const message = { ...target, notification: { title, body } };
  if (imageUrl) message.notification.image = imageUrl;
  if (link) message.data = { link };
  const resp = await fetch(
    `https://fcm.googleapis.com/v1/projects/${sa.project_id}/messages:send`,
    {
      method: "POST",
      headers: {
        Authorization: `Bearer ${accessToken}`,
        "Content-Type": "application/json",
      },
      body: JSON.stringify({ message }),
    }
  );
  if (!resp.ok) {
    throw new Error(`FCM send failed (${resp.status}): ${await resp.text()}`);
  }
  return resp.json();
}

notificationImageInput.addEventListener("change", () => {
  const file = notificationImageInput.files && notificationImageInput.files[0];
  if (!file) return;
  pendingNotificationImageFile = file;
  const reader = new FileReader();
  reader.onload = () => {
    notificationImagePreview.src = reader.result;
    notificationImagePreview.classList.remove("hidden");
  };
  reader.readAsDataURL(file);
});

notificationForm.addEventListener("submit", async (e) => {
  e.preventDefault();
  notificationFormError.classList.add("hidden");
  notificationFormSuccess.classList.add("hidden");
  notificationSendBtn.disabled = true;
  const originalLabel = notificationSendBtn.textContent;
  notificationSendBtn.textContent = "Sending…";

  try {
    const sa = loadServiceAccount();
    if (!isValidServiceAccount(sa)) {
      throw new Error("Set up your service account above first.");
    }

    const title = notificationTitleInput.value.trim();
    const body = notificationBodyInput.value.trim();
    const link = notificationLinkInput.value.trim();
    if (!title || !body) {
      throw new Error("Enter a title and a message.");
    }
    if (link && !/^https?:\/\//i.test(link)) {
      throw new Error("Link must start with http:// or https://");
    }

    let imageUrl = "";
    if (pendingNotificationImageFile) {
      const imageRef = ref(storage, `notification_images/${Date.now()}.jpg`);
      await uploadBytes(imageRef, pendingNotificationImageFile, {
        contentType: pendingNotificationImageFile.type || "image/jpeg",
      });
      imageUrl = await getDownloadURL(imageRef);
    }

    const accessToken = await getOAuthToken(sa);
    await sendFCMv1(sa, accessToken, { topic: "all_users" }, { title, body, link, imageUrl });

    notificationForm.reset();
    pendingNotificationImageFile = null;
    notificationImagePreview.classList.add("hidden");
    notificationImagePreview.src = "";
    notificationFormSuccess.classList.remove("hidden");
  } catch (error) {
    notificationFormError.textContent = error.message;
    notificationFormError.classList.remove("hidden");
  } finally {
    notificationSendBtn.disabled = false;
    notificationSendBtn.textContent = originalLabel;
  }
});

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
