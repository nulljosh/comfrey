import { useState } from 'react';
import CatIcon from './CatIcon';
import ProCard from './ProCard';
import { usePro } from '../hooks/usePro';
import { VERSION, KEY as SEEN } from './WhatsNew';

const FLAG = 'healstack_onboarded';
const ROWS = [
  ['looks', 'A few small habits', 'Three are picked to start you off. A missed day is just a missed day.'],
  ['body', 'Points to press', 'Tap a zone on the foot or the hand to see where and how.'],
  ['meds', 'What mixes badly', 'Log what you take, and check it before you add something.'],
];

// New here: never welcomed on this browser, and nothing logged yet.
export const isNew = () => ![FLAG, 'dose:log', 'dose:maxxing', 'dose:biometrics'].some((k) => localStorage.getItem(k));

export default function Welcome({ onDone }) {
  const pro = usePro();
  const [offer, setOffer] = useState(false);
  const done = () => { localStorage.setItem(FLAG, '1'); localStorage.setItem(SEEN, VERSION); onDone(); };
  return (
    <div className="welcome summary" role="dialog" aria-modal="true" aria-labelledby="welcome-title">
      <div className="welcome-in">
        <img src="/icon.svg" alt="" width="72" height="72" />
        {offer ? (
          <>
            <h1 id="welcome-title">Want the patterns too?</h1>
            <ProCard pro={pro} />
            <button type="button" className="welcome-free" onClick={done}>Keep it free</button>
          </>
        ) : (
          <>
            <h1 id="welcome-title">Welcome to<br />Comfrey</h1>
            <ul>{ROWS.map(([cat, title, text]) => <li key={cat}><CatIcon cat={cat} size={32} /><div><b>{title}</b><p>{text}</p></div></li>)}</ul>
            <p className="welcome-note">What you log is yours. It syncs to your account, and we never sell it or show you ads.</p>
            <button type="button" className="welcome-go" autoFocus onClick={() => (pro.loading || pro.isPro ? done() : setOffer(true))}>Continue</button>
          </>
        )}
      </div>
    </div>
  );
}
