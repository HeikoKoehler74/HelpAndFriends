# Help & Friends

 <img src="./HelpAndFriends/Assets.xcassets/AppLogoHelpAndFriends.imageset/AppLogoHelpAndFriends.png" width="200">

**Die lokale Drehscheibe für Hilfe und Freundschaft.**

"Help & Friends" ist deine unkomplizierte App, um in deiner Nachbarschaft Unterstützung zu finden und neue Kontakte zu knüpfen. Egal, ob du eine helfende Hand für den Umzug, einen liebevollen Babysitter oder jemanden suchst, der deine Leidenschaft für ein Hobby teilt – hier bist du richtig. Wir verbinden Menschen, die Hilfe suchen oder anbieten möchten, und fördern so ein starkes, unterstützendes Gemeinschaftsgefühl. Bei uns steht der nachbarschaftliche Gedanke im Vordergrund, ganz ohne kommerziellen Hintergrund.


**Für wen ist diese App?**

"Help & Friends" richtet sich an alle, die...

* ... Unterstützung im Alltag benötigen (Babysitting, Hunde betreuen, Einkäufe erledigen, handwerkliche Hilfe, Umzugshilfe etc.).
* ... gerne anderen helfen und ihre Zeit und Fähigkeiten einbringen möchten.
* ... neu in der Gegend sind und Kontakte knüpfen möchten.
* ... Menschen mit gleichen Interessen für gemeinsame Aktivitäten suchen.
* ... eine unkomplizierte Möglichkeit zur nachbarschaftlichen Hilfe und zum Aufbau von Freundschaften suchen.


**Was macht "Help & Friends" besonders?**

Im Gegensatz zu kommerziellen Dienstleistungsplattformen liegt der Fokus bei "Help & Friends" auf dem **gemeinschaftlichen Aspekt**. Wir möchten echte Verbindungen fördern und eine Plattform für **kostenlose Hilfe und Freundschaften** bieten. Die Möglichkeit zur **Bewertung** schafft Vertrauen innerhalb der Community.


## Design

<p>
  <img src="./img/loginscreen1.png" width="200">
  <img src="./img/registrieren2.png" width="200">
 <img src="./img/home.png" width="200">
 <img src="./img/foryou.png" width="200">
</p>


## Features

- [X] **Benutzerregistrierung und Login:** Sichere und einfache Kontoerstellung.
- [X] **Detaillierte Profilerstellung:** Teile deine Fähigkeiten, Interessen und Hilfsangebote.
- [X] **Umkreissuche:** Finde Hilfe und Kontakte in deiner Nähe.
- [X] **Anfragesystem:** Stelle Anfragen für benötigte Hilfe ein.
- [X] **Hilfsangebote:** Biete deine Unterstützung in verschiedenen Bereichen an.
- [X] **In-App Nachrichten:** Direkte Kommunikation zwischen Nutzern.
- [ ] **Bewertungssystem:** Gib und erhalte Feedback nach erfolgreicher Interaktion.
- [ ] **Freundschaftsanfragen:** Vernetze dich mit Menschen, die du näher kennenlernen möchtest.
- [ ] **Interessensbasierte Gruppen (geplant):** Finde Gleichgesinnte für gemeinsame Hobbys.
- [X] **Blockier- und Meldesystem :** Spamschutz.


## Technischer Aufbau

#### Projektaufbau
Die App ist in einer modularen Struktur aufgebaut, um eine gute Übersichtlichkeit und Wartbarkeit zu gewährleisten. Wir verwenden das **Model-View-ViewModel (MVVM)** Architekturmuster, um die Benutzeroberfläche von der Geschäftslogik zu trennen.

* **Models:** Datenmodelle, die die Anwendungsdaten repräsentieren.
* **Views:** SwiftUI-Views, die die Benutzeroberfläche darstellen.
* **ViewModels:** Klassen, die die Logik für die Views bereitstellen und Daten für die Anzeige aufbereiten.
* **Repositories:** Verantwortlich für den Datenzugriff (z.B. von Firebase).
* **Services:** Hilfsklassen für spezifische Aufgaben (z.B. Netzwerkkommunikation).


#### Datenspeicherung
Die Benutzerdaten, Anfragen, Angebote und Nachrichten werden in **Firebase** gespeichert. Wir nutzen Firebase aufgrund seiner Echtzeitfunktionen, der einfachen Skalierbarkeit und der guten Integration mit iOS. Die **Authentifizierung** erfolgt ebenfalls über Firebase Authentication.

#### API Calls
* **API** zur Standortbestimmung und Umkreissuche (https://opencagedata.com/)

#### 3rd-Party Frameworks
* **Firebase:** Für Authentifizierung, Datenspeicherung (Firestore) und möglicherweise weitere Dienste in der Zukunft.


## Ausblick

Die Entwicklung von "Help & Friends" ist ein fortlaufender Prozess. In Zukunft planen wir folgende Erweiterungen:

* **Gruppen für gemeinsame Interessen:** Nutzer sollen Gruppen zu ihren Hobbys oder Interessen erstellen und beitreten können, um sich auszutauschen und gemeinsame Aktivitäten zu planen.
* **Erweiterte Suchfilter:** Noch genauere Filter, um die passende Hilfe oder Kontakte zu finden (z.B. nach spezifischen Fähigkeiten oder Verfügbarkeiten).
* **Kalenderintegration:** Möglichkeit, Verfügbarkeiten für Hilfeleistungen oder gemeinsame Treffen im Kalender zu hinterlegen.
* **Push-Benachrichtigungen:** Um Nutzer über neue Anfragen, Nachrichten oder passende Angebote in ihrer Nähe zu informieren.
* **Verbesserung des Bewertungssystems:** Detailliertere Bewertungsmöglichkeiten und vielleicht die Möglichkeit, "Badges" für besondere Hilfsbereitschaft zu vergeben.

Wir freuen uns über dein Interesse an "Help & Friends" und sind gespannt auf dein Feedback!
