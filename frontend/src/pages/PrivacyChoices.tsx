import { type FormEvent, useEffect, useState } from "react";
import { deleteAccount, fetchMyData, type MyData, stopEmails, TooYoungError, updateDetails } from "../api/account";

export default function PrivacyChoices() {
  // undefined = loading, null = not logged in
  const [data, setData] = useState<MyData | null | undefined>(undefined);
  const [form, setForm] = useState({ name: "", birthday: "" });
  const [confirming, setConfirming] = useState(false);
  const [password, setPassword] = useState("");
  const [busy, setBusy] = useState(false);
  const [notice, setNotice] = useState("");
  const [error, setError] = useState("");

  const show = (found: MyData | null) => {
    setData(found);
    if (found) setForm({ name: found.name ?? "", birthday: found.birthday ?? "" });
  };

  useEffect(() => {
    fetchMyData().then(show).catch((problem: Error) => setError(problem.message));
  }, []);

  /** Runs one action at a time and puts the outcome on the page. */
  async function run(action: () => Promise<string>) {
    setError("");
    setNotice("");
    setBusy(true);
    try {
      setNotice(await action());
    } catch (problem) {
      if (problem instanceof TooYoungError) setData(null); // the account no longer exists
      setError((problem as Error).message);
    } finally {
      setBusy(false);
    }
  }

  const save = (event: FormEvent) => {
    event.preventDefault();
    run(async () => {
      show(await updateDetails(form.name.trim(), form.birthday));
      return "Saved.";
    });
  };

  const stop = () =>
    run(async () => {
      await stopEmails();
      return "You won't get emails from our list.";
    });

  const remove = (event: FormEvent) => {
    event.preventDefault();
    run(async () => {
      await deleteAccount(password);
      setData(null);
      return "Your account has been deleted.";
    });
  };

  return (
    <main className="account choices">
      <h1 className="account__title">Your Privacy Choices</h1>
      <p>We don't sell or share your personal information. Here you can see, change or delete it.</p>
      <p className="choices__notice" role="status">{notice}</p>
      <p className="account__error" role="alert">{error}</p>

      {data === null && (
        <>
          <p>Log in to manage your information.</p>
          <a className="account__button" href="/signup">Log In or Sign Up</a>
          <p className="account__hint">To stop our emails, use the unsubscribe link in any of them.</p>
        </>
      )}

      {data && (
        <>
          <section>
            <h2>Your Information</h2>
            <form className="account__form" onSubmit={save}>
              <label htmlFor="choice-email">Email</label>
              <input id="choice-email" type="email" value={data.email} readOnly />
              <label htmlFor="choice-name">Name</label>
              <input id="choice-name" type="text" required maxLength={80} value={form.name}
                onChange={(e) => setForm({ ...form, name: e.target.value })} />
              <label htmlFor="choice-birthday">Birthday</label>
              <input id="choice-birthday" type="date" required min="1900-01-01" value={form.birthday}
                disabled={!data.can_change_birthday} onChange={(e) => setForm({ ...form, birthday: e.target.value })} />
              <p className="account__hint">
                {data.can_change_birthday ? "You can change your birthday once." : "Your birthday has been changed once."}
              </p>
              <button type="submit" className="account__button" disabled={busy}>Save Changes</button>
            </form>
            <a className="account__plain" href="/orders">See My Orders</a>
          </section>

          <section>
            <h2>Emails</h2>
            <p>Stop news, discount and update emails to {data.email}.</p>
            <button type="button" className="account__button account__button--light" disabled={busy} onClick={stop}>
              Stop Emails
            </button>
          </section>

          <section>
            <h2>Delete Account</h2>
            <p>Removes your account, order history and email list entry. This can't be undone.</p>
            {confirming ? (
              <form className="account__form" onSubmit={remove}>
                <label htmlFor="choice-password">Enter your password to confirm</label>
                <input id="choice-password" type="password" required maxLength={128} autoComplete="current-password"
                  value={password} onChange={(e) => setPassword(e.target.value)} />
                <button type="submit" className="account__button" disabled={busy}>Yes, Delete It</button>
                <button type="button" className="account__plain" onClick={() => setConfirming(false)}>
                  Keep My Account
                </button>
              </form>
            ) : (
              <button type="button" className="account__button account__button--light" onClick={() => setConfirming(true)}>
                Delete My Account
              </button>
            )}
          </section>
        </>
      )}
    </main>
  );
}
