"""Every boss: its proposal in words and the code that draws it, side by side so they cannot disagree."""
ALL = {}
FIELDS = ("plan", "outline", "uneven", "stuff", "who", "shows", "idle", "walk", "wind", "strike", "hurt", "broken", "death")


def boss(key, name, size, shade, sun, **words):
    def keep(fn):
        assert key not in ALL, key
        ALL[key] = dict(words, key=key, name=name, size=size, shade=shade, sun=sun, draw=fn, tyrant="/" not in key)
        return fn
    return keep
