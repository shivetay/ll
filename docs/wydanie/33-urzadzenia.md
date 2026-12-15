# 33. Testy urządzeń i przerwań

[Plan wydania](README.md) · LL-002, LL-013, LL-031, LL-057, LL-064, LL-065, LL-066, LL-067, LL-072

Podstawą jest [macierz wykonania](urzadzenia.csv). Wszystkie wiersze startują jako NOT_RUN. Wypełnij po jednej kopii dla każdego rzeczywistego modelu, wariantu i buildu. Pole device_class opisuje profil do znalezienia. W dowodzie zapisz model, Android, RAM, ABI, GPU, odświeżanie, rozdzielczość, gęstość, wycięcie, preset i stan zasilania. Bez numeru seryjnego.

## Dobór urządzeń

| Profil | Minimalna rola w próbie |
|---|---|
| A • słaby ARM64, 16:9 | Najstarszy osiągalny system z zakresu docelowego, mało pamięci, 30 FPS, brak miejsca, 150% tekstu |
| B • średni ARM64, 19,5:9 | 60 FPS, szybka edycja planu, słuchawki, tło i powrót |
| C • szeroki ARM64, 21:9 | Wycięcie po obu stronach, gest Wstecz, obrót między orientacjami poziomymi, EN |
| D • środowisko 16 KB | Potwierdzony rozmiar strony, start silnika, wczytanie wszystkich bibliotek i pełny skok |
| E • poprzednia wersja ze sklepu | Instalacja in-place N−1 → N z właściwym podpisem, drugi start, odczyt kopii i historii |

Jeden telefon może spełniać kilka ról po zapisaniu dowodu. Emulator uzupełnia pokrycie wersji i konfiguracji, fizyczny sprzęt jest podstawą prób dotyku, termiki i rzeczywistej płynności. MinSdk 26 jest założeniem projektu do porównania z manifestem wydania. Nie deklaruj obsługi niedostępnej konfiguracji na podstawie samego ustawienia eksportu.

## Przebieg serii

1. Czysta instalacja i uruchomienie offline, odmowa zgód, wybór PL lub EN, szkolenie i powrót. Po ponownym starcie ten sam etap. Następnie aktywna umowa, edycja planu, próba, wykonanie, wynik, roszczenie, powtórka.
2. Przerwij osobno na szkicu, po utrwaleniu zamiaru, po publikacji wyniku, w ostatniej sekundzie odliczania, przed i po odbiorze. Rozróżnij przejście w tło, zakończenie procesu oraz restart urządzenia. Po wznowieniu porównaj spójność rewizji, czas, liczbę wizyt, stan przedmiotów i kwotę przyznaną tylko raz. Przy utracie ciągłości zegara odczytaj gotowy raport.
3. Na izolowanym profilu przygotuj kontrolowany brak miejsca i wadliwą kopię. Sprawdź odmowę bez częściowej opłaty. Przywróć miejsce i powtórz to samo żądanie. Nie usuwaj prawdziwego profilu testera ani danych innych aplikacji.
4. Uruchom [profil 20](../produkcja/20-wydajnosc.md) z wyłączonym panelem. Mierz czasy klatek, próbę ≤300 ms, prognozę ≤2500 ms, generowanie p95 ≤1500 ms i rozmiar bazowy <150 MB. Oznacz brakujące pomiary. Wyłącz z oceny wyłącznie jawnie opisane rozgrzewki.
5. Oddzielny przebieg na ścieżce Play. Przed aktualizacją zachowaj kontrolny stan N−1. Aktualizacja bez odinstalowania. Zmiana podpisu tymczasowego debug nie jest testem migracji. Sprawdź urządzenie z 16 KB według [instrukcji Androida](https://developer.android.com/guide/practices/page-sizes), zapisz faktyczny rozmiar strony i wynik kontroli bibliotek.

Werdykty PASS, FAIL, BLOCKED lub NOT_RUN. Obowiązkowy wiersz bez dowodu nie przechodzi odbioru. Każdy FAIL łączy się z numerem błędu i powtórką na poprawionym buildzie. Utrata danych, podwojenie wypłaty, brak startu lub niemożność dalszej gry wstrzymują RC.
