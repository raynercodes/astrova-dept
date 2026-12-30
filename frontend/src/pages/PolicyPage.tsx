/** Shared layout for the privacy policy and terms: a title, numbered sections and a contact. */
import type { ReactNode } from "react";

export const SUPPORT_EMAIL = "support@astrovadept.com";
export const Email = () => <a href={`mailto:${SUPPORT_EMAIL}`}>{SUPPORT_EMAIL}</a>;

export interface Section {
  heading: string;
  body: ReactNode;
}

interface Props {
  title: string;
  updated: string;
  lead: string;
  sections: Section[];
}

export default function PolicyPage({ title, updated, lead, sections }: Props) {
  return (
    <main className="policy">
      <h1 className="policy__title">{title}</h1>
      <p className="policy__lead">
        {lead}
        <br />
        Last updated {updated}.
      </p>
      <ol className="policy__sections">
        {sections.map(({ heading, body }) => (
          <li key={heading}>
            <h2>{heading}</h2>
            {body}
          </li>
        ))}
      </ol>
    </main>
  );
}
