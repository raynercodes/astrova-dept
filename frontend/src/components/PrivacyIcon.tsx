/** California's "privacy choices" icon (check and X), shown next to the link as its rules ask. */
export default function PrivacyIcon() {
  return (
    <svg className="privacy-icon" viewBox="0 0 30 14" aria-hidden="true">
      <rect x="0.6" y="0.6" width="28.8" height="12.8" rx="6.4" fill="#fff" />
      <path d="M16.5 1H23a6 6 0 0 1 0 12h-10z" fill="#06f" />
      <rect x="0.6" y="0.6" width="28.8" height="12.8" rx="6.4" fill="none" stroke="#06f" strokeWidth="1.2" />
      <path d="M5 7.2l2.3 2.4 4-5" fill="none" stroke="#06f" strokeWidth="1.6" />
      <path d="M18.5 4.5l5 5m0-5l-5 5" fill="none" stroke="#fff" strokeWidth="1.5" />
    </svg>
  );
}
