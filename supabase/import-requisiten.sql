-- Vollstaendige Requisitenliste: Konzept WiSe26_27.csv (42 Eintraege).
-- Voraussetzung: supabase/schema.sql wurde bereits ausgefuehrt.
-- Im Supabase SQL Editor ausfuehren.
-- Bestehende Eintraege mit gleicher ID oder gleichem Namen bleiben unveraendert.
-- Wiederholtes Ausfuehren erzeugt keine weiteren Eintraege dieser Liste.
-- Prioritaeten: Villeicht -> Vielleicht; Unbeding -> Unbedingt;
-- So bald wie moeglich -> Wichtig (Originaltext in den Anmerkungen).
-- Leerer Status -> Offen; leere Prioritaet -> Keine.
-- Fotos, Links und Zuweisungen waren nicht in der CSV enthalten.

BEGIN;

INSERT INTO public.props (id, name, priority, status, context, first_scene, other_scenes, notes)
SELECT source.id::uuid, source.name, source.priority, source.status,
       source.context, source.first_scene, source.other_scenes, source.notes
FROM (VALUES
('b89e1c8a-df28-5ca9-b199-740a79d89920', 'Rettungsboot', 'Vielleicht', 'Offen', 'Annika scherzt, Christoph gegebenenfalls im Rettungsboot nach Hause zu schicken; später will Christoph Rettungsboote zählen.', '[Bild 1 Szene 1]', '[Bild 3 Szene 2]', ''),
('0fb7cb22-f381-5508-b54c-742fdc91c0a6', 'Glasharfe', 'Keine', 'Offen', 'Lothar spricht über Doras Instrument; Dora stimmt die mit Wein gefüllten Gläser während der Probe.', '[Bild 1 Szene 2]', '[Bild 3 Szene 5]', ''),
('d9711c8f-b99c-5eba-8fd5-97d8eacac766', 'Anker / Anker lichten', 'Unbedingt', 'Offen', 'Der Kapitän will zur Abfahrt den Anker lichten; Bötle sagt später, man hätte ihn fast schon gelichtet.', '[Bild 1 Szene 2]', '[Bild 1 Szene 3]', ''),
('1f783006-77bc-5b11-8fc9-e2fad18c5c38', 'Uhr', 'Keine', 'Offen', 'Bötle schaut beim Warten auf die letzten Passagiere immer wieder auf die Uhr.', '[Bild 1 Szene 2]', '', ''),
('3dae6260-f325-592f-9511-1184aa3a0c69', 'Gepäck / Koffer', 'Keine', 'In Arbeit', 'Bodo schleppt viele Gepäckstücke bis zur Gangway; außerdem spielen Koffer beim Einschiffen und in der Crew-Choreografie eine Rolle.', '[Bild 1 Szene 2]', '[Bild 1 Szene 3] · [Bild 2 Szene 1] · [Bild 2 Szene 2] · [Bild 2 Szene 6]', 'Aus Schwimmnudeln gebaut'),
('974b0f64-fbff-5929-a219-01418213f4e5', 'Hochzeitsring / Ringschachtel', 'Keine', 'Offen', 'Mathias verbirgt eine Schachtel, Flori zeigt ihren Verlobungsring; Mathias scheitert mehrfach am Antrag und präsentiert schließlich den Ring.', '[Bild 1 Szene 2]', '[Bild 3 Szene 1] · [Bild 3 Szene 5] · [Bild 5 Szene 5] · [Bild 5 Szene 7] · [Bild 6]', ''),
('233b8027-7740-54f4-8014-dd3cd2622fb8', 'Gangway', 'Keine', 'Offen', 'Erika geht an Bord, während Bodo mit Gepäck hinterherkommt und die Koffer vor der Gangway fallen.', '[Bild 1 Szene 3]', '', 'Tür CA & Wendeltreppe'),
('06663c45-3304-5354-8d4e-14fe25781e04', 'Wischmopp / Putzgerät', 'Keine', 'Offen', 'Die Crew putzt in der Choreografie; Katharina wischt Bodenflächen. Ein Wischmopp wird nicht ausdrücklich vorgeschrieben.', '[Bild 2 Szene 2]', '[Bild 2 Szene 7] · [Bild 3 Szene 5] · [Bild 4 Szene 1]', ''),
('5d715162-d9e4-5ba9-854c-f0adabcdcfa3', 'Skatspiel / Skatkarten', 'Keine', 'Offen', 'Bötle spielt mit Erika und Bodo Skat; später streiten Mutter und Sohn darüber, und im Finale fliegen Skatkarten.', '[Bild 2 Szene 4]', '[Bild 5 Szene 1] · [Bild 5 Szene 4] · [Bild 6]', ''),
('72c54412-04ab-511d-bc5d-ff064d32621c', 'Lyriker Buch', 'Keine', 'Offen', 'Lyriker konzepiert', 'Bild 2 Szene 1', '', 'Überdimensioniert'),
('35239997-e3b6-556e-9c53-edb1be890b8a', 'Torte(n)', 'Keine', 'Offen', 'Die Bediensteten bringen eine große Torte zur Ehrung Erikas; im Finale folgen Aufpust-Torten.', '[Bild 2 Szene 4]', '[Bild 6]', 'Gebastelt
6 Stück
Wunderkerzen möglich
echte Sahne / rasierschaum'),
('0a612b90-d5b1-5798-9883-06b4426bba9e', 'Tisch', 'Keine', 'Offen', 'Die Karten liegen beim Skatspiel auf dem Tisch; Mathias sitzt später im Speisesaal am Tisch und beim Dinner gibt es Tischgruppen.', '[Bild 2 Szene 4]', '[Bild 5 Szene 5] · [Bild 6]', ''),
('81f7415d-8d1a-5460-8cf5-c9744c670ef1', 'Bericht / Blatt', 'Keine', 'Offen', 'Der Kapitän liest einen offiziellen Bericht und unterschreibt versehentlich die falsche Seite.', '[Bild 2 Szene 5]', '', ''),
('904b1889-c224-5f51-b684-a8d57da4b30f', 'Müllkorb', 'Keine', 'Offen', 'Bettina räumt in Fredericks Kabine ein Papierchen in den Müllkorb.', '[Bild 2 Szene 6]', '', 'Von der Therme bereitgestellt?'),
('f147bdcb-a2d4-5784-8622-ab79734e83e0', 'Shuffleboard', 'Keine', 'Offen', 'Frederick spricht vom Spiel; Christoph und Frederick spielen mit Cue und Disks; später reden sie erneut darüber.', '[Bild 2 Szene 6]', '[Bild 3 Szene 2] · [Bild 3 Szene 7] · [Bild 4 Szene 3] · [Bild 5 Szene 3a]', ''),
('9998b362-1b1d-559a-bfce-edb011a8d3eb', 'Eis / Eiswaffeln', 'Keine', 'Offen', 'Christoph drückt Dora zwei Eiswaffeln in die Hand; danach bringt er Frederick Zitroneneis. Der Eisverkäufer monologisiert später.', '[Bild 3 Szene 1]', '[Bild 3 Szene 2] · [Bild 5 Szene 1]', 'Noch von Amor-Fati übrig?

Eiskugeln = Bälle'),
('d87fdd7e-7a51-5c0a-a1e0-b0cb85490581', 'Eiswagen', 'Keine', 'Offen', 'Eisverkäufer verkauft an Deck', '[Bild 3 Szene 1]', '', 'Gerschirrwagen vom feelgood ausgeschmückt
ODER "Barwagen vom P"
zur anderen Hälfte Bar'),
('64777ccb-1545-56ed-8e2a-10f2370b7f53', 'Sonnencreme', 'Keine', 'In Arbeit', 'Christoph muss sich nachcremen, insbesondere die Ohren; beim Shuffleboard möchte er den Sonnenschutz erneuern.', '[Bild 3 Szene 1]', '[Bild 3 Szene 2]', 'Überdimensional groß'),
('f28d6177-d695-5f76-a15b-ca44c684bb0e', 'Fels / Wolke', 'Keine', 'Offen', 'Der Kapitän hält eine Wolke für Felsen; dieser Irrtum wird später von Mathias erwähnt.', '[Bild 3 Szene 3]', '[Bild 3 Szene 6]', 'Wolken mit Schaummaschine'),
('419fab9a-2cba-5797-a4a9-285faae6466b', 'Urne', 'So bald wie möglich', 'Offen', 'Erika und Bodo streiten über die Urne mit Heikos Asche; auf der Mainau wird sie entleert, später wird erneut darüber gestritten.', '[Bild 3 Szene 4]', '[Bild 4 Szene 2] · [Bild 5 Szene 4]', 'Kommt in Billo-plastiktüte

Priorität aus CSV: So bald wie möglich'),
('16062d69-deaf-5a86-88a7-5c3ff147390e', 'Plastikpalme', 'Keine', 'Offen', 'Edna versteckt sich hinter einer Plastikpalme, als Erika zur Bar kommt.', '[Bild 3 Szene 4]', '', ''),
('9ac7ac2d-14fa-517a-8095-e5c6ce0073ab', 'Campari Soda', 'Keine', 'Offen', 'Erika fordert von Bodo einen Campari Soda, wartet vergeblich darauf und geht selbst zur Bar.', '[Bild 3 Szene 4]', '', 'Mit Zitronenscheibe und Mini-Sonnenschirm'),
('a6c2e589-a108-57eb-8e0e-3e646598a3f6', 'Wein / Weinflasche', 'Unbedingt', 'Offen', 'Dora füllt Weingläser zum Stimmen der Glasharfe; später wird Wein serviert bzw. verschüttet und im Finale geworfen.', '[Bild 3 Szene 5]', '[Bild 4 Szene 1] · [Bild 5 Szene 1] · [Bild 5 Szene 5] · [Bild 6]', '3D gedruckt

Marko modelliert
Maßstab 2:1'),
('b25a1638-b91b-5ec9-a78c-e2e160a3c36e', 'Weinglas', 'Unbedingt', 'Offen', '', '', '', ''),
('a8860913-f5c5-52ca-a5d9-66f2142f368f', 'Whisky / Whiskey', 'Keine', 'Offen', 'Katharina verschüttet den Inhalt eines Whiskyglases über den Kapitän; nach dem Finale verlangt er Whisky.', '[Bild 3 Szene 6]', '[Bild 6]', ''),
('135fa6f3-f7e2-5e65-be6a-ab8147ae27b4', 'Liegen und Gurkenmaske', 'Keine', 'Offen', 'Bettina und Lea entspannen im Spa auf Liegen mit Gurkenscheiben im Gesicht.', '[Bild 3 Szene 7]', '', ''),
('f00a51a4-9b69-5400-8371-d4d10ea29577', 'Rezept', 'Keine', 'Offen', 'Arzt reicht Lea Nux Vormica 30 für die Verdauung', '[Bild 3 Szene 7]', '', ''),
('47e4a818-820b-5f42-9aee-8eb4287bbac3', 'Sektglas', 'Keine', 'Offen', 'Bettina, Lea und Margot haben beim Landgang je ein Sektglas in der Hand.', '[Bild 4 Szene 3]', '', ''),
('6aafd2c8-87bd-5134-9363-db309c21b6eb', 'Palme', 'Wichtig', 'Offen', 'Erika kippt die Asche hinter eine Palme im Palmenhaus; Edna legt später Blumen dort ab.', '[Bild 4 Szene 2]', '', 'Priorität aus CSV: So bald wie möglich'),
('b1d0047b-9838-594b-aa1d-8ee2f566eac0', 'Blumenstrauß', 'Keine', 'Offen', 'Edna legt einen Strauß an der Palme nieder; beim Dinner stehen Plastikblumensträuße auf Tischen, im Finale wird ein Strauß eingesetzt.', '[Bild 4 Szene 2]', '[Bild 6]', ''),
('d3b1acc9-ebb2-535f-a08a-b0f41e0c572d', 'Wind in den Haaren', 'Keine', 'Offen', 'Wind weht während Leas nachdenklichem Blick in die Ferne durch ihr Haar; szenischer Effekt statt Gegenstand.', '[Bild 4 Szene 3]', '', ''),
('9ac1af94-c113-530d-9ea2-dc92f6521cd8', 'Möbelstück', 'Vielleicht', 'Offen', 'Der Kapitän stößt beim Abgehen gegen ein Möbelstück oder alternativ gegen eine Person.', '[Bild 5 Szene 2]', '', ''),
('5ed1c5dc-a1a9-575a-a7b6-cbdef8650764', 'Serviette', 'Keine', 'Offen', 'Katharina versucht den Rotweinfleck auf Mathias’ Anzug mit einer Serviette zu beseitigen.', '[Bild 5 Szene 5]', '', ''),
('87fa5125-b2d6-5353-acc6-6c1fddb18eab', 'Wasserbomben', 'Keine', 'Offen', 'Unsere Idee', 'Inferno Abschluss', '', ''),
('f541412d-6b6f-5a7e-bb0b-e09fa8eb37e8', 'Bodos Wellensittich', 'Keine', 'Offen', 'Unsere Idee 
Bodo hat den Käfig mit im Gepäck', '[Bild 1 Szene 3]', '', 'Karla bring Käfig mit'),
('4777d9fc-cf04-5a3a-bed7-cf4d8a5d9811', 'riesiger Wels', 'Keine', 'Offen', 'Annika sichtet den Wels und weist Frederik darauf hin', '[Bild 3 Szene2]', '', 'FK'),
('da88ad57-42a4-5c4b-923d-a13564431d0f', 'Seifenblasen / Badeschaum', 'Keine', 'Offen', 'Der Fels ist in Seifenblasen gehüllt. Schaum Maschine', 'Wolken simulieren', '', ''),
('a47ac44c-7072-55d1-b2e9-7ac4499c9c09', 'Blutspringler Plame', 'Keine', 'Offen', 'Inferno', 'unsere Idee', '', ''),
('dcef58e0-5154-5b38-ad4b-cc33a633bb9e', 'Steuerrad', 'Keine', 'Offen', 'Kapitän hält das Rad mit einer Hand', 'unsere Idee', '', ''),
('b3134c6a-73bf-555a-adac-0ad6e7c61e55', 'Protestschild', 'Keine', 'Offen', 'Kim ist aktivistisch gegen Kreuzfahrt engagiert', '', '', '„Klimaschutz statt Kreuzfahrtschmutz„'),
('b6c5ebf5-2a06-5aad-9c3c-ca3601427af4', 'Geschirrhandtücher', 'Keine', 'Offen', '', '', '', '7 stück'),
('8be5443e-306a-5aff-9a76-d7fb0e9b1c5c', 'Lange staubwedel', 'Keine', 'Offen', '', '', '', '7 stück')
) AS source(id, name, priority, status, context, first_scene, other_scenes, notes)
WHERE NOT EXISTS (
    SELECT 1 FROM public.props AS existing
    WHERE existing.id = source.id::uuid OR existing.name = source.name
)
ON CONFLICT (id) DO NOTHING
RETURNING id, name;

COMMIT;
