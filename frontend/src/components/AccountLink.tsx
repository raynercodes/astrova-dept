export default function AccountLink() {
  return (
    <a href="/account" className="account-link" aria-label="Your account">
      {/* Head and shoulders, drawn in the same line weight as the bag */}
      <svg viewBox="0 0 24 24" aria-hidden="true">
        <circle cx="12" cy="8" r="4" />
        <path d="M4 21c0-4.4 3.6-7 8-7s8 2.6 8 7" />
      </svg>
    </a>
  );
}
