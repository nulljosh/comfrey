import { describe, it, expect, vi, beforeEach, afterEach } from 'vitest';
import { render, screen, fireEvent, waitFor } from '@testing-library/react';
import { MemoryRouter } from 'react-router-dom';
import Profile from '../pages/Profile';

// The web half of buying Pro. The shared API is a stand-in here, so no card and no Stripe are involved.
const auth = vi.hoisted(() => ({ user: { id: 'u1' }, signOut: () => {} }));
vi.mock('../context/AuthContext', () => ({ useAuth: () => auth }));
vi.mock('../lib/spark', () => ({
  spark: { auth: { getSession: async () => ({ data: { session: { access_token: 'token' } } }) } },
}));
vi.mock('../hooks/useProfile', () => ({
  useProfile: () => ({ profile: { substances: [], conditions: [], pendingTests: [], notes: '' }, saveProfile: () => {}, profileLoading: false }),
}));

const FREE = { pro: false, source: null, trial: true };
const PAID = { pro: true, source: 'stripe', trial: false };
const reply = (body, ok = true) => ({ ok, json: async () => body });
const show = () => render(<MemoryRouter><Profile /></MemoryRouter>);
const posts = () => fetch.mock.calls.filter(([, opts]) => opts.method === 'POST');

beforeEach(() => {
  window.history.replaceState(null, '', '/');
  vi.stubGlobal('fetch', vi.fn());
});
afterEach(() => {
  vi.unstubAllGlobals();
  window.history.replaceState(null, '', '/');
});

describe('Buying Pro on the web', () => {
  it('goes from the plan button to checkout and back to Pro', async () => {
    fetch.mockImplementation(async (url, { method }) => reply(method === 'POST' ? { url: '#/profile?pro=done' } : FREE));
    const { unmount } = show();
    fireEvent.click(await screen.findByText('$14.99 a year'));
    await waitFor(() => expect(window.location.hash).toBe('#/profile?pro=done'));
    const [[url, opts]] = posts();
    expect(url).toMatch(/\/pro\/machaon\/checkout$/);
    expect(opts.headers.Authorization).toBe('Bearer token');
    expect(JSON.parse(opts.body)).toEqual({ plan: 'yearly' });
    unmount();

    // Back from checkout: the first answer is still free, the next one is paid.
    fetch.mockReset();
    fetch.mockResolvedValueOnce(reply(FREE)).mockResolvedValue(reply(PAID));
    show();
    expect(await screen.findByText('You have Comfrey Pro', {}, { timeout: 4000 })).toBeTruthy();
    expect(screen.getByText('Manage plan')).toBeTruthy();
    expect(screen.queryByText('$14.99 a year')).toBeNull();
  });

  it('asks for no free days with ?pay=now', async () => {
    window.history.replaceState(null, '', '/?pay=now');
    fetch.mockImplementation(async (url, { method }) => reply(method === 'POST' ? { url: '#/profile' } : FREE));
    show();
    fireEvent.click(await screen.findByText('$1.99 a month'));
    await waitFor(() => expect(posts()).toHaveLength(1));
    expect(JSON.parse(posts()[0][1].body)).toEqual({ plan: 'monthly', trial: false });
  });

  it('says what went wrong and lets the person try again', async () => {
    fetch.mockImplementation(async (url, { method }) => (method === 'POST' ? reply({ error: 'Card service is down' }, false) : reply(FREE)));
    show();
    fireEvent.click(await screen.findByText('$14.99 a year'));
    expect((await screen.findByRole('alert')).textContent).toBe('Card service is down');
    expect(screen.getByText('$14.99 a year').disabled).toBe(false);
  });
});
