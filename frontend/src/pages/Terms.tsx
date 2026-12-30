/** Terms of use, including the age rules. */
import PolicyPage, { Email, type Section } from "./PolicyPage";

const SECTIONS: Section[] = [
  {
    heading: "Agreeing to These Terms",
    body: <p>By using this site or creating an account, you agree to these terms. If you do not agree, please do not use it.</p>,
  },
  {
    heading: "Age Requirements",
    body: (
      <ul>
        <li>You must be at least 13 years old to create an account or give us personal information</li>
        <li>If you are under 18, you need a parent or guardian's permission to use this site or buy from it</li>
        <li>A parent or guardian who gives that permission is responsible for the purchase and the account</li>
        <li>We may close or delete any account that does not meet these rules</li>
      </ul>
    ),
  },
  {
    heading: "Birthdays and Birthday Discounts",
    body: (
      <p>
        We use the birthday you give us to check your age and to offer you birthday discounts. Give your real birthday.
        You can correct it once in <a href="/privacy-choices">Your Privacy Choices</a>. Birthday discounts may change or end, have
        no cash value, and are limited to one account per person.
      </p>
    ),
  },
  {
    heading: "Your Account",
    body: (
      <p>
        Give accurate information, keep your password private, and tell us if you think someone else is using your
        account. You are responsible for what happens under it.
      </p>
    ),
  },
  {
    heading: "Orders and Prices",
    body: (
      <p>
        Items are sold while available. We may cancel and refund an order if an item is out of stock, a price or
        description was wrong, or the order looks fraudulent. Payments are processed by Stripe.
      </p>
    ),
  },
  {
    heading: "Returns",
    body: (
      <p>
        Returns and refunds follow our <a href="/returns">Return &amp; Refund Policy</a>.
      </p>
    ),
  },
  {
    heading: "Our Art and Brand",
    body: (
      <p>
        The artwork, designs, logos and content on this site belong to ASTROVA DEPT. Please do not copy, sell or reuse
        them without our written permission.
      </p>
    ),
  },
  {
    heading: "Fair Use of the Site",
    body: <p>Do not try to break, overload or scrape the site, or get into anyone else's account.</p>,
  },
  {
    heading: "Changes and Contact",
    body: (
      <p>
        If these terms change, we will update the date at the top. Questions? Email <Email />.
      </p>
    ),
  },
];

export default function Terms() {
  return (
    <PolicyPage
      title="Terms of Use"
      updated="December 29, 2026"
      lead="The rules for using ASTROVA DEPT."
      sections={SECTIONS}
    />
  );
}
