/**
 * How long one API instance keeps shared reference data (exam catalogue, syllabus topics). It keeps database egress low;
 * the cost is that a Desk change to an exam or a topic can take this long to reach learners.
 */
export const CATALOGUE_CACHE_MS = 5 * 60_000;
