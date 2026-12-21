# ADR 0021 · Ravengrad po szkoleniu

## Kontekst

Pierwsza część [LL-036](https://github.com/shivetay/ll/issues/36) rozszerza [kryjówkę](0019-kryjowka.md) i [gospodarkę](0020-gospodarka.md). M1 zachowuje własną sakiewkę i termin. Profil oraz scenariusz M1 mają odrębne dzienniki operacji.

## Decyzja

- Dopiero ukończone szkolenie otwiera miasto, także w debug APK. Do LL-053 odblokowanie sprawdzamy na izolowanych profilach testowych. Z ośmiu miejsc sześć obsługuje usługi, a Biblioteka i Poufne sprawy czekają na LL-037.
- Profil przechowuje zapasy, saldo, kolor stroju, czas i zmęczenie. Opcjonalne pole `city` zapisuje posiłek, liczbę zamknięć, datę targu, dzienny limit zaufania od handlu i ostatnie 20 opłat. Starszy profil zaczyna z pustą historią miasta. Zatwierdzenie wymaga tej samej rewizji, którą gracz widział przy wycenie.
- Pogłoska u pasera i dokument u informatora używają działającego notatnika i złota M1. Oferta uwzględnia rozgłos i rabaty właściciela. Potwierdzenie sprawdza ponownie oba stany. Nie przenosimy złota pomiędzy zapisami.
- Czekanie i pokój ruszają zegar profilu. Rozpoznanie M1 nadal działa we własnym oknie 48 h. Pierwsze rozliczenie rzeczywistej wizyty po szkoleniu zużywa posiłek, przesuwa czas profilu o dobę i nalicza zmęczenie według LL-007. Korzysta z identyfikatora rozliczenia sprzętu. Piąte zamknięcie DONE lub FAILED zapowiada targ od kolejnego świtu na dobę. Próby, odtworzenia i wizyty pośrednie nie zwiększają licznika zamknięć.
- Kalendarz pokazuje siedem dni i osiem cykli. Godziny dyżurów są w [danych miasta](../../game/data/ravengrad.gd). Zastępcy obsługują podstawowy handel bez premii kontaktu. Handel osobisty daje po jednym punkcie zaufania do dwóch dziennie na osobę, najwyżej do 40. Startowe +5 pozostaje w kreatorze.

## Alternatywy i konsekwencje

Wspólna sakiewka wymagałaby transakcji między dwoma zapisami. Osobne rozliczenie pozwala wznowić zakup po utracie odpowiedzi. Kosztem jest oddzielny czas M1. Podczas licznika można przeglądać miasto, transakcje czekają na raport.

Ceny robocze do LL-068 obejmują fiolkę za 15, zioła za 20 i barwienie za 25. Próg alchemii wynosi 100 reputacji według [mapy miasta](../solo/Lockpick-Lords-miasto-kryjowka.md). Barwienie przełącza trzy istniejące warianty. Zioła i fiolki trafiają do skrzyni. Paser skupuje wytrychy. Księga M1 pozostaje celem umowy. Echa, pamięć NPC, rotacja, rezerwacje i okazje specjalne pozostają w drugiej części #36.

## Kontrola

[Handel i czas](../../game/tests/gut/test_city_trade.gd) oraz [interfejs i zapis](../../game/tests/gut/test_city_services.gd) obejmują m.in. dziewięć pochodzeń, dyżury przez północ, utratę odpowiedzi, powtórzenie wizyty i izolację budżetów. Na telefonie przed LL-053 sprawdzić blokadę po restarcie i działanie warsztatu. Po LL-053 sprawdzić dotyk mapy, zmianę języka, cofanie z wyceny, powrót z tła i zakup przed świtem.

## Ilustracja mapy

[Widok Ravengradu](../../game/assets/art/m1/ravengrad.png) powstał w ImageGen na potrzeby Lockpick Lords, bez zewnętrznych materiałów źródłowych. Plik PNG jest przechowywany w Git LFS. [Znaczniki](../../game/ui/boot/ravengrad.gd) wskazują współrzędne na ilustracji 1860 × 846. Nazwy PL i EN, kłódki oraz cele dotykowe dodaje interfejs gry.
