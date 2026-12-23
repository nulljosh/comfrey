import { useState } from 'react';
import { dayKey } from '../utils/date';
import { TRACKS, MAX_PLAN } from '../data/maxxing';

const KEY = 'dose:maxxing';
const OLD_KEY = 'dose:facemaxxing:checked'; // ticks from the Facemaxxing page: { day: { id: true } }
const parse = (k) => { try { return JSON.parse(localStorage.getItem(k)) || null; } catch { return null; } };

export function loadMaxxing() {
  const saved = parse(KEY);
  const plan = {};
  for (const t of Object.keys(TRACKS)) {
    const known = new Set(TRACKS[t].habits.map((h) => h.id));
    const mine = saved?.plan?.[t];
    plan[t] = Array.isArray(mine) ? mine.filter((id) => known.has(id)).slice(0, MAX_PLAN) : TRACKS[t].starter;
  }
  return { plan, done: saved?.done || parse(OLD_KEY) || {} };
}

export const lastDays = (n, from = new Date()) =>
  Array.from({ length: n }, (_, i) => new Date(from.getFullYear(), from.getMonth(), from.getDate() - (n - 1 - i)));

export function useMaxxing(track) {
  const [state, setState] = useState(loadMaxxing);
  const save = (next) => { localStorage.setItem(KEY, JSON.stringify(next)); setState(next); };
  const today = dayKey();
  const ids = new Set(TRACKS[track].habits.map((h) => h.id));
  const plan = state.plan[track];
  const isDone = (id, day = today) => !!state.done[day]?.[id];

  return {
    plan,
    full: plan.length >= MAX_PLAN,
    isDone,
    doneToday: plan.filter((id) => isDone(id)).length,
    // A day counts once anything in this track was ticked. No streaks: a missed day is just a missed day.
    week: lastDays(7).map((date) => ({ date, on: Object.entries(state.done[dayKey(date)] || {}).some(([id, v]) => v && ids.has(id)) })),
    toggle: (id) => save({ ...state, done: { ...state.done, [today]: { ...state.done[today], [id]: !isDone(id) } } }),
    add: (id) => plan.length < MAX_PLAN && !plan.includes(id) && save({ ...state, plan: { ...state.plan, [track]: [...plan, id] } }),
    remove: (id) => save({ ...state, plan: { ...state.plan, [track]: plan.filter((x) => x !== id) } }),
  };
}
