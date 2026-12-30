/** Privacy policy. Every line should match what the site really does: update both together. */
import PolicyPage, { Email, type Section } from "./PolicyPage";

const SECTIONS: Section[] = [
  {
    heading: "What We Collect",
    body: (
      <ul>
        <li>Your email address and password when you create an account. We store the password only in scrambled form</li>
        <li>Your name and birthday</li>
        <li>The orders you place while logged in: items, total, date and order number</li>
        <li>Your email address if you join our email list</li>
        <li>Anything you send us when you contact support</li>
      </ul>
    ),
  },
  {
    heading: "Payments",
    body: (
      <p>
        Payments are handled by Stripe on Stripe's own page. We never receive or store your full card number. Stripe
        collects your payment and contact details under its own privacy policy.
      </p>
    ),
  },
  {
    heading: "How We Use It",
    body: (
      <>
        <p>To run your account, show your orders, answer your questions and, if you joined the list, send you news.</p>
        <p>
          We use your birthday to check your age and to offer you birthday discounts. It is never shown publicly. Every email from our list has an
          unsubscribe link.
        </p>
      </>
    ),
  },
  {
    heading: "Cookies and Browser Storage",
    body: (
      <ul>
        <li>A cookie that keeps you logged in for up to 30 days</li>
        <li>A cookie that lasts 24 hours if we could not create an account because of age</li>
        <li>Your shopping bag and animation setting, saved in your own browser</li>
        <li>We do not use advertising or tracking cookies</li>
      </ul>
    ),
  },
  {
    heading: "Sharing",
    body: (
      <p>
        We do not sell your personal information. We share it only with the services that help us run the store, such as
        payment, hosting and email providers, or when the law requires it.
      </p>
    ),
  },
  {
    heading: "Your Choices",
    body: (
      <>
        <p>
          Go to <a href="/privacy-choices">Your Privacy Choices</a> to see, change or delete your information and to stop
          our emails.
        </p>
        <p>
          We keep your information while your account is open. Deleting your account removes your account details, order
          history and email list entry. Stripe keeps its own payment records, and we may keep records the law requires.
        </p>
      </>
    ),
  },
  {
    heading: "Security",
    body: <p>We take reasonable steps to protect your information, but no website can promise perfect security.</p>,
  },
  {
    heading: "Children",
    body: (
      <>
        <p>
          Accounts are not for children under 13, and we do not knowingly keep their information. If a birthday shows
          that someone is under 13, we delete the account.
        </p>
        <p>
          If you are a parent or guardian and think your child gave us information, email <Email />.
        </p>
      </>
    ),
  },
  {
    heading: "Changes and Contact",
    body: (
      <p>
        If this policy changes, we will update the date at the top. Questions? Email <Email />.
      </p>
    ),
  },
];

export default function Privacy() {
  return (
    <PolicyPage
      title="Privacy Policy"
      updated="December 29, 2026"
      lead="What ASTROVA DEPT. collects, why, and the choices you have."
      sections={SECTIONS}
    />
  );
}
