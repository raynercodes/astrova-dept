import { useEffect, useState, type FormEvent } from "react";
import { fetchEmailList, removeSubscriber, sendTest, sendToEveryone, type EmailList as List } from "../api/admin-email";

interface Props {
  password: string;
  version: number; // changes when the admin presses Refresh
}

/** Who has signed up, and a box to write to all of them from hello@astrovadept.com. */
export default function EmailList({ password, version }: Props) {
  const [list, setList] = useState<List | null>(null);
  const [subject, setSubject] = useState("");
  const [body, setBody] = useState("");
  const [testTo, setTestTo] = useState("");
  const [status, setStatus] = useState("");
  const [error, setError] = useState("");
  const [busy, setBusy] = useState(false);

  async function run(work: () => Promise<string>) {
    setBusy(true);
    setStatus("");
    setError("");
    try {
      setStatus(await work());
    } catch (e) {
      setError(e instanceof Error ? e.message : "Something went wrong.");
    } finally {
      setBusy(false);
    }
  }

  const reload = async () => setList(await fetchEmailList(password));

  useEffect(() => {
    reload().catch((e: Error) => setError(e.message));
  }, [password, version]);

  const count = list?.emails.length ?? 0;
  const written = subject.trim() !== "" && body.trim() !== "";
  const outcome = (live: boolean) => (live ? "" : " (test mode: saved in backend/outbox, not sent)");

  function send(event: FormEvent<HTMLFormElement>) {
    event.preventDefault();
    if (!window.confirm(`Send "${subject.trim()}" to ${count} ${count === 1 ? "person" : "people"}? This can't be undone.`)) return;
    void run(async () => {
      try {
        const done = await sendToEveryone(password, { subject, body }, count);
        setSubject(""); // cleared, so a second click can't send it twice
        setBody("");
        const failed = done.failed ? ` ${done.failed} failed.` : "";
        return `Sent to ${done.sent}.${failed}${outcome(done.live)}`;
      } finally {
        await reload();
      }
    });
  }

  function test() {
    void run(async () => {
      const done = await sendTest(password, { subject, body }, testTo);
      return `Test sent to ${testTo}.${outcome(done.live)}`;
    });
  }

  function remove(email: string) {
    if (!window.confirm(`Remove ${email} from the list?`)) return;
    void run(async () => {
      await removeSubscriber(password, email);
      await reload();
      return "Removed.";
    });
  }

  return (
    <section className="admin__section">
      <h2 className="admin__heading">Email List</h2>
      <div className="admin__body">
        {list && !list.live && (
          <p className="admin__note">Test mode: emails are saved to the backend/outbox folder. Nothing is really sent.</p>
        )}

        <form className="compose" onSubmit={send}>
          <p className="compose__from">From: ASTROVA DEPT. &lt;hello@astrovadept.com&gt;</p>
          <label>Subject<input value={subject} maxLength={150} required onChange={(e) => setSubject(e.target.value)} /></label>
          <label>Message<textarea value={body} rows={9} maxLength={20000} required onChange={(e) => setBody(e.target.value)} /></label>
          <p className="admin__note">Your mailing address and an unsubscribe link are added to the bottom.</p>
          <div className="compose__test">
            <label>Send a test to<input type="email" value={testTo} onChange={(e) => setTestTo(e.target.value)} /></label>
            <button type="button" disabled={busy || !written || !testTo.includes("@")} onClick={test}>Send test</button>
          </div>
          <button type="submit" className="compose__send" disabled={busy || !written || count === 0}>
            Send to everyone ({count})
          </button>
          {status && <p role="status">{status}</p>}
          {error && <p role="alert">{error}</p>}
        </form>

        <h3>{count} on the list</h3>
        <ul className="subscribers">
          {list?.emails.map((email) => (
            <li key={email}>
              <span>{email}</span>
              <button type="button" disabled={busy} aria-label={`Remove ${email}`} onClick={() => remove(email)}>Remove</button>
            </li>
          ))}
        </ul>
      </div>
    </section>
  );
}
