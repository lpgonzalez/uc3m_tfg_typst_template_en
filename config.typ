// =====================================================================
//  THESIS CONFIGURATION  —  EDIT YOUR DATA HERE
//  ---------------------------------------------------------------------
//  This is the file you personalise (equivalent to tfg_vars.tex). Together
//  with your content in chapters/ and others/, your references in
//  bibliography/bibliography.bib and the terms in others/glossary.typ.
// =====================================================================

// --- Work information ------------------------------------------------
#let info = (
  title: "Example Bachelor's Thesis title",
  author: "Name Surname",
  advisor: "Advisor's name",
  degree: "Bachelor in Computer Science and Engineering",
  university: "Universidad Carlos III de Madrid",
  academic-year: "2024-2025",
  thesis-type: "Bachelor's Thesis",
  place-and-date: "Leganés, June 2025",
  license: "cc",                       // cc / reserved
  keywords: ("Keyword 1", "Keyword 2", "Keyword 3"),
)

// --- Show the demo chapter? ------------------------------------------
// Set it to false for the final version (it is just example content).
#let show-demo = true

// --- Generative AI (GenAI) use declaration (mandatory annex) ----------
// Set show-explanations to false for the final version (without the hints).
#let ai = (
  show-explanations: true,
  used: true,                       // did you use GenAI? (true/false)
  confidential-data: false,         // Part 1, Q1
  copyrighted-material: false,      // Part 1, Q2
  personal-data: false,             // Part 1, Q3
  terms-respected: true,            // Part 1, Q4
  system-name: "ChatGPT 4o",
  decl-purpose: "search for information",
  decl-prompt: "Write here the prompt you used",
  decl-interaction: "describe what you did with the AI's answer",
  reflection: "Write here your personal assessment (free format): the strengths and weaknesses you found when using GenAI tools, and whether they helped your learning, development or conclusions.",
)
