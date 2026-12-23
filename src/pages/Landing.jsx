import { useState } from 'react';
import HabitCard from '../components/HabitCard';
import BodyMap from '../components/BodyMap';
import ZoneDetail from '../components/ZoneDetail';
import FooterPulse from '../components/FooterPulse';
import { TRACKS } from '../data/maxxing';
import { FOOT } from '../data/bodyShapes';
import { footZones } from '../data/reflexology';
import { SUBSTANCES } from '../data/substances';
import './landing.css';

const APP_STORE = 'https://apps.apple.com/app/id6785764864';
const REPO = 'https://github.com/nulljosh/comfrey';
const SPECS = [
  ['Habits', `${TRACKS.looks.habits.length} for looks, ${TRACKS.life.habits.length} for life`],
  ['Maps', 'Feet, hands, belly and acupuncture points'],
  ['Face scan', 'Five seconds on your own device. Tells you what to work on, never a score'],
  ['Medications', `${SUBSTANCES.length} in the library, with interaction checks`],
  ['Price', 'Free. Pro adds patterns and lab charts'],
  ['Runs on', 'Any browser. iPhone, iPad and Mac from the App Store'],
  ['Source', 'Open, under Apache 2.0'],
];
const LINKS = [
  ['Use it', [['Try it here', '#press'], ['App Store', APP_STORE], ['Specs', '#specs']]],
  ['Project', [['Source', REPO], ['Brand kit', '/brand/'], ['More apps', 'https://jaybulb.com']]],
  ['Help', [['Email', 'mailto:info@jaybulb.com'], ['Privacy', '/privacy'], ['Terms', '/tos']]],
];

// Joshua Tree's page plan: a full-screen scene with the real thing in it, then one headline and one big picture at a time.
// Everything on this page is the app itself. Ticks made here are kept when you sign in on this browser.
export default function Landing({ onGetStarted, toggle }) {
  const [zoneId, setZoneId] = useState('solar-plexus');
  const zone = footZones.find((z) => z.id === zoneId);
  return (
    <div className="lp summary-vars" id="top">
      <header className="lp-bar">
        <a className="lp-logo" href="#top"><img src="/icon.svg" alt="" width="24" height="24" />Comfrey</a>
        <nav aria-label="Main"><a href="#press">Reflexology</a><a href="#looks">Looks</a><a href="#life">Life</a><a href="#specs">Specs</a></nav>
        {toggle}
        <button type="button" className="lp-open" onClick={onGetStarted}>Sign in</button>
      </header>

      <main>
        <section className="lp-hero">
          <div className="lp-scene" aria-hidden="true">{['far', 'mid-hill', 'near', 'front'].map((k) => <i key={k} className={`lp-${k}`} />)}</div>
          <div className="lp-copy">
            <h1>Feel better, <em>bit by bit.</em></h1>
            <p>Small habits for how you look and live, and maps of the points to press when something&rsquo;s sore.</p>
            <div className="lp-cta">
              <button type="button" className="lp-btn" onClick={onGetStarted}>Start free</button>
              <a className="lp-btn lp-ghost" href="#press">Try it here</a>
            </div>
          </div>
          <div className="lp-live"><HabitCard track="looks" /><p>This is the real app. Go ahead, tick one.</p></div>
        </section>

        <section className="lp-sec lp-dark" id="press" data-theme="dark">
          <h2>Press here.</h2>
          <p className="lp-lead">Tap a zone to see where it is and how to press it.</p>
          <div className="lp-press summary">
            <BodyMap shape={FOOT} zones={footZones} selected={zoneId} onSelect={(id) => id && setZoneId(id)} label="Foot, seen from below" />
            <ZoneDetail zone={zone} />
          </div>
          <p className="lp-small">Reflexology is for relaxing. It doesn&rsquo;t diagnose or treat illness.</p>
        </section>

        <section className="lp-sec" id="looks">
          <h2>Looksmaxxing, minus the nonsense.</h2>
          <p className="lp-lead">Nobody rates your face. Every habit says how good the evidence is, and the risky stuff is on a list called Skip these.</p>
          <dl className="lp-skip">{TRACKS.looks.skip.map(([what, why]) => <div key={what}><dt>{what}</dt><dd>{why}</dd></div>)}</dl>
        </section>

        <section className="lp-sec lp-field" id="life">
          <div><h2>Lifemaxxing is mostly small stuff.</h2><p className="lp-lead">Wake up at the same time. Message a friend. Pick up to five, and forget about streaks.</p></div>
          <HabitCard track="life" />
        </section>

        <section className="lp-sec" id="meds">
          <h2>It checks your medications, too.</h2>
          <p className="lp-lead lp-last">Log what you take and look up what mixes badly. It can miss things, so ask a pharmacist before you change anything.</p>
        </section>

        <section className="lp-sec" id="specs">
          <h2>Specs</h2>
          <dl className="lp-specs">{SPECS.map(([k, v]) => <div key={k}><dt>{k}</dt><dd>{v}</dd></div>)}</dl>
          <div className="lp-cta lp-mid"><button type="button" className="lp-btn" onClick={onGetStarted}>Start free</button><a className="lp-btn lp-ghost" href={APP_STORE}>App Store</a></div>
          <p className="lp-small">On the App Store it&rsquo;s still called Machaon. The new look comes to iPhone and Mac next.</p>
        </section>
      </main>

      <footer className="lp-foot">
        <section className="lp-story" aria-label="About Comfrey">
          <img src="/icon.svg" alt="" width="72" height="72" loading="lazy" />
          <div><h2>Named after a weed.</h2><p>Comfrey grows in ditches and gardens. People wrapped it around sprains for centuries and called it knitbone. Please don&rsquo;t eat it, though. It&rsquo;s hard on the liver.</p></div>
        </section>
        <nav className="lp-dir" aria-label="Footer">
          {LINKS.map(([title, links]) => <div key={title}><h3>{title}</h3><ul>{links.map(([name, href]) => <li key={name}><a href={href}>{name}</a></li>)}</ul></div>)}
        </nav>
        <p className="lp-meta"><span>Comfrey{typeof __APP_VERSION__ !== 'undefined' ? ` v${__APP_VERSION__}` : ''} &middot; Apache License 2.0</span> <span>&copy; 2026 Joshua Trommel</span> <span>Made in Vancouver, BC</span></p>
        <FooterPulse />
      </footer>
    </div>
  );
}
