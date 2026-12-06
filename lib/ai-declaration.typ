// =====================================================================
//  GENERATIVE AI (GenAI) USE DECLARATION  — mandatory UC3M annex
//  ---------------------------------------------------------------------
//  Replica of the official form. The hints (in green) and the Part 2 guide
//  are shown only if show-explanations is true; set it to false for the
//  final, submission-ready version.
//  Note: the official, legally binding version of this form is in Spanish;
//  this is a faithful English rendering for theses written in English.
// =====================================================================

#let ai-selected-bg = rgb("#FFE066")   // selected option
#let ai-fill-bg = rgb("#D7E9FF")       // values you fill in
#let ai-hint-color = rgb("#1A7F5A")    // guidance text

// Highlights a value written by the student.
#let ai-fill(body) = highlight(fill: ai-fill-bg, body)

// Full-width framed box to write in.
#let ai-box(body, height: 2cm) = block(
  width: 100%, height: height, stroke: 0.5pt, inset: 6pt, above: 0.8em, below: 0.8em,
  breakable: false,   // do not split the box across pages
  body,
)

// Drawn check boxes (render in any font).
#let mark-on = box(baseline: 0.15em, width: 0.85em, height: 0.85em, stroke: 0.6pt, inset: 0.5pt, align(center + horizon, text(size: 0.75em, sym.checkmark)))
#let mark-off = box(baseline: 0.15em, width: 0.85em, height: 0.85em, stroke: 0.6pt)

// YES/NO cells: the chosen option gets a ticked box, background and bold.
#let ai-yes-cell(val, body) = if val {
  table.cell(fill: ai-selected-bg)[#mark-on #strong(body)]
} else {
  table.cell[#mark-off #body]
}
#let ai-no-cell(val, body) = if val {
  table.cell[#mark-off #body]
} else {
  table.cell(fill: ai-selected-bg)[#mark-on #strong(body)]
}

// ---------------------------------------------------------------------
//  Full declaration.
//  IMPORTANT: the real values are passed from the `ai` dictionary in
//  main.typ. Edit them there (not these defaults, which get overridden).
// ---------------------------------------------------------------------
#let ai-declaration(
  show-explanations: true,
  used: true,
  confidential-data: false,
  copyrighted-material: false,
  personal-data: false,
  terms-respected: true,
  system-name: "ChatGPT 4o",
  decl-purpose: "search for information",
  decl-prompt: "Write here the prompt you used",
  decl-interaction: "describe what you did with the AI's answer",
  reflection: "Write here your personal assessment.",
) = {
  // Hint (green, italic) as its own block, separated from the rest of the content.
  let hint = body => if show-explanations { block(above: 0.9em, below: 0.9em, text(fill: ai-hint-color, style: "italic", body)) }
  let qtable(yes, no) = table(columns: (1fr, 1fr), stroke: 0.5pt, inset: 6pt, yes, no)

  // Short title for the bookmark and the table of contents; the full official
  // name goes as a subtitle on the page.
  heading(numbering: none)[GenAI use declaration]

  block(below: 1em, text(size: 13pt, weight: "bold")[Declaration on the use of Generative Artificial Intelligence (GenAI) in the Bachelor's Thesis (TFG)])

  [*I have used GenAI in my thesis*]

  hint[Mark as appropriate:]

  align(center, table(
    columns: (3.5cm, 3.5cm), stroke: 0.5pt, inset: 6pt, align: center,
    ai-yes-cell(used, [YES]), ai-no-cell(used, [NO]),
  ))

  if used {
    hint[If you marked YES, complete the following 3 parts of this document.]

    // ============== PART 1 ==============
    heading(level: 2, numbering: none)[Part 1: declaration of legal, ethical and responsible behaviour]

    [Bear in mind that the use of GenAI entails risks and may lead to serious academic consequences: the assessment of your thesis may be compromised if the use of GenAI involves confidential data, materials protected by copyright, or personal data, and it is done without meeting the conditions required in each case (authorisation of the data subjects, authorisation of the rights holders, and following the University's instructions).]

    [*Question 1.* In my interaction with GenAI tools I have provided *confidential data* always with the due authorisation of the parties involved. Confidentiality covers any information that a person or organisation wishes to protect for legal, commercial, privacy or strategic reasons (such as patents or trade secrets).]
    qtable(
      ai-yes-cell(confidential-data, [YES, I have used such data with the authorisation of the parties involved]),
      ai-no-cell(confidential-data, [NO, I have not used confidential data]),
    )

    [*Question 2.* In my interaction with GenAI tools I have provided *materials protected by copyright* always with the authorisation of the respective rights holders.]
    qtable(
      ai-yes-cell(copyrighted-material, [YES, I have used such materials with the authorisation of the copyright holders; or without it because they fall under a legal exception: works in the public domain; licensed works (e.g. Creative Commons); or use of excerpts for research purposes (right of quotation).]),
      ai-no-cell(copyrighted-material, [NO, I have not used materials protected by copyright]),
    )

    [*Question 3.* In my interaction with GenAI tools I have provided *personal data* with the due authorisation of the parties involved.]
    qtable(
      ai-yes-cell(personal-data, [YES, I have used such data with the authorisation of the parties involved and in accordance with the instructions in the #link("https://www.uc3m.es/secretaria-virtual/media/secretaria-virtual/doc/archivo/doc_guia-proteccion-datos/guia-basica-de-actuacion-para-los-supuestos-de-tratamiento-de-datos-personales-en-el-proceso-de-elaboracion-de-una-tesis-doctoral-o-un-trabajo-fin-de-titulacion-2.pdf")[guide approved by the University]]),
      ai-no-cell(personal-data, [NO, I have not used personal data]),
    )

    [*Question 4.* My use of the GenAI tool has *respected its terms of use*, as well as the essential ethical principles, not steering it maliciously towards an inappropriate result for the submitted work.]
    qtable(
      ai-yes-cell(terms-respected, [YES]),
      ai-no-cell(terms-respected, [NO]),
    )

    // ============== PART 2 ==============
    heading(level: 2, numbering: none)[Part 2: technical use declaration]

    hint[Use the following declaration model as many times as necessary, in order to reflect all the types of interaction you have had with GenAI tools. Include one example per type of use carried out.]

    hint[Some common uses — documentation and writing: support for reflection (analysing alternatives and approaches); reviewing or rewriting paragraphs; searching for information; searching and summarising bibliography; translating texts. Developing specific content: assistance with lines of code; generating diagrams/images/audio/video (state it also in a footnote to the element); optimisation processes; data processing; inspiration for ideas in the creative process.]

    hint[In each case you may add *the prompt* (the request made to the GenAI) and *the interaction* (what you did after the answer). Example: «I declare having used the GenAI system ChatGPT 3.5 to search for information using the prompt: "Give me an example that illustrates the 15-minute City in Spain" with the following interaction: the inclusion of the example of the Chamartín district in the report».]

    [*My declaration:*]
    ai-box(height: 2.5cm)[*I declare* having used the GenAI system #ai-fill(system-name) to #ai-fill(decl-purpose) using *the prompt:* "#ai-fill(decl-prompt)" with the following interaction: #ai-fill(decl-interaction).]

    // ============== PART 3 ==============
    heading(level: 2, numbering: none)[Part 3: reflection on usefulness]

    hint[Provide a personal assessment (free format) of the strengths and weaknesses you have identified in the use of GenAI tools, and whether they helped your learning, the development or the conclusions of your work.]

    ai-box(height: 5cm, reflection)
  } else {
    [I have not used GenAI tools in my thesis, so parts 1, 2 and 3 of this declaration do not apply.]
  }
}
