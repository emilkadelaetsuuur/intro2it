# Competitors and mechanics: reference Roblox hits and the digging/treasure niche (state as of 2026-12-01)

> **Method note for the report writer (read first).**
> - All findings below come from **web-search result summaries/snippets** gathered on 2026-12-01. Full-page fetches were **blocked by the session network policy** for every host tried (rostats.io, geeiq.com, en.wikipedia.org, allthings.how, kotaku.com, bloxodes.com, beebom.com), so no page was read in full and no Roblox game page was opened directly. The search budget for the session was then exhausted, leaving several planned queries unrun (listed under Gaps).
> - Consequence: numbers are "as reported by the cited page according to the search summary". Where the summary did not say which of several result pages a number came from, the most likely page is cited and the item is marked *(attribution approximate)*.
> - Most per-game wikis for the 2026 games (Steal An Egg, Fake an Egg, Clean the Moon!, Throw Food For Animals, Grow a Garden 2) are **unofficial SEO fan sites that contradict each other**; treat every price as "order of magnitude, verify in-game".
> - Player-count trackers disagree heavily (some sample snapshots and miss peaks). Every figure is tagged with tracker + date where the source gave one.
> - "Verified" in these notes = stated by a cited source. "Estimate/inference" = my own reasoning, kept in the Inferences blocks.

---

## 1. Per-game mechanics, progression and economy numbers (core loop, first minutes, price ladders, rarities, mutations, rebirths, offline, steal rules, trading, events, codes)

### Takeaway
The reference hits share one skeleton: a 1-tap acquisition action → an item of random rarity that pays cash/sec passively → exponential price ladder (roughly ×3–×10 per step) → rebirth gated by **cash + specific collectible** that gives a permanent multiplier and a small defensive perk → mutations as a second multiplicative rarity axis → a fixed weekly live-event slot. Steal-type games add a short timed base lock (≈60 s, +10 s per rebirth) and a "carrier is slowed and drops loot when hit" rule; these are the numbers most directly transferable to a buried-chest game.

### Cited Findings

#### 1.1 Steal a Brainrot (SaB) — the structural template for "item pays cash/sec until someone steals it"
- Developer/ownership: owned by DoBig Studios (Do Big Studios); Fandom lists creator as BRAZILIAN SPYDER (Sammy) — [Wikipedia](https://en.wikipedia.org/wiki/Steal_a_Brainrot), [Roblox Fandom](https://roblox.fandom.com/wiki/BRAZILIAN_SPYDER/Steal_a_Brainrot)
- Created May 16, 2025; server size **8** — [rblxstat](https://rblxstat.com/games/7709344486)
- Core loop: buy brainrots (Italian-brainrot meme characters) and steal them from other players — [Wikipedia](https://en.wikipedia.org/wiki/Steal_a_Brainrot). Purchases come off a shared conveyor; a bought brainrot goes to the buyer's base — [robloxtopguide](https://robloxtopguide.pages.dev/guide) *(attribution approximate)*
- **Base lock:** new players get a 60-second lock (one guide says 50 s); duration grows with rebirths; it must be **manually re-locked** after expiry — [Pro Game Guides](https://progameguides.com/roblox/how-to-steal-and-defend-in-steal-a-brainrot-pvp-base-protection-tips/), [Fandom: Methods Of Stealing](https://stealabrainrot.fandom.com/wiki/Methods_Of_Stealing) *(attribution approximate)*
- **Steal rule:** thieves wait for the lock to drop; picking up a brainrot **slows the carrier**; the owner chases; a carrier who is **hit drops it** — [Pro Game Guides](https://progameguides.com/roblox/how-to-steal-and-defend-in-steal-a-brainrot-pvp-base-protection-tips/), [MuMuPlayer guide](https://www.mumuplayer.com/blog/roblox-steal-a-brainrot-beginner-guide.html)
- Paid aggression (single-source, unverified): a 39-Robux purchase opens another player's base — [gameanomaly](https://gameanomaly.com/steal-a-brainrot-guide/) *(attribution approximate)*
- **Rarity tiers and income/sec ranges:** Common $1–14/s; Rare $15–75/s; Epic $75–325/s; Legendary $300–1.9K/s; Mythic $1.9K–18.5K/s; Brainrot God $17.5K–317.5K/s; then Secret (and OG) — [games.gg tier list](https://games.gg/steal-a-brainrot/guides/steal-a-brainrot-complete-brainrot-tier-list/), [allthings.how values](https://allthings.how/steal-a-brainrot-values-belt-price-and-income-per-second-for-all-99-brainrots/) *(attribution approximate)*
- **Price → income examples (payback time):** Bombardiro Crocodilo (Mythic) $500K → $2,500/s (200 s payback); Harpuccino (Mythic) $4.6M → $14K/s (~330 s); Cocofanto Elefanto (Brainrot God) $5M → $17.5K/s (~285 s); "Cash or Card" (Secret) $40B → $100M/s (400 s), Secret data updated Nov 2026 — [allthings.how list](https://allthings.how/steal-a-brainrot-brainrots-rarities-and-prices-full-list/), [urgametips](https://urgametips.com/steal-a-brainrot-characters/), [stealabrainrotcalculatorcom](https://stealabrainrotcalculatorcom.com/steal-a-brainrot-values/)
- **Mutations:** Gangster Footera $30/s plain → $38/s Gold → $45/s Diamond (≈×1.27 and ×1.5); mutations multiply income without changing cost; "Phantom" listed at ×12 — [allthings.how belt values](https://allthings.how/steal-a-brainrot-values-belt-price-and-income-per-second-for-all-99-brainrots/), [bloxguidesgg values](https://bloxguidesgg.com/games/steal-a-brainrot/values). Traits stack with mutations — [allthings.how](https://allthings.how/steal-a-brainrot-roblox-efficient-stealing-events-and-rebirths)
- **Rebirth table (consensus of Eldorado / sabexistcount / rblxguide; 19 levels as of Sep–Oct 2026):**

  | R | Cash | Required brainrot(s) |
  |---|---|---|
  | 1 | $500K | Trippi Troppi + Gangster Footera |
  | 2 | $1.5M | Brr Brr Patapim + Boneca Ambalabu |
  | 3 | $12.5M | Trulimero Trulicina + Chimpanzini Bananini |
  | 4 | $35M | Glorbo Fruttodrillo + Chef Crabracadabra |
  | 5 | $100M | Orangutini Ananassini + Frigo Camelo |
  | 6 | $350M | Bombardiro Crocodilo |
  | 7 | $1B | Bombombini Gusini |
  | 8 | $5B | Te Te Te Sahur |
  | 9 | $12.5B (one source $25B) | Cocofanto Elefanto |
  | 10 | $125B (one source $250B) | Girafa Celestre |
  | 11 | $800B (one source $1T) | Tralalero Tralala |
  | 12 | $3.5T (one source $7T) | Odin Din Din Dun |
  | 13 | $14T (one source $35T) | Trenostruzzo Turbo 3000 |
  | 14 | $40T | Trippi Troppi Troppa Trippa |
  | 15 | $100T (one source $500T) | Pakrahmatmamat |
  | 16 | $1Qa | Los Tralaleritos |
  | 17 | $2Qa | Job Job Job Sahur + Chicleteira Bicicleteira |
  | 18 | $10Qa | Graipuss Medussi |
  | 19 | $30Qa | La Grande Combinasion |

  — [Eldorado](https://www.eldorado.gg/blog/steal-a-brainrot-en/steal-a-brainrot-rebirth-guide/), [sabexistcount](https://sabexistcount.com/wiki/steal-a-brainrot-rebirth-list), [rblxguide](https://rblxguide.com/games/steal-a-brainrot/updates/sab-rebirth-guide-2026), [lootester](https://lootester.com/steal-a-brainrot-rebirth-guide-2026/); a conflicting early table (R1 $1M, R2 $3M) exists at [stealabrainrotgame.net](https://stealabrainrotgame.net/en/guides/rebirth-requirements/)
- **Rebirth rewards:** each rebirth resets all brainrots in base and all cash — [Beebom](https://beebom.com/steal-a-brainrot-rebirth-guide-levels-and-rewards/); typical reward is a money-multiplier step and **+10 s base lock time** (one guide: a mid-level rebirth brings lock to 190 s total) — [Sportskeeda](https://www.sportskeeda.com/roblox-news/steal-brainrot-rebirth-1-guide), [Sportskeeda R13](https://widgets.sportskeeda.com/roblox-news/steal-brainrot-rebirth-13-guide) *(attribution approximate)*; R19 gives ×19 income, $250T starting cash, +1 slot, +10 s lock and "Grief Shield"; starting-cash bonus is tiny vs cost ($250T back on $30Qa ≈ 0.8%) — [lootester](https://lootester.com/steal-a-brainrot-rebirth-guide-2026/) *(attribution approximate)*. Sources disagree on early multipliers (one lists R1 = ×0.5 with $5K bonus, another R3 = ×2 with $25K) — same sources
- Rebirth 1 originally required Tung Tung Tung Sahur; swapped for Gangster Footera after a copyright issue — [sabexistcount](https://sabexistcount.com/wiki/steal-a-brainrot-rebirth-list) *(attribution approximate)*
- Players dodge the rebirth wipe by parking units in a second/friend's base — [allthings.how](https://allthings.how/steal-a-brainrot-roblox-efficient-stealing-events-and-rebirths)
- **Index (collection book):** completing the Normal index gives +0.5× base multiplier; Gold, Diamond and Rainbow indexes each add another +0.5× and a matching base skin; Diamond index = all 92 non-event units in Diamond form — [Fandom: Index](https://stealabrainrot.fandom.com/wiki/Index), [Sportskeeda](https://www.sportskeeda.com/roblox-news/how-get-diamond-base-steal-brainrot). Event indexes: Aquatic (25 units, 23 needed for Aquatic Base) — [Sportskeeda](https://www.sportskeeda.com/roblox-news/steal-brainrot-aquatic-index-all-fishing-event-brainrots); Summer index added June 13, 2026 (20 units, 18 needed for Summer Base) — [lootester](https://lootester.com/steal-a-brainrot-summer-index/), [rblxguide](https://rblxguide.com/games/steal-a-brainrot/updates/steal-a-brainrot-summer-index-guide-2026)
- **Event cadence:** weekly content update + "Admin Abuse" on **Saturday 3:00 PM ET**, lasting ~30–45 min; second weekly slot "Taco Tuesday" **Tuesday 6:00 PM ET**; cadence has held for most of 2026 with interruptions — [Fandom: Admin Abuse](https://stealabrainrot.fandom.com/wiki/Admin_Abuse), [bloxstonks](https://bloxstonks.com/steal-a-brainrot/admin-abuse/), [Eldorado](https://www.eldorado.gg/blog/steal-a-brainrot-admin-abuse-schedule-explained/). One outlier guide adds a Wednesday 7 PM ET session — [sbrainrot.com](https://sbrainrot.com/steal-a-brainrot-admin-abuse/)
- Average session: 10.03 min (Rolimons, snapshot ~Oct 2026); 6.7–7.5 min (RoMonitor Stats, 14-day avg); ~3.5 min (DevForum post, ~Feb–Mar 2026, method unclear) — [Rolimons](https://www.rolimons.com/game/109983668079237), [RoMonitor](https://romonitorstats.com/experience/109983668079237/), [DevForum](https://devforum.roblox.com/t/how-do-slop-games-do-so-well/4510868)

#### 1.2 Steal An Egg (2026's #1 game)
- Launched July 25, 2026 (Rival Ducks creation date; Max Power Gaming); a Fandom page gives Aug 20, 2026 (outlier). Developer name reported as "and Collect Rare Pets" (studio) — [Rival Ducks](https://rivalducks.com/apps/radar/games/10563114921-steal-an-egg), [Max Power Gaming](https://www.maxpowergaming.co/post/roblox-s-top-games-in-august-2026-murder-mystery-2-and-steal-an-egg-take-over), [Fandom](https://robloxcities.fandom.com/wiki/Steal_an_Egg)
- Core loop: sneak into guarded nests, grab an egg, carry it back to base; hatched eggs become pets that generate income; speed training and rebirth open harder areas and more valuable eggs; co-op delivery plus PvP stealing; **7-player servers** — [steal-an-egg-wiki.wiki](https://steal-an-egg-wiki.wiki/en/), [stealaegg.com beginner guide](https://stealaegg.com/guides/beginner/) *(attribution approximate; fan wikis)*
- Rarity ladder (one fan wiki): Common → Uncommon → Rare → Epic → Legendary → Mythic → Cosmic → Secret → Eternal → Divine (10 tiers; another wiki lists 10 tiers with different examples) — [steal-an-egg.github.io rarities](https://steal-an-egg.github.io/rarities/)
- Timed world event: a recurring **five-minute rare-egg race** — [stealanegg-wiki.wiki](https://www.stealanegg-wiki.wiki/) *(attribution approximate)*
- Rebirth: improves chance of rarer eggs; cost/reset rules not publicly verified by the wikis — [stealanegg-wiki.wiki](https://www.stealanegg-wiki.wiki/)
- **Treadmill + "Reels" (the removed mechanic):** speed was trained on an in-game treadmill (or bought with real money); the treadmill showed "Reels", an auto-playing short-video feed, and watching/scrolling was tied to an in-game advantage — [Kotaku](https://kotaku.com/roblox-cracks-down-on-doomscrolling-games-like-steal-an-egg-that-forces-players-to-watch-reels-while-running-on-a-treadmill-2000727952), [GamesRadar](https://www.gamesradar.com/games/simulation/roblox-takes-down-controversial-doomscrolling-game-promises-to-remove-others-that-reward-watching-a-continuous-feed-of-content-as-theyre-not-appropriate-for-younger-users/)
- **Takedown and re-upload:** offline Aug 24 into Aug 25, 2026 (roughly 3–4 hours by one account), hours after reaching #1; quickly re-uploaded **without the Reels feature**; ~800K active players right after return — [Kotaku](https://kotaku.com/roblox-cracks-down-on-doomscrolling-games-like-steal-an-egg-that-forces-players-to-watch-reels-while-running-on-a-treadmill-2000727952), [allthings.how](https://allthings.how/steal-an-egg-roblox-ban-why-it-happened-and-how-it-returned/), [egamers.io](https://egamers.io/robloxs-no-1-game-steal-an-egg-was-pulled-hours-after-reaching-the-top/), [RBXevents on X](https://x.com/RBXevents_/status/2091995510517186717)
- **New Roblox policy that followed:** games are barred (from Roblox Kids and Select) if they combine a media feed + autoplay / continuous loop / infinite scroll or autoscroll + a reward or implied reward for continued watching — [GamesRadar](https://www.gamesradar.com/games/simulation/roblox-takes-down-controversial-doomscrolling-game-promises-to-remove-others-that-reward-watching-a-continuous-feed-of-content-as-theyre-not-appropriate-for-younger-users/), [qoo10 tech](https://www.qoo10.co.id/en/tech/148738/roblox-removes-steal-an-egg-rewards-doomscrolling/). The policy page does not name Steal An Egg; Roblox gave no game-specific reason — [stealaneggwiki.com](https://stealaneggwiki.com/why-was-steal-an-egg-removed)
- Unverified community claims: the game was "vibecoded" / copied from Pet Simulator 99; alternatively it "was not banned, its maturity rating was removed and reset" — [troy on X](https://x.com/RobloxVoiceChat/status/2092082988276191310) and related posts
- An update named "Sammy Is Coming" coincided with the all-time peak (Sept 19, 2026) — [rbxpedia](https://rbxpedia.com/steal-an-egg/guides/player-count/)

#### 1.3 Grow a Garden (GaG, 2025)
- Launched March 25, 2025 (Notebookcheck; some sources say March 26); created by a teenager, later operated with Splitting Point / Do Big — [Notebookcheck](https://www.notebookcheck.net/Unbelievable-record-Free-Roblox-game-hits-5-million-concurrent-players-more-than-any-game-on-Steam.1023197.0.html), [Yahoo](https://tech.yahoo.com/gaming/articles/millions-flocking-grow-virtual-gardens-160456564.html), [Wikipedia](https://en.wikipedia.org/wiki/Grow_a_Garden)
- Core loop: buy seeds → plant → plants grow in real time (including **while offline**, cited by players as a key factor) → harvest → sell → buy rarer seeds — [Notebookcheck](https://www.notebookcheck.net/Unbelievable-record-Free-Roblox-game-hits-5-million-concurrent-players-more-than-any-game-on-Steam.1023197.0.html), [Andy Hall substack](https://freesystems.substack.com/p/the-algorithm-behind-steal-a-brainrot)
- **Limited-stock shop:** seed shop restocks **every 5 minutes**; the rarer the seed, the lower its chance to be in stock; instant restock costs **79 Robux** — [Fandom: Seed Shop](https://growagarden.fandom.com/wiki/Seed_Shop), [TechWiser merchants](https://techwiser.com/grow-a-garden-all-merchants-list/)
- Price/stock examples: Carrot 10 Sheckles (Common, 100% stock chance); Strawberry 50 (Common, 100%); top-tier Prismatic "Burning Bud" 40,000,000 with ~0.29% (1 in 340) stock chance — [TechWiser](https://techwiser.com/grow-a-garden-all-merchants-list/), [gagcalculatorvalue stock](https://gagcalculatorvalue.com/stock)
- **Mutations (value multipliers):** Gold ×20 with 1% natural chance (one site says ×25); Rainbow ×50 with 0.1% natural chance; Shocked ×100; Fractured ×92; Aurora ×90; Voidtouched ×135; newer lists go up to Astral ×365 / Goldsparkle ×500; 158–172+ mutations total by 2026; many applied by weather events — [Miraheze wiki](https://growagarden.miraheze.org/wiki/Mutations), [Beebom (Apr 2026)](https://beebom.com/roblox-grow-a-garden-mutation-guide/), [gagdata](https://www.gagdata.com/mutations), [growagardencalcs](https://growagardencalcs.com/mutation-guide)
- Live ops: regular events (Working/Bizzy Bees, Summer Update, seasonal); free rare prizes for attending live weekend events hosted by the creators; pets gain value faster with regular logins — [Business Standard](https://www.business-standard.com/technology/tech-news/roblox-grow-a-garden-sets-record-breaking-down-the-success-of-idle-games-125080400649_1.html), [Andy Hall substack](https://freesystems.substack.com/p/the-algorithm-behind-steal-a-brainrot)
- Still receiving events in late 2026 (Fall Market event 2026) — [timesaver.gg](https://timesaver.gg/blog/grow-a-garden-fall-market-event-2026)

#### 1.4 Grow a Garden 2 (GaG2, 2026)
- Roblox place created May 2026; public launch **June 12, 2026, 10:00 AM PT** — [games.gg](https://games.gg/news/grow-a-garden-2-release-date/), [RoMonitor](https://romonitorstats.com/experience/97598239454123/)
- New vs GaG1: stealing mechanics, day/night cycle, defensive plants, redesigned map — [bloxultra](https://bloxultra.com/grow-a-garden-2) *(attribution approximate)*
- **Night-steal rules (directly relevant to a "tide" style exposure window):** ~10-minute cycle = ~7.5 min day + 30 s dusk warning + ~2 min night when stealing is active; crops cannot be stolen while the owner stands inside their own fence; thieves are slowed while carrying, teleport is disabled while carrying, and a Shovel hit makes them drop the loot; private servers remove stealing entirely — [allthings.how](https://allthings.how/grow-a-garden-2-night-stealing-and-base-defense-mechanics/), [lootester](https://lootester.com/grow-a-garden-2-night-stealing/), [nerdschalk](https://nerdschalk.com/how-to-stop-people-stealing-your-crops-in-grow-a-garden-2/)
- Defensive items: crops Dragon's Breath (one guide says Robux-only), Cactus, Venus Fly Trap; Bee pet ≈1,000,000 Sheckles; Gnome gear ≈100,000 Sheckles — [gag2tools](https://gag2tools.com/night-stealing/defense/), [allthings.how](https://allthings.how/grow-a-garden-2-base-defense-how-to-stop-thieves-from-stealing-your-crops/)
- **Seed price ladder (Sheckles):** Carrot 1; Strawberry 10; Blueberry 25 (all 100% stock); Pineapple 10K at launch, later listed 30,000 / 99 Robux; Mushroom (Epic) 15,000; Mango (Epic) 300,000; Cherry (Legendary) 1.2M; Venom Spitter 30M; Dragon's Breath 90M — [vpesports](https://vpesports.com/guides/roblox-grow-a-garden-2-seed-tier-list), [changelog](https://www.growagardencalculator.com/grow-a-garden-2/wiki/changelog/), [unanswered.io](https://unanswered.io/guide/grow-a-garden-seeds-prices-how-to-get-shop), [TheGamer](https://www.thegamer.com/grow-a-garden-2-crops-price-resale-list-best-seeds/)
- Shop: "Sam's Seed Shop", stock refresh every 5 minutes; paid refresh 39 Robux — [grow-a-garden-2.wiki](https://grow-a-garden-2.wiki/seed-shop/), [unanswered.io](https://unanswered.io/guide/grow-a-garden-seeds-prices-how-to-get-shop)
- Mutations (Aug 2026 value list): Eclipsed ×80, Bloodlit ×70, Glow ×70, Ignited ×60, Starstruck ×50, Veil ×50, Amber ×20 (last two added in Fall Harvest update); a calculator shows a 3,840-Sheckle plant becoming ~159K with Electric (≈×41) — [timesaver.gg](https://timesaver.gg/blog/grow-a-garden-2-value-list), [mygardencalculator](https://mygardencalculator.com/grow-a-garden-2/)

#### 1.5 Clean the Moon! (Lunarlit Works) — small "clean a zone" simulator, NOT a top-chart hit
- Created October 12, 2026; max 20 players per server; co-op cleaning — [Rolimons](https://www.rolimons.com/game/76678170614451), [bloxron](https://bloxron.com/clean-the-moon)
- Core loop / first minutes: sweep dust in Zone 1 → sell at Sell Pad when tank/backpack is full → buy upgrades → clear zone to drop the barrier to Zone 2 → 3 → 4; later unlock cleaning robots (automation), conveyors, a lunar base, new craters — [allthings.how starter guide](https://allthings.how/clean-the-moon-starter-guide-how-to-play-in-roblox/), [bloxron](https://bloxron.com/clean-the-moon), [lootwiki](https://lootwiki.com/clean-the-moon/how-to-play/)
- Three core upgrade lines: broom (tool), backpack (capacity), moon boots (speed) — [clean-the-moon.wiki](https://www.clean-the-moon.wiki/)
- Recorded early prices (snapshots from one play session, not a full list): Lunar Shovel level 3→4 for $2.00; Backpack purchase $1.00; Bucket container $3.50; Sack $10.00 (requires Bucket); tools chain Lunar Shovel → Push Broom → Roller Sweeper — [allthings.how](https://allthings.how/clean-the-moon-starter-guide-how-to-play-in-roblox/), [clean-the-moon.wiki moon dust guide](https://www.clean-the-moon.wiki/en/guide/clean-the-moon-moon-dust)
- Codes (Nov 2026): `25KMEMBERS` and `500KVISITS`, 40 Gems each; in-game "Free Gift" gives +50 Gems; codes are case-sensitive, one use per account — [G2A](https://www.g2a.com/news/features/games-codes/clean-the-moon-codes/), [bloxron codes](https://bloxron.com/clean-the-moon/codes)
- Name collisions: "Sweep The Moon" (DomBlox Games, Roblox) and "Moon Sweepers" (DragDrop Games, Steam — non-Roblox) are different games — [mooncleaning.net](https://mooncleaning.net/moon-cleaning-game-roblox/)

#### 1.6 Throw Food For Animals (autumn 2026 breakout)
- Developer: Goofy Chupacabra; created September 18, 2026; first reached Up-and-Coming / Top Trending on October 24, 2026; **5 players per server** — [newtoplay](https://newtoplay.com/games/throw-food-for-animals), [Rolimons](https://www.rolimons.com/game/120219252362013) *(attribution approximate)*
- Core loop: throw food as far as possible → distance decides which zone/animals you reach, food type decides which animals are attracted → place animals in your pen where they earn cash/sec → reinvest — [Sportskeeda](https://www.sportskeeda.com/roblox-news/throw-food-for-animals-a-beginner-s-guide), [games.gg](https://games.gg/roblox/guides/roblox-throw-food-for-animals-beginners-guide/)
- First minutes: free Carrot as starter food; a throw meter (stop near 20 for a strong launch); train Throw Power at the pull-up bar (trainable stat → farther throws → rarer animals); Food Shop sits immediately left of the base entrance; suggested order Throw Power → pull-up bar → food → pen size — [throwfoodforanimals.com](https://throwfoodforanimals.com/guides/how-to-play/), [ldplayer](https://www.ldplayer.net/weblog/roblox-throw-food-for-animals-beginner-guide.html), [showgamer](https://showgamer.com/en/guides/7625-gayd-po-brosit-edu-dlya-zhivotnyh-dlya-novichkov-kak-igrat-kachat-silu-i-zarabatyvat)
- **Food price ladder:** Carrot free → Apple $30 → Banana $150 → Toast $4K → Orange $20K → Pear $200K → Cheese $1M → … Bacon $150B → … Golden Apple (Secret-rarity food) $120Qa → top items Supernova Cake $66Vg / Black Sun Souffle (Tier 19, "Sovereign" rarity); 50–54 foods across ~20 tiers; guides conflict on some values (Burger $1.3B vs $1.3T; Fillet $5.7T vs $57T) — [allthings.how](https://allthings.how/throw-food-for-animals-all-food-items-and-shop-prices/), [Eldorado](https://www.eldorado.gg/blog/roblox-en/throw-food-for-animals-food-list/), [showgamer](https://showgamer.com/en/guides/7622-spisok-edy-v-brosit-edu-dlya-zhivotnyh-vse-45-primanok-ceny-i-tiry-2026), [Sportskeeda](https://www.sportskeeda.com/roblox-news/all-food-throw-food-for-animals)
- Drop-chance / income samples: Banana in Savanna can attract a "Large Hyena" at **1 in 1,296** paying $861/s; Orange → Diamond Aardvark $1.44K/s; Apple → Gold Badger $18/s (Gold/Diamond and size variants exist); a GameRant headline cites a "$300B Diamond Fenrir" — [throwfoodforanimals.net](https://throwfoodforanimals.net/) *(attribution approximate)*, [GameRant](https://gamerant.com/roblox-throw-food-for-animals-all-food-list-how-to-get/)
- Codes: none exist and there is no redeem UI as of Dec 1, 2026; free animals come from the Shop's "Free Item" row (e.g., Hyena) — [Eldorado](https://www.eldorado.gg/blog/throw-food-for-animals/throw-food-for-animals-codes/), [SuperCheats](https://www.supercheats.com/throw-food-for-animals-codes), [bloxron](https://bloxron.com/throw-food-for-animals/codes)
- Runs "Admin Abuse" events (1.5M concurrent claimed during one) — [YouTube short](https://www.youtube.com/shorts/9jnHl79Q8oQ)

#### 1.7 Fake an Egg (Oct 2026, steal-genre variant with disguise)
- Developer Slime Time Studios; launched October 4, 2026; 3.7M visits in first two weeks; 10 players per server (single source) — [fake-an-egg.wiki](https://www.fake-an-egg.wiki/), [allthings.how](https://allthings.how/fake-an-egg-roblox-how-to-play-full-guide/) *(attribution approximate)*
- Core loop: collect eggs from a shared central field → hatch in your pen → pets generate cash → rebirth for permanent multipliers; you spawn with exactly enough cash for one Common egg; first egg is the $30 Bunny Egg — [games.gg](https://games.gg/roblox/guides/fake-an-egg-beginners-guide/), [Pro Game Guides](https://progameguides.com/roblox/complete-fake-an-egg-beginners-guide/)
- **Disguise/steal twist:** players disguise themselves as an egg, blend into the field, wait for an opening and steal a pet, then escape; **Scanners** reveal whether an egg in the field is real or a disguised player, and are rarity-gated (an Uncommon Scanner cannot reveal a Legendary egg) — [allthings.how](https://allthings.how/fake-an-egg-roblox-how-to-play-full-guide/), [bo3.gg scanners](https://bo3.gg/games/articles/all-scanners-in-fake-an-egg)
- Rebirth 1 requirement (conflicting): hatch 1 Bunny Egg + $750, or hatch 1 Chicken Egg + $3.0K; rebirth **keeps pets** and removes only cash; reward = permanent cash multiplier + egg-hatch-speed multiplier — [games.gg](https://games.gg/roblox/guides/fake-an-egg-beginners-guide/), [allthings.how](https://allthings.how/fake-an-egg-roblox-how-to-get-better-pets-and-rebirth-fast/), [fakeaneggwiki.wiki](https://fakeaneggwiki.wiki/progression/rebirth/)
- Mutations randomly appear on eggs in the field; mutated egg → higher-earning pet; Fuse Machine and weather traits exist; "offline mutations" advertised but unspecified — [fake-an-egg.wiki](https://www.fake-an-egg.wiki/), [fakeanegg-wiki.wiki](https://fakeanegg-wiki.wiki/)
- Codes: no verified code and no code box — [fakeaneggwiki.wiki](https://fakeaneggwiki.wiki/)

#### 1.8 Fish It (Fish Atelier)
- Rod price ladder: Luck Rod $250 (50% Luck) → Carbon Rod $900 → Lucky Rod $10,000 → Midnight Rod $50,000 → Steampunk Rod $215,000 (175% Luck, 19% Speed) → Fluorescent Rod $715,000 → Astral Rod $1,000,000 (350–380% Luck) → Hazmat Rod $1.3–1.38M → Ares Rod $3,000,000 → Angler Rod $8,000,000 → Bamboo Rod $12,000,000; Robux rods: Angelic 399, Hyper 999; ~32 rods total — [TechWiser](https://techwiser.com/fish-it-rods-how-get/), [Beebom](https://beebom.com/fish-it-rods-guide/), [allthings.how](https://allthings.how/fish-it-rods-tier-list-and-full-stats/), [bloxguidesgg](https://bloxguidesgg.com/games/fish-it/rods)
- Positioning: a simplified copy of Fisch that overtook the original — [Max Power Gaming](https://www.maxpowergaming.co/post/fish-it-how-a-simplified-copycat-became-one-of-roblox-s-biggest-hits)
- Flat CCU curve, long sessions and reports of multi-account AFK farming fuelled suspicion of inflated numbers — [gam3s.gg](https://gam3s.gg/news/fish-it-unexpected-rise-to-the-top-of-roblox/) *(attribution approximate)*

#### 1.9 Fisch (WoozyNate)
- Criticism: new Secret fish have drop rates so low that Robux boosts "feel almost necessary" — [GINX TV](https://www.ginx.tv/en/roblox/fisch-dead-game)
- Decline attributed (low-authority source) to unresolved gameplay issues, infrequent updates, competition — [Prezi](https://prezi.com/p/285w-4mpi5xm/the-downfall-of-fisch-on-roblox/)
- Same developer made the digging game DIG — [Dig Roblox Wiki](https://dig-roblox.fandom.com/wiki/Dig_Roblox_Wiki)

#### 1.10 Plants Vs Brainrots (Yo Gurt Studio)
- Released Aug 1, 2025 — [Max Power Gaming](https://www.maxpowergaming.co/post/roblox-s-latest-breakout-game-is-plants-vs-brainrots), [profitable.app](https://profitable.app/roblox/games/plants-brainrots)
- Seed shop: 15 seeds from Cactus $200 up to King Limone $670,000,000; rarity tiers Rare → Epic → Legendary → Mythic → Godly → Secret; Grape $2–2.5M, Mango $357–367M (sources differ) — [Fandom: Plants Shop](https://plants-vs-brainrots.fandom.com/wiki/Plants_Shop), [allthings.how](https://allthings.how/plants-vs-brainrots-plants-list-prices-damage-and-secret-seeds/)
- Shop restocks every 5 minutes; instant restock 80 Robux; high-tier seeds more likely during update windows/admin events — [Fandom: Plants Shop](https://plants-vs-brainrots.fandom.com/wiki/Plants_Shop), [theclick.gg](https://www.theclick.gg/plants-vs-brainrots-seeds/)
- Mutations: brainrot mutations Normal/Gold/Diamond/Neon/Frozen applied by weather; event multipliers Upsidedown ×6, Underworld ×6.5, Magma ×6.5, Galaxy ×7.5 — [Destructoid](https://www.destructoid.com/plants-vs-brainrots-plant-and-brainrot-list/), [GameRant](https://gamerant.com/roblox-plants-vs-brainrots-how-get-all-plants-brainrots/)
- Rebirth: each rebirth = **+50% Luck and +50% Money**, stacking permanently; plants, gear and earlier bonuses are kept; each rebirth also unlocks card slots — [bitrue blog](https://www.bitrue.com/blog/plants-vs-brainrots-roblox-guide-2026), [rosenberryrooms](https://www.rosenberryrooms.com/plants-vs-brainrots-cards-update-guide/)

#### 1.11 99 Nights in the Forest (retention / co-op hooks only)
- Co-op scaling: enemy spawns scale per player while resource scarcity tightens with more players; cultist raids overwhelm solo players but groups with barricades survive — [primalcam case study](https://www.primalcam.com/post/99-nights-in-the-forest-a-roblox-game-development-case-study), [GameDaily](https://gamedaily.com/games/99-nights-in-the-forest-robloxs-survival-horror-darling-dominating-october-2025-charts)
- Retention hooks: visible progress bar (% of 99 nights survived), mystery clues rewarding exploration, a new enemy type every 10 nights; clear loop, readable visuals, fair progression — [primalcam](https://www.primalcam.com/post/99-nights-in-the-forest-a-roblox-game-development-case-study), [Bloxodes](https://bloxodes.com/articles/99-nights-in-the-forest-shows-what-the-roblox-front-page-is-missing)
- One source says up to 25 players share a server (unconfirmed) — [GameDaily](https://gamedaily.com/games/99-nights-in-the-forest-robloxs-survival-horror-darling-dominating-october-2025-charts) *(attribution approximate)*

### Inferences
- **Price ladder shape (my calculation from cited prices).** Throw Food For Animals food steps: ×5, ×27, ×5, ×10, ×5 (30 → 150 → 4K → 20K → 200K → 1M). SaB rebirth cash steps: ×3, ×8.3, ×2.8, ×2.9, ×3.5, ×2.9, ×5, ×2.5, ×10, ×6.4, ×4.4, ×4, ×2.9, ×2.5, ×10, ×2, ×5, ×3 — i.e. a geometric ladder with a median step ≈×3–4 and occasional ×8–10 "walls". GaG2 seeds: 1 → 10 → 25 → 10K–15K → 300K → 1.2M → 30M → 90M. A chest/shovel ladder with ×3–5 steps and a ×10 wall every 4–5 steps matches the genre.
- **Payback time (my calculation).** In SaB the cash-generating unit pays for itself in roughly 200–400 seconds at every tier sampled (Mythic through Secret). That is a concrete tuning target: a buried chest of rarity N should return the "cost to obtain it" in ~3–7 minutes of survival.
- **Mutation axis.** Steal-type games keep mutation multipliers small (≈×1.25, ×1.5, up to ×12) because income is continuous; grow/sell-type games use huge multipliers (×20–×500) because value is realised once at sale. A cash-per-second chest game belongs in the first group.
- **Rebirth gate = cash + named collectible.** SaB requires specific units (so players must hunt/steal a particular item), Fake an Egg requires "hatch one X egg" + cash, PvB gives flat +50% money/+50% luck. First rebirth is reachable fast (Fake an Egg: $750–$3K; SaB: $500K with $1–75/s commons/rares plus stealing) — i.e. likely within the first session or two.
- **Defensive perk scaling with rebirth** (+10 s lock per rebirth in SaB) is the proven way to make rebirth feel valuable in a theft game; the analogue for buried chests could be deeper burial / longer dig-up time / stronger alarm radius per rebirth.
- **Carrier rules are near-identical across SaB and GaG2** (slowed while carrying, drop on hit, teleport disabled). A dug-up chest being carried to a new burial spot should follow the same rule.
- GaG2's 7.5 min day / 30 s warning / 2 min night is the closest existing precedent for the planned hourly "tide" exposure window; note it is ~6× more frequent than hourly.
- "Sammy Is Coming" update name in Steal An Egg suggests a cross-promotion or involvement of the SaB creator; the snippets do not confirm this.
- Clean the Moon! (peak ~24.5K) and Fake an Egg (peak ~164K) are useful as mechanic references but should not be presented as "most successful" games; the real chart leaders in Nov 2026 are Steal An Egg and Throw Food For Animals among the newcomers.

### Gaps
- **Not retrievable this session (network/search limits):** full SaB mutation table and conveyor spawn odds per rarity; SaB trading rules, offline-income rules and codes; Steal An Egg egg prices, rarity odds, rebirth costs, lock/shield rules, codes, trading; GaG1 trading/gifting rules, server size, session length, offline cap; GaG2 rebirth/ascension, pets, trading, server size; Clean the Moon! rebirth, pets, gems sinks, robot offline behaviour; Throw Food For Animals mutation multipliers, rebirth requirements, throw-power costs, pen-slot costs, steal rules, offline earnings; Fake an Egg egg price/rarity list; Fish It secret-fish odds, rebirth, trading, events; Fisch rod prices, launch date, event cadence; PvB rebirth cost thresholds.
- Unverified recollection from the researcher's training data (NOT sourced in this session, do not cite as fact): SaB mutation multipliers are commonly listed as Gold ×1.25, Diamond ×1.5, Rainbow ×10; Fisch launched in October 2024; 99 Nights in the Forest is usually described as a small-squad (about 5 player) server game, which conflicts with the "25 players" snippet.
- "First 5 minutes" for most games is described only qualitatively by guides; no source gives a timed first-session funnel.
- Offline income: confirmed only for GaG1 (plants grow offline). For SaB/Steal An Egg no source in the results stated whether income accrues offline.

---

## 2. The digging / treasure / shovel niche on Roblox, and whether "Bury a Treasure" already exists

### Takeaway
Two searches found **no Roblox game named "Bury a Treasure", "Bury Your Treasure", "Bury a Chest", "Hide a Treasure", "Steal a Treasure" or "Bury a Brainrot"**, and no game with the bury-then-earn-until-dug-up loop; this is absence of evidence from web search only (Roblox's own search could not be queried). The digging niche itself is real but mid-sized: the best digging titles peak around 60K–120K concurrent (DIG, Dig & Clean, Dig to Earth's Core) and decay to hundreds or a few thousand, and none combines digging with PvP stealing.

### Cited Findings
- **Name check.** Search for the exact titles returned no Roblox game; nearest hits were non-Roblox (an AR app "ARrrrrgh" where one player hides a chest and another finds it; Sea of Thieves forum; itch.io games) and Roblox's The Classic event quest "Buried Treasure" — [Common Sense Media](https://www.commonsensemedia.org/app-reviews/arrrrrgh), [Sportskeeda](https://www.sportskeeda.com/roblox-news/roblox-the-classic-buried-treasure-guide)
- A game called **"Hide a Brainrot"** was announced in a YouTube community post, mechanics not described — [YouTube post](https://www.youtube.com/post/UgkxcCGXM3y9AgeQ3H66qqj0mer978y5K7pl). Other "verb a Brainrot" spin-offs: Unbox a Brainrot (35M+ visits; smash crates, unlock/evolve brainrots), Hunt a Brainrot (group ~9,300 members), Rob the Brainrot, Brainrot Hide And Seek (prop-hunt) — [Rolimons: Unbox a Brainrot](https://www.rolimons.com/game/80234405571477), [Rolimons group](https://www.rolimons.com/group/267047983), [Roblox](https://www.roblox.com/games/109133567023483/Rob-the-Brainrot), [Roblox](https://www.roblox.com/games/82026946230619/Brainrot-Hide-And-Seek)
- **DIG** (by WoozyNate, the Fisch developer): created Feb 2025; all-time peak 119,871 (Rolimons; snapshot about a year old); open-world digging with regional shops (Fox Town start with tutorial, Cinder Shores, Mount Charcoal), charms, NPC quests; 33 shovels as of Update 3 — [Rolimons](https://www.rolimons.com/game/126244816328678), [Dig Roblox Wiki](https://dig-roblox.fandom.com/wiki/Shovels), [digtionary](https://digtionary.org/wiki/Fox_Town)
  - DIG shovel ladder: Toy Shovel $350 (Fox Town) → Ruby Shovel $6,500 (Cinder Shores) → Shortcake Shovel $45,000 (quest-gated) → Draconic $170,000 → Solstice $190,000 → Prismatic $250,000 → Glinted $345,000 → Starfire $600,000 — [Dig Roblox Wiki](https://dig-roblox.fandom.com/wiki/Shovels), [TechWiser](https://techwiser.com/all-shovels-in-dig-roblox/), [Pro Game Guides](https://progameguides.com/roblox/dig-shovel-tier-list/)
- **Dig It** (separate game): shovels gated by level and currency "D$": Magma Shovel D$67,500 (level 30+), Solar Shovel D$500,000, Black Hole Shovel D$2,500,000 + 90 alien goo — [Dig It Fandom](https://dig-it-roblox.fandom.com/wiki/Shovels), [GameRant](https://gamerant.com/roblox-dig-it-how-get-all-shovels/)
- **Dig & Clean 🧼** (studio "Squeaky Clean!", released ~July 9, 2026): loop = detect with a detector → dig with a shovel → spray-clean to reveal rarity → sell or display in a personal museum; three upgrade lines (detector, shovel, spray bottle); 87 items, 8 islands (incl. event islands), **16 item rarities**; 10 gamepasses priced 99–1,499 Robux; ~119–131M visits; peak **118,376 on Sept 13, 2026**, 2026 average ~4,721 (Statroblox) — [Roblox Fandom](https://roblox.fandom.com/wiki/Squeaky_Clean!/Dig_%26_Clean), [robolibrary](https://robolibrary.org/wikis/dig-and-clean), [Rolimons](https://www.rolimons.com/game/83038462357724), [Statroblox top-100 2026](https://statroblox.com/top-100/2026)
- **⛏️ Dig to Earth's CORE!** (Slime Mine Studios): all-time peak 60,179 on May 17, 2025; 24-h peak 317 (Rolimons, late 2026 snapshot); 653 players on Sept 5, 2026 (RoCodes). Loop: swing pickaxe straight down, each swing earns Cash; eggs/pets per world give cash multipliers, Golden/Diamond pet upgrades; gems for character upgrades — [Rolimons](https://www.rolimons.com/game/81440632616906), [RoCodes](https://rocodes.gg/codes/dig-to-earths-core), [Sportskeeda](https://www.sportskeeda.com/roblox-news/dig-earth-s-core-a-beginner-s-guide)
- **Drill to Earth's Core 🌎**: 24-h peak 12,123; 20 players per server; codes current Nov 2026 — [Rolimons](https://www.rolimons.com/game/101906032112547), [RoCodes](https://rocodes.gg/codes/drill-to-earths-core)
- **DigCrew**: record ~7,622 concurrent on Nov 15, 2026; ~1.6K–2.1K live late Nov 2026; 8 players per server; rank #1,057 of 18,490 tracked — [Rival Ducks](https://rivalducks.com/apps/radar/games/10770299564-digcrew), [rblxstat](https://rblxstat.com/games/10770299564)
- **Dig Deep**: 5,733 playing at one late-2026 check; 25 players per server; 2 gamepasses (49–299 Robux) — [myleafs](https://www.myleafs.com/app/roblox/game-worth/115175190808402)
- Small co-op dig games: Clear the Avalanche: Dig & Rescue (peak 981 on Nov 14, 2026); Dig Out the Town [1–4 Player] (peak 125 on Nov 1, 2026) — [Rival Ducks](https://rivalducks.com/apps/radar/games/10772837025-clear-the-avalanche-dig-rescue), [Rival Ducks](https://rivalducks.com/apps/radar/games/10772586083-dig-out-the-town)
- **Treasure Hunt Simulator** (HenryDev, 2018-era): dig down for treasure, sell for coins, buy better tools; 14 players per server; 173 playing on Nov 28, 2026 (RBLXSTAT); 318 on Aug 8, 2026 (RoCodes) — [Roblox Fandom](https://roblox.fandom.com/wiki/Community:HenryDev/Treasure_Hunt_Simulator), [RBLXSTAT](https://rblxstat.com/games/540856839/codes), [RoCodes](https://rocodes.gg/codes/treasure-hunt-simulator)
- **Build A Boat For Treasure** (Chillz Studios, 2016): 9,742 CCU (RoMonitor, Nov 2026; last release Nov 16, 2026); 13,853 on Sept 11, 2026 (BloxBunny); all-time peak 89,627 on Apr 2, 2021 (Rolimons) vs 68.97K (RoMonitor) — [RoMonitor](https://romonitorstats.com/experience/537413528/), [BloxBunny](https://bloxbunny.com/games/210851291/build-a-boat-for-treasure), [Rolimons](https://www.rolimons.com/game/537413528)
- **Treasure Quest** (Nosniy Games): 28–36 players online late 2026; all-time peak 6,539 on Oct 2, 2021 (Rolimons) — [Rolimons](https://www.rolimons.com/game/2960777560), [RoWatcher](https://rowatcher.com/games/1069201198/treasure-quest)
- **Metal Detecting Simulator!** (BIG Games): closed May 28, 2022; no active Roblox metal-detecting hit found — [BIG Games Fandom](https://biggames.fandom.com/wiki/Metal_Detecting_Simulator!), [Rolimons](https://www.rolimons.com/game/1509515037)
- Older treasure titles: Treasure Hunt Islands (HD Games; island exploration for buried treasure), Treasure Digging Tycoon — [Sportskeeda](https://sportskeeda.com/roblox-news/roblox-treasure-hunt-islands-codes-january-2023-free-gems-boosts), [Sportskeeda](https://www.sportskeeda.com/roblox-news/roblox-treasure-digging-tycoon-codes-january-2023-free-rewards)
- Context: no digging game is in the 2026 top tier; Dig & Clean is the only digging title in Statroblox's 2026 top-100-by-average table — [Statroblox](https://statroblox.com/top-100/2026)
- Complaints found (adjacent genres only): Fisch — ultra-low Secret drop rates make Robux boosts feel mandatory — [GINX TV](https://www.ginx.tv/en/roblox/fisch-dead-game); Fish It — AFK multi-accounting — [gam3s.gg](https://gam3s.gg/news/fish-it-unexpected-rise-to-the-top-of-roblox/)

### Inferences
- The niche gap is real on the evidence available: existing digging games are PvE collect-and-sell (DIG, Dig It, Dig & Clean) or vertical "dig to the core" incremental games; existing steal games use fixed visible bases. None found hides loot in a shared open map. The "Verb a Noun" title pattern ("Bury a Treasure") is consistent with 2025–2026 discovery conventions (Steal a…, Grow a…, Fake an…, Unbox a…, Hunt a…, Hide a…).
- Digging games show the classic spike-and-decay: Dig to Earth's Core fell from 60K to a few hundred (>99%); Dig & Clean's 2026 average (~4.7K) is ~4% of its peak. Digging alone does not retain; the social/steal layer and weekly events are what the team must rely on.
- Dig & Clean's "reveal rarity only after cleaning" is a cheap suspense beat that maps directly onto "chest rarity revealed when opened/buried".
- Because the name check relied on web search (which indexes Roblox poorly) the team should manually search roblox.com/discover for "bury", "закопай", "treasure", "stash" before committing to the title.

### Gaps
- Could not query Roblox's own search or Rolimons/RoMonitor game search, so the non-existence of a same-named or same-mechanic game is **not proven**.
- DIG and Dig It: no current (Nov 2026) concurrent figures retrieved (the planned query hit the search limit); Dig It's developer and peak not found.
- Player complaints specific to digging games (DIG, Dig It, Dig & Clean) were not found; no review/DevForum threads surfaced.
- "Dig to China"-style games other than Dig to/Drill to Earth's Core were not individually identified.
- One-line non-Roblox note: Steam titles "Metal Detector Simulator" and "Dirt Fishing: Metal Detecting Simulator" exist with ~0 current players — [steamwatch](https://steamwatch.info/game/5372570).

---

## 3. Typical session length, server size and map size of "Steal a …" and "Grow a …" games

### Takeaway
Steal-type games run on very small servers (5–10 players) and short sessions (tracker averages 7–10 minutes for Steal a Brainrot); cleaning/co-op sims go up to 20. Map size is not published anywhere found, but all of these games are single-screen hubs where every base is visible from the centre.

### Cited Findings
- Steal a Brainrot: server size **8** — [rblxstat](https://rblxstat.com/games/7709344486)
- Steal An Egg: **7**-player servers — [steal-an-egg-wiki.wiki](https://steal-an-egg-wiki.wiki/en/) *(fan wiki)*
- Throw Food For Animals: up to **5** players per server — [newtoplay](https://newtoplay.com/games/throw-food-for-animals)
- Fake an Egg: **10** players per server (single source) — [allthings.how](https://allthings.how/fake-an-egg-roblox-how-to-play-full-guide/) *(attribution approximate)*
- Clean the Moon!: max **20** players — [Rolimons](https://www.rolimons.com/game/76678170614451)
- Digging games for comparison: DigCrew 8, Treasure Hunt Simulator 14, Drill to Earth's Core 20, Dig Deep 25 — [Rival Ducks](https://rivalducks.com/apps/radar/games/10770299564-digcrew), [Roblox Fandom](https://roblox.fandom.com/wiki/Community:HenryDev/Treasure_Hunt_Simulator), [Rolimons](https://www.rolimons.com/game/101906032112547), [myleafs](https://www.myleafs.com/app/roblox/game-worth/115175190808402)
- Steal a Brainrot session length: Rolimons average playtime **10.03 min**; RoMonitor Stats session length **6.7–7.5 min** (14-day average); DevForum post ~**3.5 min**; a fan wiki's "45–90 minutes" is uncited and inconsistent with trackers — [Rolimons](https://www.rolimons.com/game/109983668079237), [RoMonitor](https://romonitorstats.com/experience/109983668079237/), [DevForum](https://devforum.roblox.com/t/how-do-slop-games-do-so-well/4510868), [stealabrainrot.org](https://stealabrainrot.org/wiki)
- GaG2 world clock: a full day/night cycle is ~10 minutes — [allthings.how](https://allthings.how/grow-a-garden-2-night-stealing-and-base-defense-mechanics/)
- GaG2: "Sam's Seed Shop is the small green stall in the center of the map" (hub-and-spoke layout) — [unanswered.io](https://unanswered.io/guide/grow-a-garden-seeds-prices-how-to-get-shop)

### Inferences
- Design target implied by the data: one core loop iteration must complete in well under the ~7–10 minute average session; GaG2's 10-minute cycle and the 5-minute shop restock / 5-minute rare-egg race are both tuned to guarantee at least one "event" per average session. An **hourly** tide would be seen by only a small minority of sessions; a 10–15-minute cadence fits the measured session length far better (my estimate).
- Small servers (5–10) keep every rival recognisable and every theft personal. For a hidden-stash game, 8–12 players on an island small enough to cross in ~20–30 seconds is the closest analogue (my estimate; no source gives stud dimensions).

### Gaps
- No source gave map dimensions (studs) for any game.
- GaG1 and GaG2 server size and average session length were not retrieved (search limit reached). Session length for Steal An Egg, Throw Food For Animals and Fish It not found (Fish It only described as "long session times").

---

## 4. Design patterns credited for virality

### Takeaway
Commentary consistently credits five things: (1) theft/loss moments that produce shareable emotional clips, (2) timed scarcity — 5-minute limited-stock restocks and scheduled weekend live events ("admin abuse") that concentrate players into predictable spikes, (3) offline/passive progress that makes returning rewarding, (4) visible status (other players can see your base/garden, rare variants, collection indexes with multiplier rewards), and (5) creator/YouTuber coverage and inter-game "rivalry" stunts. Formal analyst pieces (Naavik) frame these games as proven F2P idle patterns re-skinned for Roblox's audience.

### Cited Findings
- Clips: SaB spreads because players post emotional reactions to losing a valuable brainrot; absurd visuals and "YOU STOLE MY BRAINROT" moments suit TikTok/YouTube — [Andy Hall substack](https://freesystems.substack.com/p/the-algorithm-behind-steal-a-brainrot), [Screen Rant](https://screenrant.com/roblox-steal-brainrot-fad-explanation/) *(attribution approximate)*
- Social friction: constant tension between defending your base and being tempted to raid others — [Gameflip](https://gameflip.com/en/blog/cozy-chaos-why-grow-a-garden-and-steal-a-brainrot-are-the-perfect-low-stress-games-right-now)
- Visible status: players can see each other's gardens; competition is about who has the rarest items — [Andy Hall substack](https://freesystems.substack.com/p/the-algorithm-behind-steal-a-brainrot)
- Timed scarcity: rotating seed shop where rarer items appear only briefly; pets gain value faster with regular logins; free rare prizes for attending live weekend events — [Andy Hall substack](https://freesystems.substack.com/p/the-algorithm-behind-steal-a-brainrot)
- FOMO as load/monetisation management: limited skins, passes and weekly events concentrate demand into predictable windows (developer opinion piece) — [DEV Community](https://dev.to/wlz/why-grow-a-garden-and-steal-a-brainrot-bet-on-boring-idle-tech-the-luau-loop-behind-2djf)
- Proven-pattern remix: GaG "evokes FarmVille, Hay Day and Idle Farming Empire"; breakout Roblox hits take tried F2P patterns and redesign them for Roblox — [Naavik](https://naavik.co/digest/predicting-the-next-big-hits-on-roblox/)
- Simplicity + passive rewards; offline growth named by players as the key factor; TikTok traction and low entry barrier — [Eneba](https://www.eneba.com/hub/news/grow-a-garden-hits-21-9-million-concurrent-players-making-roblox-the-center-of-gaming/), [Notebookcheck](https://www.notebookcheck.net/Unbelievable-record-Free-Roblox-game-hits-5-million-concurrent-players-more-than-any-game-on-Steam.1023197.0.html)
- Recurring events as return reasons — [Business Standard](https://www.business-standard.com/technology/tech-news/roblox-grow-a-garden-sets-record-breaking-down-the-success-of-idle-games-125080400649_1.html)
- Meme IP: built on the TikTok "Italian brainrot" trend — [Wikipedia](https://en.wikipedia.org/wiki/Steal_a_Brainrot)
- Collection book with gameplay reward: SaB indexes grant +0.5× base multiplier each plus a cosmetic base skin — [Fandom: Index](https://stealabrainrot.fandom.com/wiki/Index)
- Paid shortcut on the scarcity timer: instant shop restock for 79 Robux (GaG), 39 Robux (GaG2), 80 Robux (PvB) — [Fandom: Seed Shop](https://growagarden.fandom.com/wiki/Seed_Shop), [grow-a-garden-2.wiki](https://grow-a-garden-2.wiki/seed-shop/), [Fandom: Plants Shop](https://plants-vs-brainrots.fandom.com/wiki/Plants_Shop)
- Simplified clone beats the complex original: Fish It (simpler) reached 500K+ and later 2.7M vs Fisch's ~100K at the comparable time — [RoWatcher News](https://rowatcher.com/news/fish-it-reels-in-270k-players-inside-roblox-s-most-addictive-casual-game-of-2026), [Max Power Gaming](https://www.maxpowergaming.co/post/fish-it-how-a-simplified-copycat-became-one-of-roblox-s-biggest-hits)
- Durability warning: across 28 Roblox games that reached 1M concurrent, the median decline from peak was 90.9% — [Max Power Gaming](https://www.maxpowergaming.co/post/the-million-player-curse-why-roblox-s-biggest-hits-struggle-to-last)
- Platform risk: TD Cowen alleged bot activity inflated GaG's visibility (Roblox disputed it); Roblox removed Steal An Egg's video-feed reward mechanic and wrote policy against it — [Wikipedia: Grow a Garden](https://en.wikipedia.org/wiki/Grow_a_Garden), [GamesRadar](https://www.gamesradar.com/games/simulation/roblox-takes-down-controversial-doomscrolling-game-promises-to-remove-others-that-reward-watching-a-continuous-feed-of-content-as-theyre-not-appropriate-for-younger-users/)
- Copyright risk in meme content: SaB had to swap a required character (Tung Tung Tung Sahur) after a copyright issue — [sabexistcount](https://sabexistcount.com/wiki/steal-a-brainrot-rebirth-list) *(attribution approximate)*

### Inferences
- Mapping to the planned game: "someone dug up my Mythic chest" is the direct analogue of the stolen-brainrot clip; the proximity alarm creates the chase; treasure maps are a tradeable, screenshot-able artefact. The hidden location adds a second clip type (the reveal/hunt) that fixed-base steal games lack.
- The limited-stock shop on a 5-minute timer with a Robux skip appears in GaG, GaG2 and PvB with almost identical parameters (5 min; 39–80 Robux). A "shovel/map merchant" restocking every 5 minutes is a low-risk copy of structure.
- Fixed weekly slots (Saturday 3 PM ET update + admin event; a second mid-week slot) are a schedule players learn; a new game should pick one slot and keep it.
- Avoid attention-reward mechanics (watch-to-earn feeds) and third-party meme IP: both produced platform/legal action against the references.

### Gaps
- Friend boosts and server-wide rare-drop announcements were on the brief's list but no retrieved source documented them for these games (query hit the search limit). They are widely believed to exist in SaB/GaG but are unverified here.
- No Deconstructor of Fun, GameDeveloper or gamesindustry.biz analysis and no developer interview (Sammy/BrazilianSpyder, Jandel, Splitting Point, Do Big) was retrieved. The DevForum thread "How do 'slop' games do so well?" exists but only one figure from it was surfaced — [DevForum](https://devforum.roblox.com/t/how-do-slop-games-do-so-well/4510868).

---

## 5. Growth speed of each breakout game and its triggers; player counts as of late November 2026

### Takeaway
Breakouts typically idle for weeks or months, then explode within days once creators and the recommendation system pick them up: GaG took ~8 weeks from launch to 5M, SaB ~7 weeks to 1.5M and one more week to 5M, Throw Food For Animals ~5 weeks to first trend and then to 2.4M within about a month, Steal An Egg under a month from sub-100K to #1. Triggers named in sources are YouTuber coverage, a headline update/event, and cross-game stunts ("admin war"). In November 2026 Steal An Egg leads the platform (≈0.4–1.5M concurrent depending on tracker and hour) and Throw Food For Animals is the fastest riser.

### Cited Findings

**Chart context, November 2026**
- RoStats November 2026 monthly chart: #1 Steal An Egg (avg ~822K, peak ~7.6M), #2 Brookhaven RP (avg 358,182), #3 Blox Fruits (avg 285,001); biggest riser Throw Food For Animals (avg ~12.5K → ~234K month-over-month) — [RoStats](https://rostats.io/charts/2026-11)
- Steal An Egg live snapshots: 1.5M on Nov 10, 2026 (one tracker); ~860,000 on Nov 20, 2026 (Roblox-sourced chart); ~438K on another live chart (undated) — [GeeIQ](https://geeiq.com/resources/blog/top-roblox-games), [livecounts.nl](https://livecounts.nl/roblox-charts/), [rblxdb](https://rblxdb.com/roblox-player-count) *(attribution approximate)*
- Statroblox 2026 year table: Steal An Egg averages 1,400,315 concurrent on an average day — [Statroblox](https://statroblox.com/top-100/2026)
- Also consistently in the top 10: Adopt Me!, Murder Mystery 2, 99 Nights in the Forest, RIVALS, Jujutsu Shenanigans — [GeeIQ](https://geeiq.com/resources/blog/top-roblox-games), [RoStats](https://rostats.io/charts/2026-11)
- Platform headwind: an article reports Roblox daily players fell for the first time in Q3 2026 (headline only) — [GGRecon](https://www.ggrecon.com/articles/roblox-daily-players-fall-q3-2026/)

**Steal a Brainrot**
- Launched May 15/16, 2025; "started off slow but grew as YouTubers like Infinite and Foltyn made videos" — [rblxstat](https://rblxstat.com/games/7709344486), [YouTube Fandom](https://youtube.fandom.com/wiki/Steal_a_Brainrot)
- >1.5M peak concurrent by July 3, 2025; ~5–5.2M about a week later — [Wikipedia](https://en.wikipedia.org/wiki/Steal_a_Brainrot), [rolearn case study](https://rolearn.dev/case-studies/brainrot-game-meme-culture-25m-ccu/)
- Aug 23, 2025 mock "admin war" with Grow a Garden: SaB became the second game past 20M — [Wikipedia](https://en.wikipedia.org/wiki/Steal_a_Brainrot)
- 24,136,040 peak (RTC post, mid-Sept 2025) beating GaG's 22,346,725 — [RTC on X](https://x.com/Roblox_RTC/status/1966948186653863995?lang=en)
- All-time record: **25,868,678 on Oct 11, 2025** (Guinness); PocketGamer.biz reports 25.4M — [Guinness World Records](https://www.guinnessworldrecords.com/world-records/503322-most-concurrent-players-for-a-videogame-made-in-roblox), [PocketGamer.biz](https://www.pocketgamer.biz/robloxs-steal-a-brainrot-becomes-first-game-to-surpass-25m-concurrent-players/)
- A "47M" SaB figure on a fan site is actually Roblox's platform-wide record (47.4M, Aug 2025) — [PocketGamer.biz](https://www.pocketgamer.biz/robloxs-steal-a-brainrot-becomes-first-game-to-surpass-25m-concurrent-players/)
- 2026: tracker-measured peak 1,304,032 on Oct 3, 2026 (rblxstat) — [rblxstat](https://rblxstat.com/games/7709344486)

**Grow a Garden / Grow a Garden 2**
- Launched March 25, 2025; >5M on May 17–18, 2025 ("Blood Moon" update; RoMonitor) — nearly double the previous Roblox record — [Notebookcheck](https://www.notebookcheck.net/Unbelievable-record-Free-Roblox-game-hits-5-million-concurrent-players-more-than-any-game-on-Steam.1023197.0.html), [Wikipedia](https://en.wikipedia.org/wiki/Grow_a_Garden)
- ~9M by late May 2025; 11.7M after the "Bizzy Bees" update, falling to 7.6M within an hour (event-driven spikes) — [Eneba](https://www.eneba.com/hub/news/grow-a-garden-hits-21-9-million-concurrent-players-making-roblox-the-center-of-gaming/), [Wikipedia](https://en.wikipedia.org/wiki/Grow_a_Garden)
- 21.3M on June 21, 2025 (Summer Update); 21,963,800 on July 19, 2025; 22.3M (22,346,725) on Aug 23, 2025 — [Eneba](https://www.eneba.com/hub/news/grow-a-garden-hits-21-9-million-concurrent-players-making-roblox-the-center-of-gaming/), [Naavik](https://naavik.co/digest/predicting-the-next-big-hits-on-roblox/), [Wikipedia](https://en.wikipedia.org/wiki/Grow_a_Garden); Fast Company cites 21.6M — [Fast Company](https://www.fastcompany.com/91357216/how-roblox-handles-millions-of-players-on-viral-games-like-grow-a-garden)
- GaG2 (launched June 12, 2026): all-time peak 976K in June 2026 (RoWatcher) vs 687,572 (GGAID) vs 518,440 on Aug 7, 2026 (IntelBricks); "current" readings across trackers range from ~2K to ~450K at different times — [RoWatcher](https://rowatcher.com/games/10200395747/grow-a-garden-2), [GGAID](https://www.ggaid.com/roblox/games/grow-a-garden-2-10200395747), [IntelBricks](https://www.intelbricks.com/games/grow-a-garden-2-10200395747)

**Steal An Egg**
- Launched July 25, 2026; August 2026 chart rose from under 100,000 to over 1.3M; averaged ~543K in its first full month; removed and re-uploaded Aug 24–25; ~800K after return — [Max Power Gaming](https://www.maxpowergaming.co/post/roblox-s-top-games-in-august-2026-murder-mystery-2-and-steal-an-egg-take-over), [Kotaku](https://kotaku.com/roblox-cracks-down-on-doomscrolling-games-like-steal-an-egg-that-forces-players-to-watch-reels-while-running-on-a-treadmill-2000727952)
- All-time peak ≈**14.3M on Sept 19, 2026** ("Sammy Is Coming" update); RoVitals logs 14,272,591; third-highest ever behind SaB and GaG; 11.3B visits; IntelBricks' sampled peak is only ~3.6M (Aug 29, 2026) — [rbxpedia](https://rbxpedia.com/steal-an-egg/guides/player-count/), [RoVitals](https://rovitals.com/records), [IntelBricks](https://www.intelbricks.com/games/steal-an-egg-10563114921)
- Do not confuse with "Steal a Egg" by Crazay Minds (June 2025, peak 155) — [RoWatcher](https://rowatcher.com/games/7861158392/steal-a-egg)

**Throw Food For Animals**
- Created Sept 18, 2026; first charted Oct 24, 2026; all-time peak **2,448,726** (Rolimons) / 2.45M; 181,091 on Nov 23, 2026; 344,029 at another late-Nov reading; RoStats monthly average ~234K for November — [Rolimons](https://www.rolimons.com/game/120219252362013), [newtoplay](https://newtoplay.com/games/throw-food-for-animals), [endgametools](https://endgametools.com/en/roblox/players/throw-food-for-animals), [bloxswaps](https://bloxswaps.com/blog/most-popular-games-on-roblox), [RoStats](https://rostats.io/charts/2026-11)

**Fake an Egg**
- Launched Oct 4, 2026; 3.7M visits in two weeks; peak 163,873 (Rolimons) / 141,573 on Oct 25, 2026 (another tracker); 34,408 on Oct 31; 14,190 on Nov 9, 2026; one live counter showed 30.9K later in November — [Rolimons](https://www.rolimons.com/game/97289366402005), [endgametools](https://endgametools.com/en/roblox/players/fake-an-egg), [livecounts.nl](https://livecounts.nl/roblox-game-player-count/?id=97289366402005), [rblxstat records](https://rblxstat.com/lists/record-breaking-roblox-games)

**Clean the Moon!**
- Created Oct 12, 2026; ~13.3M visits; all-time peak 24,508; 7-day peak 3,600; 1,862 playing at the Rolimons snapshot (late Nov 2026); fan wikis showed 13.2K and ~4,027 (Oct 29, 2026) at other moments — [Rolimons](https://www.rolimons.com/game/76678170614451), [clean-the-moon-wiki.wiki](https://clean-the-moon-wiki.wiki/)

**Fish It / Fisch**
- Fish It: jumped to 50,000 average CCU in August 2025 after months at a few thousand; later exceeded 1M average; all-time peak 2,716,766–2,719,050 (sixth in Roblox history at the time); later snapshots 273,185 and 73,135 — [gam3s.gg](https://gam3s.gg/news/fish-it-unexpected-rise-to-the-top-of-roblox/), [RoWatcher](https://rowatcher.com/games/6701277882/upd-fish-it), [GGAID](https://www.ggaid.com/roblox/games/fish-it-6701277882)
- Fisch: late-2024 peak "500,000+" (GINX) vs all-time 753,555 (GGAID); ~55,800 online at GGAID's snapshot; ~150K "daily" per GINX — [GINX TV](https://www.ginx.tv/en/roblox/fisch-dead-game), [GGAID](https://www.ggaid.com/roblox/games/fisch-5750914919)

**Plants Vs Brainrots**
- Released Aug 1, 2025; peak 8,654,525 on Oct 11, 2025 (fourth all-time on that list); another report cites only 3.2M from Rolimons (tracker sampling) — [EverybodyWiki](https://en.everybodywiki.com/List_of_Roblox_games_by_peak_concurrent_users), [ts2.tech](https://ts2.tech/en/robloxs-newest-phenomenon-plants-vs-brainrots-breaks-records-heres-why-everyones-obsessed/), [gam3s.gg](https://gam3s.gg/news/plants-vs-brainrots-roblox-viral-hit/)

**99 Nights in the Forest**
- All-time peak ~14.2M concurrent; "more than 300,000" recently; still top-10 in Nov 2026 — [Wikipedia list](https://en.wikipedia.org/wiki/List_of_Roblox_games), [ComicBook.com](https://comicbook.com/gaming/news/roblox-survival-horror-title-is-quietly-becoming-one-of-the-games-biggest-hits/), [RoStats](https://rostats.io/charts/2026-11)

### Inferences
- Time-to-breakout pattern (computed from cited dates): GaG 53 days to 5M; SaB ~48 days to 1.5M, ~55 days to 5M; PvB ~71 days to 8.65M; Throw Food For Animals 36 days from creation to first trending chart; Steal An Egg ~30 days to #1; Fish It needed "months" at a few thousand before its August 2025 jump. A new game should plan for a 4–8 week quiet soft-launch with weekly updates before judging it.
- Peaks are event peaks, not steady state: GaG lost 4M concurrent within an hour after an update drop; Steal An Egg's November average (~0.8M) is ~6% of its September peak and ~11% of its November peak. Balance and server capacity should be planned for 5–10× swings around the weekly event slot.
- Tracker caveat for the report: "all-time peak" values from sampling trackers (IntelBricks, some Rolimons pages) understate event peaks by 2–4× versus Guinness/RTC/RoVitals figures; always quote tracker + date.
- Rolimons' title "[EXTINCT] Fake an Egg" is most likely an in-game update tag in the game's name (like "[🎃]"), not a statement that the game is dead, since other trackers show 14K–31K players in November 2026.

### Gaps
- Exact time to first 10K and first 100K concurrent was not found for any game; only the milestones above are documented in retrieved sources.
- Current (late-Nov 2026) concurrent figures for Steal a Brainrot, Grow a Garden (1), Plants Vs Brainrots, Fish It, Fisch, DIG and Dig It were not retrieved with dates; the RoStats, GeeIQ and Rolimons pages could not be opened (hosts blocked) and the follow-up searches hit the session search limit.
- No developer interviews or post-mortems with first-party retention/monetisation numbers were retrieved.
- To close these gaps the session needs fetch access to: rostats.io, geeiq.com, en.wikipedia.org, rolimons.com, romonitorstats.com, allthings.how, kotaku.com, bloxodes.com, beebom.com, devforum.roblox.com and roblox.com, plus a higher web-search allowance.
