# CozyStats

CozyStats is a Balatro mod adding Run History to the game. Every played hand is automatically recorded together with jokers and held cards. All past runs can be viewed in the History tab in main menu. Within a run view, played hands are sorted by ante and blind, shown with score breakdown as well as jokers and held hands at the time of playing. Run can also be renamed to better keep track of it.

The mod was originally supposed to feature more stats, hence the more general name. I (NoxZet) am unlikely to continue much development, and so I am releasing this mod as is, arguably packed with a great polished feature.

There is an unpolished feature that enhances the "Card Stats" (accessible in "Stats" menu) with paging and an option to show win count of individual jokers. This can be enabled by uncommenting line 124 in `main.lua`.

### History TODO
- Add Blind/Boss info
- Record and display content of deck
- Display card back (deck) and stake
- Change name editor to Balatro default one
- Search/filter functionality
- Deleting runs
- Setting to not save runs that don't make it past 1st ante

### Other TODO
- Fix cards not animating in Card Stats
- Fix the terrible controller support in Card Stats
- Fun stats such as: Wheel of Fortune success rate, Gros Michel/Cavendish breaking rate...

This project is released under GPL version 3. In a nutshell, you can do anything you want with it for your own use. If you release a modification to the public, it must retain this license (ie. you must permit anyone who downloads your modification to make their own modifications and distribute them). Snippets from this mod are likewise permitted to be used in other mods that use GPL 3 license. Also retain `NoxZet` credit in mod tab (in `author` field of `CozyStats.json`), along with any new one(s).