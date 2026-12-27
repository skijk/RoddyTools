Roddy Tools (DaylightUI Plugin)
Version 4.6.2-beta.6 • WoW Forever
Roddy Tools har utvecklats med hjälp av OpenAI Codex.
/roddy → Display → Renew on pets och Mending on pets är separata reglage som är på som standard. Aktivera önskade pet-ramar i DaylightUI. Dina och andra prästers markeringar visas på egna pets, partypets och raidpets oberoende av reglagen för spelare.
Bilderna visar exempel på en egen konfiguration. DaylightUI visar ramar, rollikoner, debuffar och återstående tid. Pilarna visar Roddy Tools indikatorer för Renew, Prayer of Mending, saknade buffar och aggro. Roddy Tools kan även justera placering och avstånd för DaylightUI:s debuffverktygstips.
Använd /roddy för inställningar och /roddy stock för Auto Restock. Äldre makron med /rra och /rstock fungerar fortfarande.
Debuff tooltip gap styr avståndet nedåt för Below icon och Below left. Standard 36. /roddy tips visar diagnostik.
/roddy tips probe undersöker ramen under muspekaren efter tre sekunder.
/roddy tips reset tillämpar din sparade placering igen utan att ändra profilen.
4.5.1 • Skyddade svar från UnitIsUnit hanteras vid buffuppdateringar och /roddy check.
/roddy → Display → Debuff tooltip position. Standard är Below left (Grid2). Aktivera Debuff tooltip on hover i DUI. Samma val gäller party och raid. Låsta ikoner uppdateras efter strid.
Aggro uppdateras vid händelser och ramändringar. Ingen periodisk aggrokontroll.
Nyhet • Black border på varje indikator. Standard 1, välj 0 för att stänga av. Fortitude och Spirit delar inställning.

Stäng spelet. Ta bort den gamla addonmappen RoddyRaidAuras från
_forever_\Interface\AddOns\ och lägg RoddyTools där. Behåll WTF-mappen.
Starta WoW med DaylightUI, Unit Frames och Roddy Tools aktiverade.
Pluginet använder samma interna modulnamn för DUI-profilen som RRA 3.2.
Kör inte båda versionerna samtidigt.

Plugins > Roddy Tools > Auto Restock eller /roddy stock
Varje karaktär börjar med tom lista och Auto-buy av.
1. Klicka i föremålsfältet och Shift-klicka på ett föremål eller skriv Item ID.
2. Ange önskat totalantal i väskorna och klicka Add / set.
3. Ändra med Edit och Add / set. Remove tar bort raden. Reglaget under Active pausar den.
4. Ange valfritt tak i hela guld per besök och tryck Save. 0 betyder inget tak.
5. Slå på Auto-buy när du är klar. Chat styr sammanfattningen.
   Håll Shift när du öppnar en handlare för att hoppa över besöket.

Bags / Target / Missing visar antal i väskor, mål och återstående behov.
Banken räknas inte. Listan behandlas uppifrån i hela försäljningspaket.
Varor med extra valuta hoppas över. Inga köp i strid. Ett obekräftat köp
stoppar påfyllningen. Kostnadstaket gäller bara Roddy Tools och inte
reparationer, manuella köp eller andra addons. Undvik parallell auto-buy.
Automatisk reparation finns redan i DUI > Bags > Vendors > Repair automatically.

Plugins > Roddy Tools > Raid Indicators eller /roddy
Standard för att komplettera DUI
Låt DUI visa egen Renew i grönt och egen Mending i orange.
RRA visar andras Renew i gult (övre vänster, X 11 Y 2) och andras
Mending i rött (övre höger, X 2 Y 2). Storleken är 8.
Justera offset efter dina egna DUI-rutor. Positiva värden flyttar inåt.
Vill du samla alla fyra i pluginet, stäng av motsvarande indikatorer
i DUI och slå på My Renew och My Mending i pluginet.

Test other priests eller /roddy test visar aktiverade markörer för andra.
Test my spells eller /roddy mine kräver att egna markörer är aktiverade i RRA.
Avsluta med End test eller /roddy off. Testet upphör vid strid.
Förhandsvisningar är exempel. Kontrollera verkliga buffar med en annan
präst i grupp. Pluginet använder klientens filter PLAYER och !PLAYER.
Förändringar av layout under strid skjuts upp tills striden är över.

Aggro i 4.1 läses direkt via UnitThreatSituation (2 eller 3).
Stäng av Aggro colors i DUI > Unit Frames > Raid 10/20/40 > Extras
för att dölja den röda ramen. Låt Aggro > Show dot vara aktivt i
Roddy Tools > Threat Indicators. Vid dold hotstatus visas ingen röd prick.
DUI dokumenterar warn enbart för egna ramar. RRA visar bara signaler
som DUI skickar för party- och raidramar. X ökar åt höger och Y uppåt.
/roddy aggro testar placeringen. /roddy warn kräver aktiverad varning.
/roddy off avslutar. Testet simulerar en signal utan att skapa verklig aggro.

4.6 • Missing Buffs
Öppna /roddy → Missing Buffs. Ange en buffs Spell ID på en av fyra
Custom-rader och välj Save. Kontrollera namnet. Alla kastare räknas.
Samma lista gäller för alla synliga gruppmedlemmar i aktiva ramar.
Flytta rader med Up och Down. Första buffen som saknas styr rutans färg.
Som standard kommer Fortitude (grön) före Spirit (orange).
Reglaget pausar kontrollen. Clear tar bort en egen buff.
Välj färg under Indicator colors. Test visar färgen, /roddy off avslutar.
Ordning, färger och val sparas i DaylightUI-profilen.
Alla prästers singel- och gruppbuffar räknas. Dolda buffuppgifter,
döda, frånkopplade och ej synliga spelare kan ge en tom ruta.
Testa med /roddy fort och /roddy spirit. Avsluta med /roddy off.

4.2 • Party och raid
/roddy all aktiverar party, raid och alla fyra Renew- och Mending-rutor
i aktuell DUI-profil. Färger och placering behålls. Kommandot är valfritt.
Om DUI visar samma buffar, stäng av motsvarande indikatorer där.
Utanför testläge, markera en buffad spelare och skriv /roddy check.
scan=true betyder att läsningen kördes, inte att alla buffar är läsbara.

4.3 • Strid
Spelets egna buffilter hålls aktiva även när direktavläsningen fungerar.
/roddy check visar on när ett filter är aktiverat, inte att buffen finns.
error betyder att klienten rapporterat ett fel. not-built betyder att
indikatorn ännu inte har kunnat skapas. Testa på en riktig gruppmedlem.
