// Configuration & State
const DEFAULT_COGNITO_DOMAIN = window.COGNITO_DOMAIN || 'devops-auth.auth.us-west-2.amazoncognito.com';
const DEFAULT_COGNITO_CLIENT = window.COGNITO_CLIENT_ID || 'c4i2ucnvpssvrof4ga5gth44o';

let COGNITO_DOMAIN = localStorage.getItem('technodev_cognito_domain') || DEFAULT_COGNITO_DOMAIN;
let COGNITO_CLIENT_ID = localStorage.getItem('technodev_cognito_client') || DEFAULT_COGNITO_CLIENT;
const COGNITO_REDIRECT_URI = window.COGNITO_REDIRECT_URI || window.location.origin + window.location.pathname;

let API_BASE = window.API_BASE_URL || localStorage.getItem('technodev_api_url') || '';
let WS_URL = window.WS_ENDPOINT_URL || localStorage.getItem('technodev_ws_url') || '';

if (window.API_BASE_URL) localStorage.setItem('technodev_api_url', window.API_BASE_URL);
if (window.WS_ENDPOINT_URL) localStorage.setItem('technodev_ws_url', window.WS_ENDPOINT_URL);

let accessToken = null;
let ws = null;
let wsReconnectTimer = null;
let cachedUsers = [];
let cachedProducts = [];
let cachedOrders = [];
let cart = [];
let activeCategory = 'all';

// Utility Functions
const money = n => 'Rp ' + Number(n || 0).toLocaleString('id-ID');
const escapeHtml = s => String(s ?? '').replace(/[&<>"']/g, c => ({
  '&': '&amp;',
  '<': '&lt;',
  '>': '&gt;',
  '"': '&quot;',
  "'": '&#39;'
}[c]));

// Cognito Authentication
function getCognitoToken() {
  const hash = location.hash.slice(1);
  if (hash) {
    const p = new URLSearchParams(hash);
    if (p.get('error')) {
      toast(p.get('error_description') || p.get('error'), 'error');
      history.replaceState(null, '', location.pathname);
      return null;
    }
    const token = p.get('access_token');
    const id = p.get('id_token');
    if (token) {
      localStorage.setItem('technodev_access_token', token);
      localStorage.setItem('technodev_id_token', id || '');
      localStorage.setItem('technodev_token_expiry', String(Date.now() + Number(p.get('expires_in') || 3600) * 1000));
      try {
        const payload = JSON.parse(atob(id.split('.')[1]));
        localStorage.setItem('technodev_username', payload['cognito:username'] || payload.email || 'customer');
        localStorage.setItem('technodev_email', payload.email || '');
      } catch (e) {}
      history.replaceState(null, '', location.pathname);
      return token;
    }
  }
  const stored = localStorage.getItem('technodev_access_token');
  const expiry = Number(localStorage.getItem('technodev_token_expiry') || 0);
  if (stored && Date.now() < expiry) return stored;
  if (stored) cognitoLogout(false);
  return null;
}

function cognitoLogin() {
  if (!COGNITO_DOMAIN || !COGNITO_CLIENT_ID) {
    toast('Configure Cognito in Store Connection first.', 'error');
    openSettings();
    return;
  }
  location.href = `https://${COGNITO_DOMAIN}/login?response_type=token&client_id=${encodeURIComponent(COGNITO_CLIENT_ID)}&redirect_uri=${encodeURIComponent(COGNITO_REDIRECT_URI)}&scope=openid+email+profile`;
}

function cognitoLogout(redirect = true) {
  ['technodev_access_token', 'technodev_id_token', 'technodev_token_expiry', 'technodev_username', 'technodev_email'].forEach(k => localStorage.removeItem(k));
  if (ws) {
    ws.close();
    ws = null;
  }
  if (redirect && COGNITO_DOMAIN && COGNITO_CLIENT_ID) {
    location.href = `https://${COGNITO_DOMAIN}/logout?client_id=${encodeURIComponent(COGNITO_CLIENT_ID)}&logout_uri=${encodeURIComponent(COGNITO_REDIRECT_URI)}`;
  } else {
    showStore();
  }
}

// App Initialization
window.addEventListener('DOMContentLoaded', () => {
  accessToken = getCognitoToken();
  document.getElementById('apiUrl').value = API_BASE;
  document.getElementById('wsUrl').value = WS_URL;
  document.getElementById('cognitoDomainInput').value = COGNITO_DOMAIN;
  document.getElementById('cognitoClientInput').value = COGNITO_CLIENT_ID;

  if (!accessToken && COGNITO_DOMAIN && COGNITO_CLIENT_ID) {
    document.getElementById('authGate').classList.remove('hidden');
  } else {
    loadProducts();
    if (WS_URL) connectWs();
  }

  document.querySelectorAll('.filter').forEach(b => b.addEventListener('click', () => {
    document.querySelectorAll('.filter').forEach(x => x.classList.remove('active'));
    b.classList.add('active');
    activeCategory = b.dataset.category;
    renderProducts();
  }));
});

// UI Feedback & Settings
function toast(message, type = 'info') {
  const el = document.createElement('div');
  el.className = 'toast';
  el.textContent = message;
  el.style.borderLeft = `3px solid ${type === 'error' ? '#e18a75' : type === 'success' ? '#c8f169' : '#b5c6a2'}`;
  document.body.appendChild(el);
  setTimeout(() => el.remove(), 3500);
}

function openSettings() {
  document.getElementById('settingsOverlay').classList.remove('hidden');
}

function closeSettings() {
  document.getElementById('settingsOverlay').classList.add('hidden');
}

function saveApiUrl() {
  API_BASE = document.getElementById('apiUrl').value.trim().replace(/\/+$/, '');
  localStorage.setItem('technodev_api_url', API_BASE);
  loadProducts();
  toast('REST API connection saved', 'success');
}

function saveWsUrl() {
  WS_URL = document.getElementById('wsUrl').value.trim();
  localStorage.setItem('technodev_ws_url', WS_URL);
  if (WS_URL) connectWs();
}

function saveCognitoConfig() {
  COGNITO_DOMAIN = document.getElementById('cognitoDomainInput').value.trim();
  COGNITO_CLIENT_ID = document.getElementById('cognitoClientInput').value.trim();
  localStorage.setItem('technodev_cognito_domain', COGNITO_DOMAIN);
  localStorage.setItem('technodev_cognito_client', COGNITO_CLIENT_ID);
  if (!accessToken && COGNITO_DOMAIN && COGNITO_CLIENT_ID) {
    document.getElementById('authGate').classList.remove('hidden');
  }
}

// API Client Helper
async function apiCall(path, method = 'GET', body = null) {
  if (!API_BASE) {
    toast('Connect your REST API in Store Connection.', 'error');
    return null;
  }
  try {
    const headers = { 'Content-Type': 'application/json', 'Accept': 'application/json' };
    if (accessToken) headers.Authorization = `Bearer ${accessToken}`;
    const options = { method, headers };
    if (body) options.body = JSON.stringify(body);
    const response = await fetch(`${API_BASE}${path}`, options);
    const data = await response.json().catch(() => ({}));
    if (!response.ok) {
      toast(data.error || `API error ${response.status}`, 'error');
      return null;
    }
    return data;
  } catch (e) {
    toast('Network error: ' + e.message, 'error');
    return null;
  }
}

// Product Catalog & Rendering
async function loadProducts() {
  const data = await apiCall('/products');
  if (!data) {
    document.getElementById('productsContent').innerHTML = '<div class="empty-state">Your collection is waiting. Connect the REST API using Store Connection.</div>';
    return;
  }
  cachedProducts = data.products || data || [];
  renderProducts();
}

function productCategory(p) {
  const c = String(p.category || '').toLowerCase();
  if (c.includes('audio') || c.includes('head') || c.includes('speaker')) return 'audio';
  if (c.includes('mobile') || c.includes('phone') || c.includes('tablet')) return 'mobile';
  if (c.includes('wear') || c.includes('watch')) return 'wearables';
  return 'accessories';
}

function productShape(p) {
  const s = (String(p.category || '') + ' ' + String(p.name || '')).toLowerCase();
  if (/head|audio|ear|buds/.test(s)) return 'headphones';
  if (/watch|wear/.test(s)) return 'watch';
  if (/speaker/.test(s)) return 'speaker';
  if (/camera/.test(s)) return 'camera';
  if (/tablet|ipad/.test(s)) return 'tablet';
  return 'phone';
}

function renderProducts() {
  const q = (document.getElementById('productSearch')?.value || '').toLowerCase();
  const products = cachedProducts.filter(p => (activeCategory === 'all' || productCategory(p) === activeCategory) && (`${p.name} ${p.category} ${p.description || ''}`).toLowerCase().includes(q));
  const el = document.getElementById('productsContent');
  if (!products.length) {
    el.innerHTML = '<div class="empty-state">No objects found. Try another search.</div>';
    return;
  }
  el.innerHTML = products.map((p, i) => `
    <article class="product-card" onclick="openProduct('${String(p.id).replace(/'/g, '')}')">
      <div class="product-visual" style="background:${['#e5e6dc', '#e5e0d8', '#dce5df', '#e6e2d8'][i % 4]}">
        <span class="product-tag">${escapeHtml(p.category || 'Essential')}</span>
        <div class="shape ${productShape(p)}"></div>
        <button class="quick-add" title="Quick add" onclick="event.stopPropagation();quickAdd('${String(p.id).replace(/'/g, '')}')">+</button>
      </div>
      <div class="product-info">
        <div>
          <h3>${escapeHtml(p.name)}</h3>
          <p>${escapeHtml(p.sku || p.category || 'TECHNODEV SELECT')}</p>
        </div>
        <div class="price">${money(p.price)}</div>
      </div>
    </article>
  `).join('');
}

function findProduct(id) {
  return cachedProducts.find(p => String(p.id) === String(id));
}

function openProduct(id) {
  const p = findProduct(id);
  if (!p) return;
  document.getElementById('productDetail').innerHTML = `
    <div class="product-visual" style="height:220px;margin:18px 0;background:#e3e5db">
      <div class="shape ${productShape(p)}"></div>
    </div>
    <div class="eyebrow">${escapeHtml(p.category || 'Selected object')} · ${escapeHtml(p.sku || '')}</div>
    <h2 style="margin-top:9px">${escapeHtml(p.name)}</h2>
    <div style="font:14px var(--mono);margin:12px 0">${money(p.price)}</div>
    <p>${escapeHtml(p.description || 'A considered essential, selected for everyday use.')}</p>
    <p>Availability: ${Number(p.stock || 0) > 0 ? `${p.stock} in stock` : 'Contact us for availability'}</p>
    <div class="modal-actions">
      <button class="btn" onclick="quickAdd('${String(p.id).replace(/'/g, '')}');closeProduct()">ADD TO BAG +</button>
    </div>
  `;
  document.getElementById('productOverlay').classList.remove('hidden');
}

function closeProduct() {
  document.getElementById('productOverlay').classList.add('hidden');
}

// Shopping Cart Management
function quickAdd(id) {
  const p = findProduct(id);
  if (!p) return;
  if (Number(p.stock) <= 0) {
    toast('This item is currently out of stock.', 'error');
    return;
  }
  const row = cart.find(x => String(x.product.id) === String(id));
  if (row) row.quantity++;
  else cart.push({ product: p, quantity: 1 });
  updateCart();
  toast(`${p.name} added to your bag.`, 'success');
}

function updateCart() {
  document.getElementById('cartCount').textContent = cart.reduce((n, x) => n + x.quantity, 0);
  document.getElementById('cartTotal').textContent = money(cart.reduce((n, x) => n + x.quantity * Number(x.product.price), 0));
  const el = document.getElementById('cartItems');
  if (!cart.length) {
    el.innerHTML = '<div class="empty-state">Your bag is taking a little break.</div>';
    return;
  }
  el.innerHTML = cart.map((x, i) => `
    <div class="cart-row">
      <div class="cart-thumb">
        <div class="shape ${productShape(x.product)}"></div>
      </div>
      <div>
        <h4>${escapeHtml(x.product.name)}</h4>
        <small>${money(x.product.price)}</small>
        <div class="qty">
          <button onclick="changeQty(${i},-1)">−</button>
          <span>${x.quantity}</span>
          <button onclick="changeQty(${i},1)">+</button>
        </div>
      </div>
      <button class="close" onclick="removeCart(${i})">×</button>
    </div>
  `).join('');
}

function changeQty(i, n) {
  cart[i].quantity += n;
  if (cart[i].quantity <= 0) cart.splice(i, 1);
  updateCart();
}

function removeCart(i) {
  cart.splice(i, 1);
  updateCart();
}

function openCart() {
  updateCart();
  document.getElementById('cartOverlay').classList.remove('hidden');
}

function closeCart() {
  document.getElementById('cartOverlay').classList.add('hidden');
}

// Orders & Users Management
async function checkout() {
  if (!cart.length) {
    toast('Your bag is empty.', 'error');
    return;
  }
  closeCart();
  await loadUsers();
  if (!cachedUsers.length) {
    toast('Create a customer profile before checkout.', 'error');
    openUserModal();
    return;
  }
  const first = cart[0];
  document.getElementById('orderUser').innerHTML = cachedUsers.map(u => `<option value="${escapeHtml(u.id)}">${escapeHtml(u.full_name || u.username)} · ${escapeHtml(u.email)}</option>`).join('');
  document.getElementById('orderProduct').innerHTML = cachedProducts.map(p => `<option value="${escapeHtml(p.id)}" data-price="${Number(p.price)}" data-stock="${Number(p.stock)}">${escapeHtml(p.name)} · ${money(p.price)}</option>`).join('');
  document.getElementById('orderProduct').value = first.product.id;
  document.getElementById('orderQuantity').value = first.quantity;
  document.getElementById('orderAddress').value = '';
  document.getElementById('orderNotes').value = cart.map(x => `${x.product.name} × ${x.quantity}`).join('; ');
  updateOrderTotal();
  document.getElementById('orderModal').classList.remove('hidden');
}

function openAccount() {
  if (!accessToken && COGNITO_DOMAIN && COGNITO_CLIENT_ID) {
    cognitoLogin();
    return;
  }
  document.getElementById('storefront').classList.add('hidden');
  document.getElementById('accountView').classList.remove('hidden');
  document.getElementById('accountTitle').textContent = localStorage.getItem('technodev_username') ? `Welcome, ${localStorage.getItem('technodev_username')}.` : 'Your account.';
  loadOrders();
  loadUsers();
  if (WS_URL && !ws) connectWs();
  window.scrollTo(0, 0);
}

function showStore() {
  document.getElementById('authGate').classList.add('hidden');
  document.getElementById('accountView').classList.add('hidden');
  document.getElementById('storefront').classList.remove('hidden');
  window.scrollTo(0, 0);
}

async function loadUsers() {
  const data = await apiCall('/users');
  if (!data) return;
  cachedUsers = data.users || data || [];
  const el = document.getElementById('usersContent');
  if (el) el.innerHTML = '';
}

async function loadOrders() {
  const data = await apiCall('/orders');
  const el = document.getElementById('ordersContent');
  if (!data) {
    if (el) el.innerHTML = '<p>Could not load orders. Check your API connection.</p>';
    return;
  }
  cachedOrders = data.orders || data || [];
  if (!el) return;
  if (!cachedOrders.length) {
    el.innerHTML = '<p>No orders yet. Your next great find is waiting.</p>';
    return;
  }
  el.innerHTML = `
    <div class="eyebrow" style="margin-top:38px">Order history</div>
    <table class="data-table">
      <thead>
        <tr><th>Order</th><th>Item</th><th>Qty</th><th>Total</th><th>Status</th><th></th></tr>
      </thead>
      <tbody>
        ${cachedOrders.map(o => `
          <tr>
            <td>${escapeHtml(String(o.id).slice(0, 8))}</td>
            <td>${escapeHtml(o.product_name || o.product_id || '—')}</td>
            <td>${escapeHtml(o.quantity)}</td>
            <td>${money(o.total_price)}</td>
            <td><span class="status">${escapeHtml(o.status)}</span></td>
            <td><button class="filter" onclick="openStatusModal('${String(o.id).replace(/'/g, '')}','${String(o.status).replace(/'/g, '')}')">UPDATE</button></td>
          </tr>
        `).join('')}
      </tbody>
    </table>
  `;
}

function openUserModal() {
  document.getElementById('editUserId').value = '';
  document.getElementById('userModalTitle').textContent = 'Customer details';
  ['userUsername', 'userEmail', 'userFullName', 'userPhone', 'userAddress'].forEach(id => document.getElementById(id).value = '');
  document.getElementById('userModal').classList.remove('hidden');
}

function closeModal(type) {
  document.getElementById(type + 'Modal').classList.add('hidden');
}

async function saveUser() {
  const id = document.getElementById('editUserId').value;
  const body = {
    username: document.getElementById('userUsername').value.trim(),
    email: document.getElementById('userEmail').value.trim(),
    full_name: document.getElementById('userFullName').value.trim(),
    phone: document.getElementById('userPhone').value.trim() || null,
    address: document.getElementById('userAddress').value.trim() || null
  };
  if (!body.username || !body.email || !body.full_name) {
    toast('Username, email and full name are required.', 'error');
    return;
  }
  const result = await apiCall(id ? `/users/${id}` : '/users', id ? 'PUT' : 'POST', body);
  if (result) {
    closeModal('user');
    toast('Customer profile saved.', 'success');
    loadUsers();
  }
}

function updateOrderTotal() {
  const s = document.getElementById('orderProduct');
  const o = s.options[s.selectedIndex];
  document.getElementById('orderTotal').value = money(Number(o?.dataset.price || 0) * Number(document.getElementById('orderQuantity').value || 0));
}

async function saveOrder() {
  const body = {
    user_id: document.getElementById('orderUser').value,
    product_id: document.getElementById('orderProduct').value,
    quantity: Number(document.getElementById('orderQuantity').value),
    shipping_address: document.getElementById('orderAddress').value.trim() || null,
    notes: document.getElementById('orderNotes').value.trim() || null
  };
  if (!body.user_id || !body.product_id || body.quantity < 1) {
    toast('Complete the required checkout fields.', 'error');
    return;
  }
  const result = await apiCall('/orders', 'POST', body);
  if (result) {
    closeModal('order');
    cart = [];
    updateCart();
    toast('Order placed. Thank you.', 'success');
    loadOrders();
    loadProducts();
    openAccount();
  }
}

function openStatusModal(id, status) {
  document.getElementById('statusOrderId').value = id;
  document.getElementById('statusSelect').value = status;
  document.getElementById('statusModal').classList.remove('hidden');
}

async function updateOrderStatus() {
  const result = await apiCall(`/orders/${document.getElementById('statusOrderId').value}`, 'PUT', { status: document.getElementById('statusSelect').value });
  if (result) {
    closeModal('status');
    toast('Order status updated.', 'success');
    loadOrders();
  }
}

// WebSocket Management
function toggleWs() {
  if (ws && ws.readyState === WebSocket.OPEN) {
    disconnectWs();
    return;
  }
  WS_URL = document.getElementById('wsUrl')?.value.trim() || WS_URL;
  if (!WS_URL) {
    openSettings();
    toast('Add a WebSocket endpoint first.', 'error');
    return;
  }
  localStorage.setItem('technodev_ws_url', WS_URL);
  connectWs();
}

function connectWs() {
  if (!WS_URL) return;
  if (ws && ws.readyState === WebSocket.OPEN) ws.close();
  const username = localStorage.getItem('technodev_username') || 'guest';
  try {
    ws = new WebSocket(WS_URL + '?username=' + encodeURIComponent(username) + (accessToken ? '&token=' + encodeURIComponent(accessToken) : ''));
  } catch (e) {
    toast('Invalid WebSocket URL.', 'error');
    return;
  }
  ws.onopen = () => {
    document.getElementById('wsStatus').textContent = 'Connected · ' + username;
    document.getElementById('wsToggleBtn').textContent = 'DISCONNECT';
    appendRtItem('system', 'Connected as ' + username);
    toast('Live connection established.', 'success');
  };
  ws.onmessage = e => {
    try {
      handleWsMessage(JSON.parse(e.data));
    } catch (_) {
      appendRtItem('raw', e.data);
    }
  };
  ws.onclose = () => {
    document.getElementById('wsStatus').textContent = 'Disconnected';
    document.getElementById('wsToggleBtn').textContent = 'CONNECT LIVE';
    appendRtItem('system', 'Connection closed');
    if (WS_URL) {
      clearTimeout(wsReconnectTimer);
      wsReconnectTimer = setTimeout(connectWs, 5000);
    }
  };
  ws.onerror = () => appendRtItem('error', 'WebSocket error');
}

function disconnectWs() {
  clearTimeout(wsReconnectTimer);
  WS_URL = '';
  localStorage.setItem('technodev_ws_url', '');
  if (ws) {
    ws.onclose = null;
    ws.close();
    ws = null;
  }
  document.getElementById('wsStatus').textContent = 'Disconnected';
  document.getElementById('wsToggleBtn').textContent = 'CONNECT LIVE';
}

function wsSend(data) {
  if (!ws || ws.readyState !== WebSocket.OPEN) {
    toast('WebSocket is not connected.', 'error');
    return false;
  }
  ws.send(JSON.stringify(data));
  return true;
}

function wsSendPing() {
  wsSend({ action: 'ping' });
}

function wsGetConnections() {
  wsSend({ action: 'get_connections' });
}

function handleWsMessage(data) {
  const action = data.action || 'unknown';
  appendRtItem(action, JSON.stringify(data));
  if (action === 'order_status_changed') {
    toast(`Order ${String(data.order_id).slice(0, 8)} · ${data.new_status}`);
    loadOrders();
  } else if (action === 'notification') {
    toast(data.message || 'New notification');
  } else if (action === 'pong') {
    toast('Pong received.', 'success');
  } else if (action === 'error') {
    toast(data.message || 'WebSocket error', 'error');
  }
}

function appendRtItem(type, message) {
  const feed = document.getElementById('rtFeed');
  if (!feed) return;
  if (feed.textContent.includes('Waiting for events')) feed.textContent = '';
  const row = document.createElement('div');
  row.style.cssText = 'padding:7px 0;border-bottom:1px solid #ffffff18';
  row.textContent = `${new Date().toLocaleTimeString()} [${type}] ${message}`;
  feed.prepend(row);
  while (feed.children.length > 150) feed.lastChild.remove();
}