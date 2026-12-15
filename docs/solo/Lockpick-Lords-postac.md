# Księga postaci • priorytet 2 • widoki 11–18

[Uruchom lokalnie](Lockpick-Lords-postac.html). Pobierz katalog docs/solo i otwórz plik w przeglądarce. GitHub pokazuje kod. Domyślna sesja zaczyna się na karcie Runy. Odnośniki do poszczególnych ekranów mają własne klucze sesji. Nawigacja wewnątrz pliku zachowuje jeden profil.

| Nr | Widok | Przykład | Obraz |
|---|---|---|---|
| 11 | Karta postaci | [HTML](Lockpick-Lords-postac.html#11) | [PNG](Lockpick-Lords-postac-11.png) |
| 12 | Drzewko umiejętności | [HTML](Lockpick-Lords-postac.html#12) | [PNG](Lockpick-Lords-postac-12.png) |
| 13 | Szczegóły umiejętności | [HTML](Lockpick-Lords-postac.html#13) | [PNG](Lockpick-Lords-postac-13.png) |
| 14 | Awans poziomu | [HTML](Lockpick-Lords-postac.html#14) | [PNG](Lockpick-Lords-postac-14.png) |
| 15 | Przebudowa umiejętności | [HTML](Lockpick-Lords-postac.html#15) | [PNG](Lockpick-Lords-postac-15.png) |
| 16 | Aktywne efekty | [HTML](Lockpick-Lords-postac.html#16) | [PNG](Lockpick-Lords-postac-16.png) |
| 17 | Tytuły i personalizacja profilu | [HTML](Lockpick-Lords-postac.html#17) | [PNG](Lockpick-Lords-postac-17.png) |
| 18 | Reputacja osobista | [HTML](Lockpick-Lords-postac.html#18) | [PNG](Lockpick-Lords-postac-18.png) |

## Założenia wersji solo

Po jednym zadaniu szkoleniowym gracz wraca do kryjówki i sam wybiera kolejne działania. Rozwój jest niezależny od kampanii i PvP. Stosujemy dziewięć ścieżek z [LL-033](https://github.com/shivetay/ll/issues/33), [katalog zdolności](https://github.com/shivetay/ll/issues/33#issuecomment-7691604819), [próby](https://github.com/shivetay/ll/issues/33#issuecomment-7691805749), [progresję solo](Lockpick-Lords-progresja-solo.md), [zasady reputacji](Lockpick-Lords-reputacja-solo.md) i [karty akcji](Lockpick-Lords-karty-akcji.md). Starsze pięć gałęzi w BACKLOG.md i PU za rozdziały nie obowiązują w tym projekcie. Układ interfejsu, częściowy zwrot stopni, prezentacja symboli i profil testowy to propozycje do oceny.

**Wspólna obsługa.** Poziomy ekran 1280 × 720, ciemny kamień i miedź, portret w pikselach, ograniczona paleta, wyróżnienie bieżącej ścieżki. Na górze poziom, dostępne PU, reputacja R, rozgłos H i złoto. Po lewej nawigacja, pośrodku podgląd, z prawej szczegóły i działania. W drzewku daj więcej miejsca siatce. Węższy ekran przenosi zakładki nad kartę. W grze zapewnij wariant jednej kolumny, przewijanie bez utraty fokusu, tekst PL/EN, nazwy przy ikonach, przyciski min. 48 dp, przerwy 8 dp i odpowiedniki bez animacji. Dla czytnika odczytaj ścieżkę, stopień, nazwę, koszt, stan, brakującą przesłankę i skutek.

**Przepływ.** Z podsumowania przejdź do właściwej ścieżki, wybierz stopień, przeczytaj zmianę, zatwierdź i wróć bez rozpoczynania skoku. Raport kieruje do 14 po awansie i 18 po zmianie rangi. Trener otwiera 15. Z planera otwieraj szczegóły brakującego wymagania z możliwością powrotu do szkicu. Dotknięcie niedostępnego węzła nadal otwiera opis. Domyślne „Wróć” w potwierdzeniu nie pobiera opłaty. Przy wizycie makieta blokuje zmiany profilu do zakończenia testu.

## 11. Karta postaci

**Przykład.** Runa, Dziecko ulicy, L18, 10 600 XP, R1490, H24, 1600 złota. Poziom zaczyna się od 9484 XP, następny od 10 714. Pasek pokazuje 1116/1230, brakuje 114. Źródła PU to 17 za awanse, 3 za poziomy 5/10/15 i 3 za pierwsze awanse gildii. Ukrywanie V kosztowało 9, Przebiegłość III 4, Zręczność IV 6. Z 23 zostały 4. Próba Szarego Kruka jest zaliczona. Można kupić Ducha lub zainwestować punkty gdzie indziej.

- **Tożsamość.** Portret, imię, tytuł, pochodzenie, stała cecha i aktualna ranga. Uliczny instynkt zmniejsza hałas ruchu o 5%. Każde z dziewięciu pochodzeń może kupić wszystkie stopnie. Jednorazowych prezentów i zaufania nie naliczaj po zmianie tytułu.
- **Statystyki wyprawy.** Pokaż bazę, źródła, wynik po ograniczeniu i niewykorzystaną część. W przykładzie widoczne są hałas, liczba reguł planu B, limit mikstur, tożsamości, wybrane synergie i mistrzostwa. W grze rozwiń również udźwig, torbę, skutki F, kondycję sprzętu i porównanie zestawów.
- **Sprzęt.** Założenie lub zdjęcie płaszcza zmienia sylwetkę i źródła hałasu. Wizerunek nagrody w Sali Legend pozostaje. Przejście do [magazynu](Lockpick-Lords-magazyn.md) powinno zachować ID przedmiotu. Osobny demonstrator magazynu ma własny stan.
- **Granice.** Standardowy test 5–95%, maks. 4 reguły awaryjne, 7 miejsc, udźwig 10, 3 przedmioty mistrzowskie i 1 mityczny. Bazowa reguła B i próba na sucho są dostępne każdemu. Oddziel automatyczne zaliczenia od testów procentowych.

## 12. Drzewko umiejętności

Dziewięć poziomych ścieżek, każda po sześć stopni. Znany węzeł ma znacznik ✓, dostępny jest złoty i pokazuje cenę, zablokowany ma przerywaną krawędź. Kolor uzupełnia tekst. Dotknięcie dowolnego węzła prowadzi do 13. Wynik oblicz z poziomów ścieżek po każdej zmianie. Nie zapisuj osobno 54 sprzecznych flag.

| Stopień | Nazwa | Koszt PU | Suma | Warunek |
|---|---|---:|---:|---|
| I | Nowicjusz | 1 | 1 | Dostępny bez klasy |
| II | Uczeń | 1 | 2 | I |
| III | Czeladnik | 2 | 4 | II |
| IV | Specjalista | 2 | 6 | III, próg synergii z drugim IV |
| V | Ekspert | 3 | 9 | IV, otwiera bezpłatną próbę |
| VI | Mistrz | 4 | 13 | V i zaliczona właściwa próba |

Pełne drzewo kosztuje 117 PU. Budżet 40 pozwala na trzy pełne gałęzie i jeden dodatkowy punkt albo jedno mistrzostwo i trzy gałęzie V. Nauczyciel nie wymaga zaufania, wykupienia lekcji ani rozbudowy sali, aby rozpocząć próbę. [Trening](Lockpick-Lords-trening.md) daje formę i ewentualne XP według własnego limitu.

## 13. Szczegóły umiejętności

Na karcie umieść nazwę i numer stopnia, wymaganą poprzednią zdolność, koszt bieżący, sumę w ścieżce, stan wiedzy, powiązane akcje, mentora oraz nagrodę próby. Przełączniki I–VI służą wyłącznie do porównania. Jeżeli gracz nie spełnia wymagań, pokaż najbliższy brak oraz drogę do jego usunięcia. Zakup sprawdza aktualny profil ponownie po potwierdzeniu i odlicza wyłącznie koszt wybranego stopnia. Niższe zdolności pozostają.

**Przykład.** Runa może zapłacić 4 PU za Ducha. Wtedy ma 0 wolnych PU. Może też podnieść Przebiegłość z III na IV za 2 PU i zachować 2. Próba odblokowuje prawo do VI, tytuł i nagrodę. Nabycie VI nie daje drugiej kopii przedmiotu. Przycisk testowy „zalicz próbę” zapisuje tylko uprawnienie i tytuł, bez rozliczania złota, R i XP.

### Katalog 54 zdolności

#### 1. Ukrywanie • Szary Kruk

| Stopień | Zdolność | Skutek |
|---|---|---|
| I | Cichy krok | Hałas ruchu −15%. |
| II | Dziecko nocy | Widoczność w cieniu −20%. |
| III | Wstrzymany oddech | Wydłuża czas pozostawania w ukryciu bez wzrostu podejrzliwości. |
| IV | Miękkie lądowanie | Zmniejsza hałas wspinaczki i zeskoków. |
| V | Zniknięcie | Dodaje reakcję awaryjną pozwalającą schować się w dostępnej kryjówce. |
| VI | Duch | Raz na skok pierwsze zauważenie w półmroku wywołuje jedynie podejrzenie. |

Próba „Człowiek, którego nie było”. Relikt • Płaszcz Szarego Kruka. Tytuł • Niewidzialny.

#### 2. Przebiegłość • Lis

| Stopień | Zdolność | Skutek |
|---|---|---|
| I | Niewinna mina | Podejrzliwość NPC rośnie o 15% wolniej. |
| II | Małe kłamstwo | Odblokowuje wymówki podczas kontroli. |
| III | Człowiek wielu twarzy | Umożliwia korzystanie z przebrań. |
| IV | Fałszywy trop | Pozwala skierować uwagę NPC na inne wydarzenie. |
| V | Fałszerz | Umożliwia tworzenie falsyfikatów dokumentów i podmianę przedmiotów w kontraktach. |
| VI | Mistrz mistyfikacji | Umożliwia zaplanowanie dwóch tożsamości podczas jednego skoku. |

Próba „Bal tysiąca twarzy”. Relikt • Maska Lisa. Tytuł • Człowiek tysiąca twarzy.

#### 3. Siła • Wielki Bruno

| Stopień | Zdolność | Skutek |
|---|---|---|
| I | Mocny grzbiet | Udźwig +20%. |
| II | Krzepkie ramiona | Mniejsza kara do prędkości przy obciążeniu. |
| III | Siłacz | Umożliwia przesuwanie ciężkich obiektów na mapie. |
| IV | Żelazny chwyt | Umożliwia wspinaczkę z ciężkim łupem. |
| V | Niezmordowany | Zmniejsza skutki zmęczenia i przeciążenia. |
| VI | Niedźwiedzia siła | Pozwala wynieść jeden ponadgabarytowy przedmiot, np. posąg lub skrzynię. |

Próba „Ciężar królestwa”. Relikt • Pas Tytana. Tytuł • Góra mięśni.

#### 4. Mechanizmy i pułapki • Trybik

| Stopień | Zdolność | Skutek |
|---|---|---|
| I | Techniczne oko | Zwiększa szansę rozpoznania mechanizmu podczas zwiadu. |
| II | Złota rączka | Czas interakcji z mechanizmami −20%. |
| III | Rozbrajanie | Odblokowuje specjalistyczny wariant A11. Podstawowe obejście pozostaje dostępne. |
| IV | Konstruktor | Umożliwia wytwarzanie dodatkowych wabików i urządzeń użytkowych. |
| V | Odzysk | Pozwala odzyskać komponenty po udanej interakcji. |
| VI | Mistrz mechanizmów | Raz na skok pozwala ponowić nieudany test mechanizmu bez zużycia dodatkowego narzędzia. |

Próba „Serce zegarmistrza”. Relikt • Monokl Zegarmistrza. Tytuł • Architekt mechanizmów.

#### 5. Alchemia • Matka Piołun

| Stopień | Zdolność | Skutek |
|---|---|---|
| I | Zielarz | Udostępnia podstawowe receptury. |
| II | Destylacja | Czas działania eliksirów +25%. |
| III | Oszczędny warzelnik | 25% szans na dodatkową porcję. |
| IV | Eksperymentator | Udostępnia zaawansowane receptury. |
| V | Synergia | Pozwala utrzymać działanie dwóch różnych eliksirów jednocześnie. |
| VI | Kamień filozoficzny | Pozwala przygotować jedną ulepszoną miksturę przed skokiem. |

Próba „Piąta esencja”. Relikt • Fiolka Pierwszego Alchemika. Tytuł • Arcymag mikstur.

#### 6. Inteligencja • Archiwista

| Stopień | Zdolność | Skutek |
|---|---|---|
| I | Spostrzegawczość | Zwiad ujawnia dodatkowy fakt. |
| II | Dobra pamięć | Informacje pozostają aktualne dłużej. |
| III | Plan B | Dodaje jedną regułę awaryjną w planerze. |
| IV | Analityk | Zawęża przedziały szans na podstawie zebranych informacji. |
| V | Przewidywanie | Porównuje dwie prognozy w jednej próbie. Podstawowy plan B pozostaje dostępny dla wszystkich. |
| VI | Geniusz zbrodni | Dodaje dwie kolejne reguły awaryjne i wskazuje najbardziej ryzykowny etap planu. |

Próba „Partia z królem”. Relikt • Notatnik Archiwisty. Tytuł • Wielki Strateg.

#### 7. Charyzma • Lady Violetta

| Stopień | Zdolność | Skutek |
|---|---|---|
| I | Dobry rozmówca | Ceny informacji −10%. |
| II | Targowanie | Korzystniejsze ceny zakupu i sprzedaży. |
| III | Perswazja | Odblokowuje dodatkowe opcje dialogowe. |
| IV | Znajomości | Zapewnia dostęp do informatorów i specjalnych zleceń. |
| V | Urok osobisty | Zwiększa skuteczność negocjacji i przekonywania NPC. |
| VI | Srebrny język | Raz na skok umożliwia dodatkową próbę wyjaśnienia obecności w sytuacji społecznej. |

Próba „Cena jednego słowa”. Relikt • Sygnet Lady Violetty. Tytuł • Książę salonów.

#### 8. Ślusarstwo • Stary Klucz

| Stopień | Zdolność | Skutek |
|---|---|---|
| I | Uczeń ślusarza | +5 p.p. do testów ślusarstwa. |
| II | Pewna dłoń | Ogranicza zużycie wytrychów. |
| III | Czucie zapadek | Dodaje próbę otwarcia w ramach zaplanowanej akcji. |
| IV | Klucznik | Udostępnia kopiowanie kluczy w warsztacie. |
| V | Precyzja | Czas otwierania zamków −30%. |
| VI | Król zamków | Automatycznie zalicza najprostsze zamki i daje premię do zaawansowanych. |

Próba „Skarbiec siedmiu zamków”. Relikt • Złoty Klucz. Tytuł • Pan siedmiu zamków.

#### 9. Zręczność • Ruda Kotka

| Stopień | Zdolność | Skutek |
|---|---|---|
| I | Lekkie palce | Premia do kradzieży kieszonkowej. |
| II | Równowaga | Udostępnia trudniejsze przejścia terenowe. |
| III | Akrobata | Odblokowuje trasy po dachach. |
| IV | Zwinne dłonie | Skraca czas interakcji z przedmiotami. |
| V | Kieszonkowiec | Umożliwia podmianę przedmiotów w ekwipunku NPC. |
| VI | Człowiek kot | Udostępnia wyjątkowe przejścia akrobatyczne i dodatkową reakcję po nieudanym teście wspinaczki. |

Próba „Dziewięć żyć”. Relikt • Buty Rudej Kotki. Tytuł • Król dachów.

Wartości nieokreślone liczbowo pozostają do kalibracji w LL-068. Dla A11 stosuj specjalistyczny wariant od III. Inteligencja III dodaje jedną regułę, VI jeszcze dwie. Przy A08 najłatwiejszy wariant może zostać zaliczony bez rzutu. Obowiązujące limity działają na końcu. Nazwa „Synergia” na Alchemii V oznacza pojemność dwóch różnych efektów mikstur i nie zajmuje miejsca w kombinacjach ścieżek.

## 14. Awans poziomu

Po wypłacie pokaż łączną zmianę XP, poziom przed i po, przekroczone progi, nowe PU, odblokowania i pozostały dystans. Gracz może wydać punkty od razu lub zostawić je. Zamknięcie okna niczego nie cofa. Zbiorcza wypłata z kilkoma progami daje jedno podsumowanie i jeden wpis w kronice.

- Poziom 1 startuje od zera. Samouczek daje 42 + 58 XP raz. Poziom 2 wymaga 100. Do następnego poziomu potrzeba 3 × (30 + 12L) na L2–5, 4 × na L6–15 i 5 × na L16–29. [Pełna tabela](Lockpick-Lords-progresja-solo.md) jest podstawą kontroli.
- Oblicz nowy poziom z całkowitych XP. PU z poziomów = L − 1 + floor(L/5). Dodaj liczbę pierwszy raz osiągniętych wyższych rang. Nie dodawaj PU za rozdziały, odczyt raportu, wyposażenie, trening ani zakup VI.
- Przykład L2 przy 250 łącznych XP to 150/162. Dodaj 220. Wynik 470 XP daje L4, 10/234 i dwa nowe PU. Kolejne 224 XP dają L5 i dwa punkty, bo jest to również próg premiowy.
- L30 od 28 204 XP pokazuje MAX. Zachowaj dalsze XP w statystykach. Brak kolejnych punktów za nadwyżkę. Gracz bez zdobytych rang ma wtedy 35 PU, a awans do Legendy daje łącznie 40. Utrata rangi nie obniża tego budżetu.

## 15. Przebudowa umiejętności

U trenera lewa kolumna wyświetla dziewięć par „obecny → zachowany”. Minus zdejmuje ostatni stopień, plus przywraca wyłącznie stopnie z pierwotnego profilu. „Wyzeruj szkic” zaznacza pełny zwrot. „Cofnij szkic” przywraca pierwotną konfigurację. W demonstracji wyjście z zakładki odrzuca szkic. W grze przy zmianach pokaż ostrzeżenie o odrzuceniu. Zakup nowej ścieżki następuje po zwrocie.

1. Zlicz różnicę faktycznie wydanych PU. W przykładzie stosujemy tabelę kosztów skumulowanych. Docelowo historyczne koszty zapisuj przy zakupie. Darmowe cechy i nagrody nie podlegają zwrotowi.
2. Pierwsza zaakceptowana przebudowa jest bezpłatna. Następne kosztują 50 × bieżący poziom za całą zmianę. Przy L18 to 900 złota. Pusty szkic, anulowanie, brak środków i aktywna wizyta nie zmieniają licznika. Zmiana poziomu przy otwartym potwierdzeniu wymaga ponownej wyceny.
3. Pokaż usuwane zdolności i powiązania. Ukrywanie V → III daje 5 PU i wyłącza „Cień na dachach”. Przebiegłość poniżej III unieważnia rolę A19, poniżej VI drugą tożsamość. Spadek Alchemii poniżej V wymaga wyboru jednej mikstury. Mniejsza liczba reguł B, udźwig lub utrata karty oznaczają konflikt w szkicu.
4. Zachowaj przedmioty, receptury, tytuły, próby, osiągnięcia, zasoby, XP i rangi. Nie niszcz niezgodnych zestawów. Wskaż plan wymagający korekty. Przy braku miejsca na zdjętą rzecz poproś o wybór magazynu przed zapisem. Nie pobieraj opłaty za nieukończoną zmianę.
5. Zapisz stopnie, złoto, zwrot PU, aktywne synergie i konflikty razem. Po pełnym zwrocie w profilu startowym pozostają 23 PU, oznaka zaliczonej próby i tytuł Niewidzialny. Powrót do VI wymaga odtworzenia I–V i ponownej zapłaty 4 PU, bez powtarzania próby.

## 16. Aktywne efekty i synergie

Dla każdego efektu pokazuj źródło, wartość, jednostkę, moment końca i zastosowanie. Rozdziel stałe cechy, udział sprzętu, jednorazową formę, wypoczynek, wpływ F i czasowe mikstury. Licz bazę, następnie dodatki i mnożniki danego parametru, na końcu limit. Zmiana hałasu o procent nie oznacza dodatkowych punktów procentowych w teście. Efekt nieaktywny lub wykorzystany pozostaw do wglądu z wyjaśnieniem.

| Źródło przykładu | Wartość | Koniec działania |
|---|---:|---|
| Uliczny instynkt | −5% hałasu | Stała cecha |
| Cichy krok | −15% | Utrata stopnia I |
| Płaszcz Szarego Kruka | −6% | Zdjęcie lub utrata sprawności |
| Napar Cichego Kroku | −35% | Od minuty 20, z Destylacją od 25 |
| Forma Ukrywania z sali IV | +6 pp | Koniec najbliższej rzeczywistej wizyty |
| F52 | −3 pp, +5% czasu | Zmiana przedziału zmęczenia |

W tym przykładzie źródła redukcji sumują się do 61%. Po limicie pozostaje 55%, nadmiar 6 pp. Po wygaśnięciu naparu pozostaje 26%. Zdejmując płaszcz przed wygaśnięciem można zobaczyć, jak znika nadmiar bez zmiany końcowego wyniku. Podgląd minuty nie przewija zegara świata. Test o bazie 67% z formą i F52 daje 70%, bez formy 64%. Dla Siły V docelowo stosuj połowę kar F według zasad akcji. Przykład licznika w makiecie ilustruje stały przypadek F52.

Właściwa wizyta rezerwuje ID formy, odpoczynku i wybranych efektów. Przejście na B nie odnawia premii. Zwiad, próba i powtórka nie zużywają formy. Dwa różne efekty mikstur wymagają Alchemii V. Ponowienie tego samego efektu wymaga potwierdzenia utraconego czasu, bez sumowania mocy. Szczegóły jakości i czasu w [laboratorium](Lockpick-Lords-laboratorium.md).

### 15 kombinacji

Wymagane co najmniej IV w obu ścieżkach. Odblokowanie jest bezpłatne, wybór jawny. Do trzech aktywnych naraz, w grze do czterech z odpowiednią Koroną. Gdy zabraknie miejsca, wskaż co trzeba odpiąć. Zmiana nie przelicza wstecz wcześniejszych transakcji. Efekt przygotowania musi być zaznaczony przed usługą.

| Para | Nazwa | Zastosowanie |
|---|---|---|
| Ukrywanie + Zręczność | Cień na dachach | Cichy ruch po dachach. |
| Ukrywanie + Alchemia | Widmo | Dłuższe działanie mikstur skradania. |
| Ukrywanie + Ślusarstwo | Cichy włamywacz | Mniejszy hałas przy interakcji z zamkami. |
| Przebiegłość + Charyzma | Mistrz oszustwa | Unikalne tożsamości i dialogi. |
| Inteligencja + Przebiegłość | Intryga | Dodatkowy wariant przygotowania wydarzenia miejskiego. |
| Inteligencja + Mechanizmy i pułapki | Inżynier | Dokładniejsza analiza urządzeń podczas zwiadu. |
| Inteligencja + Alchemia | Eksperymentator | Dostęp do unikalnych receptur. |
| Siła + Zręczność | Atleta | Mniejsze ograniczenia akrobatyki przy obciążeniu. |
| Siła + Mechanizmy i pułapki | Rzemieślnik | Wytwarzanie ulepszonych narzędzi. |
| Siła + Ukrywanie | Cichy olbrzym | Mniejszy hałas przy transporcie ciężkiego łupu. |
| Charyzma + Inteligencja | Negocjator | Dodatkowe warunki kontraktu do wyboru. |
| Charyzma + Zręczność | Iluzjonista | Unikalne akcje podczas festynów i przyjęć. |
| Ślusarstwo + Mechanizmy i pułapki | Zegarmistrz | Premia do złożonych interakcji technicznych. |
| Alchemia + Siła | Mutant | Silniejsze działanie eliksirów fizycznych. |
| Alchemia + Charyzma | Nadworny alchemik | Ekskluzywne zlecenia i kontakty. |

## 17. Tytuły i personalizacja profilu

Portret, pole przydomka, ramka i symbol mają podgląd przed zapisem. „Cofnij” przywraca ostatni zatwierdzony wygląd. Tytuł można ukryć. Niedostępny element podaje warunek, bez pobierania złota i PU. Symbol Kruka, Gwiazdy lub Księżyca widać na zapięciu płaszcza. Wizerunek profilu nie zmienia roli w zleceniu ani premii sprzętu.

| Różne zaliczone próby | Tytuł | Nagroda lub dostęp |
|---|---|---|
| 1 | Uczeń mistrza | Sala Legend |
| 3 | Człowiek wielu talentów | Srebrna ramka |
| 5 | Wielki złodziej | Wygląd kryjówki |
| 7 | Bohater półświatka | Złota ramka |
| 9 | Legenda dziewięciu | Jeden list w kryjówce |

Dziewięć tytułów indywidualnych opisano przy ścieżkach. „Lockpick Lord” wymaga osobnego zaliczenia dobrowolnego wyzwania „Dziesiąty mistrz”. Samo 9/9 odblokowuje list. Nie wymusza dalszej fabuły. Obecna ranga gildii, najwyższa ranga i tytuł to różne pola. Ponowienie próby, zmiana zestawu, spadek R i przebudowa nie odbierają odznak. W grze zachowaj wybrany tytuł przez stabilne ID również po zmianie języka.

## 18. Reputacja osobista

Pokaż R, obecną i najwyższą rangę, dystans do awansu, granicę utrzymania i limit zleceń K. Obok pokaż rozgłos H oraz skutki dla nowych ofert i zakupów. Historia zmiany w grze powinna zawierać źródło, kwotę przed i po, informację o pierwszym PU i skrót do raportu. Zaufanie konkretnego NPC oraz czujność lokalna nie zmieniają się automatycznie przy zmianie R.

| Ranga | Awans od | Zachowaj od | Maks. K | Przykład |
|---|---:|---:|---:|---|
| Pętak | 0 | 0 | 5 | Dostęp do podstawowych usług |
| Kieszonkowiec | 100 | 85 | 5 | Pierwsze eliksiry i przebrania |
| Włamywacz | 300 | 255 | 10 | Specjalistyczne wyposażenie |
| Rabuś | 700 | 595 | 15 | Zaawansowane usługi |
| Mistrz cienia | 1500 | 1275 | 22 | Dodatkowa oferta |
| Legenda | 3000 | 2550 | 30 | Najtrudniejsze kontrakty |

Po zmianie R przejdź wszystkie przekroczone progi. Spadek następuje dopiero poniżej 85% progu posiadanej rangi. R255 zachowuje Włamywacza, R254 odbiera rangę. R299 nie przywraca jej, R300 przywraca bez drugiego PU. W przykładzie R1490 +10 daje awans do Mistrza cienia i 1 PU. Jeżeli w jednej operacji osiągnięto kilka nowych rang, przyznaj po jednym PU za każdą. R ma dolną granicę 0, nadwyżka ponad 3000 zostaje. Wcześniej podpisane umowy zachowują uprawnienia. Zapewnij drogę do dokończenia trwającej umowy nawet przy utracie dostępu do nowego zakupu.

| H | Stan | Sklep / informator dla bazy 100 | Wpływ |
|---|---|---|---|
| 0–24 | Nieznany | 100 / 100 | Standard |
| 25–49 | Zauważony | 110 / 110 | Zmiana obsady wybranych map |
| 50–74 | Poszukiwany | 120 / 200 | Poprzedni efekt i rozpoznanie stroju ×1,25 |
| 75–100 | List gończy | 130 / 200 | Poprzednie skutki oraz do trzech ofert bez nowych pilnych |

H ogranicz do 0–100. Przy wycenie uwzględnij rabat do 20%, potem jeden właściwy mnożnik i zaokrąglenie w górę. Bez podwyżki skupu, grzywny i urzędowej redukcji. Każde 1440 aktywnych minut obniża H o 3. Zaliczenie na przynajmniej dwie sakiewki odejmuje 8 raz. W ratuszu redukcja do 20 kosztuje 30 × L. Nie naliczaj przy H0. Sterowanie progami na ekranie jest testem bez transakcji.

## Profil, zapis i integracja

Zapis wersjonuje ID postaci, pochodzenie, całkowite XP, nagrodzone progi, poziomy dziewięciu ścieżek, koszty zapłacone, identyfikatory prób, liczbę przebudów, wybrane synergie, tytuły i wygląd, R, rangę bieżącą i najwyższą, H oraz rezerwacje efektów. Sprawdź spójność budżetu przy wczytaniu. Nadwyżka lub brak historycznego wpisu wymaga diagnostyki przed wydaniem PU. Sam poziom nie wystarcza do odtworzenia dawnych wydatków.

W profilu gry nadawaj każdej operacji własne ID. Podpisz wersję profilu i cennika, sprawdź je po potwierdzeniu, zapisz wszystkie zmiany jednocześnie, dopiero potem pokaż animację. Powtórzenie zwraca pokwitowanie. Testuj przerwanie przed i po zapisie, migrowanie z kopii oraz odczyt nowszej nieznanej wersji bez nadpisywania. Przy migracji pięciu dawnych gałęzi zachowaj kopię, oddziel zatwierdzone mapowania od nierozstrzygniętych i nie twórz dodatkowych PU na podstawie samych nazw. Migracja i przeliczniki wymagają decyzji przed wdrożeniem.

## Scenariusze odbioru

1. **11** • Sprawdź 19/23 wydanych i 4 dostępne. Zdejmij płaszcz. Przy aktywnej miksturze redukcja nadal wynosi 55%.
2. **12** • Odwiedź 54 węzły. Zablokowany nadal otwiera kartę. Sprawdź koszty 13 za gałąź i 117 za wszystkie.
3. **13** • Kup Ducha po anulowanej próbie zakupu. Oczekuj 0 PU. Dla każdej gałęzi sprawdź osobno blokadę V → VI, zaliczenie bez wydania punktów i zakup za 4.
4. **14** • Wczytaj L2 i dodaj 220. Sprawdź L4 i 10/234. Przy L30 bez rang 35, po zdobyciu wszystkich rang 40 PU.
5. **15** • Anuluj, wyzeruj i zatwierdź. Po darmowej przebudowie kup I, powtórz reset za 900 i sprawdź brak środków na następną zmianę przy saldzie 700.
6. **16** • Sprawdź 61 → 55 → 26, odpięcie synergii i limit trzech. Włącz wizytę testową, sprawdź blokadę edycji, po zakończeniu formę zużytą raz.
7. **17** • Wybierz dostępny tytuł i symbol, anuluj, zatwierdź ponownie. Zweryfikuj blokadę złotej ramki poniżej siedmiu prób i tytułu końcowego przed dodatkowym wyzwaniem.
8. **18** • Sprawdź R255/254/299/300 i R2550/2549/3000, wszystkie granice H, utrzymanie najwyższej rangi i brak powtórnych PU.

Automatyczna kontrola działa w przeglądarce po dopisaniu `?qa` do lokalnego adresu pliku HTML. Wynik pojawia się na dolnym pasku i w atrybucie `data-result` elementu body. Profil kontrolny ma oddzielny klucz.

**Granice makiety.** PL, przykładowa postać i przedmioty, stałe F52, fragment premii ruchu i testu, scenariusze XP, R, H i mistrzostwa sterowane przez testującego. Trzy miejsca synergii bez Korony. Przykład nie generuje prób, nie nalicza rzeczywistych nagród, nie aktualizuje osobnych makiet i nie symuluje całego planu. Zapis sesji w bieżącej karcie opiera się na sessionStorage. Przy braku dostępu pozostaje pamięć do odświeżenia. Sprawdzenie urządzenia, EN, trwałego zapisu, migracji, pełnych limitów i integracji Godot jest osobnym etapem.
