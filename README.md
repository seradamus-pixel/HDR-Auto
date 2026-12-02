# HDR-Auto

Prosta aplikacja w zasobniku Windows. Gdy system zgłasza aktywne odtwarzanie
multimediów, aplikacja włącza HDR na ekranach obsługujących HDR. Po zatrzymaniu
odtwarzania przywraca poprzedni stan HDR.

## Uruchomienie

1. Uruchom `Uruchom-HDR-Auto.cmd`.
2. Kliknij prawym przyciskiem ikonę aplikacji w zasobniku, aby ręcznie włączyć
   HDR, wyłączyć HDR albo zakończyć program.

Automatyczne przełączanie działa także z odtwarzaniem wykrywanym przez Windows,
np. z przeglądarki lub zgodnego odtwarzacza. Odtwarzacz może wymagać obsługi
systemowych kontrolek multimedialnych.

## Autostart

Uruchom `Zainstaluj-Autostart.cmd`. Program doda skrót dla bieżącego
użytkownika do folderu autostartu i uruchomi HDR-Auto od razu.

## Ważne

- HDR musi być obsługiwany przez monitor, kartę graficzną i kabel.
- Aplikacja nie zamyka ani nie steruje odtwarzaczem.
- Jeżeli HDR było już włączone przed rozpoczęciem filmu, pozostanie włączone po
  zakończeniu.
