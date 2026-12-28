import mark from "../assets/mark.svg";

/** The brand story. It's plain text on purpose: edit the sentences here to change the page. */
export default function About() {
  return (
    <main className="about">
      <img className="about__mark" src={mark} alt="" width="120" height="120" />
      <h1 className="about__title">About ASTROVA</h1>
      <p>
        ASTROVA is the artistic expression of near-death experiences (NDEs) and the ideas surrounding them. What began as
        a fascination with these experiences grew into something more, a way to explore consciousness, the soul,
        existence, and what may lie beyond what we know.
      </p>
      <p>
        The artwork behind ASTROVA is shaped by these experiences and the different perspectives they bring to our
        understanding of reality. Through art and fashion, the goal is to bring these ideas to life and give people
        something they can see, feel, and interpret in their own way.
      </p>
      <p className="about__wish">We hope every day you're able to feel GOD's LOVE and see what we see.</p>
      <p className="about__tagline">See beyond reality.</p>
    </main>
  );
}
