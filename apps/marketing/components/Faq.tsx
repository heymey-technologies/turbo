"use client";

import React from "react";
import { FAQS as faqs } from "../lib/faqs";



export default function Faq() {
  return (
    <section className="c-faq" id="faq" data-faq="">
      <div className="c-faq__trail" data-trail=""></div>

      <div className="c-faq__content">
        <h2 className="c-faq__title">FAQs</h2>
        <div className="c-faq__list">
          {faqs.map((faq, idx) => (
            <div className="c-accordion" key={idx}>
              <details>
                <summary>{faq.q}</summary>
              </details>
              <div>
                <div>
                  <p>{faq.a}</p>
                </div>
              </div>
            </div>
          ))}
        </div>
      </div>
    </section>
  );
}
