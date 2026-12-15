# Wytyczne pracy z AI: Lockpick Lords

Ten plik agent AI (Claude Code i inne) czyta na początku każdej sesji. Opis gry, uruchomienie i układ
repozytorium są w [README.md](README.md), zadania i ich warunki odbioru w [BACKLOG.md](BACKLOG.md),
a automatyzacja wydań w [docs/AUTOMATYZACJA-WYDAN.md](docs/AUTOMATYZACJA-WYDAN.md).

## Self-learning

Na początku sesji przeczytaj również [AGENTS.md](AGENTS.md) i [rejestr lekcji](docs/LESSONS.md).
Przed zmianą zastosuj kontrole dotyczące zadania. Po potwierdzonym błędzie lub korekcie właściciela
uzupełnij odpowiednią lekcję o przyczynę i sprawdzalną metodę zapobiegania zgodnie z AGENTS.md.

## Projekt w skrócie

- Mobilna gra 2D pixelart o planowaniu średniowiecznych skoków, Android w poziomie.
- **Godot 4.6.x stable, typowany GDScript, renderer GL Compatibility.** Nie podnoś wersji i nie używaj
  API z nowszych wydań bez zgody właściciela.
- Bazowy widok 1280×720, filtrowanie nearest.
- Projekt silnika leży w `game/` (`res://`), serwer w `server/`.

## Zasady nadrzędne

1. **Symulacja jest deterministyczna.** `game/sim/` działa bez scen i UI, w stałym tiku, na liczbach
   o stałej precyzji. Losowość tylko z jawnym seedem, nigdy `randi()` ani `randf()` bez seeda. Ten sam
   plan i seed dają ten sam wynik, a `server/verifier` liczy go tym samym rdzeniem co klient.
2. **Warstwy się nie mieszają.** Logika w `core`, `sim`, `meta`; prezentacja w `ui`, `view`. Symulacja
   nie zależy od prezentacji.
3. **Gracz widzi tylko to, co wie.** Planer i podgląd nie zdradzają ukrytych faktów, przejść ani osób.
4. **Piksele są ostre.** Bez filtrowania tekstur i rozmywającego skalowania.
5. **Zasoby binarne idą przez Git LFS** (`game/assets/`). Przed ich dodaniem `git lfs install --local`.
   Każdy zasób z zewnątrz ma zapisane źródło i licencję.
6. **Jedno zadanie z backlogu to jedna spójna zmiana.** Nie zaczynaj zadania, którego zależności
   (numery w nawiasach kwadratowych) nie są zrobione, i nie bierz kolejnego bez zgody.

## Styl kodu (GDScript)

- Typuj pola, parametry i wartości zwracane. `:=` tylko gdy typ prawej strony jest znany statycznie.
- W kodzie typowanym `mini/maxi/clampi/absf` zamiast `min/max/clamp/abs`.
- Nazwy klas, funkcji i zmiennych po angielsku, komentarze `##` po polsku. Teksty UI przez tłumaczenia
  w `game/data/localization` (PL i EN), nie na sztywno w kodzie.
- Wcięcia tabulatorami. `.tscn` i `project.godot` edytuj ręcznie tylko minimalnie.
- Martwy kod usuwasz w tej samej zmianie, razem z wywołaniami, komentarzami i testami.

## Praca nad zadaniem

1. **Przeczytaj** zadanie (LL-xxx), jego zależności i kod, którego dotyka.
2. **Dopytaj przed kodem.** Fakty ustalasz sam, decyzje należą do właściciela. Pytaj w rundach, przy
   każdym pytaniu z rekomendacją. Nie pisz kodu przed potwierdzeniem.
3. **Zapisz decyzje** w komentarzu do issue. Trudne do odwrócenia (mechanika, architektura, schemat
   bazy, bezpieczeństwo, PvP) dodatkowo jako ADR w `docs/adr/NNNN-opis.md`: kontekst, decyzja,
   rozważane opcje, konsekwencje. Przyjętego ADR nie przepisujesz, tylko zastępujesz nowym.
4. **Test najpierw** dla logiki: jeden czerwony test, najmniejszy kod do zielonego, powtórz. Wartości
   oczekiwane bierz z zadania lub dokumentacji, nie z powtórzenia obliczeń kodu.
5. **Zweryfikuj**, przejrzyj własny diff i otwórz PR.

## Weryfikacja

```sh
godot --headless --path game --editor --quit
godot --headless --path game --quit-after 2
```

- Godot potrafi zakończyć się kodem 0 mimo błędów, więc czytaj log: `SCRIPT ERROR` i `ERROR:` to porażka.
- Uruchom `scripts/ci/test-godot.sh` zgodnie z README. Testy GUT 9.6.1 dziel według obszaru w `game/tests/gut/`.
- Determinizm testuj wprost: dwa przebiegi z tym samym seedem dają identyczny wynik.
- Sprawdzaj to, czego dotyka zmiana. Sama dokumentacja nie wymaga testów.
- Jeśli nie da się czegoś sprawdzić (brak Godota, telefon, AAB), napisz to wprost.

Warunek odbioru z backlogu: dowód w issue (wynik testu, nagranie, pomiar albo zaakceptowana decyzja).
UI sprawdź w PL i EN oraz na telefonie w poziomie. Zmiana zapisu gry ma test migracji.

## Git i PR

- Gałąź `<typ>/<ll-xxx-krótki-opis>`, typ: `feat`, `fix`, `ci`, `docs`, `chore`, `refactor`, `test`.
- Commit: `typ: opis po angielsku (LL-xxx)`, małe i logiczne.
- PR do `main` z opisem: co, dlaczego, jak sprawdzone, czego nie sprawdzono, co z bezpieczeństwem.
- Zmiana zależna od niescalonej gałęzi odbija od niej i tam kieruje PR. Stos scalaj od góry.
- Po otwarciu PR śledź review i CI, poprawki dodawaj kolejnymi commitami. Nie wyłączaj testów i nie
  przepisuj historii.
- **Merge do `main` robi wyłącznie właściciel.** Tagi i wydania tylko na jego prośbę.

## Kiedy najpierw zapytać

- Mechaniki, balans, ekonomia, monetyzacja, zakres 1.0 i kolejność zadań.
- Wersja Godota, nowe addony i zależności.
- Ustawienia wyświetlania, preset eksportu, uprawnienia Androida.
- Nowe usługi zewnętrzne i każda zmiana w chmurze (z nazwą projektu, za każdym razem).

## Bezpieczeństwo i prywatność

- Do repozytorium nie trafiają klucze, hasła, keystore'y ani `.env`. Nie wklejaj ich do PR i issue.
- **Klient nie jest zaufany.** Wynik najazdu, stawki, nagrody i ranking liczy albo weryfikuje serwer.
  W kliencie tylko klucz publishable/`anon`, nigdy `service_role`.
- Każda tabela Supabase ma RLS, minimalne uprawnienia (także na kolumnach) i testy pgTAP: właściciel
  tak, obcy gracz nie. Migracji już wgranej nie edytujesz.
- To samo żądanie wysłane dwa razy daje jedno rozliczenie.
- Dane graczy: tylko potrzebne, kasowane razem z kontem, bez danych osobowych i tokenów w logach.

## Review

Najpierw bezpieczeństwo (czy gracz może zobaczyć, zmienić albo zdobyć coś, czego nie powinien),
potem poprawność, determinizm, testy i styl.

- 🔴 **blokuje merge:** wyciek sekretu, tabela bez RLS, zmiana cudzych danych, wynik ustawiany przez
  klienta, dane osobowe w logach.
- 🟠 **poprawić przed merge:** brak testu RLS, brak walidacji po stronie serwera, brak limitu rozmiaru
  lub częstotliwości, zależność bez przypiętej wersji.
- 🟡 **drobne:** reszta.

Uwagę 🔴/🟠 opisz konkretnie: plik i linia, scenariusz nadużycia, propozycja poprawki.
