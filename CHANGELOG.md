# VoidQuest Changelog

## 1.0.0 — 2026-12-26
- **VoidQuest is now part of VoidMap.** The quest guide lives in VoidMap from VoidMap 0.5.0 on; updating VoidQuest installs VoidMap through the CurseForge app. Your saved data moves to VoidMap by itself the first time it loads. This version is a small file that only hands your data over; it runs nothing else.

## 0.3.66 — 2026-12-20
- **WoW Forever, fixed: the LFG button's chat post shows the quest as a real link.** It sent the quest's name as plain text, so nobody could click it to see what it is. The post also names the elites you still need ("Blasted Lands: Grol the Destroyer, Lady Sevine").
- **WoW Forever: shift-click a quest while you're typing and it goes into that text box,** in chat or in the LFG post. When you aren't typing, shift-click still shows you the way.
- **WoW Forever: "List in Group Finder" on a quest's LFG window** opens VoidLFG's List me with the quest's zone ticked and shows what to type in the note.
- **WoW Forever, fixed: the box at the quest giver said "nothing lasting" about quest lines that end in a good bag.** It only counted blue or better rewards, and most bags are green. Now a bag with 14 or more slots always counts, and a smaller one counts when it's bigger than your smallest bag. You see it by name: "Leads to: Demon Hide Sack (16-slot bag)".
- **WoW Forever: a "?" on the map for quests that are ready but the game marks nowhere.** Some quests count as done the moment you take them ("find out what became of Kirith") and showed nothing at all. Click the "?" for the way there.
- **WoW Forever, fixed: long quest lines named the wrong next quest.** More than 10 quests from the end (the Demon Hide Sack's line has 22), the "do this first" line stopped in the middle. It now goes all the way to the one you're on.
- **WoW Forever: search bags by size in the Quest Book.** "18 slot bag" or "16+ slot" lists the quests that give one, the bosses that drop one and the vendors that sell one. Drops from raids that aren't open yet are left out of every search.
- **WoW Forever, fixed: "You aren't in a party." after a layer hop, from other addons too.** When the hop's helper leaves, the game still counts you as "in a group" of one for a while, and any addon that talks to the party then (DBM does) got that line back in chat. While nobody else is in your group it is now hidden; in a real group it still shows.

## 0.3.65 — 2026-12-14
- **WoW Forever, fixed: a "blocked action" error from VoidNet during fights.** When the game turned you away from the Void sharing channel and the retry landed in a fight, the addon tried to leave the channel mid-combat, which the game blocks (BugSack showed `LeaveChannelByName`). It now waits until the fight is over, then rejoins.

## 0.3.64 — 2026-12-12
- **WoW Forever, fixed: a stray "You aren't in a party." in chat.** When a layer hop didn't go through (you accepted the helper's invite but the group never formed), VoidLayer still tried to leave the group as it moved on, and the game answered "You aren't in a party." at what looked like random moments. Now it only leaves a group you're really in. The fix reaches every Void addon you run.

## 0.3.63 — 2026-12-11

- **WoW Forever, fixed: the players box could say "rejoining..." for minutes after you were back in.** When the game turns you away from the Void sharing channel for a moment (it does that after some loading screens), VoidNet tries again and gets back in, but the box only showed your numbers again at its next 5-minute check. Now it reads the channel as soon as you're back in, so the numbers return within seconds. The fix reaches every Void addon you run.

## 0.3.62 — 2026-12-09

- **WoW Forever, fixed: Void addons no longer take your low chat channel numbers.** The Void sharing channels used to be joined before the game's own, so General or Trade had a different number for you than for everyone else (ask a guildie "what number is General?" and yours didn't match). Now the Void channels are moved behind the game's channels and any you joined yourself, keeping their order, so /1, /2 and the rest match everyone else's. It happens by itself a few seconds after you log in, never in combat or in a battleground.
- **WoW Forever, fixed: Blizzard's quest tracker no longer pops up in battlegrounds.** Inside a battleground or arena your outdoor setting for the tracker now applies, also after a /reload in one.
- **WoW Forever: raids are open.** The list of quests that need a raid now names the raid (or raids) each one needs, so VoidGear can show the quests of Onyxia's Lair again while the raids that aren't open stay hidden.

## 0.3.61 — 2026-12-08

- **WoW Forever, fixed: Void sharing no longer shows "blocked" after a loading screen.** Right after a loading screen (entering a dungeon, a battleground, a /reload) the game can turn you away from the sharing channel for a moment. VoidNet read that as a ban and used up every backup channel in seconds, so sharing stayed "blocked" for up to an hour. Now it tries the same channel again (after 20, 40 and 80 seconds) and only moves on if it keeps being refused; a real ban or a changed password still moves on at once. While it tries again, the Players online box says "rejoining..." instead of "blocked".

## 0.3.60 — 2026-12-07

- **WoW Forever: hijackers of the sharing channel are kept out, without hurting innocent players.** Only an act the game itself names (someone kicking or banning a player, or changing the channel password) can mark a player as a hijacker, and only after they were asked and never answered as a Void player over about half an hour; a Void player heard from in the last hour is never marked. Such a mark is shared with other Void players (it counts once 3 of them saw it), and a Void player who owns the channel bans marked hijackers from it. What is only suspected (someone handed moderator powers by hand, a refusal right after someone gained power) stays on your client: that player just isn't handed the channel.
- **WoW Forever, fixed: sharing no longer gets stuck on "blocked".** When VoidNet moved to a backup channel, it joined the new channel before the game had let go of the old one; the game refused that join, it was read as a ban, and every backup of the hour went in seconds: the players box said "blocked" until a /reload. It now leaves first and joins once the old channel is gone, and tries a refused join once more before it counts. When every backup refuses you (someone can take them over, since the names come from public code), it falls back to one of the hour's channels that still lets you in and stays there, instead of showing "blocked" for the rest of the hour; only if all four refuse you does it show "blocked", and it tries again every 5 minutes. A channel owner who doesn't answer now gets 5 checks a minute apart (was 3, 30 seconds apart) before everyone moves, so a Void player busy in a long boss fight isn't taken for a hijacker.

## 0.3.59 — 2026-12-07

- **WoW Forever: gear set data for VoidGear's new Gear sets tab.** Every set on WoW Forever with where each piece comes from (dungeon drops with their chance, quests, vendors with the rank or standing they need, crafting), plus the reputation and PvP vendors' other gear. VoidGear 1.3.14 shows it.

## 0.3.58 — 2026-12-06

- **WoW Forever: the quest sword says why.** Some mobs get the gold sword because they drop something a quest needs even though the quest never names them (Dredge Strikers in Silithus drop the Sandworm Meat that Kitchen Assistance's dumplings are cooked from). Their tooltip now says so: "Drops Sandworm Meat for Kitchen Assistance".
- **WoW Forever: which quests need a raid.** VoidQuest now knows the quests that need a raid even when you hand them in outside one (Head of Onyxia in Orgrimmar, the Brood of Nozdormu quests in Tanaris, the Thunderfury chain), from VoidDB. VoidGear uses it to keep raid rewards off its Quest upgrades while WoW Forever has no raids open.

## 0.3.57 — 2026-12-05

- **VoidHub window, calendar pages (with VoidCalendar):** with "My time" on, events sit on their date in your time (a 12 AM raid showed a day late). The month view's "+N more" no longer hides under the third event. The Start page's next event shows its time, skips events that already started, and says "Running now" for holidays under way.

## 0.3.56 — 2026-12-03

- **Retail: the quest sword over the mobs your quests need.** A gold sword over a mob that counts for one of your unfinished objectives (read from the game's own tooltip for it), a pale blue one over rares. Same switch as on WoW Forever (/vq dots); Questie's own icon wins when Questie shows one.
- **Retail: fixed a freeze** in the guide on a map that is its own parent (the climb to the zone now stops).
- **Quest Book (WoW Forever):** when a dungeon's entrance isn't known yet, the message names VoidMap's dungeon guide, which learns it (VoidDungeon moved into VoidMap 0.4.0).
- **VoidHub window:** VoidDungeon is listed as part of VoidMap; the PvP rank page marks your next rank on its bar; with VoidHonor installed, its voidscout.io sharing switches show there too; a new VoidLayer picture.

## 0.3.55 — 2026-11-30

- **Quest Book:** during a search that lists dungeon drops it redraws only when a drop name it's waiting for arrives, and a quest that fails to load no longer redraws it.
- **VoidHub window (WoW Forever): no more redrawing over and over.** Its pages redraw only when something they're waiting for arrives. The Quest Book page used to redraw whenever any item loaded anywhere in the game (tooltips, the Auction House), and the gear upgrade pages could redraw every second with a short pause.

## 0.3.54 — 2026-11-29

- **VoidHub window, Start page:** the weather where you are, next to your zone, with an animated sky behind your name: rain, snow, a sandstorm, the sun by day, or the moon and stars on a clear night.
- **VoidHub window:** new pictures for VoidHonor (the battleground box with its capture timers) and VoidChat (the Trade board) on the pages of Void addons you don't have yet.

## 0.3.53 — 2026-11-29

- **New: Legacy points page (WoW Forever).** Open the VoidHub window (right-click the VoidHub minimap button, or /vhub) and go to Quests > **Legacy**. It shows your Legacy points (earned on your account, what this character can use, unspent). Click the perks you want and it lists the order to buy them in, with any points a perk needs spent first. Under that, the quickest open challenges for you, easiest first: the dungeons you still need (click for the way there), class levels on your alts, professions (on a character that has them), Field of Honor weeks, ranks, reputations and raids. Times are a rough guide.

## 0.3.52 — 2026-11-27

- **Fixed: lag in battlegrounds.** Inside a battleground or arena the quest guide kept redrawing on every battleground event, though it has nothing to guide there (in Alterac Valley it was half of all addon work, with hitches up to 60 ms). It now keeps its last picture until you leave, then redraws once. About 11 times less work in Alterac Valley.

## 0.3.51 — 2026-11-26

- **Fixed: Void players losing each other every hour (WoW Forever).** On the hour, every player's addon checked the new hour's shared channel at once. With 200+ players the channel's owner couldn't answer them all in time, so most addons gave up on it and moved to backup channels: within minutes everyone was spread over 4 channels, sharing only with a slice of the others, and the players box dropped (230 to 65 on the Alliance side). Now a few players check right away and the rest later, spread out, so everyone stays together. A channel taken over by someone else is still left within minutes. Also: the players box shows the right count a minute after the hour instead of five, and a channel's owner is no longer missed in channels of 300+ players.

## 0.3.50 — 2026-11-25

- **VoidHub window (WoW Forever):** right-click the VoidHub minimap button (or type /vhub) for every Void addon in one window: quests, layers, gear, gold, professions, combat, dungeons and more, each drawn from its own addon, with a Start page for what to do right now. Addons you don't have show a screenshot and how to get them. Shift + right-click opens Copy settings from another character. It comes inside every Void addon: nothing extra to install.
- Notes your reputation at quest givers whose quests need one, to find the real requirement where the game's own quest data is wrong (Blackmaw Hold's Timbermaw quests).

## 0.3.49 — 2026-11-25

- **Much lighter on your computer.** VoidQuest was the heaviest Void addon: its guide panel redrew itself several times a second, on every loot. It now redraws only when your quest log really changes, and not at all on a flight path (once when you land). In our measurements it went from 1.57 to 0.28 ms a frame, and stutters dropped from 159 to 9 per 1000 frames.
- **Map and minimap "!" pins stay put** and only move when you do; quest data shared by other players is added once a minute instead of all the time.
- **Route without the freeze.** Opening Route used to lock the game for a second or two while it planned. It now plans a little at a time, and keeps the plan: turning in, abandoning, picking up or finishing a quest changes the route in place. "Plan again" starts over.
- **WoW Forever: the other faction's quests are gone.** Quests only the other side can take no longer show in the guide, the Quest Book, the zone list or on the map.
- **Quest Book:** a quest you haven't taken yet says how many quests come before it and where it starts, right on its row.

## 0.3.48 — 2026-11-24

- **Layers work again after the game's November 20 update (WoW Forever).** The update gave every NPC a number of its own, so the layer read off the NPCs around you kept jumping. The layer engine every Void addon shares (from VoidLayer 0.6.0) now names your layer itself and lets the game keep the name right: a world refresh or a hop gives you a new name, Void players who turn out to be on one layer take one name, and a layer hop turns down an invite from a helper who's on your layer already.

## 0.3.47 — 2026-11-21

- **Works next to Questie.** With Questie running, the map "!", minimap objective dots, quest mob icons on nameplates and NPC tooltip quest lines show once (Questie's), the two no longer flip Blizzard's quest tracker on and off, and auto accept / turn-in never clicks the same quest window as Questie's. Turn off Questie's "Available Normal Quests" and VoidQuest draws the "!" again; "Hide Questie" brings all of VoidQuest's marks back.

## 0.3.46 — 2026-11-20

- **Quest givers in English.** Some quest givers learned from other players showed in Spanish ("Tabernero Farley" for Innkeeper Farley). Every name now comes from the NPC itself, in English.
- **More Alliance quest givers and mob spots (WoW Forever).** About 170 quests got a better giver, spot or turn-in from Alliance players, and more quest mobs are where players actually found them.

## 0.3.45 — 2026-11-20

- **The guide says how to do a quest (WoW Forever).** Under a quest in your log: where what it asks for comes from (and when that's inside a dungeon), "Do it alone: leave your group" for quests you must do alone, who to bring it to, and the quest that comes next. Built for The Talisman of Kazdor, for every quest (3,505).
- **No "!" for quest givers who won't talk to you yet (WoW Forever).** 128 more quests know the reputation they need, from Blizzard's own quest data: the Timbermaw quests in Azshara (Furze, Elder Bramblesnap, Gatekeeper Rageroar) now say "Needs Neutral with Timbermaw Hold" instead of showing a "!" at a hostile giver.
- **Fewer quests of the other faction.** 68 more quests are known to be for one faction only (from Blizzard's data, or because every NPC who gives them serves one side), so they no longer show to the other.

## 0.3.44 — 2026-11-20

- **More quests know where they start and end (WoW Forever).** The quest data now has WoW Forever's newest content, including the Alcaz Prison chain (More Valuable Than Gold ends at Connery's Trunk in Westfall): 4,416 quests with a known giver (was 3,791), 6,289 chain links (was 5,403), and more mob spots. Plus what VoidQuest players measured, Horde and Alliance: 3,207 mob spots and 644 quest givers.
- Fixed: 19 quests had lost the names of their rewards.

## 0.3.43 — 2026-11-20

- **Quest mob spots and quest givers updated with what VoidQuest players found (WoW Forever).** 3,175 mob spots are now measured by players instead of taken from outside data (8.3%, up from 6.3%), 17 mobs players found counting for a quest were added, and 14% of quest givers are now player-measured (up from 12%).
- **Summon quests: the object first (WoW Forever).** For quests where you do something at an object before the target shows up, the route's first stop is that object: the Ruined Lifeboat before Negolash, the Seal of the Earth before its boss, Eliza's grave. With VoidGPS, searching the quest takes you there too, then to the boss once you've used it.

## 0.3.42 — 2026-11-19

- **The zone suggestion no longer looks like a quest you're on (WoW Forever).** The line under the zone name now reads "! Not taken yet: Stranglethorn Fever from Witch Doctor Unbagwa" with the quest name in white, not the green of the quests in your log. With nothing to suggest it says so in grey.
- **The guide step has its own box.** Under the Zones / Dungeons tabs, the quest you're guided to ("Pick up", "Talk to", the way there) sits in a thin box, and an **Active** heading starts the list of your quests below it.
- **Quest items you can safely delete are now exact (WoW Forever).** The red "safe to destroy" mark shows only when every quest that uses the item is turned in, or is one your character can never take. Items a quest hands you (like Bel'dugur's Note) are kept until you turn that quest in; items for repeatable turn-ins are always kept. Items from quests you finished before VoidQuest was watching now get a verdict too, and hovering an item in your bank shows the same answer. When in doubt, it says keep.
- **LFG on elite quests (WoW Forever).** Elite quests in your list get a small orange **LFG** tag. Click it to see who in chat mentioned that quest or its elite in the last 30 minutes (click a name to whisper), a ready-made LFG line you can edit and post with one click (nothing is sent before you click Post), and a button to ask VoidQuest players on the same quest. While you quest, one chat line tells you when someone in chat names one of your elite quests (setting, on by default).
- Settings: the two group-up boxes showed unticked while they were on; fixed.

## 0.3.41 — 2026-11-18

- **The Quest Book finds dungeon drops (WoW Forever, with VoidDungeon).** Search "sword", "two hand axe", "off hand", "plans" or an item's name and, below the quests, every boss drop that fits: the boss, the dungeon and its levels, and the drop chance, the ones for your level first. **Only what I can use** works here too, and a dungeon or boss name narrows it ("sword deadmines"). Click one for the way to the dungeon's entrance.
- **The "worth it for you" box:** hover an item in it for its tooltip; shift-click links it in chat.

## 0.3.40 — 2026-11-18

- **Quests that start from an object are shared too (WoW Forever).** A pylon, a wanted poster or a book that gives a quest was only learned by the player who found it. Now it reaches other VoidQuest players like a quest giver does, so new quests (like the ones in Shen'dralas) fill in faster for everyone.
- **Strange Pylons** (Shen'dralas) now has its "!" at the Shen'dralar Pylon.

## 0.3.39 — 2026-11-18

- **Quest mob spots and quest givers measured by Void players (WoW Forever).** VoidQuest now also shares, once each, the quest givers and mob spots the shipped data has but Void players haven't confirmed yet. Once two players agree, VoidDB ships the spot they measured. This version already ships over 2,400 measured mob spots and turn-in spots recorded at the quest window.
- Quest data updated: more quest givers, turn-ins, levels and mob spots, and the reputation players saw quests give (2+ players).
- `/vq net` also says what came in from other players: new to you, backing a spot that isn't settled yet, or already known; and how many questions you answered.

## 0.3.38 — 2026-11-17

- **Layer helping finds players faster (WoW Forever).** A layer question now reaches the Void players it asks in about a second instead of eleven, so Refresh and hops see the other layers right away. Same message rate over time, well under the game's limit.

## 0.3.37 — 2026-11-17

- **VoidNet: one hidden channel for every Void addon (WoW Forever).** VoidLayer, VoidSweep, VoidQuest, VoidGather, VoidBounty and VoidDungeon now share ONE channel instead of one each. The Void players box shows **VoidNet** (every Void addon player online, each counted once) with **Layer helpers** under it. Players on an older version are still reached through the old channel, which goes away 30 days after the last of them updates.
- **Harder to grief:** the channel name changes every hour, with backups. If someone takes the channel over, bans or kicks Void players, or changes its password, every Void addon moves to the backup and ignores that player for 24 hours (a report from others counts only when 3 different Void players saw it). Nothing is shown as a list of names.
- **You can now help other players change layer** (WoW Forever): when a Void player on your layer asks, you send them a quick group invite, only while you're solo and out of combat. A short pop-up says so once. Don't want it? Turn it off with a checkbox at the bottom of VoidQuest's settings (the same switch for every Void addon).
- **Record the mobs you see (WoW Forever):** VoidQuest keeps every mob you see or kill in the open world: its name, level, where you stood closest to it, and your kills. It stays on your computer; `/vq atlas` shows it. It's used to check quest data. Turn it off in settings (Guidance).
- **Void windows open in front** of other windows and come forward when you click them; only one first-time pop-up shows at a time.

## 0.3.36 — 2026-11-16

- **WoW Forever: a quest item you'll need later says so.** Hover it and VoidQuest tells you the quest it's for, its level, who gives it and where, and whether you can take it yet ("Needs level 35 (you're 30)", "First: ...", or "You can take it now").
  - Every WoW Forever quest counts, not just the ones in your log, so an item for a quest you haven't picked up yet is marked keep.
  - Items used somewhere first are covered too: the **Sacred Mallet** says to use it at the altar on top of Jintha'Alor to make the Mallet of Zul'Farrak, which summons Gahz'rilla in Zul'Farrak.
- **No more yellow ? on quest items in your bags.** It meant "no quest found" but read as "delete me". An item VoidQuest can't place now has no mark, and its tooltip says to keep it if unsure. The red X ("safe to destroy") only shows when its quest is turned in and no other quest needs it.
- After updating, restart WoW fully (a /reload isn't enough: there's a new data file).

## 0.3.35 — 2026-11-16

- **WoW Forever: whose loot is this mob?** Hover a mob and a small box above its tooltip tells you:
  - **"Loot: free, not tagged yet"**: nobody has hit it.
  - **"Loot: yours"** or **"your group's"** (with the loot rule) while it's fighting you or your group.
  - **"Loot: someone else's"**: another player tagged it first, and who it's fighting when that's another player.
  - **"Loot: open"**: it's fighting something else and no other player has tagged it.
  - On a corpse with loot left: **"yours, loot it"** or **"not yours"**.
  - Turn it off in Settings > Guidance > "Whose loot on mob tooltips".

## 0.3.34 — 2026-11-16

- **WoW Forever: 217 more quests get the gold sword and map dots.** The game's tooltip only names the mobs your quest log asks for, so many quests had nothing at all. Now VoidQuest marks them itself:
  - **Mobs that drop something the quest needs** even when the log doesn't list it (Grim Message's Witherbark Skulls for Nimboya's pike).
  - **Places to go**, as a spot on your map ("Go here for: ..."), gone once that part is done.
  - **What to use your quest item on**, and things like "use the cannon".
  - **Mobs whose kills count** for your quest.
  - The sword shows only while that quest is in your log and not finished.
- Windows open in front of the Void windows already open, and come forward when you click them.

## 0.3.33 — 2026-11-15

- **Quests to take along (WoW Forever):** hover a quest in your log to see the quests you haven't picked up that go with it: the same mobs, or mobs in the same area. Their "!" on the world map turns gold (even outside your density setting) and says which quest it goes with.

## 0.3.32 — 2026-11-15

- **Credits:** the game data this addon ships is now called **VoidDB**; full credits and licences of the open data in it are in NOTICE.txt and the README.

## 0.3.31 — 2026-11-15

- **WoW Forever: sharing works like a torrent now.** Quest givers, quest-mob spots and quest facts used to go to a few random players once and stop. Now every Void player compares what they know with one random player every few minutes and only what differs moves, so a find reaches everyone and players who log in later still get it, with the same small traffic at 50 or 5,000 players. VoidDungeon's mob marks and VoidSweep's rare spots, kill times and respawn times share the same network (one channel for all of them).
- **Players on older versions keep working.** Their reports still count and they still get yours. Once no older version has been seen anywhere for 30 days, the old messages stop by themselves (they start again if one shows up). `/vq net` shows when an older version was last heard.

## 0.3.30 — 2026-11-14

- **The quest you're on gets the same badges as the lines below it:** how many in your group are on it, how many VoidQuest players here are on it, and the **S** to share it with whoever doesn't have it. Alt-click it to share, and its tooltip lists who in your group has it.

## 0.3.29 — 2026-11-14

- **Quest mobs get a sword, not a "!".** The yellow "!" over mobs you need for a quest looked just like a quest giver's. It's now a gold sword (a pale blue one over rares), so a "!" always means someone to talk to.
- **Group quest progress in a mob's tooltip, tidied up.** In a group the game lists every quest, then every player, then each player's count, one per line (four quests in a group of four was over 30 lines). Now each objective is one line with everyone on it: "Bloodscalp Ear /15: You 7 · Elementrix 10 · Poptimus 8 · Mokiya 9", names in class colors. Quests you still need come first, then ones a groupmate needs, and finished quests shrink to one line ("Hunt for Yenniku: everyone done"). Solo tooltips stay as they were.

## 0.3.28 — 2026-11-13

- **WoW Forever: quest rewards that were missing are back, 213 quests in all, mostly dungeon quests.** Blizzard's Forever data leaves out the item rewards of many Classic quests, so "Into The Scarlet Monastery" showed no Sword of Omen. The Quest Book now shows those rewards with item tooltips, and searching for an item finds the quest: type "sword of omen".
- **"Pick one" only when it's known.** For the filled-in quests the data doesn't say which items you choose from and which you get anyway. VoidQuest reads that from the game: right away for quests in your log, and for any other quest once a quest giver has shown it to you (it's remembered). Until then the items are listed with "not known yet which are a choice", never a guess.

## 0.3.27 — 2026-11-12

- **Fixed: a side of a box could be missing**, e.g. the right line of the recipes box and its buttons when the game window is an odd number of pixels wide. Every Void box now always shows all four border lines.

## 0.3.26 — 2026-11-12

- **WoW Forever: when an item a quest needs comes from another quest, it says so.** Catch of the Day wants Bloodbelly Fish, and Jinar'Zillen only offers "Fish in a Bucket", which looks like a low-level side quest. The quest's hover (and VoidMap's quest page) now reads "Bloodbelly Fish: take 'Fish in a Bucket' from Jinar'Zillen, it gives them (it asks for Shellfish from a Shellfish Trap, or buy them)", and the route sends you to Jinar'Zillen for that step.
- **Fixed: inside a dungeon the panel listed every quest you have.** With none of that dungeon's quests in your log, it filled up with other zones' quests. Now it shows only the dungeon's own quests, or "No quests of yours for Razorfen Kraul", with the rest under "+N more".
- **WoW Forever: group up with players on the same quest.** Ctrl-click a quest in the panel (or `/vq group`): VoidQuest finds the other VoidQuest players in your zone on that quest and asks the 4 closest with a pop-up (your name, level and class, Accept or No thanks). Whoever accepts joins your group by itself. Ctrl-click again to ask the next ones. No thanks, or no answer within 5 minutes, means that player is never asked about that quest again. You can turn being asked off in settings.
- **WoW Forever: route plan, the best order for your quests.** The panel's new **Route** button (or `/vq route`) plans every quest in your log you can do solo: where to do it, where to hand it in, in the order that wastes the least time, with turn-ins batched, and adds quests you could pick up on the way when they're worth the detour, and the next quest in a chain right after the turn-in that opens it, and areas you haven't discovered yet when they're on the way (Explore Azeroth is a Legacy point). Quests above your level count as slower and wait until you've levelled toward them. It shows the total time, XP and XP per hour; click a step to be guided there. Dungeon, raid and elite quests are listed apart. Plans again when your log changes.
- **Quest levels in front of quest names** on the panel: "[30] Horde Presence", [30D] dungeon, [30R] raid, [30+] elite. Settings: "Show quest levels".
- **WoW Forever: hover an NPC to see its quests for you.** A quest giver's tooltip lists the quests it has that you can take now, with their level; a turn-in NPC's lists the quests in your log it takes.
- **WoW Forever: quest history.** The Quest Book's tooltip says when you turned a quest in and at what level.
- **WoW Forever: how long a quest really takes, and the XP per hour.** VoidQuest players measure the quests they do solo at the quest's level (within 2 levels), counting only the time spent on that quest, and share it. Once two players agree, the quest's tooltip and the box beside the quest window say "Takes about 10 min solo at its level · ~18,000 XP/hour".
- **WoW Forever: quests players give up on** are marked "Players often give up on this one" (abandoned after 10+ minutes of work, unfinished, not grey for them).
- **WoW Forever: see who's on your quests here.** A small grey number at the end of a quest line shows how many other VoidQuest players in your zone are on it (hover for the line, Ctrl-click to group up). Arriving in a zone, one chat line says how many share your quests, at most once per zone every 30 minutes (can be turned off). No pop-ups.
- **WoW Forever: escort quests say why the giver may be missing.** While another player has an escort going (Free at Last, Freedom to Ruul, Missing In Action and 42 more), the giver is gone for everyone until it ends. The pickup line and the quest's tooltip now say so: "Escort quest: if Lakota Windsong isn't here, another player is on the escort. Back in a few minutes."
- **Players check the escort list together.** VoidQuest notes what you really see at escort quests: a group member starting one, one failing, and how long you waited at the giver before it was offered. That's shared like rewards are (held back 10-20 minutes, no names), so a quest the list missed shows the note once two players saw it is an escort, and the note gives the real wait ("Players waited about 5 minutes").
- **Every VoidQuest window can be dragged and stays where you put it**, even after a restart: Quest Book, route plan, zone list, settings, campaign and zone guides, weekly tracker. The guide panel's spot now survives a restart too.
- **The players-here box:** its tooltip no longer covers the box while you drag it, and it opens above or below the box depending on where the box sits on screen.
- The Void hub's info window now stays where you put it.

## 0.3.25

- **WoW Forever: only quests you can take get a "!".** VoidQuest now checks what every quest needs before its giver offers it: your level, class and race, an earlier quest, a profession skill or a reputation. A quest for another class or race, or one closed off by a quest you did, no longer shows; a quest you can't take yet waits, and the zone list says why ("Needs level 30", "Needs Honored with ...").
- **A grey "!" for quests that need an earlier quest somewhere else**, at the giver: hover it for "Go get *The Swarm Grows* from Korran in The Barrens first", click it for the way there. It names the first step you still need, even several quests back.
- Escort quests (like Free at Last) show again; a data flag had hidden them as holiday quests.
- **The Void hub button opens one panel now:** every Void addon you have by name, grouped, with its on/off switches under it, and a Background slider. It replaces the ring of unnamed icons.

## 0.3.24

- **Share one quest at a time.** The Share button is gone (it offered your whole log to everyone in the group). In a group, a small green **S** now sits at the end of each quest line that someone in your group doesn't have: click it to share just that quest, hover it to see who's missing it.
- **The panel's buttons moved to the bottom.** Book, Zone, Lines, the quest-density button, settings and the Blizzard-tracker box sit in a row along the bottom edge, so the title at the top always has room.
- **Resizing is live.** Drag the corner and the quest lines, buttons and group counts follow as you drag; a taller panel shows more quests right away.

Tested on WoW Forever (retail not re-tested).

## 0.3.23

- **The panel's buttons stay inside it.** In a group, the Share button could hang out past the left edge of a narrow quest panel. The buttons now shrink to fit the panel's width. Tested on WoW Forever (retail not re-tested).

## 0.3.22

### WoW Forever
- **No more "!" that appear and vanish.** On a fresh install (or a zone VoidQuest hasn't seen) every quest's level was still loading, so every quest got a "!" on the map until the levels came in and the too-high ones dropped off a few seconds later. A "!" now waits until its quest's level is known (or 8 seconds, if the game never answers).
- **Hunters and druids:** pointing at a tracked mob's dot reads it once, at the average of where your cursor was, instead of once per wiggle.

## 0.3.21

### WoW Forever: quest-mob spots, closer
- **The spot is where you got closest to the mob.** While a quest mob's nameplate is up, VoidQuest checks how near it is with the game's own range checks (about 10, 20 and 28 yards) and keeps the spot where you were closest: within 10 yards when you ride past, instead of where its nameplate first showed up 40+ yards away.
- **Hunters and druids:** point at a tracked mob's dot on the minimap (Track Beasts / Humanoids) and that quest mob's exact spot is saved.

## 0.3.20

### WoW Forever: quest-mob spots, shared
- **Mob markers learn from everyone.** When a quest mob's nameplate shows up, VoidQuest already remembered where; now spots the shipped data doesn't have go to other VoidQuest players, and **once three players have seen a mob at the same spot, it's a marker for everyone**. The spot is averaged, so it settles where the mobs really are. Mobs players confirm count for a quest our data doesn't link get markers too.
- **Quests you've already done count.** Mobs of quests you don't have (done, or never taken) are recorded too, with no icon for you, so their spots help everyone still on those quests.
- Sent like quest givers: held back until you've left the map or 10-20 minutes, never live; tiny messages; `/vq net` shows your spots and how many were confirmed. Your earlier sightings are shared once.

### WoW Forever: sharing per faction
- **Horde and Alliance now share on separate channels.** The channel listed both factions, but whispers don't cross them, so every message to the other faction bounced and the Players online box counted players you couldn't reach. `/vq net` now also shows how many whispers bounced.
- Older versions stay on the old channel: please update.

## 0.3.19

### WoW Forever: the Quest Book
- **New: the Quest Book** — like the achievements window, for quests. The **Book** button on the panel (next to Zone), a key binding, or `/vq book`.
  - **Every zone on the left** with your progress (done / total), grouped by Kalimdor, Eastern Kingdoms and dungeons.
  - **Done, can do now, in your log, later**: filter buttons with counts. Quests far above your level are "later"; a grey **?** is a quest you're still on, a yellow **?** one that's ready to turn in.
  - **Search quests by their rewards**: "off hand sword", "blue leather pants", "green cloak", "bag". Every word has to fit the same reward: its slot, weapon or armor type, quality (blue, green, purple...) or name. Quest names and zones work too.
  - **Only what I can use** (on by default): leaves out rewards your class can't wear or wield.
  - **Reward icons on every line**: hover for the item, shift-click to link, ctrl-click to try it on. Click the quest for the way to its giver.
  - **Summary**: your progress overall and per continent, and the quests you can do now closest to your level.
- **Only your faction's quests**: Blizzard's quest data leaves the faction blank on most Forever quests, so Horde players saw Ironforge and Darnassus quests (and Alliance players Orgrimmar ones). VoidQuest now knows each quest's side (from VoidDB), everywhere: the Quest Book, the zone list, the map's "!" and the quest box. Hidden test quests are gone too.
- **Bags**: every quest that gives a bag, with its size ("12-slot bag", "8-slot quiver"), and the bags you can buy, normal and reagent bags (herb, mining, skinning), with price, the nearest vendor and the way there. Quest tooltips now say a bag's size.

### WoW Forever
- **Find your quest's mobs:** one marker per unfinished objective on the minimap edge pointing the way while it's out of range, at the spot once in range, gone when you're there. Red = kill, yellow = drops the item, blue = object, pale gold = the game's own objective point.
- **Quest icon on nameplates** over each mob in view that counts for your unfinished objectives (and rares), from the game's own quest data.
- **Learns where mobs really are:** spots you see quest mobs at feed the markers (stays on your PC).
- **Quest rewards shared:** quest rewards and reputation gains seen in game are shared with other VoidQuest players and confirmed by two before use. See Privacy.
- **Pins to another continent** take the zeppelin (and VoidGPS's learned boats when installed).
- Coffer key and delve tracking no longer run on Forever.

## 0.3.17

- **WoW Forever: the quest's own rewards, for you.** The box beside the quest window now reads the rewards straight from the quest window and says which are for your character: "Rewards for you: Quilboar Blaster", or "Rewards: none for your Rogue (mail, shields)". A blue reward you can use makes it **worth it for you**. Blizzard's quest data has no rewards for many quests (A Vengeful Fate showed "nothing lasting" even though it offers a blue gun).

## 0.3.16

- **WoW Forever: dungeon or out in the world?** The box beside the quest window now starts with what kind of quest it is: **Dungeon quest: Wailing Caverns (bring a group)**, **Raid quest**, **Elite quest: hard to solo**, or **Regular quest, out in the world (solo)**. When a later quest in the chain goes into a dungeon, the chain line says so: "Goes into: Razorfen Kraul". Elite quests inside a dungeon that Blizzard's data doesn't tag as dungeon quests (Waking Naralex, Vorrel's Revenge...) count as dungeon quests.
- **The box shows on every quest now**, also when there's nothing more to it: "Repeatable. No follow-up quest and no reputation: only its own reward (Bloodbelly Fish)". Before, it stayed hidden.
- **Which reputation, and how much:** faction lines say the amount the quest gives, "Undercity +100 (you: Friendly)...". A quest's reputation is set per quest, not by who gives it, so an Orgrimmar orc's quest can pay Undercity.

## 0.3.15

- **WoW Forever: reputation discounts.** At **Honored**, a faction's vendors and trainers charge you **10% less**. We measured it in game: full price at Friendly, exactly 10% off at Honored, the same as Classic. The quest window's box now says so for a quest that gives reputation with a capital, a goblin town or a faction with a reputation vendor, until you're Honored: "Thunder Bluff (you: Friendly): at Honored, 10% off its vendors". For your own race's capital it adds **your riding skill and mount too**, the biggest purchase while leveling.

## 0.3.14

- **WoW Forever: is this quest worth it for you?** When an NPC offers you a quest, a box beside the quest window says **worth it for you** (green) or **nothing lasting for you** (grey), for your character, and why:
  - **The rest of the chain:** how many quests are left, how much XP, and what it leads to (an ability, a blue item you can use, a mount, a key), or "nothing lasting after it".
  - **The factions it gives reputation with:** what each one sells or unlocks for you and at which standing, next standing first, for example "Revered: <item> (one-handed sword)". "For you" means your weapon types and armor, not caster-only gear on a melee class (or the other way round), recipes for your professions, and mounts. A faction with nothing for you says so ("nothing for your Rogue (caster gear)"), and one that sells nothing says "reputation only". Your home cities are left out of that, since they're on almost every quest.
  - Hovering a quest line in the panel, the zone list or a map "!" shows the short version.
  - Which items need a standing comes from WoW Forever's own item tooltips, read for every vendor item (318 items across 19 factions).

## 0.3.13

- **Nothing about other players is saved any more:** the short list of players who had just logged off (it kept the online count right after a reload) now lasts only for your session, and the old saved list is deleted.

## 0.3.12

- **The way there, for quests in another zone (with VoidGPS):** hover a quest and its tooltip shows how to get to its next stop (the turn-in NPC, the giver or the objective), step by step, for example "1. Fly to Orgrimmar (from Camp Taurajo) 2. Take the zeppelin outside Orgrimmar to Grom'gol 3. Walk 832 yd to Hemet Nesingwary". **Shift-click** the quest and VoidGPS guides you leg by leg. The step at the top of the panel gets a "Way there" line too; click it to be guided.
- **Quests ready to turn in say so first:** a green **Turn in:** in front of the name. At the end of the line it was the first thing cut off on a long line, so it was hard to see which quest was done.

## 0.3.11

- **Fixed: the step you're on now shows its details on hover.** The top line of the panel (and its objective line under it) only said "Click: set a map pin". It now shows the same tooltip as the quest lines below: what to do, the story, your progress on each objective, the quest level and who in your group has it.

## 0.3.10

- **Fixed: box borders missing a side.** Depending on where a window sat on screen, its left, right or bottom line could vanish. Borders are now exactly one screen pixel and can't round away.

## 0.3.9 (beta)

- **WoW Forever: quest sharing moved to a new password-protected channel, a fresh one every day.** The old channel was open: anyone could join it by hand, become its owner and ban players, and a banned player's sharing silently stopped (the players box showed "—"). Now every VoidQuest player joins that day's channel with its password, and at 00:00 UTC everyone moves to the next one together, so even if someone gets in, it only lasts until the next day. Players on older versions still get whispers but aren't counted until they update.
- **"blocked" in the players box** when the game won't let you into the sharing channel, and `/vq net` says why.

## 0.3.8 (beta)

- **WoW Forever: see what quest sharing is doing.** `/vq net` now also lists the sharing traffic since the counter started: questions and new quest givers sent to and received from other VoidQuest players, how often nobody else was online, and how often a question had nothing new to answer. Most quest givers already ship with the addon, so sharing is quiet by design; this shows it's working.

## 0.3.7 (beta)

- **Quick switch for the quest panel:** left-click the Void hub button by your minimap and a Quick switches box opens next to the addon icons, with Quest panel on/off (also `/vquick`). In combat it switches when the fight ends.

## 0.3.6 (beta)

- **Fixed: clicks in the panel didn't always land.** While you quest the panel redraws often (loot, kills, quest updates), and a redraw between pressing and releasing the mouse button lost the click. The panel and My Quests now wait for you to let go before redrawing.

## 0.3.5 (beta)

- **Fixed: after a /reload mid-fight the quest item buttons didn't work.** Their setup is blocked in combat; it now happens when combat ends.
- **Fixed: in a WoW Forever dungeon, Blizzard's quest tracker came back on top of the panel.** It only comes back where it holds objectives you need (delves, the Labyrinth, retail dungeons); your setting applies everywhere else.

## 0.3.4 (beta)

- **Share quests quicker.** In a group, a **Share** button in the panel offers your group every quest you have that someone in it doesn't; alt-click a quest line to share just that one.
- **The whole quest text in the tooltip.** Hovering a quest line showed only the start of its story; it now shows all of it.
- **Right-click a quest line** opens it in VoidMap's quest page when VoidMap is installed.
- **WoW Forever: grey quests follow Blizzard.** A low-level quest no longer gets a "!" on the map (or becomes the guide's next pick-up) unless Low-Level Quests is on in the map's Filter, the same as the "!" over the quest giver's head. Before, a giver like Derek Swiftdigger had a pin but nothing over his head.

## 0.3.3 (beta)

- **WoW Forever: the players box is right after a /reload.** Players who logged off stay on the sharing channel's list; VoidQuest already left them out once a message to them bounced, but forgot that on every reload, so the count jumped up for a minute. It now remembers.

## 0.3.2 (beta)

- **A yellow star marks grey quests worth keeping.** When a quest in your log turns grey, a small star in front of its name means it still matters: a dungeon, elite or class quest, a blue or better reward, or a chain that leads to one. No star = safe to abandon. Hover a grey quest to see why. (Replaces the [keep] / [low] tags.)
- **WoW Forever: Min / Mid / Max now work.** Min = important quests only (the starred kind), Mid = + every quest on a known quest chain, Max = every quest. It decides what the guide's "Next: Pick up" line and the map's "!" suggest; quests in your log always show. Forever starts on Max, the same as before.
- **WoW Forever: the zone list (/vq fz) stars the important quests.**
- **WoW Forever: blue rewards count before you pick a quest up**, so a quest is starred and kept on Min from the start.
- **/vq chains** also shows how many quests in your zone each density keeps.

## 0.3.1 (beta)

- **WoW Forever: the players box shows the right VoidQuest count.** VoidGather, VoidQuest and VoidSweep each read their own sharing channel's member list, but the game hands out only one list at a time, so they took it from each other and the count jumped around. They now take turns.
- **Offline players stay off the count.** A player who logged off stays at 0 until a message to them goes through again. Before, they came back as "online" every 30 minutes.

## 0.3.0 (beta)

- **WoW Forever: thousands of quest givers, turn-ins and quest chains out of the box.** VoidQuest now ships data from VoidDB (about 4,500 quest givers with their spots, turn-in NPCs, and 3,600 chain links), instead of only the givers players had found so far (176). The map's "!" markers, the zone list and the grey quest keep / drop marks all use it. Your own finds still win where they differ.
- **Grey quests are graded on real chains**, so a grey quest that leads to a good reward or a dungeon quest is marked keep.
- **Lighter sharing.** VoidQuest only shares quest givers the shipped data doesn't already have.
- **Licence: VoidQuest is now GPL-3.0** (was MIT), because VoidDB's data includes GPL-3.0 open data. See Credits in the README.

## 0.2.6 (beta)

- **Grey quests: keep or drop.** Grey quest lines are marked **[keep]** when they still matter (a dungeon, raid, elite or class quest, a blue reward, or a chain leading to one) or **[low]** when they're safe to abandon. Hover for why; `/vq chains` lists them.
- **WoW Forever: quest chains.** Blizzard doesn't give addons Classic quest chains, so VoidQuest learns them as you play: turn a quest in and the next one the NPC offers is its follow-up. This update ships 78 chain links already found.
- **Where quest items come from.** The quest line's tooltip names the mob or object your quest item drops from, learned from what you loot. `/vq drops` lists it. Nothing is drawn on your map.
- **WoW Forever: 176 known quest givers** (was 148).
- **Fixed:** hovering a quest with a money reward in the Forever zone list caused an error. Sharing no longer breaks while the game's chat lockdown is on (encounters), and joining the sharing channel waits until it's allowed.

## 0.2.5 (beta)

- **Leftover quest items.** Quest items often stay in your bags after the quest, and it's hard to tell what you can throw away. VoidQuest now checks each one: still needed (by a quest in your log, or it starts a quest you haven't done), **safe to destroy** (every quest it was tied to is turned in and can't be done again), or **probably not needed** (nothing in your log needs it, but it can't be sure what it was for). The reason shows in the item's tooltip, and `/vq leftovers` lists them. With VoidBags 1.2.28 they're marked in your bags. Nothing is ever destroyed for you.

## 0.2.4 (beta)

- **Quest item buttons for every quest, near the quest.** Each quest item gets its own button beside the panel (up to 6), shown only while you're near that quest (within about 1,000 yards, or in its zone when the game doesn't know where it is), with the closest on top. Before, one button stuck to a single quest's item, even a continent away.
- **WoW Forever: items from your bags.** Most Classic quests never tell the game which item is theirs (a flare gun to fire, a totem to place), so there was no button. VoidQuest now learns the item a quest hands you when you accept it, and otherwise matches an item the quest's text names. `/vq items` lists what it found.
- **Dungeons: the dungeon's quests first.** Inside Wailing Caverns the lines listed your Barrens quests and hid the dungeon's own behind "+8 more". Inside a dungeon or raid, its quests now lead and outdoor quests wait under "+N more".

## 0.2.3 (beta)

- **Quest lines are coloured by level**, like the quest log: gray (far below you), green, yellow (your level), orange, red (too high for now). Hover a line for its level.
- **See who in your group is on each quest**: a small blue badge at the right of a line counts the group members who have it too, and the line's tooltip names them. Works in parties and raids.
- **Reward advice on quest choices**: a green arrow on the reward that's an upgrade for you (with VoidGear installed it compares stats for your class and spec, otherwise item level), and a gold coin on the one worth the most gold (most quest rewards bind when picked up, so that's the vendor price). Hover the reward for why. You still pick; `/vq rewards` turns it off.
- **WoW Forever:** ships with 148 known quest givers (was 122).

## 0.2.2 (beta)

- **Read a quest by hovering it.** The tooltip on a quest line now shows what to do and the start of the quest's story, plus your progress.
- **Right-click a quest line** to open the whole quest in the quest log (left-click still tracks it). Works in the "My Quests" list too, which now has the same tooltip.
- Settings buttons are wide enough for their text ("My quests (all, not just campaign)..." spilled out), and the leveling coach's line follows the panel's width when you resize it.

## 0.2.1 (beta)

- **Drag to resize the panel** — a grip in its bottom-right corner. Bigger shows more quests, wider fits longer names.
- **Zones and Dungeons tabs** (WoW Forever) — click to switch the quests under the guide. Dungeons groups your dungeon quests under each dungeon's name (Wailing Caverns, Ruins of Lordaeron...). On retail, dungeon quests get their own group at the bottom of the list.
- **The panel fills up** — no more "+1 more" over empty space; quests from other zones show under "Other zones" when there's room.
- The guide no longer jumps to a dungeon quest just because you walk past its entrance.

## 0.2.0 (beta)

First public release.

- **Guide panel** with the next step pinned: campaign and zone guides built live from the game, and a leveling coach.
- **Follows the quest nearest to you** and lists your quests in the zone you're in first.
- **Hands-free** accept and turn-in (optional), pausing on reward choices.
- **WoW Forever:** every quest in a zone with level, XP and rewards; "!" on the map for quests whose giver is known; too-high quests kept off the map; quest givers shared with other VoidQuest players online (a spot is used once two players agree); ships with 122 known quest starts.
- **Players online box** shared with VoidGather and VoidSweep (`/vq box`).
