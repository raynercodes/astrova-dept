import { type FormEvent, useEffect, useState } from "react";
import { currentAccount, enter, logOut } from "../api/account";

const MIN_PASSWORD = 8; // the server enforces the same number

type Mode = "login" | "signup";

/** Sign up, log in, or (once you're in) see who you are and log out. */
export default function Account() {
  const [email, setEmail] = useState<string | null | undefined>(undefined); // undefined = still checking
  const [mode, setMode] = useState<Mode>("signup");
  const [form, setForm] = useState({ email: "", password: "" });
  const [show, setShow] = useState(false);
  const [busy, setBusy] = useState(false);
  const [error, setError] = useState("");

  useEffect(() => {
    currentAccount().then(setEmail).catch(() => setEmail(null)); // show the form; sending it reports problems
  }, []);

  const choose = (next: Mode) => {
    setMode(next);
    setError("");
    setShow(false);
    setForm((current) => ({ ...current, password: "" }));
  };

  async function submit(event: FormEvent) {
    event.preventDefault();
    setError("");
    if (mode === "signup" && form.password.length < MIN_PASSWORD) {
      setError(`Use at least ${MIN_PASSWORD} characters.`);
      return;
    }
    setBusy(true);
    try {
      setEmail(await enter(mode, form.email.trim(), form.password));
      setForm({ email: "", password: "" });
    } catch (problem) {
      setError((problem as Error).message);
    } finally {
      setBusy(false);
    }
  }

  async function leave() {
    setError("");
    try {
      await logOut();
      setEmail(null);
    } catch {
      setError("We couldn't log you out. Please try again.");
    }
  }

  if (email === undefined) return <main className="account" aria-busy="true" />;

  if (email) {
    return (
      <main className="account">
        <h1 className="account__title">Your Account</h1>
        <p>You're logged in as</p>
        <p className="account__email">{email}</p>
        <a className="account__button" href="/orders">My Orders</a>
        <a className="account__button account__button--light" href="/shop">Shop Now</a>
        <button type="button" className="account__plain" onClick={leave}>Log Out</button>
        <p className="account__error" role="alert">{error}</p>
      </main>
    );
  }

  return (
    <main className="account">
      <h1 className="account__title">{mode === "login" ? "Log In" : "Sign Up"}</h1>
      <div className="account__tabs" role="group" aria-label="Choose log in or sign up">
        <button type="button" aria-pressed={mode === "login"} onClick={() => choose("login")}>Log In</button>
        <button type="button" aria-pressed={mode === "signup"} onClick={() => choose("signup")}>Sign Up</button>
      </div>

      <form className="account__form" onSubmit={submit}>
        <label htmlFor="account-email">Email</label>
        <input id="account-email" type="email" required autoComplete="email" value={form.email}
          onChange={(e) => setForm({ ...form, email: e.target.value })} />

        <label htmlFor="account-password">Password</label>
        <div className="account__secret">
          <input id="account-password" type={show ? "text" : "password"} required maxLength={128}
            autoComplete={mode === "login" ? "current-password" : "new-password"} value={form.password}
            aria-describedby={mode === "signup" ? "account-hint" : undefined}
            onChange={(e) => setForm({ ...form, password: e.target.value })} />
          <button type="button" aria-pressed={show} onClick={() => setShow(!show)}>{show ? "Hide" : "Show"}</button>
        </div>
        {mode === "signup" && (
          <p id="account-hint" className="account__hint">At least {MIN_PASSWORD} characters.</p>
        )}

        <button type="submit" className="account__button" disabled={busy}>
          {busy ? "One moment..." : mode === "login" ? "Log In" : "Create Account"}
        </button>
        <p className="account__error" role="alert">{error}</p>
      </form>
    </main>
  );
}
