# Lockpick Lords

Mobilna gra 2D o planowaniu średniowiecznych skoków. Pierwszy commit obejmuje szkielet projektu i ekran startowy. Kolejne kroki opisuje [backlog GitHub](BACKLOG.md).

## Praca z agentem

Zacznij od [instrukcji agenta](AGENTS.md) i [rejestru lekcji](docs/LESSONS.md).

## Start

1. Przygotuj Godot 4.6.x stable (standard, GDScript) i Git LFS. Przed dodaniem binarnych zasobów wykonaj `git lfs install --local` oraz `git lfs pull` w repozytorium.
2. Zaimportuj [game/project.godot](game/project.godot) w Godot i uruchom projekt (F5). Oczekiwany widok to złoty napis „Lockpick Lords” na granatowym tle.
3. Z katalogu repozytorium sprawdź start bez okna, jeśli plik wykonywalny silnika jest dostępny jako `godot`.

```sh
godot --headless --path game --editor --quit
godot --headless --path game --quit-after 2
```

Docelowa platforma to Android w poziomie. Bazowy widok 1280×720, renderer Compatibility, filtrowanie nearest dla pixel artu. Eksport i integracje online są osobnymi zadaniami. Boot nie wymaga kluczy ani logowania.

## Układ repozytorium

`game/` odpowiada `res://` z §6.2 dokumentacji v2.4. Katalogi oznaczone przez `.gitkeep` rezerwują miejsce na przyszłe moduły.

| Katalog | Odpowiedzialność |
| --- | --- |
| game/core, core/services | Zegar, zapis, profil i interfejsy usług |
| game/sim/{plan,recon,ai} | Typowany GDScript, symulacja bez scen i UI, stała precyzja i jawny seed |
| game/procgen, solver, editor | Generator, walidacja planów i narzędzia autorów |
| game/meta, net, pvp | Progresja, komunikacja online i rywalizacja |
| game/ui, view, assets | Ekrany, prezentacja symulacji, grafika i audio |
| game/data, tests | Dane, tłumaczenia i plany wzorcowe |
| server/supabase | Migracje, testy bazy i Edge Functions |
| server/verifier | Weryfikacja przebiegów tym samym rdzeniem co klient |

Makiety i wcześniejszy prototyp przeglądarkowy są lokalnymi materiałami referencyjnymi poza projektem silnika. Do repozytorium nie dodawaj danych uwierzytelniających ani kluczy podpisu.
