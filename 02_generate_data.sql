DO $$
DECLARE
    match_total       integer;
    players_per_match integer;
    pele_total        integer;
    first_mid         integer;
    last_mid          integer;
    batch_size        constant integer := 100000;
BEGIN
    CASE current_database()
        WHEN 'cup_db_small' THEN
            match_total := 2680;
            players_per_match := 22;
            pele_total := 118;
        WHEN 'cup_db_big' THEN
            match_total := 15000000;
            players_per_match := 10;
            pele_total := 250000;
        ELSE
            RAISE EXCEPTION 'Connect to cup_db_small or cup_db_big first';
    END CASE;

    SELECT COALESCE(MAX(mid), 0) + 1
    INTO first_mid
    FROM public.cup_matches;

    WHILE first_mid <= match_total LOOP
        last_mid := LEAST(first_mid + batch_size - 1, match_total);

        INSERT INTO public.cup_matches (mid, round, year, num_ratings, rating)
        SELECT
            mid,
            (ARRAY['32nd', '16th', 'quarter_final', 'SemiFinal', 'Final'])[1 + mod(mid - 1, 5)],
            2000 + mod(mid - 1, 27),
            100 + mod(mid * 37, 9901),
            mod(mid * 7, 101) / 10.0
        FROM generate_series(first_mid, last_mid) AS matches(mid);

        INSERT INTO public.played_in (mid, name, year, position)
        SELECT
            m.mid,
            CASE
                WHEN p.slot = 1
                     AND m.mid::bigint * pele_total / match_total
                         > (m.mid - 1)::bigint * pele_total / match_total
                THEN 'pele_' || m.mid
                ELSE 'player_' || m.mid || '_' || p.slot
            END,
            m.year,
            1 + mod(p.slot - 1, 11)
        FROM public.cup_matches AS m
        CROSS JOIN generate_series(1, players_per_match) AS p(slot)
        WHERE m.mid BETWEEN first_mid AND last_mid;

        COMMIT;
        RAISE NOTICE 'Loaded % of % matches', last_mid, match_total;
        first_mid := last_mid + 1;
    END LOOP;
END;
$$;