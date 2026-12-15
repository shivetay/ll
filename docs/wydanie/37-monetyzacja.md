# 37. Monetyzacja solo

[Plan wydania](README.md) · LL-003, LL-004, LL-043, LL-058, LL-060, LL-061, LL-064, LL-070, LL-071, LL-078

## Decyzja przed udostępnieniem gry

Wariant roboczy do akceptacji w LL-003 to płatna gra solo bez reklam i zakupów w aplikacji, z ceną testową 19,99 zł w Polsce. Zachowuje pełną pętlę offline po instalacji. Cena nie została zatwierdzona. Nie zmieniono ustawień sklepu. W [regułach ustalania ceny Google Play](https://support.google.com/googleplay/android-developer/answer/6334373?hl=en) bezpłatnie udostępnionej aplikacji nie można później przestawić na płatną pod tym samym pakietem. Potwierdź model i warunki kanału próbnego przed pierwszym udostępnieniem.

| Wariant | Korzyść | Koszt i kryterium wyboru |
|---|---|---|
| A • zakup gry | Prosty przepływ offline bez sklepu wewnątrz gry | Bariera ceny przed pierwszym skokiem. Ocenić zainteresowanie po pokazaniu prawdziwego planera i raportu. |
| B • bezpłatna gra i kosmetyka | Dostęp bez opłaty wstępnej | Wymaga katalogu, obsługi zakupów, przywracania praw i wsparcia po zwrocie. |
| C • opcjonalne reklamy z nagrodą | Możliwość gry bez zakupu | Dodatkowe SDK, komunikaty prywatności, testy braku sieci, ryzyko zaburzenia rytmu. Odłożone. |

## Zasady uczciwej rozgrywki

Nie sprzedawaj pewnego wyniku, cudzej wiedzy, PU, dodatkowego rzutu, awansu, skracania odliczania ani usunięcia konsekwencji już rozliczonego skoku. Nie umieszczaj oferty po porażce, przy pustej sakiewce ani w szkoleniu. Pomoc z [22](../mechaniki/22-powrot.md), kopie zapasowe, napisy i dostępność pozostają niezależne od zakupu. Płatny wygląd nie zmienia parametrów przebrania, maski logicznej, reakcji NPC ani śladu. Porównaj dwa wykonania z tym samym seedem.

Przy wyborze B wcześniejsze propozycje „Nocny Kruk” 14,99 zł i „Gabinet mistrza” 19,99 zł pozostają pomysłami na pakiety wizualne. Nie zatwierdzają cen ani obecności IAP na premierę. Dla produktów cyfrowych ocenić [zasady płatności Play](https://support.google.com/googleplay/android-developer/answer/9858738?hl=en) dla wybranych rynków. W interfejsie pokazywać bieżącą cenę lokalną ze sklepu i dokładny zakres praw.

## Warunki włączenia wariantów dodatkowych

- B uruchamia LL-043, 058, 060 i ponowną kontrolę 064/071. PENDING pokazuje oczekiwanie. Uprawnienie dopiero po weryfikacji zakupu PURCHASED, raz na identyfikator zakupu. Potwierdzenie zgodnie z [obsługą transakcji Google Play](https://developer.android.com/google/play/billing/integrate). Sprawdzić ukończenie poza aplikacją, przerwanie, ponowienie, zwrot, odwołanie i przywrócenie na drugim urządzeniu. Prawa trwałe są odrębne od usuwanej postaci. Brak usługi nie odbiera własnego wyposażenia.
- C uruchamia LL-058, 061 i ponowną kontrolę 064/071. Oddzielny ekran, widoczna zawartość kosmetycznej nagrody i świadome uruchomienie. Brak dostępnej reklamy pozwala wrócić bez straty. Przerwanie nie obciąża portfela. Ponowiony sygnał przyznania nie dubluje nagrody. Bez przymusowego filmu. Wariant pozostaje wyłączony do decyzji o SDK, odbiorcach i zgodach.

## Próba produktowa

Pokaż ten sam zrzut i opis, następnie zapytaj o rozumienie zakresu i akceptowalność ceny. Warianty 14,99 / 19,99 / 24,99 zł testuj jako oddzielne propozycje w badaniu, bez pobierania płatności. Raportuj liczbę odpowiedzi, powody rezygnacji, oczekiwanie dodatków i rozumienie rozgrywki offline. Nie przeliczaj deklaracji na prognozę sprzedaży. Przed akceptacją zanotuj cenę, regiony, dostęp do wsparcia, odpowiedzialność za zwroty, zakres danych i kolejność integracji. Brak decyzji blokuje publikację komercyjną, nie prace nad prototypem.
