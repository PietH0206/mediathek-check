-- Jahre nachtragen fuer die Musik-App
-- Liest Jahre-Nachtrag.txt (von pieth0206.github.io/mediathek-check/jahre.html),
-- setzt das Jahr, legt den Song in die passende Jahrzehnt-Playlist
-- und nimmt ihn aus "Jahrzehnte - ohne Jahr" heraus. Dateien werden nicht veraendert, Cues bleiben.

set f to choose file with prompt "Bitte die Datei Jahre-Nachtrag.txt auswaehlen"
set raw to read f as «class utf8»
set oldTID to AppleScript's text item delimiters
set AppleScript's text item delimiters to linefeed
set zeilen to text items of raw
set anzahl to 0
set fehler to 0
set ohneName to "Jahrzehnte " & (character id 8211) & " ohne Jahr"

tell application "Music"
	set lib to library playlist 1
	set ohne to missing value
	if exists user playlist ohneName then set ohne to user playlist ohneName
	repeat with z in zeilen
		set zeile to contents of z
		if zeile is not "" then
			set AppleScript's text item delimiters to tab
			set felder to text items of zeile
			set pid to item 1 of felder
			try
				set t to (first track of lib whose persistent ID is pid)
				set year of t to ((item 2 of felder) as integer)
				set pn to item 3 of felder
				if not (exists user playlist pn) then
					set neu to make new user playlist with properties {name:pn}
					try
						if exists folder playlist "Jahrzehnte" then move neu to folder playlist "Jahrzehnte"
					end try
				end if
				if not (exists (some track of user playlist pn whose persistent ID is pid)) then duplicate t to user playlist pn
				if ohne is not missing value then
					try
						delete (every track of ohne whose persistent ID is pid)
					end try
				end if
				set anzahl to anzahl + 1
			on error
				set fehler to fehler + 1
			end try
		end if
	end repeat
end tell

set AppleScript's text item delimiters to oldTID
set msg to (anzahl as text) & " Jahre eingetragen und in die Jahrzehnt-Playlists einsortiert."
if fehler > 0 then set msg to msg & return & fehler & " Songs nicht gefunden."
display dialog msg buttons {"OK"} default button "OK"
