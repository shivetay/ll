# ADR 0019 · Kryjówka i poczta

## Kontekst

[LL-034](https://github.com/shivetay/ll/issues/34) łączy Księgę postaci z działającymi scenariuszami. [LL-024](0011-licznik.md) zachowuje jeden licznik. [LL-033](0018-profil.md) oddziela portfel gracza od budżetu M1. Szkolenie LL-053 czeka na implementację.

## Decyzja

- Na ekranie startowym wybierz **Kryjówka**. Nadal można otworzyć planer M0 i Rozpoznanie M1 bezpośrednio. Po wyjściu z usługi wracamy do miejsca, z którego ją otwarto.
- Stół bez zlecenia prowadzi do ofert. Dostępny jest jeden kontrakt M1 w dwóch wariantach. Wybór prowadzi do notatnika. Zmiana wariantu oraz zastąpienie ukończonego zlecenia wymagają potwierdzenia. Stół w trakcie zlecenia prowadzi do planu, odliczania lub raportu pierwszej wizyty z opcją poprawy. Starsze okno 180 s zachowuje szkic.
- Poczta pokazuje kontakty, oferty oraz archiwum rzeczywistych skoków M1. Dopiero zamknięcie wyświetlonego raportu potwierdza odczyt. Wpisy w opcjonalnym słowniku `state.read_reports` mają klucz równy ID wizyty i wartość `true`. Brak pola oznacza brak nowych potwierdzeń. Respektujemy również istniejące oznaczenia `read` w historii M1. Zapis wymaga zgodności profilu i rewizji, działa raz i pozostaje niezależny od nagród.
- Skrzynia i warsztat pokazują zawartość pakietu postaci. W Ćwiczeniach można otworzyć dostępne próby po V stopniu. Umiejętności prowadzą do Księgi, a przed stworzeniem postaci do kreatora.
- Miasto i ekwipunek wymagają `trained == true` także w debug APK. Tylko testy ustawiają tę flagę. Do LL-035 i LL-036 widoki służą do przeglądania zapasów i kontaktów. Nie uruchamiają transakcji.

## Rozważane opcje i konsekwencje

Zapis odczytu bezpośrednio w historii M1 zmieniałby rewizję scenariusza podczas przeglądania archiwum i oznaczał list dla wszystkich slotów. Wybrany zapis w profilu pozostawia powtórki bez zmian. Rezygnujemy z udawania ukończenia szkolenia w debug APK. Do sprawdzenia odblokowanych wejść służy wyłącznie profil testowy.

## Kontrola na telefonie

1. Otwórz Kryjówkę, sprawdź saldo, PU oraz blokady miasta i ekwipunku. Porównaj stan skrzyni z warsztatem, otwórz Umiejętności i wróć przyciskiem Androida.
2. Przy pustym M1 wybierz stół, następnie Dziedziniec. Anuluj zmianę, sprawdź prosty zamek w notatniku. Potwierdź wariant przez Pocztę i sprawdź plan. M0 ma zachować swój szkic.
3. Uruchom skok, wyjdź przez notatnik do kryjówki, sprawdź pasek stołu i blokadę rozwoju. Otwórz ponownie licznik, wyjdź i zaczekaj do końca.
4. Sprawdź liczbę nowych raportów. W Poczcie obejrzyj raport i powtórkę, zamknij je i uruchom grę ponownie. Odczyt powinien przetrwać, saldo pozostać bez drugiej wypłaty.
5. Przy zamkniętym zleceniu anuluj rozpoczęcie następnej próby. Sprawdź zachowanie raportu i archiwum. Powtórz kontrolę czytelności w PL i EN.
