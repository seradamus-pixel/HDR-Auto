# HDR-Auto

[Polski](README.md) | [English](README.en.md)

Prosta aplikacja w zasobniku Windows. Gdy system zgłasza aktywne odtwarzanie
multimediów, aplikacja włącza HDR na ekranach obsługujących HDR. Po zatrzymaniu
odtwarzania przywraca poprzedni stan HDR.

## Pobieranie i uruchomienie w Windows

1. [Pobierz paczkę Windows](https://github.com/seradamus-pixel/HDR-Auto/releases/latest/download/HDR-Auto-Windows.zip).
2. Wypakuj ZIP do wybranego folderu.
3. Uruchom `Uruchom-HDR-Auto.cmd`.
4. Kliknij prawym przyciskiem ikonę aplikacji w zasobniku, aby ręcznie włączyć
   HDR, wyłączyć HDR albo zakończyć program.

Nie wymaga instalatora ani uprawnień administratora. Wymaga Windows 10 lub 11
oraz aktywnego ekranu obsługującego HDR.

Automatyczne przełączanie działa z odtwarzaniem wykrywanym przez Windows.
Odtwarzacz może wymagać obsługi systemowych kontrolek multimedialnych.

## Autostart

Uruchom `Zainstaluj-Autostart.cmd`. Program doda skrót dla bieżącego użytkownika
do folderu autostartu i uruchomi HDR-Auto od razu.

## Ważne

- HDR musi być obsługiwany przez monitor, kartę graficzną i kabel.
- Aplikacja nie zamyka ani nie steruje odtwarzaczem.
- Jeżeli HDR było już włączone przed rozpoczęciem odtwarzania, pozostanie
  włączone po jego zakończeniu.

## Licencja

Projekt jest udostępniony na licencji MIT. Szczegóły znajdują się w pliku
`LICENSE`.
