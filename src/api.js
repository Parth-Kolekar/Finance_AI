const BASE_URL = import.meta.env.VITE_BACKEND_URL || 'http://localhost:8000';

async function getJSON(path, opts = {}) {
  const res = await fetch(`${BASE_URL}${path}`, opts);
  if (!res.ok) throw new Error(`${res.status} ${res.statusText}`);
  return res.json();
}

// --- 5-minute cache for GET requests ---
// Page navigations reuse cached data instead of calling the backend again.
// Stored in sessionStorage so it also survives a page reload (cleared when the tab closes).
const CACHE_TTL_MS = 5 * 60 * 1000;
const CACHE_PREFIX = 'financeai_api_cache:';
const inFlight = new Map(); // dedupes identical requests made at the same time

async function getCachedJSON(path) {
  const key = CACHE_PREFIX + path;

  // 1. Return cached data if it is still fresh
  try {
    const stored = sessionStorage.getItem(key);
    if (stored) {
      const { time, data } = JSON.parse(stored);
      if (Date.now() - time < CACHE_TTL_MS) return data;
    }
  } catch { /* ignore broken cache */ }

  // 2. If the same request is already running, wait for it instead of sending another
  if (inFlight.has(path)) return inFlight.get(path);

  // 3. Fetch from backend and cache the result (errors are not cached)
  const request = getJSON(path)
    .then((data) => {
      try {
        sessionStorage.setItem(key, JSON.stringify({ time: Date.now(), data }));
      } catch { /* storage full or unavailable */ }
      return data;
    })
    .finally(() => inFlight.delete(path));

  inFlight.set(path, request);
  return request;
}

export async function fetchNews() {
  return getCachedJSON('/api/news');
}

export async function fetchDashboardOverview() {
  return getCachedJSON('/api/dashboard/overview');
}

export async function fetchMarketTrends() {
  return getCachedJSON('/api/market-trends');
}

export async function fetchWatchlist(tickers) {
  return getJSON('/api/watchlist', {
    method: 'POST',
    headers: { 'Content-Type': 'application/json' },
    body: JSON.stringify({ tickers })
  });
}

export async function askAssistant(query) {
  return getJSON('/api/ask', {
    method: 'POST',
    headers: { 'Content-Type': 'application/json' },
    body: JSON.stringify({ query })
  });
}


export async function fetchCryptoData() {
  return getCachedJSON('/api/crypto');
}


export default { fetchNews, fetchWatchlist, askAssistant, fetchDashboardOverview, fetchMarketTrends };