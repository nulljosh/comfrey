import { Link, useLocation } from 'react-router-dom';

const icon = d => (
  <svg width="22" height="22" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="1.8" strokeLinecap="round" strokeLinejoin="round">{d}</svg>
);
const links = [
  { to: '/', label: 'Today', icon: icon(<><circle cx="12" cy="12" r="9"/><path d="M8 12.2l2.8 2.8L16 9.5"/></>) },
  { to: '/body', label: 'Body', icon: icon(<><circle cx="12" cy="4.5" r="2.5"/><path d="M5 9.5c4.7 1.2 9.3 1.2 14 0M9 10.3V21M15 10.3V21M9 15h6"/></>) },
  { to: '/browse', label: 'More', icon: icon(<><rect x="3" y="3" width="7" height="7" rx="1.5"/><rect x="14" y="3" width="7" height="7" rx="1.5"/><rect x="3" y="14" width="7" height="7" rx="1.5"/><rect x="14" y="14" width="7" height="7" rx="1.5"/></>) },
];

// Inner pages light up the tab they live under.
const BODY = ['/body', '/bodywork', '/feet', '/hands', '/abdomen', '/meridians', '/symptom-finder', '/sessions'];
const TODAY = ['/', '/looksmaxxing', '/lifemaxxing', '/face-scan'];
const tabFor = (path) => (TODAY.includes(path) ? '/' : BODY.includes(path) ? '/body' : '/browse');

export default function Nav() {
  const tab = tabFor(useLocation().pathname);
  return (
    <nav className="nav" aria-label="Main">
      {['nav-mobile', 'nav-desktop'].map(cls => (
        <div key={cls} className={cls}>
          {links.map(link => (
            <Link key={link.to} to={link.to} aria-current={tab === link.to ? 'page' : undefined} className={`nav-link${tab === link.to ? ' active' : ''}`}>
              {link.icon}
              <span className="nav-label">{link.label}</span>
              <span className="nav-dot" />
            </Link>
          ))}
        </div>
      ))}
    </nav>
  );
}
