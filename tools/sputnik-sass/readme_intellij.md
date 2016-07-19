## Einrichtung von Foundation SASS auf lokalem Rechner

* Ruby Dev Paket installieren (oder entsprechend lokaler Ruby Version passendes DEV Paket)
  ```bash
  apt-get install ruby2.1-dev
  ```
* aktuelle Versionen von "bundler" und "compass" gibt es nur in debian testing,
somit manuelle Installtion (siehe nächster Schritt)
  + notwendige Pakete ansonsten: ruby-bundler ruby-compass ruby-compass-core ruby-compass-import-once  
* Schritte aus README.md von Foundation abarbeiten (Requirements)
* in Verzeichnis "tools/sputnik-sass/" gehen und Foundation initialisieren
  ```bash
  bower install
  ```

## Einbindung in Intellij

+ IntelliJ Plugin "File Watchers" installieren.
+ SASS CLI installieren (sollte schon mit Punkt oben erledigt sein)
+ [SCSS-Lint](https://github.com/brigade/scss-lint/) CLI installieren
+ Intellij Plugin SCSS-Lint installieren

#### File Watchers konfigurieren
Wenn IntelliJ nicht automatisch Popup beim öffnen der Datei scss/app.SCSS
zur Konfiguration des FileWatchers bringt, dann manuell über folgenden Weg:
* File -> Settings -> Tools -> File Watchers
* neuen Watcher anlegen "SCSS Sputnik"
  + kein Haken bei "Immediate File Sync" und "Track only root files"
  + File type: "SCSS"
  + Scope: "Project Files"
  + Program: _pfad_zu_scss_
  + Arguments: --no-cache --compass -I bower_components/foundation/scss --update scss/$FileName$:css/$FileNameWithoutExtension$.css
  + Working dir: $FileParentDir$
  + Output paths to refresh: $FileParentDir$/css
  
* zweiten Watcher anlegen mit "SCSS Sputnik Minified", dieser erstellt parallel eine minifizierte Version
  + Einstellungen Identisch bis auf Arguments (dort am Ende anders)
  + Arguments: --no-cache --compass -I bower_components/foundation/scss --update scss/$FileName$:css/$FileNameWithoutExtension$.min.css --style compressed  + 

Beide Watcher können noch bei "Show console" auf "Error" gesetzt werden, dann wird in Intellij 
nicht unten immer das Ergebnis des kompilieren gezeigt, sondern nur bei Problemen

Es werden die SCSS Dateien bei Aenderung automatisch neu kompiliert und 
im Verzeichnis "css" neben den SCSS Dateien abgelegt.

Wenn die Argumente geaendert werden, kann die Datei bei jeder Aenderung auch gleich 
in das Zielverzeichnis der App neu kompiliert werden (../files/public/css)
Dann auch den "Output path to refresh" anpassen damit Intellij die Aenderungen sofort 
mitbekommt.

#### SCSS-Lint konfigurieren

Nach dem Öffnen zeigt IntelliJ ein Popup mit HInweis auf SCSS-Lint, das da aktivieren.
Im Dialogfenster dann lediglich den Pfad auswählen (/usr/local/bin/scss-lint), Rest
kann so bleiben.



#### Alternative - IntelliJ Config Files

Im .idea Verzeichnis Datei watcherTasks.xml anlegen mit folgendem Inhalt:

```xml
<?xml version="1.0" encoding="UTF-8"?>
<project version="4">
  <component name="ProjectTasksOptions">
    <TaskOptions isEnabled="true">
      <option name="arguments" value="--no-cache --compass -I bower_components/foundation/scss --update scss/$FileName$:css/$FileNameWithoutExtension$.css" />
      <option name="checkSyntaxErrors" value="true" />
      <option name="description" value="Compiles .scss files into .css files" />
      <option name="exitCodeBehavior" value="ERROR" />
      <option name="fileExtension" value="scss" />
      <option name="immediateSync" value="false" />
      <option name="name" value="SCSS" />
      <option name="output" value="$FileParentDir$/css" />
      <option name="outputFilters">
        <array />
      </option>
      <option name="outputFromStdout" value="false" />
      <option name="program" value="/usr/local/bin/scss" />
      <option name="scopeName" value="Project Files" />
      <option name="trackOnlyRoot" value="false" />
      <option name="workingDir" value="$FileParentDir$" />
      <envs />
    </TaskOptions>
    <TaskOptions isEnabled="true">
      <option name="arguments" value="--no-cache --compass -I bower_components/foundation/scss --update scss/$FileName$:css/$FileNameWithoutExtension$.min.css --style compressed" />
      <option name="checkSyntaxErrors" value="true" />
      <option name="description" value="Compiles .scss files into .css files" />
      <option name="exitCodeBehavior" value="ERROR" />
      <option name="fileExtension" value="scss" />
      <option name="immediateSync" value="false" />
      <option name="name" value="SCSS Minified" />
      <option name="output" value="$FileParentDir$/css" />
      <option name="outputFilters">
        <array />
      </option>
      <option name="outputFromStdout" value="false" />
      <option name="program" value="/usr/local/bin/scss" />
      <option name="scopeName" value="Project Files" />
      <option name="trackOnlyRoot" value="false" />
      <option name="workingDir" value="$FileParentDir$" />
      <envs />
    </TaskOptions>
  </component>
</project>
```
