import { useState } from 'react';

export const VERSION = '3.1.0';
export const KEY = 'dose_whats_new_seen';

export default function WhatsNew() {
  const [open, setOpen] = useState(() => localStorage.getItem(KEY) !== VERSION);
  const dismiss = () => { localStorage.setItem(KEY, VERSION); setOpen(false); };
  if (!open) return null;
  return (
    <div className="modal-overlay" onClick={dismiss}>
      <div className="modal-content" onClick={e => e.stopPropagation()} style={{ maxWidth: 380 }}>
        <h2 style={{ marginBottom: 12 }}>What's New in v{VERSION}</h2>
        <ul style={{ paddingLeft: 18, lineHeight: 1.7, marginBottom: 20 }}>
          <li>Face scan: five seconds, then what to work on. It stays on your device</li>
          <li>Machaon is now Comfrey. Your account and data are the same</li>
          <li>Looksmaxxing and Lifemaxxing: pick up to five habits in each</li>
          <li>New foot and hand maps</li>
          <li>Medications, labs and vitals moved to More</li>
        </ul>
        <button className="btn-primary" onClick={dismiss} style={{ width: '100%' }}>Got it</button>
      </div>
    </div>
  );
}
