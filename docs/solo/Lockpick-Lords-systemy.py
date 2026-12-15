"""Model referencyjny do przeglądu projektu solo. Uruchom przez python3."""
from itertools import product

PROGI = (0, 100, 300, 700, 1500, 3000)
LIMITY = (5, 5, 10, 15, 22, 30)
POGODA = ((35, 40, 20, 5), (20, 60, 15, 5),
          (35, 20, 35, 10), (15, 15, 20, 50))


def polowa(n, d=100):
    return (2 * n + d) // (2 * d)


def ranga(r, stara):
    while stara and r * 100 < 85 * PROGI[stara]:
        stara -= 1
    while stara < 5 and r >= PROGI[stara + 1]:
        stara += 1
    return stara


def prog(l):
    return 100 if l == 1 else (30 + 12*l) * (3 if l <= 5 else 4 if l <= 15 else 5)


def nagroda(l, k, limit, pomoc=False):
    # Typ bazowy, dwie sakiewki, bez premii za wykonanie.
    lag = pomoc and l > limit == k
    niski = k <= l - 4
    zloto = polowa((40 + 25*k) * (60 if niski else 100))
    xp = polowa((30 + 12*k) * (50 if niski and not lag else 100))
    rep = polowa((6 + 2*k) * (125 if lag else 50 if niski else 100))
    return zloto, xp, rep


def przebieg(pomoc, co_ile=0):
    # Kontrolna strata co N prób: połowa celu i terminalne schwytanie.
    l, xp, r, tier, n = 2, 0, 0, 0, 0
    wyniki = []
    while l < 30 and n < 2000:
        n += 1
        limit = LIMITY[tier]
        k = min(l, limit)
        if co_ile and n % co_ile == 0:
            xp += (30 + 12*k) // 8
            r = max(0, r - polowa(6 + 2*k, 4 if n <= 3 else 2))
        else:
            _, zdobyte, zysk = nagroda(l, k, limit, pomoc)
            xp += zdobyte
            r += zysk
        tier = ranga(r, tier)
        while l < 30 and xp >= prog(l):
            xp -= prog(l)
            l += 1
            if l % 5 == 0:
                wyniki.append(n)
    if l != 30:
        raise ValueError("Brak awansu do 30 w limicie prób")
    return wyniki


def tablica(l, tier, h, seria, gabinet):
    limit = LIMITY[tier]
    liczba = 3 if h >= 75 else 4 + (tier >= 4) + gabinet
    latwa = min(limit, max(1, l - (3 if seria >= 3 else 2)))
    return liczba, latwa, min(l, limit)


def klimat(dzien, los):
    pora = ((dzien - 1) // 28) % 4
    for i, waga in enumerate(POGODA[pora]):
        if los < waga:
            return pora, i
        los -= waga
    raise ValueError("Los poza zakresem")


def popyt(braki, nadwyzki, wydarzenie):
    return min(115, max(85, 100 + 5*(braki - nadwyzki) + wydarzenie))


def kupno(baza, indeks, rabat, narzut):
    return (baza * indeks * (100-min(20, rabat)) * narzut + 999999) // 1000000


def rozlicz(stan, klucz, kwota):
    saldo, wykonane = stan
    if klucz in wykonane:
        return stan
    if saldo + kwota < 0:
        raise ValueError("Brak środków")
    return saldo + kwota, wykonane | {klucz}


def pozostalo(minuty, uplynelo):
    if uplynelo is None:
        return 0
    return max(0, min(180, max(30, 10 + 3*minuty)) - max(0, uplynelo))


def test_fizyczny(baza, forma, f):
    kara = 10 if f >= 90 else 6 if f >= 75 else 3 if f >= 50 else 0
    return max(5, min(95, baza + forma - kara))


def plany(k, proby, koniec):
    # Każda para to sygnatura podejścia i liczba pełnych sukcesów z 32.
    dobre = {metoda for metoda, sukcesy in proby if sukcesy >= 23}
    if len(dobre) >= max(1, 4-k//10):
        return "OK"
    return "NO_PLAN" if koniec else "SEARCH_LIMIT"


def stan_frakcji(stan, zmiana):
    return min(100, max(-100, stan + zmiana))


def zamowienie(koszt, dostarczone, minimum, liczba):
    sztuki = {id_sztuki for id_sztuki, jakosc in dostarczone if jakosc >= minimum}
    if len(sztuki) != liczba or len(dostarczone) != liczba:
        return None
    return liczba * koszt + polowa(liczba * koszt * 25)


def zestaw(wymagane, typy):
    return len(set(typy)) == len(typy) and set(typy) == set(wymagane)


def ustawienie(dostepne, zajete, pola):
    return bool(pola) and pola <= dostepne and pola.isdisjoint(zajete)


def dzielnica(stan, zmiana):
    return min(10, max(0, stan + zmiana))


def modyfikatory(k, wynik, efekty):
    if len(efekty) > (2 if k >= 6 else 0) or len(efekty) != len(set(efekty)):
        return False
    if {"pilne", "pospiech"} <= set(efekty):
        return False
    return 90*(10+6*k) <= 100*wynik <= 110*(10+6*k)


def punkty(poziom, najwyzsza_ranga):
    return min(30, poziom) - 1 + min(30, poziom)//5 + najwyzsza_ranga


def testuj():
    if not __debug__:
        raise RuntimeError("Uruchom bez opcji -O")
    # 01–05. Jednokrotność, kopia sprzed operacji, zegary, efekty, rezerwacja.
    start = (200, frozenset())
    po = rozlicz(start, "w1", -10)
    assert rozlicz(po, "w1", -10) == po and po[0] == 190
    assert rozlicz(start, "w1", -10) == po
    assert [pozostalo(m, 0) for m in (1, 20, 25, 80)] == [30, 70, 85, 180]
    assert pozostalo(20, 42) == 28 and pozostalo(20, None) == 0
    assert (test_fizyczny(67, 6, 52), min(55, 61), polowa(28 * 80)) == (70, 55, 22)
    assert 200 - max(10, 20) == 180
    # 06–09. Struktura tablicy, a nie dowód wykonalności konkretnych map.
    licznik = 0
    for l, tier, h, seria, gab in product(range(1, 31), range(6), (0, 74, 75, 100), range(6), (0, 1)):
        miejsca, k1, k2 = tablica(l, tier, h, seria, gab)
        assert 1 <= k1 <= k2 <= LIMITY[tier]
        assert (miejsca == 3) == (h >= 75)
        if l > LIMITY[tier]:
            assert k2 == LIMITY[tier]
        licznik += 1
    assert tablica(10, 1, 100, 5, 1) == (3, 5, 5)
    assert nagroda(10, 5, 5) == (99, 45, 8)
    assert nagroda(8, 5, 5) == (165, 90, 16)
    assert nagroda(9, 5, 5) == (99, 45, 8)
    assert sum(map(prog, range(1, 30))) == 28204
    assert [ranga(r, t) for r, t in [(255, 2), (254, 2), (299, 1), (300, 1)]] == [2, 1, 1, 2]
    proby = [("a", 23), ("b", 22), ("a", 32)]
    assert plany(20, proby, False) == "SEARCH_LIMIT"
    assert plany(20, proby, True) == "NO_PLAN"
    assert plany(20, proby + [("b", 23)], True) == "OK"
    # 10–14. Premia, pułapy, granice czasu i pełne rozkłady pogody.
    assert [55+bonus+65+kot for bonus in (0, 35) for kot in (0, 10)] == [120, 130, 155, 165]
    assert stan_frakcji(98, 5) == 100
    assert [0 <= t < 540 for t in (-1, 0, 539, 540)] == [False, True, True, False]
    assert [klimat(d, 0)[0] for d in (1, 28, 29, 57, 85, 113)] == [0, 0, 1, 2, 3, 0]
    for i, wagi in enumerate(POGODA):
        wyniki = [klimat(1+28*i, los)[1] for los in range(100)]
        assert tuple(wyniki.count(j) for j in range(4)) == wagi
    # 15–16. Skrajne legalne ceny kupna i odsprzedaży jednego towaru.
    assert popyt(3, 0, 5) == 115 and popyt(0, 3, -5) == 85
    assert kupno(100, 110, 25, 120) == 106
    for baza in range(1, 10001):
        assert baza*115*40*125//1000000 < kupno(baza, 85, 20, 100)
    assert [450*p//100 for p in (74, 76, 78, 80)] == [333, 342, 351, 360]
    # 17–22. Granice przykładowych danych do kalibracji.
    assert zamowienie(40, [(1, 2), (2, 3)], 2, 2) == 100
    assert zamowienie(40, [(1, 2), (1, 2)], 2, 2) is None
    assert zamowienie(40, [(1, 1), (2, 3)], 2, 2) is None
    assert not zestaw("ABCDE", "AABCD") and zestaw("ABCDE", "EDCBA")
    assert ustawienie({1, 2, 3}, {1}, {2, 3})
    assert not ustawienie({1, 2, 3}, {1}, {1, 2})
    assert dzielnica(9, 2) == 10 and dzielnica(1, -2) == 0
    assert modyfikatory(10, 75, ["pospiech"])
    assert not modyfikatory(10, 75, ["pilne", "pospiech"])
    assert not modyfikatory(5, 40, ["pospiech"])
    assert punkty(30, 5) == punkty(31, 5) == 40
    print("OK • warianty tablicy:", licznik, "• ceny:", 10000)
    print("Pomoc rangi | porażka co N | poziomy 5, 10, 15, 20, 25, 30")
    for pomoc in (True, False):
        for n in (0, 5, 3):
            print(pomoc, n, przebieg(pomoc, n))


if __name__ == "__main__":
    testuj()
