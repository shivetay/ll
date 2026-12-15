# 15. Lokalizacja PL i EN

[Plan produkcji](README.md) · [GDD 3.0](../start/01-gdd.md)

LL-006, 014, 021, 053, 057. [Słownik roboczy PL/EN](teksty.csv) zawiera 238 par. Obejmuje 55 tytułów, 40 kart, 24 opisy ikon, 32 podpisy dźwiękowe, 30 komunikatów i 57 pozostałych tekstów, w tym Boot, pięć kroków M0, nazwy punktów, nawigację i dziewięć ścieżek. To baza do importu, niekompletna w zakresie przyszłych rozmów, receptur, nowych przedmiotów i opisów ofert proceduralnych.

## Umowa z autorami

- Jedno znaczenie na klucz. VIEW_01 oznacza tytuł karty aktywnego zlecenia. CARD_A01 wskazuje kartę z katalogu, STEP_WAIT ogólne czekanie M0. Nie zamieniaj ich mimo zbliżonych etykiet. Imiona osób i ID zapisu nie podlegają tłumaczeniu. Angielskie nazwy własne lokali przechodzą przegląd redakcyjny.
- Słownik projektu używa contract dla umowy, offer dla oferty, heist dla skoku, dry run dla próby, replay dla powtórki, heat dla rozgłosu i reputation dla reputacji. Odróżniaj bag od purse. Wybory formułuj czasownikiem. Wynik opisuj w czasie przeszłym lub jako stan.
- Zapisywać UTF-8. Pola key, pl, en, context. Cudzysłowy i przecinki obsługiwać jako CSV. Importuj do pl.po i en.po po sprawdzeniu duplikatów, zachowując istniejące nagłówki i trzy BOOT_*. Zmiana tekstu nie tworzy nowego ID. Usunięcie klucza wymaga sprawdzenia historycznych raportów. W tym pakiecie nie podmieniamy plików gry.
- Tekst buduj z kompletnego szablonu. Dopuszczaj zmianę kolejności nazwanych pól. Wstawiaj gotowe wartości po formatowaniu, bez interpretacji nazw graczy jako znaczników. Kwoty całkowite, czas dwucyfrowy mm:ss lub hh:mm:ss, przecinek dziesiętny PL i kropka EN. Tłumaczenie nie zmienia liczb źródłowych.

## Odmiana i brak tekstu

Dla liczby kroków PL wybierz ONE przy 1, FEW dla liczb całkowitych kończących się 2–4 z wyjątkiem 12–14, MANY dla pozostałych całkowitych, OTHER dla ułamków. EN używa ONE przy 1 i OTHER w pozostałych przypadkach. Kroki w grze zawsze całkowite. Próby 0 kroków, 1 krok, 2 kroki, 12 kroków, 22 kroki, 112 kroków. Przy zmianie języka przelicz formę i zbuduj tekst ponownie z parametrów.

Przy brakującym tłumaczeniu użyj bezpiecznej wersji PL, potem lokalnego neutralnego komunikatu ogólnego. Nigdy nie pokazuj ID ukrytego obiektu. Gdy brakuje kwoty, ceny lub skutku decyzji, zablokuj potwierdzenie i pobierz dane ponownie. W kompilacji kontrolnej zgłoś błąd z kluczem i sceną. Brak wymaganego wpisu w jednej wersji językowej blokuje odbiór.

## Próby

Porównaj zbiory kluczy, nazwy i liczebność parametrów, odmianę oraz istniejące tłumaczenia Boot. Wprowadź „Łucja-Świt”, znaki ĄĆĘŁŃÓŚŹŻ, długi tytuł i sztucznie wydłużony o 35% tekst. Zmień PL → EN na ekranie 06, w trakcie 07 i po powrocie do 47. Ten sam krok i koszt pozostają wybrane. W 150% przewijaj opis i utrzymuj widoczne akcje. Oddzielnie od automatycznej kontroli potrzebny jest odczyt na telefonie.
