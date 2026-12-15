"""Przykłady liczbowe i granice mechanik 21–25. Bez odczytu zapisów gry."""
from dataclasses import dataclass, field
from itertools import permutations, product


def expect(got, expected):
    if got != expected:
        raise AssertionError((got, expected))


def effect(tick, sources, fatigue, strong=False):
    # Jedna grupa BEST, wpis to ID wystąpienia, początek, koniec i premia /1000.
    active = {}
    for key, start, end, amount in sources:
        if start <= tick < end:
            if key in active and active[key] != amount:
                raise ValueError("sprzeczna instancja")
            active[key] = amount
    best = min(active, key=lambda k: (-active[k], k), default=None)
    band = sum(fatigue >= threshold for threshold in (50, 75, 90))
    divisor = 2 if strong else 1
    penalty = (0, 30, 60, 100)[band] // divisor
    delay = (0, 50, 100, 150)[band] // divisor
    chance = 670 + active.get(best, 0) - penalty
    return best, max(50, min(950, chance)), (101 * (1000 + delay) + 999) // 1000


def check_effects():
    data = [('b', 0, 60, 60), ('a', 0, 60, 60), ('c', 0, 90, 40)]
    for order in permutations(data):
        expect(effect(59, order + (order[0],), 52), ('a', 700, 107))
        expect(effect(60, order, 52), ('c', 680, 107))
        expect(effect(90, order, 52, True), (None, 655, 104))
    for f, prob, seconds in [(49,670,101),(50,640,107),(74,640,107),
                             (75,610,112),(89,610,112),(90,570,117)]:
        expect(effect(0, [], f), (None, prob, seconds))
    expect(effect(0, [('x',0,1,400)], 0)[1], 950)


@dataclass
class Record:
    failures: int = 0
    played: int = 0
    successes: int = 0
    light: int = 0
    methods: set = field(default_factory=set)
    districts: set = field(default_factory=set)
    badges: set = field(default_factory=set)
    rights: set = field(default_factory=set)
    journal: dict = field(default_factory=dict)

    def close(self, key, result, level=10, method=None, district=None, loads=()):
        signature = (result, level, method, district, tuple(loads))
        if key in self.journal:
            if self.journal[key] != signature:
                raise ValueError("OP_CONFLICT")
            return
        if result not in ('success', 'loss', 'expired_played', 'expired_idle',
                          'abandoned', 'technical'):
            raise ValueError("nieznany wynik")
        self.journal[key] = signature
        if result in ('expired_idle', 'abandoned', 'technical'):
            return
        self.played += 1
        if result != 'success':
            self.failures += 1
            return
        self.successes += 1
        self.failures = 0
        if level == 30:
            if method:
                self.methods.add(method)
            if district:
                self.districts.add(district)
            if loads and all(0 <= 2 * mass <= cap and cap > 0 for mass, cap in loads):
                self.light += 1
            if len(self.methods) >= 3:
                self.rights.add('frame')
            if len(self.districts) >= 5:
                self.rights.add('map')
            if self.light >= 2:
                self.rights.add('title')

    def badge(self, path):
        if not 1 <= path <= 9:
            raise ValueError("nieznana ścieżka")
        self.badges.add(path)
        if len(self.badges) == 9:
            self.rights.add('letter')


def check_return():
    r = Record()
    for i, outcome in enumerate(['loss', 'expired_played', 'abandoned', 'expired_idle',
                                 'technical', 'loss', 'loss', 'loss']):
        r.close(i, outcome)
        r.close(i, outcome)
    expect((r.failures, r.played), (5, 5))
    r.close(8, 'success')
    expect((r.failures, r.played, r.successes), (0, 6, 1))
    # Zwykła i pomocowa na limicie K5 dla L10, zaokrąglenie na końcu.
    expect([(165 * 60 * pct + 5000) // 10000 for pct in (100, 90)], [99, 89])
    try:
        r.close(8, 'loss')
    except ValueError as exc:
        expect(str(exc), 'OP_CONFLICT')
    else:
        raise AssertionError('zmieniony wynik pod tym samym ID')


def check_mastery():
    r = Record()
    for i in [*range(1, 9), 1]:
        r.badge(i)
    expect((len(r.badges), r.rights), (8, set()))
    r.badge(9)
    r.badge(9)
    expect(r.rights, {'letter'})
    r.close('early', 'success', 29, 'early', 'early', [(1, 100)])
    for i in range(5):
        loads = [(50, 100), (50 if i < 2 else 51, 100)]
        for _ in range(2):
            r.close(i, 'success', 30, i % 3 + 1, i + 1, loads)
    expect((r.light, len(r.methods), len(r.districts)), (2, 3, 5))
    expect(r.rights, {'letter', 'frame', 'map', 'title'})


def relax(duplicate, same_type, client_count, feasible, hits):
    if duplicate or same_type >= 2 or client_count >= 2 or not feasible:
        return None
    return max([4 if same_type else 0] + [i for i, hit in enumerate(hits, 1) if hit])


def check_variety():
    # hits: tytuł, układ, cel, miejsce. Sprawdzenie filtra, bez budowy map.
    for stage in range(5):
        expect(relax(False, 0, 0, True, [stage == i for i in range(1,5)]), stage)
    expect(relax(False, 1, 0, True, []), 4)
    for flags in product((False, True), repeat=4):
        for args in [(True,0,0,True), (False,2,0,True), (False,0,2,True),
                     (False,0,0,False)]:
            expect(relax(*args, flags), None)
    expect(relax(False, 0, 1, True, [True, True, True, False]), 3)


def advance(start, end, events):
    priorities = ['goal', 'expire', 'dawn', 'week', 'weather', 'city']
    return sorted({e for e in events if start < e[0] <= end},
                  key=lambda e: (e[0], priorities.index(e[1]), e[2]))


def check_world():
    order = ['goal', 'expire', 'dawn', 'week', 'weather', 'city']
    items = [(10080, name, 1) for name in order]
    for seq in permutations(items):
        expect(advance(10079, 10080, seq + (seq[0],)), items)
    events = items + [(8640, 'dawn', 2), (10081, 'city', 2)]
    expect(advance(8000, 10081, events),
           advance(8000, 10080, events) + advance(10080, 10081, events))
    r = Record()
    for i in range(5):
        r.close(i, 'success' if i < 4 else 'loss')
    expect((r.played // 3, r.played // 5, r.successes // 5), (1, 1, 0))


if __name__ == '__main__':
    for number, test in enumerate((check_effects, check_return, check_mastery,
                                   check_variety, check_world), start=21):
        test()
        print(number, test.__name__, 'OK')
