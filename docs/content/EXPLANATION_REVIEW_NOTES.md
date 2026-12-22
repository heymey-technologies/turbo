# Explanation review notes (CA, CS, TNPSC)

Scope: questions under `content/questions` whose explanation was shorter than 40 characters and whose syllabus topic
belongs to a CA (any level), CS (any level) or TNPSC exam, mapped through the topic ids in `content/syllabus/*.yaml`
(`exam.code`). 114 explanations were rewritten. All items stay `in_review`; no ids, answers, options or stems changed.

## Questions left unchanged because of a concern

None. Every one of the 114 questions was solved again from the stem alone and matched the marked answer, and none
looked ambiguous.

## Observations for the reviewer

- `content/questions/r25-tamil-nadu-b4.yaml` index 6 (0-based, the question starting "A metal rod of length 2 m"):
  the answer is correct, but the stem phrase "strain-like ratio" is informal. The stem was left unchanged.
- Most `r25-*` questions have no `id` in the YAML; ids are generated at seed time. Entries are identified by file and
  0-based position within `questions:`.
- Short explanations in out-of-scope exams (CMA, CSIR NET, UGC NET, law, banking, SSC and others) were not touched.
