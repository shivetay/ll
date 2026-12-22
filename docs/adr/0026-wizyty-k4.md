# ADR 0026 · Dwie wizyty w Domu kartografów

## Kontekst

Druga część [LL-038](https://github.com/shivetay/ll/issues/38) rozwija [umowę Heleny](0025-umowa.md). Zwykła próba M1 ma własny zegar i osobny zapis. K4 korzysta z czasu profilu, wspólnego ze sprawą Hugona. Profil po szkoleniu będzie dostępny w grze po LL-053.

## Decyzja

- Po przyjęciu umowy gracz wybiera zamek lub dziedziniec. Wybór obowiązuje przez obie wizyty. Profil przechowuje układ, ziarno, wiedzę, stan przejść, sprzęt scenariusza w planie i saldo z początkowych 120 sztuk złota M1. Nie zastępuje zwykłego szkicu M1.
- K4 wykorzystuje planer, próbę w pamięci, pakowanie, plan B i symulację M1. Pierwsza wizyta wymaga rozmowy przy biurku. Skryba Leon (N20) musi obsługiwać gracza przez cały gest w przedziale od 13 do 14. Druga wizyta wymaga wykonania odpisu kartą A13 oraz skutecznego wyjścia. Dostarczenie odpisu zamyka umowę z kwitem zwrotu klucza. W tej wersji wyważenie drzwi narusza pieczęć.
- Przyjmujemy 24 h ważności informacji o dyżurze od zakończenia zwiadu. Termin odkryć pułapek biegnie od powrotu. Historia raportu zachowuje wiedzę z chwili planowania. Wygaśnięcie informacji nie usuwa uzyskanego dowodu.
- Wejście i wyjście mieszczą się w jednej dobie liczonej od rozpoczęcia wizyty. Wyjście musi nastąpić przed 15. Powrót dokładnie w terminie umowy jest ważny. Zapisany wynik jest ukryty przez 30–180 s. Po utracie ciągłości zegara wyświetlamy go bez powtarzania symulacji.
- Schwytanie dodaje 40 czujności. Przy pozostałych wynikach alarm co najmniej 2 dodaje 25 zgodnie z progiem Ech. Skutki drzwi, światła i rozbrojenia przechodzą do kolejnej wizyty. Dowód zdobyty przed schwytaniem zostaje. Bez sygnatury po pierwszej wizycie zabrakłoby czasu na dwa etapy, więc umowa kończy się porażką.
- Raporty i szkic K4 należą do profilu. Odsłonięcie zapisuje raport, czas, zmęczenie i efekty w jednej operacji. Po końcowym wyniku biblioteka otrzymuje jeden krok budowy. Ponowne czytanie raportu nie kończy wizyty po raz drugi. Nagrody, kary i pełna gospodarka pozostają w LL-040.

## Kontrola

Zestawy [reguł](../../game/tests/gut/test_signature_rules.gd), [wizyt](../../game/tests/gut/test_signature_visit.gd) i [interfejsu](../../game/tests/gut/test_signature_ui.gd) sprawdzają oba układy, granice czasu, czujność, wiedzę, zgodność śladów, utratę odpowiedzi, powrót do szkicu, próbę, odliczanie i archiwum.
