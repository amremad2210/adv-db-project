CREATE TABLE public.cup_matches (
    mid         integer PRIMARY KEY,
    round       text NOT NULL,
    year        integer NOT NULL,
    num_ratings integer NOT NULL,
    rating      numeric(3, 1) NOT NULL
);

CREATE TABLE public.played_in (
    mid      integer NOT NULL REFERENCES public.cup_matches(mid),
    name     text NOT NULL,
    year     integer NOT NULL,
    position integer NOT NULL,
    PRIMARY KEY (mid, name)
);