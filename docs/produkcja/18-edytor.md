# 18. Edytor zawartości

[Plan produkcji](README.md) · [GDD 3.0](../start/01-gdd.md)

LL-006, 028, 029, 041, 042, 055. Projekt narzędzia autorskiego w obrębie repozytorium. Pierwszy zakres to poziom testowy z eksportem i powtórnym otwarciem. Następne panele dodają katalogi świata. Edytor czyta te same definicje i walidator co importer gry.

## Przestrzeń pracy

Lewy panel wybiera paczkę, wersję, rodzinę i element. Środek pokazuje siatkę, graf lub dialog. Prawy inspektor edytuje typowane pola, koszt i warunki. Dół zawiera błędy z JSON Pointer, odwołania przychodzące oraz podgląd czasu. Stały nagłówek wskazuje autora albo wiedzę startową. W tej drugiej opcji nie montuj warstwy pełnego świata pod półprzezroczystą maską.

| Zakładka | Edycja | Próba przed eksportem |
|---|---|---|
| Mapa i prefab | Wymiary, piętro, port, obrót, wejście, wyjście, strefy | Obrót w obie strony, ciągłość, osiągalność, zamknięty port |
| Wyposażenie | Obrys, kotwica, stany, interakcja, wariant | Kolizja punktu obsługi z inną bryłą, wolna droga powrotu |
| NPC | Archetyp, osoba, dom, zmiana, zadanie i zastępstwo | Plan przez północ, przerwa, nakładanie dyżurów, dostępność rozmowy |
| Fakty | Źródło, pewność, obserwacja, ważność, koszt | Hipoteza i fakt potwierdzony, odsłonięcie dopiero po zdarzeniu |
| Przedmiot | Slot, masa, cena, stan, właściciel, tekst i grafika | Przeniesienie partii, limit stosu, zużycie i zachowanie ID |
| Receptura | Stanowisko, poziom, składniki, produkty, koszt, minuty | Cykl darmowego zysku, brakujący składnik, duplikat wyjścia |
| Umowa | Etapy, wagi, metoda, termin, wypłata, zwrot własności | Suma 1000, legalne źródło wiedzy i zwrot w terminie |
| Dialog | Klucze PL/EN, odpowiedzi, test, skutek, następny węzeł | Dostępna droga zakończenia i jednokrotny skutek po wznowieniu |
| Grafika i audio | ID rejestru, kotwica, zdarzenie, napisy, licencja | Znany zasób, właściwy kanał i brak sygnału przed odsłonięciem |

## Operacje bez utraty pracy

Nowa paczka dostaje własny identyfikator i numer wersji. Klon zachowuje referencje zewnętrzne oraz nadaje nowe ID własnym egzemplarzom. Zmiana podpisu nie zmienia ID. Zmiana ID wymaga listy wszystkich użyć, mapowania migracyjnego i jednej operacji aktualizującej referencje. Usuwanie używanego wpisu zablokuj do wyboru zgodnego zastępstwa. Cofnięcie serii zmian odtwarza również połączenia i zaznaczenie. Edycja po cofnięciu usuwa gałąź ponowień po potwierdzeniu.

Szkic może być niekompletny. Przechowuj go osobno od opublikowanej paczki. Po zewnętrznej zmianie pliku porównaj skrót bazowy, pokaż różnice i pozwól zapisać osobną kopię. Import wyłącznie określonych typów danych i zasobów z paczki. Odrzuć powtórzone klucze, niedozwolone ścieżki oraz nieznane wersje. Brak wykonywania skryptów z importu.

## Publikacja i odbiór

1. Zapisz kopię, sprawdź typy i referencje według [03](../start/03-dane.md). Następnie geometrię, dostęp do faktów, harmonogram i koszt. Błąd blokuje eksport. Ostrzeżenie wymaga notatki autora.
2. Uruchom próbę i wykonanie na kopiach tego samego przypadku. W M0 oczekuj tras A i B. Dla paczki proceduralnej stosuj [14](14-generatory.md) i zachowaj świadectwa metod.
3. Zapisz kanoniczne dane oraz manifest zawierający wersję, listę zależności, sumy i raport. Otwórz w pustej sesji i wyeksportuj ponownie. Porównaj kanoniczne sumy, kolejność kroków, porty, współrzędne, warstwy wiedzy i wyniki. Metadane okna edytora pozostają poza paczką.
4. W negatywnej próbie usuń ledger, ustaw pusty przedział i zmień nazwę desk na zajęty ID. Wymagaj trzech niezależnych diagnoz. Cofnij i odzyskaj oryginalną sumę. Nieudana publikacja zachowuje ostatnią dobrą paczkę.
