# ADR 0003 • Wydanie wyłącznie na Androida

Status przyjęty przez właściciela podczas LL-007.

## Kontekst

LL-007 wymaga sprawdzenia powtarzalności symulacji na dwóch architekturach procesora. Projekt ma jeden preset eksportu Android Debug dla ARM64.

## Decyzja

Jedyną platformą wydania gry jest Android. Obecny debug APK zawiera biblioteki dla `arm64-v8a`. W testach logiki porównujemy ślady Godota uruchomionego bez okna na ARM64 i x86_64.

## Rozważane opcje

Rozważono ograniczenie testów do ARM64. Zachowanie x86_64 pozwala wykryć różnice w obliczeniach i spełnić warunek odbioru LL-007.

## Konsekwencje

Publikujemy wyłącznie artefakt Androida. Testy na runnerach Linux nie potwierdzają działania na telefonie. Test na urządzeniu wymaga osobnego dowodu.
