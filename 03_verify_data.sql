SELECT COUNT(*) AS match_count
FROM public.cup_matches;

SELECT
    COUNT(*) AS player_count,
    COUNT(*) FILTER (WHERE name LIKE '%pele%') AS pele_count
FROM public.played_in;

ANALYZE VERBOSE public.cup_matches, public.played_in;