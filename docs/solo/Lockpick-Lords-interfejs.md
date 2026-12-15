# Priorytet 5 • interfejs i obsługa gry solo • widoki 44–55

[Makieta PL/EN](Lockpick-Lords-interfejs.html) działa po pobraniu pojedynczego pliku i otwarciu w przeglądarce. Zacznij bez numeru od pierwszego uruchomienia. Adresy z numerem otwierają osobne przykłady w sesji karty. Po lewej znajduje się skrót do każdego widoku na potrzeby przeglądu. W grze prowadzi do nich menu oraz opisane niżej akcje.

| Widok | Przykład kontrolny | Obraz 1280 × 720 |
|---|---|---|
| [44 · Ekran startowy](Lockpick-Lords-interfejs.html#44) | Wejdź bez zgody na statystyki | [PNG](Lockpick-Lords-interfejs-44.png) |
| [45 · Menu główne](Lockpick-Lords-interfejs.html#45) | Sprawdź dokąd prowadzi kontynuacja | [PNG](Lockpick-Lords-interfejs-45.png) |
| [46 · Nowa gra i profile](Lockpick-Lords-interfejs.html#46) | Utwórz drugą postać | [PNG](Lockpick-Lords-interfejs-46.png) |
| [47 · Zarządzanie zapisami](Lockpick-Lords-interfejs.html#47) | Odtwórz poprzedni krok z kopii | [PNG](Lockpick-Lords-interfejs-47.png) |
| [48 · Grafika, dźwięk i język](Lockpick-Lords-interfejs.html#48) | Zmień język i poziom efektów | [PNG](Lockpick-Lords-interfejs-48.png) |
| [49 · Dostępność](Lockpick-Lords-interfejs.html#49) | Porównaj skalę i napisy | [PNG](Lockpick-Lords-interfejs-49.png) |
| [50 · Powiadomienia](Lockpick-Lords-interfejs.html#50) | Otwórz wpis i sprawdź licznik | [PNG](Lockpick-Lords-interfejs-50.png) |
| [51 · Encyklopedia i pomoc](Lockpick-Lords-interfejs.html#51) | Wyszukaj hałas i przejdź do lekcji | [PNG](Lockpick-Lords-interfejs-51.png) |
| [52 · Samouczek i lekcje](Lockpick-Lords-interfejs.html#52) | Zdecyduj, czy zaczekać przy kocie | [PNG](Lockpick-Lords-interfejs-52.png) |
| [53 · Ładowanie i wskazówki](Lockpick-Lords-interfejs.html#53) | Przejdź trzy etapy odczytu | [PNG](Lockpick-Lords-interfejs-53.png) |
| [54 · Ostrzeżenia i błędy](Lockpick-Lords-interfejs.html#54) | Porównaj trzy przyczyny błędu | [PNG](Lockpick-Lords-interfejs-54.png) |
| [55 · Prywatność i dane](Lockpick-Lords-interfejs.html#55) | Wyłącz opcje i anuluj usunięcie profilu | [PNG](Lockpick-Lords-interfejs-55.png) |

## Zakres i istniejące mechanizmy

Podstawa to dokumentacja 2.4 §12.6 i §16, [LL-015](https://github.com/shivetay/ll/issues/15), [LL-024](https://github.com/shivetay/ll/issues/24), [LL-053](https://github.com/shivetay/ll/issues/53), [LL-057](https://github.com/shivetay/ll/issues/57) oraz [LL-058](https://github.com/shivetay/ll/issues/58). Dla szkolenia obowiązuje nowszy opis solo z LL-053. Jedno zadanie wprowadzające kończy się w kryjówce. Dalsza gra jest swobodna, bez kampanii i PvP.

Aktualny Boot Godota inicjalizuje minimalny profil techniczny i rozpoznaje powodzenie, odzyskanie lub błąd. W repozytorium `game/core/save_service.gd` obsługuje jeden `slot_0.json`, kontrolę schematu, SHA-256, plik tymczasowy i poprzednią kopię. `game/core/profile.gd` sprawdza zamknięty zestaw pól liczbowych. Trzy miejsca, rozszerzenie schematu, kompletna migracja i poniższe przejścia stanowią projekt. Wprowadzanie nowych pól wymaga wersjonowanego formatu oraz aktualizacji walidacji.

**Wspólna oprawa.** Horyzont Ravengradu, chłodne cienie, ciepłe okna, przedmioty na tle kamiennej ściany. Złoty przycisk wskazuje następną bezpieczną czynność. Potwierdzenie podaje obiekt i skutek. Tło nie przechwytuje dotyku podczas decyzji. Przy cofnięciu zamykaj najpierw okno, potem szczegóły i ostatni widok. Wróć do tego samego pola, przewinięcia i wybranego profilu. Sterowanie nie wymaga refleksu.

**Dane.** Instalacja pamięta język, obraz, dźwięk, dostępność, wybory prywatności i ID ostatniego profilu. Każda postać oddzielnie przechowuje postęp, stan świata, rozwój, skrzynkę, kontrakty, rezerwacje i prawa do nagród. Proces odczytu pamięta jedynie żądany profil, krok i cel powrotu. Menu, pomoc, ładowanie i zamknięta aplikacja nie przesuwają [czasu świata](Lockpick-Lords-czas-solo.md).

## 44. Zaktualizowany ekran startowy

Na tle miasta wyświetl tytuł, informację o grze offline i przyciski języka, dostępności oraz prywatności. W pierwszej kolejności odczytaj ustawienia lokalne. Do rozstrzygnięcia stanu opcjonalne usługi są wyłączone. „Do menu” działa także bez sieci, decyzji o statystykach i dostępu do alertów urządzenia. Pierwsze uruchomienie nie przyznaje jeszcze wyposażenia ani złota.

| Wynik inicjalizacji | Komunikat i działanie |
|---|---|
| Brak bohatera | Menu z wyróżnioną nową grą. Brak kontynuacji pustego profilu technicznego. |
| Poprawny zapis | Nazwa postaci i bezpieczny opis miejsca wznowienia. |
| Odczytano poprzednią kopię | Pokaż odzyskany etap i ostrzeżenie o możliwej utracie ostatniego kroku. Przejdź do 47. |
| Nieobsługiwany format lub błąd wejścia | Zachowaj dane, podaj przyczynę w 54. Pozostaw ustawienia i pomoc. |

Kontrola odbioru obejmuje start w trybie samolotowym, zmianę na EN przed wyborem profilu oraz wejście po odmowie wszystkich opcji.

## 45. Menu główne

Pierwsza karta pokazuje postać, miejsce wznowienia oraz bezpieczne saldo. Druga prowadzi do 46. Niżej dostępne są zapisy, ustawienia, pomoc, prywatność i licznik nowych wpisów. Brak poprawnej postaci usuwa „Kontynuuj”. Błędna postać dostaje drogę do diagnostyki bez automatycznego tworzenia zastępcy.

Po wybraniu kontynuacji 53 rozstrzyga priorytet. Najpierw odtwórz przerwaną operację, potem trwające odliczanie lub gotowy raport, szkolenie, aktywny szkic i w końcu kryjówkę. Licznik ukrywa zmianę złota, XP, zmęczenia i wynik. Nowy skok pozostaje zablokowany. Powrót z pomocy zachowuje kartę i nie przyjmuje zlecenia. W makiecie karta po zakończeniu szkolenia reprezentuje wejście do kryjówki.

## 46. Nowa gra i wybór profilu

Proponujemy trzy imienne miejsca lokalne. Zajęte pokazuje imię, poziom, noc świata i etap. Dotknięcie wybiera postać. Puste otwiera roboczy formularz. Gdy wszystkie są zajęte, pokaż drogę do zarządzania danymi, bez nadpisywania najstarszego. Zmiana postaci podczas nierozliczonego zapisu czeka na wynik zapisu.

1. Wybierz wolne miejsce. Nadaj imię długości 2–18 znaków. Usuń zewnętrzne spacje. Dopuszczaj litery, w tym polskie, cyfry, spacje i łączniki. Porównuj nazwy po ujednoliceniu wielkości liter. Pokaż błąd przy polu i zachowaj tekst.
2. Przejdź do wyboru pochodzenia i wyglądu. Docelowo dziewięć pochodzeń oraz podsumowanie przed startem. Makieta udostępnia dwa przykłady ekonomiczne, zwykłe 120 złota i potomka kupca 155.
3. Potwierdzenie pokazuje imię, pakiet oraz pierwszy cel. Jedna operacja przydziela nowe trwałe ID, pakiet, stan szkolenia i aktywny profil. Przerwanie przed zatwierdzeniem pozwala wrócić bez wypłaty. Powtórzenie po zapisie otwiera gotową postać.
4. Izoluj plany i kopie według ID, także po usunięciu i ponownym zajęciu tego samego miejsca. Nazwa postaci nie jest kluczem zapisu.

## 47. Kontynuowanie gry i zarządzanie zapisami

Pokaż wersję bieżącą i kopię z numerem rewizji, stan kontroli, nazwę oraz krok powrotu. Kopia służy odzyskiwaniu. Przy poprawnej wersji nie udostępniaj swobodnego cofania wyniku losowania. W makiecie „Test • uszkodzenie” ustawia odwracalną flagę, „Zakończ test” ją zdejmuje. Przywrócenie wymaga osobnego potwierdzenia.

| Stan | Postępowanie |
|---|---|
| Obie wersje poprawne | Otwórz główną. Rezerwową zachowaj do następnego udanego zapisu. |
| Brak lub uszkodzenie głównej, kopia poprawna | Zweryfikuj ID, wersję, strukturę i sumę kopii. Pokaż jej etap. Przy naprawie zachowaj dobrą kopię do ponownego odczytu naprawionej wersji. |
| Obie uszkodzone | Odizoluj miejsce, pokaż 54, pozwól wybrać inne. Bez resetowania w tle. |
| Starszy obsługiwany schemat | Migruj na kopii roboczej kolejnymi wersjami. Sprawdź spójność i dopiero podmień. Przerwanie zostawia poprzedni czytelny stan. |
| Nowszy format lub błąd dostępu | Zatrzymaj zapis. Pokaż aktualizację albo ponowienie. Bez automatycznego cofania do starej kopii. |

W grze zapisuj po każdej transakcji, rozstrzygnięciu, zmianie preferencji i przy przejściu w tło. Szkic po 2 s bez edycji oraz natychmiast przed opuszczeniem. Powiąż pliki pomocnicze z ID profilu, kontraktu i rewizją. Zapisz plik tymczasowy, opróżnij bufor, odczytaj i zweryfikuj, zachowaj dobrą poprzednią wersję, podmień i sprawdź wynik. Spójność po przerwaniu sprawdź na docelowym urządzeniu.

Zachowaj ziarno, generator, plan, ekwipunek, czas, aktywne etapy, stan lokacji i wiedzę. Gdy pozostał zatwierdzony plan bez wyniku, dokończ to samo obliczenie. Gotowy wynik, rezerwacje, nagrody i ślad zapisz przed licznikiem. Po wznowieniu odczytaj wynik bez losowania. Starszy nieodtwarzalny ślad pozostawia raport. Ostatnie dziesięć powtórek nie jest źródłem salda.

## 48. Ustawienia grafiki, dźwięku i języka

| Sterowanie | Reakcja i ograniczenie |
|---|---|
| Detale pełne / niskie | Ogranicz cząstki, refleksy i tło. Zostaw siatkę, oznaczenia i filtrowanie nearest. W makiecie zmienia się faktura. |
| Muzyka / efekty 0–100 | Niezależne suwaki i liczba. Docelowo odsłuch po puszczeniu. Zero wycisza daną grupę, napisy pozostają. |
| Wibracje | Przełącznik z opisem niedostępności na sprzęcie bez wibracji. Podczas licznika brak sygnałów ujawniających przebieg. |
| Polski / English | Zastosuj od razu bez przeładowania postaci. Imiona, wartości, terminy i wybór profilu pozostają. Przechowuj identyfikatory komunikatów i parametry. |

Proponowane ustawienia demonstracyjne to muzyka 35, efekty 65, napisy włączone, wibracje wyłączone. Zapis ustawień niezależny od wybranego miejsca. Przy awarii wróć do ostatniej zachowanej wartości i pokaż 54. Kontrola obejmuje suwak 0, wartości po wznowieniu i przełączenie języka bez postaci.

## 49. Ustawienia dostępności

Skala 100/125/150% ma natychmiastowy podgląd na przykładzie kroku planu. Na wąskim ekranie lista widoków przewija się poziomo, panele mogą przejść do jednej kolumny. Przy powiększeniu zachowaj dostęp do „Wróć”, zgody i anulowania. Docelowo obszar bezpieczny dla wycięć, minimum 48 dp, kolejność czytnika od tytułu przez kontekst do decyzji.

- Zwiększony kontrast oraz tryby barw. Uzupełnij kolory ikoną i słowem. Konflikt ma kreskowanie, cel obrys i etykietę. Sprawdź również w skali szarości.
- Duże karty powiększają pole wyboru. Lista kroków zastępuje wymóg przeciągania na osi. Zapewnij wybór, „Przenieś wcześniej”, „Przenieś później” oraz odczyt nowej pozycji.
- Napisy obejmują istotny dźwięk i kierunek w powtórce. Ograniczony ruch wyłącza drgania kamery i animacje dekoracyjne. Wynik pozostaje dostępny bez odtwarzania.
- Weryfikuj PL/EN, proporcje 16:9–21:9, jedną rękę, klawiaturę, TalkBack i zmianę skali w długim dialogu. Makieta pokazuje tekstową alternatywę i statyczny przykład, bez pełnego planera.

## 50. Centrum powiadomień

Nagłówek podaje liczbę nieprzeczytanych w bieżącym profilu. Wiersz zawiera typ, źródło, czas, stan i cel. Pokaż wszystkie lub tylko nowe. „Oznacz przeczytane” dotyczy bieżącej postaci. Pusty stan odróżnia brak zdarzeń od braku nowych. Otwarcie nie zmienia wypłaty, terminu ani stanu realizacji.

| Wpis | Cel dotknięcia | Zabezpieczenie |
|---|---|---|
| Zakończenie skoku | Raport po zakończeniu licznika | Do końca ukryj sukces, porażkę i kwoty także na ekranie blokady. |
| Termin atlasu lub obietnicy | Odpowiednia usługa albo archiwum | Sprawdź aktualność w minutach świata. Bez alarmu telefonicznego na podstawie zegara świata. |
| Gotowe zamówienie | Szczegóły odbioru | Oddziel odczyt od przekazania przedmiotu. |
| Odzyskana kopia | Widok 47 | Jedna wiadomość na rewizję naprawy. |

Klucz wpisu łączy profil, źródło, ID zdarzenia i rodzaj. Ponowienie po restarcie nie dubluje licznika. Gdy cel zniknął, zachowaj opis i link do listy. Zablokowane alerty urządzenia nie wyłączają skrzynki. Przykład atlasu w HTML prowadzi do pomocy, raport do podsumowania lekcji.

## 51. Encyklopedia i pomoc

Pole wyszukiwania nad wynikami, obok pełna karta. W grze podziel wpisy na plan, wiedzę, wyposażenie, rozwój, miasto i obsługę. Wyszukiwanie uwzględnia lokalne aliasy. Obsłuż brak wyniku, wyczyszczenie i cofnięcie do źródła. Wejście z planera zachowuje zaznaczony krok, pozycję mapy i szkic. Czytanie nie przesuwa świata ani nie odkrywa niezbadanych pomieszczeń.

Przykładowe hasła to plan B, czekanie, mgła i wiedza, hałas, próba oraz zapis i kopia. Każde tłumaczy zasadę, wskazuje akcję i kieruje do ćwiczenia lub odpowiedniego miejsca. Np. przy hałasie porównaj podłoże i tempo, potem sprawdź napisy w powtórce. Przy nieznanej mechanice ukryj sekret i wynik. Test PL „hałas” oraz EN “noise” prowadzi do tej samej karty.

## 52. Samouczek i powtarzanie lekcji

„Tajemnica zamkniętej skrzyni” zaczyna się o 21:00 pierwszej nocy w piwnicy tawerny. Nie wymaga zakupów, wybranego pochodzenia ani limitu czasu. Pierwsze szkolenie nie zwiększa F i nie zużywa doby. Zapisuj każdy ukończony krok i wejściowy stan następnego.

| Krok | Działanie | Co pozostaje po wznowieniu |
|---|---|---|
| 1 | Borys prosi o ustalenie źródła stukania | Przyjęta jedna sprawa |
| 2 | Oznacz skrzynię i śpiącego kota | Poznane obiekty i wskazówka dotycząca hałasu |
| 3 | Wypożycz zestaw szkoleniowy | Ta sama pożyczka bez ponownego wydania |
| 4 | Ułóż drogę i wybierz czekanie lub ruch | Wybrany wariant i szkic |
| 5 | Sprawdź próbę i objaśnienie planu B | Ostatni krok edycji, bez kosztu |
| 6 | Zatwierdź wykonanie | Plan i ID wizyty, bez ponownego losowania |
| 7 | Otwórz skrzynię | Odkryty mechaniczny dzięcioł, rozstrzygnięty cel dodatkowy |
| 8 | Przeczytaj raport, zwróć zestaw | Zamknięta pożyczka i rozliczenie, kryjówka bez kolejnego obowiązkowego listu |

W makiecie wybór czekania chroni sen kota. Bez innych kosztów 120 + 65 = 185 złota albo 195 po premii 10. Potomek kupca ma dodatkowe 35, czyli 220 albo 230. Zlecenie daje 42 XP, pierwsze szkolenie 58 XP, razem 100. Poziom 2, jeden wolny PU, 0/162 do następnego poziomu. Wypłatę i oznaczenie ukończenia zapisz razem. Powrót z raportu otwiera swobodny wybór w kryjówce.

Po zakończeniu udostępnij osobno czekanie, plan B, mgłę, hałas i próbę. Powtórki korzystają z odizolowanego stanu, bez złota, XP, PU, zmiany reputacji, zużycia sprzętu czy postępu kontraktów. W HTML są to karty przypominające. Docelowo pokaż zadanie praktyczne oraz „Spróbuj ponownie” i „Wróć do gry” bez warunku wygranej.

## 53. Ładowanie i wskazówki

Panorama miasta i neutralna porada po jednej stronie, po drugiej etapy odczytu, kontroli spójności i odtworzenia miejsca powrotu. Zaznacz wykonane, bieżące i oczekujące etapy symbolami i tekstem. Pokaż liczby tylko przy mierzalnym postępie. Nie przedłużaj krótkiego odczytu w celu wyświetlenia porady. W HTML użytkownik przechodzi etapy ręcznie, aby móc je sprawdzić.

Wskazówki dobieraj z odkrytych pojęć. Zmiana tekstu nie korzysta z losowania symulacji. Podczas licznika nie dobieraj wskazówki na podstawie nieujawnionego wyniku. Anulowanie przed zapisem wraca do menu. W trakcie podmiany pliku dokończ operację, potem wróć. Po przerwaniu wracaj do ostatniego trwałego kroku. Błąd przekazuje do 54 profil i identyfikator operacji. Po udanym odczycie uruchom miejsce docelowe bez drugiej wypłaty.

## 54. Potwierdzenia, ostrzeżenia i błędy

Okno decyzji zawiera nazwę postaci albo przedmiotu, skutek, koszt, termin i dwie różne akcje. Domyślne „Wróć” zachowuje stan. W grze na przycisku zatwierdzającym użyj konkretnego czasownika, np. „Przywróć kopię”. Po pierwszym naciśnięciu zablokuj ponowienie do czasu wyniku. Informację o sukcesie podawaj po zapisie.

| Przypadek | Informacja | Akcje |
|---|---|---|
| Brak miejsca | Ostatnia wersja została zachowana. Nowe zmiany czekają. | Zwolnij miejsce, ponów tę samą operację albo wróć bez porzucania szkicu. |
| Błąd odczytu | Nazwa profilu i stan kopii | Sprawdź kopię w 47 lub wybierz inne miejsce. |
| Nowszy format | Potrzebna zgodna wersja gry | Aktualizacja lub powrót bez migracji w dół. |
| Cofnięcie do kopii | Stary i odzyskiwany etap | Wróć lub świadomie przywróć wskazaną wersję. |
| Przekroczenie terminu | Dokładny termin i tracona korzyść | Wróć lub zaakceptuj skutek. |
| Usuwanie | Imię, zakres i nieodwracalność | Wróć albo usuń tylko wybrany profil. |

Nie zasłaniaj błędu kolejnym oknem. Zachowaj możliwość zmiany języka po zamknięciu. Dla diagnostyki podaj krótki kod operacji bez pełnych ścieżek, imion i zawartości zapisu. Brak internetu nie uniemożliwia lokalnej gry. Testowe przykłady w 54 nie uszkadzają plików.

## 55. Prywatność i zarządzanie danymi

Oddziel lokalny postęp, opcjonalne statystyki, raporty błędów i alerty urządzenia. Przy pierwszym starcie wszystkie trzy opcje są wyłączone. „Wyłącz opcjonalne” ma działać bez sieci, bez sankcji i powtórnego pytania przy każdym uruchomieniu. Lokalny wybór alertów i uprawnienie urządzenia są oddzielnymi stanami. Odmowa systemowa pozostawia centrum 50.

- W grze przed świadomym włączeniem nie uruchamiaj opcjonalnego zbierania ani kolejki zdarzeń. Po wycofaniu zatrzymaj daną usługę i usuń niewysłane opcjonalne zdarzenia. Gdy zapis odmowy się nie uda, utrzymaj usługę wyłączoną, pokaż błąd i wymagaj potwierdzenia stanu przed ponownym uruchomieniem.
- Wyświetl wybraną postać, liczbę zajętych miejsc, opis przechowywania i zakres usunięcia. Usuń tylko wskazany profil wraz z jego kopią, plikami roboczymi, planami, śladami, skrzynką i lokalnymi przypomnieniami. Zachowaj wybory instalacji i pozostałe profile. Zablokuj odtworzenie skasowanego profilu z kopii. Przy przerwaniu dokończ usunięcie według zapisanego znacznika przed pokazaniem profili.
- Po ostatnim usunięciu menu oferuje nową grę. Lokalna operacja nie dotyczy zewnętrznego konta ani danych serwerowych. Makieta nie łączy się z usługami, nie prosi o uprawnienia systemowe i usuwa tylko dane demonstracyjne z bieżącej sesji.

## Jak odtworzyć test

1. Otwórz HTML bez numeru. Utwórz Sowę, przejdź dwa kroki, odśwież. W 47 zasymuluj uszkodzenie. Anuluj, następnie przywróć kopię. Wrócisz do stanu po pierwszym kroku.
2. Przejdź 53 i dokończ szkolenie z czekaniem. Sprawdź 195 złota, lekcję bez wypłaty i odczyt wpisu. Utwórz drugą postać jako potomka kupca. Bez czekania otrzymasz 220 złota.
3. W 55 włącz opcje, wyłącz je zbiorczo i odśwież. Anuluj usuwanie, potem usuń drugą próbkę. Pierwsza zachowuje 195 złota. W 49 ustaw 150% i kontrast, w 51 wyszukaj “noise” po przełączeniu na EN.
4. Adres z końcówką `?qa` uruchamia kontrole na osobnych danych. Wynik jest w stopce. Scenariusz dodatkowy odtwarza kopię sprzed wypłaty i sprawdza ponowne zamknięcie z 185 złota i jednym wpisem.

**Granice prototypu.** Dane żyją w sesji karty, jeśli przeglądarka dopuszcza zapis. Czynności ładowania, awarii i samouczka są skrócone. Ustawienia dźwięku, wibracji i alertów zapisują wybór bez używania sprzętu. Makieta nie wykonuje migracji plików Godota, symulacji skoku ani operacji na prawdziwym profilu. Na urządzeniach pozostają do sprawdzenia przerwania zapisu, uprawnienia, brak miejsca, bezpieczne marginesy, TalkBack, zachowanie po aktualizacji i faktyczne wyłączenie usług opcjonalnych.
