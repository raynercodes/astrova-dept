/** Contact page: one button that opens the visitor's mail app, with the address written under it. */
const SUPPORT_EMAIL = "support@astrovadept.com";

export default function Contact() {
  return (
    <main className="contact">
      <h1 className="contact__title">Contact Us</h1>
      <p>Questions about an order, a return, or sizing? Send us an email.</p>
      <a className="contact__cta" href={`mailto:${SUPPORT_EMAIL}`}>
        Email Us
      </a>
      {/* Written out too, for anyone whose browser has no mail app set up */}
      <p className="contact__address">{SUPPORT_EMAIL}</p>
    </main>
  );
}
