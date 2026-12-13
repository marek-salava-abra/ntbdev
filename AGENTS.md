# Pokyny pro Codex

- Při psaní nebo úpravách PascalScriptu pro ABRA Gen používej katalog `abra-scripting/26.5.80.jsonl` (relativně ke kořeni repozitáře). Vyhledej v něm vestavěné funkce a procedury a použij ověřené signatury, typy parametrů a výchozí hodnoty. Pokud u položky chybí popis nebo se cílová verze ABRA liší, ověř chování v Class Exploreru cílové instalace.
- V PascalScriptu pro ABRA Gen vytvářej nové knihovny jen tam, kde mají skutečné využití ve více skriptech nebo kde jejich oddělení výrazně zlepší čitelnost. Logiku používanou jediným skriptem ponechávej zpravidla přímo v něm. Používej výstižné názvy a jednoduchý tok řízení, aby se dal kód číst a upravovat bez zbytečného přeskakování mezi soubory.
