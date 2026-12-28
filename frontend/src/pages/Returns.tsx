/** The return and refund policy. The terms live here: edit the sentences to change them. */
const SUPPORT_EMAIL = "support@astrovadept.com";

const Email = () => <a href={`mailto:${SUPPORT_EMAIL}`}>{SUPPORT_EMAIL}</a>;

// The deadlines people look for first. They repeat what the sections below say.
const IN_SHORT = [
  "You have 14 days from delivery to request a return.",
  "You have 7 days from delivery to report a damaged or wrong item.",
  "Approved refunds are issued within 5–10 business days.",
];

export default function Returns() {
  return (
    <main className="policy">
      <h1 className="policy__title">Return &amp; Refund Policy</h1>
      <p className="policy__lead">
        At ASTROVA, we want you to be satisfied with your purchase. If something isn't right, we're here to help.
      </p>

      <ul className="policy__short">
        {IN_SHORT.map((line) => (
          <li key={line}>{line}</li>
        ))}
      </ul>

      <ol className="policy__sections">
        <li>
          <h2>Return Eligibility</h2>
          <p>We accept return requests within <strong>14 days of delivery</strong>. To qualify, items must:</p>
          <ul>
            <li>Be unworn, unwashed, and unused</li>
            <li>Be in their original condition</li>
            <li>Have all original tags and labels attached</li>
            <li>Be free of stains, odors, damage, or signs of wear</li>
          </ul>
          <p>Items that do not meet these requirements may be refused.</p>
        </li>
        <li>
          <h2>Starting a Return</h2>
          <p>Email <Email /> with your order number and the reason for your return.</p>
          <p>
            Please wait for approval before shipping anything back. Unauthorized returns may not be accepted.
          </p>
        </li>
        <li>
          <h2>Refunds</h2>
          <p>
            Once we've received and inspected your return, we'll email you to say whether your refund is approved.
          </p>
          <p>
            Approved refunds are issued to your original payment method within <strong>5–10 business days</strong>.
            Processing times may vary depending on your financial institution.
          </p>
          <p>Original shipping charges are non-refundable unless the return is due to an error on our part.</p>
        </li>
        <li>
          <h2>Damaged or Incorrect Items</h2>
          <p>
            If your order arrives damaged, defective, or incorrect, contact us within <strong>7 days of delivery</strong>.
            Include your order number and clear photographs of the issue. We'll review your request and arrange an
            appropriate replacement or refund.
          </p>
          <p>ASTROVA covers applicable return shipping costs for verified damaged, defective, or incorrectly shipped items.</p>
        </li>
        <li>
          <h2>Exchanges</h2>
          <p>Exchanges are subject to product availability.</p>
          <p>
            Need a different size? Contact us within the <strong>14-day return window</strong>. Items must meet the same
            return eligibility requirements.
          </p>
        </li>
      </ol>

      <section className="policy__contact">
        <h2>Contact Us</h2>
        <p>For questions about returns or refunds:</p>
        <p><Email /></p>
      </section>
    </main>
  );
}
