import { useState, useEffect, useCallback } from 'react';
import { useAuth } from '../context/AuthContext';
import { spark } from '../lib/spark';

// Machaon Pro through the shared API (jaybulb-api, src/pro.js). The server decides from the session, never from us.
const API = import.meta.env.VITE_API_URL || 'https://api.jaybulb.com';

async function call(method, action = '', body) {
  const { data } = await spark.auth.getSession();
  const token = data?.session?.access_token;
  if (!token) throw new Error('Sign in first');
  const res = await fetch(`${API}/pro/machaon${action}`, {
    method,
    headers: { Authorization: `Bearer ${token}`, 'Content-Type': 'application/json' },
    body: body && JSON.stringify(body),
  });
  const out = await res.json().catch(() => ({}));
  if (!res.ok) throw new Error(out.error || 'Something went wrong, try again');
  return out;
}

// ?pay=now skips the free days and charges today: how we check that real payments work.
const payNow = () => new URLSearchParams(window.location.search).get('pay') === 'now';

const wait = ms => new Promise(r => setTimeout(r, ms));

export function usePro() {
  const { user } = useAuth();
  const [status, setStatus] = useState(null); // null until the server answers
  const [busy, setBusy] = useState(false);
  const [error, setError] = useState('');

  useEffect(() => {
    if (!user) return undefined;
    let gone = false;
    (async () => {
      // Back from Stripe: its confirmation can land a few seconds after the person does.
      const tries = window.location.hash.includes('pro=done') ? 8 : 1;
      for (let i = 0; i < tries && !gone; i++) {
        if (i) await wait(1500);
        const s = await call('GET').catch(() => ({ pro: false, source: null, trial: true }));
        if (!gone) setStatus(s);
        if (s.pro) return;
      }
    })();
    return () => { gone = true; };
  }, [user]);

  const open = useCallback(async (action, body) => {
    setBusy(true);
    setError('');
    try {
      window.location.href = (await call('POST', action, body)).url;
    } catch (e) {
      setError(e.message);
      setBusy(false);
    }
  }, []);

  return {
    loading: status === null,
    isPro: Boolean(status?.pro),
    source: status?.source ?? null,
    trial: (status?.trial ?? true) && !payNow(),
    busy,
    error,
    buy: plan => open('/checkout', { plan, ...(payNow() && { trial: false }) }),
    manage: () => open('/portal'),
  };
}
