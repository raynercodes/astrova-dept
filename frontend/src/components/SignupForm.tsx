import { useState, type FormEvent } from "react";
import { subscribe } from "../api/subscribe";

// The form is always in exactly one of these states
type Status = "idle" | "sending" | "done" | "error";

export default function SignupForm() {
  const [email, setEmail] = useState("");
  const [website, setWebsite] = useState(""); // honeypot
  const [status, setStatus] = useState<Status>("idle");

  async function handleSubmit(event: FormEvent<HTMLFormElement>) {
    event.preventDefault(); // stop the browser from reloading the page
    setStatus("sending");
    try {
      await subscribe(email, website);
      setStatus("done");
      setEmail("");
    } catch {
      setStatus("error"); // keep what they typed so they can retry
    }
  }

  return (
    <section className="signup" aria-labelledby="signup-title">
      <h2 id="signup-title" className="footer__title">Join the Orbit</h2>
      <p className="footer__muted">Be first to hear about new collections, discounts and updates.</p>

      <form className="signup__form" onSubmit={handleSubmit}>
        <input
          className="signup__input"
          type="email"
          name="email"
          required
          autoComplete="email"
          placeholder="Your email"
          aria-label="Email address"
          value={email}
          onChange={(e) => setEmail(e.target.value)}
        />
        <input
          className="signup__trap"
          type="text"
          name="website"
          tabIndex={-1}
          autoComplete="off"
          aria-hidden="true"
          value={website}
          onChange={(e) => setWebsite(e.target.value)}
        />
        {/* Disabled while sending so a double tap can't submit twice */}
        <button className="signup__button" type="submit" disabled={status === "sending"}>
          {status === "sending" ? "Joining" : "Join"}
        </button>
      </form>

      {/* role="status" makes screen readers announce the result */}
      <p className="signup__status" role="status">
        {status === "done" && "You're in."}
        {status === "error" && "That didn't go through. Please try again."}
      </p>
      <p className="signup__fine">Unsubscribe any time.</p>
    </section>
  );
}
