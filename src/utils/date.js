export const shortDate = (d) =>
  new Date(d).toLocaleDateString('en-CA', { month: 'short', day: 'numeric' });

export const shortTime = (d) =>
  new Date(d).toLocaleTimeString('en-CA', { hour: 'numeric', minute: '2-digit' });

export const longDate = (d) =>
  new Date(d).toLocaleDateString('en-CA', { weekday: 'long', month: 'long', day: 'numeric' });

// The day and the minute on the reader's own clock, as the date inputs and the storage keys write them.
// toISOString() is UTC: west of Greenwich it turns an evening into tomorrow.
const two = (n) => String(n).padStart(2, '0');
export const dayKey = (d = new Date()) => `${d.getFullYear()}-${two(d.getMonth() + 1)}-${two(d.getDate())}`;
export const minuteKey = (d = new Date()) => `${dayKey(d)}T${two(d.getHours())}:${two(d.getMinutes())}`;
