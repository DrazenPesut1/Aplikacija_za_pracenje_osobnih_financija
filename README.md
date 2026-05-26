# Višeplatformska aplikacija za upravljanje osobnim financijama

## Opis projekta
Aplikacija za praćenje projekta omogućit će korisnicima uvid u protok novca i praćenje osobnih troškova s ciljem boljeg raspolaganja financijama. Aplikacija će korisnicima omogućiti da jednostavno unesu troškove i prihode koje kategoriziraju prema nekoj vrsti troška (hrana, računi, automobil, javni prijevoz, zdravstvo...) ili prihoda (plaća, ulaganje, dar...) te mogu postaviti štednju ili dugovanje te pratiti njihov napredak. Pregled troškova će biti omogućen prema različitim vremenskim rasponima (danas, ovaj tjedan, ovaj mjesec ili bilo koji raspon koji korisnik odabere), a osim toga aplikacija nudi pregled detalja i analizu troškova i prihoda uz pomoć grafova i izvještaja. Aplikacija će biti izvedena kao aplikacija dostupna na Android i iOS uređajima te kao desktop aplikacija s prilagođenim korisničkim sučeljem koristeći tehnologije Flutter, programski jezik Dart, dodatne pakete i bazu podataka Firebase. 

## Struktura aplikacije
**Naslovna stranica**
- stranica koju korisnik vidi pri prvom pokretanju aplikacije, sadrži ilustraciju,kratak pozdravni tekst i korisniku nudi opcije da stvori račun ili da se prijavi ako već ima postojeći račun


**Stranica za registraciju**
- sadrži ilustraciju i formu za registraciju korisnika


**Stranica za prijavu**
- sadrži ilustraciju i formu za prijavu


**Glavna Stranica**
- stranica koju korisnik vidi prilikom prijave/pokretanja aplikacije
- sadrži kategorije za troškove i primanja te mogućnost dodavanja vlastitih kategorija
- korisnik na ovoj stranici dodaje troškove ili primanja iz/u jednog od stvorenih računa na stranici za račune te ima uvid u ukupno stanje troškova i primanja


**Stranica za račune**
- stranica koja omogućava korisniku da dodaje vlastite račune 
- sastoji se od 3 podstranice za:
  - obične račune (kartice, gotovina, vaučeri, paypall...)
  - štednju 
  - dugove (prema sebi i drugima)
- korisnici će moći dodati račun, postaviti inicijalni iznos i urediti ga
- uređivanje računa podrazumijeva promjenu naziva, ikone, dodavanje ili oduzimanje od stanja računa, prijenos između računa
- računi za štednju i dugove prikazuju napredak do cilja štednje ili vraćanja/primanja duga

**Stranica za transakcije**
- stranica na kojoj korisnik može vidjeti individualne transakcije za sve kategorije poredane od najnovije do najstarije

**Stranica za statistiku**
- stranica za pregled prihoda i troškova po kategorijama putem grafova
- npr., moguć je pregled troškova za određeni mjesec u postotcima po kategorijama

## Tehnologije
Tehnologije korištene za izvedbu aplikacije na klijentskoj strani su radni okvir Flutter i programski jezik Dart. Na poslužiteljskoj strani koristi se FastAPI uz relacijsku bazu podataka PostgreSQL (program pgAdmin4), a za autentifikaciju korisnika platforma Supabase zbog jednostavne integracije s Flutter aplikacijama.
Android emulatori pruženi od strane Android Studia se koriste za razvoj i testiranje aplikacije, a glavno razvojno okruženje je VS-Code.

- Flutter 3.41.5
- Dart 3.11.3
- Python 3.12
- FastAPI 0.135.2
- PostgreSQL 18

## Resursi
- [Flutter dokumentacija](https://docs.flutter.dev/)
- [Flutter Course](https://www.youtube.com/watch?v=VPvVD8t02U8&t=37026s)

## Korišteni paketi
- [Font Awesome Icons](https://pub.dev/packages/font_awesome_flutter)
- [Ionicons](https://pub.dev/packages/ionicons)
- [Flutter Colorpicker](https://pub.dev/packages/flutter_colorpicker)
- [Flutter Iconpicker](https://pub.dev/packages/flutter_iconpicker)
- [Page Transition](https://pub.dev/packages/page_transition)
- [Formatter](https://pub.dev/packages/intl)
- [Dashed Circular Progress Bar](https://pub.dev/packages/dashed_circular_progress_bar)
- [Styled Divider](https://pub.dev/packages/styled_divider)
- [Auto Route](https://pub.dev/packages/auto_route)
- [Http](https://pub.dev/packages/http)

## Plan projekta
- #9.3. - 16.3.
    - definiranje strukture projekta
    - definiranje strukture baze podataka
    - definiranje toka korisničkog sučelja (dijagram stanja)
 
- #16.3. - 23.3.
    - napraviti stranice za registraciju i prijavu korisnika
    - implementirati autentifikaciju korisnika
    - implementirati odjavu korisnika
 
- #23.3. - 6.4.
    - implementiranje i stvaranje sučelja za CRUD operacije za račune (transakcijske, dugovanja, štednju)
    - omogućiti praćenje ciljeva štednje i dugovanja

- #6.4. - 20.4.
    - implementiranje i stvaranje sučelja za CRUD operacije za kategorije i troškove
    - stvaranje i brisanje kategorija, unos troškova i prihoda
 
- #20.4. - 4.5.
    - implementiranje pregleda transakcija i filtriranje po datumu
 
- #4.5 - 18.5.
    - implementiranje grafičkog prikaza analitike transakcija
    - grafovi za kategorije, tok vremena...
 
- #18.5. - 25.5.
    - poboljšanje korisničkog sučelja
    - prilagodba sučelja za desktop aplikaciju (responzivan dizajn)
 
- #25.5. -  6.6.
    - testiranje aplikacije na odgovarajućim uređajima
    - testiranje i otklanjanje pogrešaka kod autentifikacije, CRUD operacije, analitike...
    - funkcijski i integracijski testovi



<img width="659" height="553" alt="Snimka zaslona 2026-05-26 022447" src="https://github.com/user-attachments/assets/8faa3cff-1037-4ab8-8d10-d8e6ef1156cc" />


## Tijek projekta
- 19.3. - definirana inicijalna struktura projekta
- 24.3. - implementirana autentifikacija korisnika za registraciju
- 1.4. - dodano korisničko sučelje za autentifikaciju, prijava i odjava korisnika te navigacija za glavne stranice aplikacije
- 10.4. - dodano sučelje i operacije CR za financijske račune
- 12.4. - dodane UD operacije za financijske račune
- 13.4. - uređeno sučelje, dodane kategorije
- 17.4. - dodane CRUD operacije za kategorije
- 30.4. - dodane CRUD operacije za transakcije
- 3.5. - dodano filtriranje transakcija po vremenu
- 10.5. - detaljni pregled transakcija i kategorija
- 12.5. - poboljšanje pregleda kategorija
- 20.5. - dodane ponavljajuće transakcije
- 20.5. - dodane ponavljajuće transakcije
- 21.5. - dodano praćenje štednji i dugovanja
- 24.5. - dodan pregled analitike i poboljšan dizajn
