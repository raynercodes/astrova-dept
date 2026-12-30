import { type FormEvent, useEffect, useState } from "react";
import { type AccountInfo, currentAccount, enter, logOut, saveProfile, TooYoungError } from "../api/account";

const MIN_PASSWORD = 8; // the server enforces the same number

type Mode = "login" | "signup";

/** Sign up, log in, or (once you're in) see who you are and log out. */
export default function Account() {
  const [account, setAccount] = useState<AccountInfo | null | undefined>(undefined); // undefined = still checking
  const [about, setAbout] = useState({ name: "", birthday: "" });
  const [mode, setMode] = useState<Mode>("signup");
  const [form, setForm] = useState({ email: "", password: "" });
  const [show, setShow] = useState(false);
  const [busy, setBusy] = useState(false);
  const [error, setError] = useState("");

  useEffect(() => {
    currentAccount().then(setAccount).catch(() => setAccount(null)); // show the form; sending it reports problems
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
      setAccount(await enter(mode, form.email.trim(), form.password));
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
      setAccount(null);
    } catch {
      setError("We couldn't log you out. Please try again.");
    }
  }

  async function submitAbout(event: FormEvent) {
    event.preventDefault();
    setError("");
    setBusy(true);
    try {
      setAccount(await saveProfile(about.name.trim(), about.birthday));
    } catch (problem) {
      if (problem instanceof TooYoungError) setAccount(null); // the account no longer exists
      setError((problem as Error).message);
    } finally {
      setBusy(false);
    }
  }

  if (account === undefined) return <main className="account" aria-busy="true" />;

  if (account && !account.name) {
    return (
      <main className="account">
        <h1 className="account__title">About You</h1>
        <p>One last step. Tell us your name and birthday.</p>
        <form className="account__form" onSubmit={submitAbout}>
          <label htmlFor="account-name">Name</label>
          <input id="account-name" type="text" required maxLength={80} autoComplete="name" value={about.name}
            onChange={(e) => setAbout({ ...about, name: e.target.value })} />

          <label htmlFor="account-birthday">Birthday</label>
          {/* Starts empty and doesn't say what age passes, so there's nothing to aim for */}
          <input id="account-birthday" type="date" required min="1900-01-01" autoComplete="bday" value={about.birthday}
            onChange={(e) => setAbout({ ...about, birthday: e.target.value })} />
          <p className="account__hint">
            We use your birthday to check your age and for birthday discounts. See our <a href="/privacy">Privacy Policy</a>.
          </p>

          <button type="submit" className="account__button" disabled={busy}>
            {busy ? "One moment..." : "Save"}
          </button>
          <p className="account__error" role="alert">{error}</p>
        </form>
        <button type="button" className="account__plain" onClick={leave}>Log Out</button>
      </main>
    );
  }

  if (account) {
    return (
      <main className="account">
        <h1 className="account__title">Your Account</h1>
        <p>Hi {account.name}, you're logged in as</p>
        <p className="account__email">{account.email}</p>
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

        {mode === "signup" && (
          <p className="account__hint">
            By creating an account you agree to our <a href="/terms">Terms of Use</a> and{" "}
            <a href="/privacy">Privacy Policy</a>.
          </p>
        )}

        <button type="submit" className="account__button" disabled={busy}>
          {busy ? "One moment..." : mode === "login" ? "Log In" : "Create Account"}
        </button>
        <p className="account__error" role="alert">{error}</p>
      </form>
    </main>
  );
}
