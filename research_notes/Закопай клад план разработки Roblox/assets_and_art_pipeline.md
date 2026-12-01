# Assets and art pipeline for a small Roblox team ("Bury a Treasure"), state as of 1 December 2026

> **Read this first (research conditions).** This session could not open any web page directly: every fetch to create.roblox.com, devforum.roblox.com, about.roblox.com, kenney.nl, meshy.ai and quaternius.com failed (hosts are outside the session's allowed network domains). The shared web-search budget also ran out after about 40 searches, before the VFX, UI, icon-pack, font, free-SFX-licence, Discord-hiring, open-source-3D-AI and tutorial topics could be searched.
> Consequences:
> - Everything under "Cited Findings" comes from search-result summaries of the linked pages, not from reading the full page. Exact numbers (prices, quotas, limits) should be re-checked on the linked primary page before money is spent.
> - Everything I know only from background knowledge (knowledge cutoff mid-2026) and could not confirm in this session is placed under "Gaps" and labelled **UNVERIFIED LEAD**. Treat those as pointers to check, not as facts.
> - Verified facts and developer opinions are separated: opinions are tagged **(opinion)** or **(user report)**; company claims are tagged **(company claim)**.

---

## 1. Roblox Creator Store (Toolbox) in 2026: asset types, paid assets, buyer licence, malicious free models

### Takeaway
The Creator Store sells models and plugins for real USD (models $2.99–$249.99, plugins $4.99–$249.99) through Stripe-onboarded sellers, alongside a large free catalogue; free models with scripts remain the main security risk, and the community answer is "read every script yourself, search for `require`/`getfenv`/`loadstring`, and use a scanner plugin only as a second opinion". The exact buyer-licence wording and the late-2026 "New Requirements to Publish to the Creator Store" rules could not be read in this session.

### Cited Findings
- To set USD prices a creator needs a seller account: 2-Step Verification on the Roblox account, residence in a country supported by Roblox's third-party payments provider, and an application through Stripe (review "can take up to 7 days"; states: Information Needed / Success / Rejected). One Stripe account per Roblox account. — [Creator Store docs](https://create.roblox.com/docs/production/creator-store); [Sell on the Creator Store](https://create.roblox.com/docs/production/sell-on-creator-store)
- Price limits: models minimum $2.99 and maximum $249.99; plugins $4.99 to $249.99. — [Sell on the Creator Store](https://create.roblox.com/docs/production/sell-on-creator-store)
- Seller payout: after Roblox's 10% tax and fee deduction, creators are paid 90% of transactions to their onboarded bank account (DevForum announcement from the 2024 launch; re-check current docs). — [Creator Store: Buy and Sell Plug-Ins with Real-World Currency](https://devforum.roblox.com/t/creator-store-buy-and-sell-plug-ins-with-real-world-currency/2923445)
- Real-currency pricing did not force all assets to be priced; free assets remain. — [Creator Store: Buy and Sell Plug-Ins with Real-World Currency](https://devforum.roblox.com/t/creator-store-buy-and-sell-plug-ins-with-real-world-currency/2923445)
- General eligibility to publish on the Creator Store includes an account at least 2 days old that has not been recently banned. — [Creator Store docs](https://create.roblox.com/docs/production/creator-store)
- A 2026 DevForum announcement titled "New Requirements to Publish to the Creator Store" exists (thread ID 4820095, at least 4 pages of replies); its body could not be retrieved, so the new rules are unknown here. — [DevForum thread](https://devforum.roblox.com/t/new-requirements-to-publish-to-the-creator-store/4820095)
- (user report) One seller reported that "since the Aug 26 update" pricing was disabled on all their models and payouts were frozen; this is a single account, not an official statement. — [DevForum thread, page 4](https://devforum.roblox.com/t/new-requirements-to-publish-to-the-creator-store/4820095?page=4)
- Audio on the Creator Store: publicly distributing short sound effects requires the creator to be 13+, ID-verified and in good moderation standing. — [Public Sound Effects Upload Are Now Available for Creators](https://devforum.roblox.com/t/public-sound-effects-upload-are-now-available-for-creators/2980704)
- Licensed music is searchable in the Creator Store's Audio tab and in Studio's Toolbox panel (see section 8). — [TechTimes, 28 Jul 2026](https://www.techtimes.com/articles/321852/20260728/roblox-adds-independent-music-catalog-creator-store-exposure-model-leaves-pay-gap-open.htm)
- A DevForum thread titled "Free Synty asset packs released in the marketplace" exists (2021), i.e. some Synty low-poly packs were published as free Roblox marketplace assets; content and current availability not checked. — [DevForum thread](https://devforum.roblox.com/t/free-synty-asset-packs-released-in-the-marketplace/1283755)
- Malicious free models — community scanner plugins posted on DevForum:
  - "Security Scanner (Anti-Hack)" plugin: flags suspicious `require()` calls to external modules and `loadstring`, `getfenv`, `setfenv`; its author says no scanner is 100% perfect. — [DevForum](https://devforum.roblox.com/t/anti-hack-security-scanner-plugin/4308790)
  - "ShieldScan – Anti-Backdoor Scanner for Roblox Studio": free Studio plugin aimed at malicious scripts in free models and imported assets; author says false positives are still being reduced. — [DevForum](https://devforum.roblox.com/t/shieldscan-anti-backdoor-scanner-for-roblox-studio/4736119)
  - "GameTree": older tool that keyword-scans scripts for `require`, `getfenv`, `setfenv`; the author notes a plain keyword scan misses tricks such as assigning `require` to a variable first. — [DevForum](https://devforum.roblox.com/t/gametree-malicious-script-backdoor-scanning-tool/359230)
- Manual checks recommended by DevForum posters (opinion):
  - Use Ctrl+Shift+F (Find All) to search the whole place for `require` and `getfenv`; `getfenv` is commonly used to hide `require`. — [Removing Backdoors 101](https://devforum.roblox.com/t/removing-backdoors-101/545574); [How to remove backdoors from your game](https://devforum.roblox.com/t/how-to-remove-backdoors-from-your-game/511548)
  - Check the publisher: models from new accounts are more likely to be infected. — [How to check for backdoors](https://devforum.roblox.com/t/how-to-check-for-backdoors/2970564)
  - If a `require(<assetId>)` line is not needed for the model, delete it rather than trust it. — [Trying to access a Module (AssetID) suspected (virus)](https://devforum.roblox.com/t/trying-to-acess-a-moduleassetid-suspectedvirus/4556665)
  - Keyword scanners give false positives on legitimate admin systems that use `require` (Adonis, HD Admin) and miss obfuscated code, so combine a scanner with reading every script. — [Removing Backdoors 101](https://devforum.roblox.com/t/removing-backdoors-101/545574)
- Separately from the Creator Store: in May 2026 Roblox introduced new publishing requirements for games (age checks, ID verification and 2-factor authentication for all-ages games). — [New Publishing Requirements & Evaluation Process for Games](https://devforum.roblox.com/t/new-publishing-requirements-evaluation-process-for-games/4573166)

### Inferences
- For a pure-art asset (mesh, texture, sound) the safe procedure is: insert into an empty test place, delete every Script/LocalScript/ModuleScript inside it, keep only MeshParts/Parts/textures, then copy into the real game. A prop, tree or chest never needs a script.
- The team only needs a buyer account, not a seller account, so the Stripe country restriction (which matters for Russia-based sellers) does not block buying assets; whether a card issued in Russia works at checkout was not verified.
- Because the 2026 publishing-requirements thread tightened who may publish to the store, the proportion of throwaway-account malicious models may have dropped, but this is a guess until the thread is read.

### Gaps
- Not retrieved: the full list of asset types in the store (models, meshes, plugins, audio, decals/images, fonts, video), the exact licence a buyer receives for a paid or free asset, refund rules, and the text of the 2026 "New Requirements to Publish" announcement. Primary pages to read: [Creator Store docs](https://create.roblox.com/docs/production/creator-store) and the [DevForum thread](https://devforum.roblox.com/t/new-requirements-to-publish-to-the-creator-store/4820095).
- UNVERIFIED LEAD: the Toolbox has category tabs for Models, Plugins, Audio, Images/Decals, Meshes, Videos and Fonts, and shows a "verified creator" badge and a script-warning dialog when a model containing scripts is inserted.
- UNVERIFIED LEAD: assets acquired from the Creator Store are licensed for use inside Roblox experiences only (Roblox Terms of Use), not for export to other engines.
- No information found on whether Creator Store purchases can be paid from Russia or the CIS.

---

## 2. Roblox's own generative AI tools as of late 2026

### Takeaway
Roblox Studio's Assistant can generate a textured mesh from a text prompt (Cube 3D, free to use), generate tiling materials, and plan/build/test in an "agentic" loop; 4D generation (functional objects such as drivable cars) is aimed at in-experience creation rather than at producing a team's art set, and Scene Generator was announced at RDC 2026 for "later in 2026". No independent quality review of Cube output for stylised low-poly props was found, and no current quota numbers were found.

### Cited Findings
- Cube 3D launched in March 2025 as Roblox's foundation model for 3D; reported as a 1.8B-parameter model trained on 1.5M 3D assets, with text-to-mesh as its first capability. — [Roblox newsroom, Mar 2025](https://corp.roblox.com/newsroom/2025/03/introducing-roblox-cube)
- The Mesh Generation API was made available in Studio through Assistant's `/generate` command and as an in-experience API; "there is no cost associated with using the Mesh Generation API"; it takes text and produces single mesh-plus-texture objects. — [Beta: Cube 3D Generation Tools and APIs for Creators](https://devforum.roblox.com/t/beta-cube-3d-generation-tools-and-apis-for-creators/3558947)
- A later beta update improved quality and added bounding-box control: a selected Part defines the size and location the generated mesh must fit. — [Cube 3D Model Updates](https://devforum.roblox.com/t/beta-cube-3d-model-updates-better-quality-and-bounding-box-control/3828156); [Assistant Updates](https://devforum.roblox.com/t/assistant-updates-mesh-generation-new-mcp-server-tools-screenshot-tool-and-more/4527258)
- Assistant exposes a `generate_mesh` tool (textured 3D mesh from a text prompt) and a `generate_material` tool (custom material variants from a prompt), available through Assistant and the built-in Studio MCP Server. — [Assistant Updates: Mesh Generation, New MCP Server Tools, Screenshot Tool, and More](https://devforum.roblox.com/t/assistant-updates-mesh-generation-new-mcp-server-tools-screenshot-tool-and-more/4527258)
- 16 April 2026, "Roblox Studio is Going Agentic": Planning Mode (Assistant inspects code and data model, asks questions, produces an editable plan, then implements it), Mesh Generation (places textured objects from text prompts, built on Cube), and Procedural Model Generation announced as "coming soon"; during execution the agent reads output logs, takes screenshots and uses keyboard/mouse input to playtest. — [Roblox newsroom](https://about.roblox.com/newsroom/2026/04/roblox-studio-going-agentic); [TechCrunch, 16 Apr 2026](https://techcrunch.com/2026/04/16/robloxs-ai-assistant-gets-new-agentic-tools-to-plan-build-and-test-games/)
- (company claim) 44% of the top 1,000 creators use Roblox Assistant or third-party AI tools via MCP. — [Roblox newsroom](https://about.roblox.com/newsroom/2026/04/roblox-studio-going-agentic)
- 4D generation entered beta in February 2026: it produces objects that function, not only static meshes. Two schemas were described: Car-5 (modular objects) and Body-1 (single-mesh objects). "During the beta, we're focusing on in-experience creation." — [Roblox newsroom, Feb 2026](https://about.roblox.com/newsroom/2026/02/accelerating-creation-powered-roblox-cube-foundation-model); [DevForum beta thread](https://devforum.roblox.com/t/beta-4d-generation-unlock-new-types-of-gameplay/4331818)
- (company claim) In Roblox's test game Wish Master, players who used 4D generation showed a 64% increase in play time. — [Roblox newsroom, Feb 2026](https://about.roblox.com/newsroom/2026/02/accelerating-creation-powered-roblox-cube-foundation-model)
- CubePart (May 2026): described by Roblox as an open-vocabulary, part-controllable 3D mesh generator, to be available inside Studio "soon". — [Roblox newsroom, May 2026](https://about.roblox.com/newsroom/2026/05/cubepart-roblox-open-vocabulary-part-controllable-3d-generator)
- Texture Generator: creates new textures for an existing mesh from a natural-language prompt and is geometry-aware; it does not handle animation. In the 2024 beta thread a creator complained that 5 generations was too low and staff said quotas would be raised "very soon" (no current number found). — [AI on Roblox docs](https://create.roblox.com/docs/ai/accelerated-workflows); [Texture Generator beta thread](https://devforum.roblox.com/t/texture-generator-beta/2880635)
- Material Generator: prompt-based, creates seamless tiling 2D images saved as MaterialVariants, suited to terrain, floors and walls. — [AI on Roblox docs](https://create.roblox.com/docs/ai/accelerated-workflows); [Materials docs](https://create.roblox.com/docs/parts/materials)
- Avatar Auto-Setup: rigs, cages and segments a 3D model into an animatable avatar; the body must fit a 10,742-triangle budget with per-part caps; multi-mesh bodies are recombined and decimated; textures are baked. — [Avatar Setup specifications](https://create.roblox.com/docs/avatar-setup/auto-setup-requirements)
- Animation Clip Editor (Studio Beta): FBX and glTF animation files can be imported from the Animation Editor; imported clips are saved locally and need a separate upload step. — [Animation Clip Editor beta](https://devforum.roblox.com/t/studio-beta-animation-clip-editor-improved-importing-and-gltf-support/4260501)
- RDC 2026 (San Jose, about 11–12 September 2026; one source says it ended 13 September): Scene Generator announced — text prompt plus reference image produces a functional layout that can be refined in Studio, planned for Build and Studio "later in 2026"; also AI playtesting without real players and NPCs that pick up objects and generate dialogue. — [Roblox newsroom: RDC 2026](https://about.roblox.com/newsroom/2026/09/rdc-2026-the-world-needs-more-play); [AllThings.How recap](https://allthings.how/roblox-rdc-every-major-announcement-for-players-and-creators/)
- (company claim) About 9,000 games were published through the prompt-based "Build" tool, and 71% of its creators had never used Studio (figure appeared in RDC 2026 coverage; which outlet carried it was not pinned down). — [Roblox newsroom: RDC 2026](https://about.roblox.com/newsroom/2026/09/rdc-2026-the-world-needs-more-play); [GamesBeat](https://gamesbeat.com/roblox-hits-20-and-opens-rdc-2026-to-invite-the-world-to-play-and-make-games-dave-baszucki-keynote/)
- A third-party tool, Metain, advertises an "Animation Editor (Beta)" that extracts motion from an uploaded video into Roblox-compatible keyframes (vendor claim, not tested). — [Welcome to Metain](https://devforum.roblox.com/t/welcome-to-metain/4557413)
- Press tone was not uniformly positive: PC Gamer covered Roblox's AI 3D modelling tools with a sceptical headline. — [PC Gamer](https://pcgamer.com/software/platforms/roblox-reveals-new-ai-powered-3d-modeling-tools-to-empower-the-creation-of-anything-anywhere-by-anyone-which-were-probably-not-meant-to-read-too-closely)

### Inferences
- For this project the directly useful Roblox AI tools are: Assistant mesh generation with a bounding box (filler props such as rocks, crates, barrels), Material Generator (sand, wet sand, planks, rope), Texture Generator (re-skinning one chest mesh into rarity variants), and Assistant itself for scripting. 4D generation and Scene Generator are aimed at player-side or whole-scene creation and are less relevant to a hand-curated 30–60 item collectible set.
- Since Cube output is a single mesh plus texture, a consistent "one palette, flat-shaded" look across 60 collectibles is unlikely to come from prompts alone; a human pass in Blender (or one base mesh with texture/colour variants) is the safer way to get a uniform style.
- Because generation inside Studio is free and outputs are already Roblox assets, there is no licence question for Cube-generated meshes used inside the team's own experience.

### Gaps
- No current quota or rate-limit numbers found for mesh, texture or material generation.
- No independent developer reviews of Cube mesh quality (triangle counts, topology, style consistency) were found; the one search for them returned nothing relevant.
- Not found in this session: an official Roblox text-to-audio / SFX generator, or text-to-animation. Text-to-speech and speech-to-text APIs were not searched successfully.
- UNVERIFIED LEAD: Roblox's Animation Editor has an "Animation Capture – Body" feature that converts a short video of a person into an R15 animation (and face capture for heads). The search in this session did not surface it, so its 2026 status needs checking in the [Animation docs](https://create.roblox.com/docs/animation).
- Whether Scene Generator and Procedural Model Generation had actually shipped by 1 December 2026 is unknown.

---

## 3. Third-party AI 3D generators: pricing, licence, output, workflow into Roblox

### Takeaway
Paid tiers of Meshy, Tripo, Rodin and Sloyd all cost roughly $12–$30 per month at entry level and are the tiers that carry clear commercial rights; free tiers are either CC BY 4.0 with attribution (Meshy) or non-commercial and public (Tripo). Third-party price trackers disagree on plan names and prices, so the vendor's own pricing page must be read on the day of purchase.

### Cited Findings
- **Meshy** (https://www.meshy.ai)
  - Free plan: 100 credits per month; the free allowance was cut from 200 to 100 credits in mid-August 2026 (week 33), when quarterly billing was also added. — [Meshy docs: Pricing & Credits](https://docs.meshy.ai/pricing); [PricingSaaS diff 2026-W33](https://pricingsaas.com/companies/meshy/diffs/2026W33)
  - Models made on the Free plan are licensed CC BY 4.0 (commercial use allowed, attribution required); all paid plans include commercial use; one third-party source says paid plans give private ownership without attribution (not confirmed in the official docs summary). — [Meshy docs: Pricing & Credits](https://docs.meshy.ai/pricing); [Costbench: Meshy free plan](https://costbench.com/software/ai-3d-generation/meshy/free-plan/)
  - Prices conflict between sources: Meshy's pricing page is summarised as Pro $20/month, Studio $60/month, Enterprise custom; another tracker lists Pro $20, Premium $40, Studio $70, Ultra $100 per month; the docs name Free, Pro, Premium and Ultra for individuals and Studio and Enterprise for teams. — [Meshy pricing](https://meshy.ai/pricing); [Meshy help: plans](https://help.meshy.ai/en/articles/12062933-meshy-pricing-plans-free-pro-studio-enterprise); [Costbench: Meshy](https://costbench.com/software/ai-3d-generation/meshy/)
  - (third-party claim) One guide says exporting models out of Meshy requires a paid plan. — [3D AI Studio: Is Meshy AI free?](https://www.3daistudio.com/3d-generator-ai-comparison-alternatives-guide/is-meshy-ai-free)
- **Tripo** (https://www.tripo3d.ai)
  - Free plan output is public and restricted to non-commercial use (described as CC BY 4.0, non-commercial); any paid tier grants commercial rights for models generated under that subscription. — [Costbench: Tripo free plan](https://www.costbench.com/software/ai-3d-generation/tripo-ai/free-plan/); [Tripo licence guide](https://www.tripo3d.ai/game-development/3d-assets-license-game-development)
  - Free credits are reported as 300 per month by one source and 200 per month (about 13 models, up to 15 downloads) by another. — [Costbench: Tripo free plan](https://www.costbench.com/software/ai-3d-generation/tripo-ai/free-plan/); [ToolRadar: Tripo pricing](https://toolradar.com/tools/tripo-ai/pricing)
  - Paid: Pro about $20/month billed yearly ($240) with 3,000 credits; another tracker cites a Professional plan from $15.90/month; Max about $90/month with 25,000 credits. — [3D AI Studio price comparison, checked 1 Nov 2026](https://www.3daistudio.com/3d-generator-ai-comparison-alternatives-guide/ai-3d-generator-pricing-compared); [ToolRadar](https://toolradar.com/tools/tripo-ai/pricing)
- **Rodin / Hyper3D** (https://hyper3d.ai)
  - Tiers reported: free starter with 10 credits; Education $12/month; Creator $24/month (another listing says $30); Business $120/month; Enterprise custom. Credits are consumed on download, not on generation. — [Hyper3D pricing](https://hyper3d.ai/pricing); [Costbench: Rodin](https://www.costbench.com/software/ai-3d-generation/rodin-hyper3d/)
  - Commercial terms conflict: one review says commercial rights are included on the free tier; an October 2026 source says the pricing page only spells out a commercial licence for Business and advises reading the licence before selling anything made on Free or Creator. — [Dupple review, Jul 2026](https://dupple.com/reviews/rodin-ai); [Costbench: Rodin hidden costs](https://www.costbench.com/software/ai-3d-generation/rodin-hyper3d/hidden-costs/)
- **Sloyd** (https://www.sloyd.ai)
  - Plans: Guest (free), Plus $15/month, Pro $50/month, Studio & Enterprise custom; a commercial-use licence is listed from Plus, and Pro adds marketplace reselling (layout of the listing is ambiguous). — [Costbench: Sloyd](https://costbench.com/software/ai-3d-generation/sloyd/)
- **Roblox import behaviour relevant to AI meshes:** an individual mesh cannot exceed 20,000 triangles, and Studio automatically decimates an imported mesh that is over the limit. — [Onboarding for artists](https://create.roblox.com/docs/onboarding/artists)

### Inferences
- A practical pattern for a small budget: subscribe to one generator for a single month (about $20), batch-generate the whole chest/treasure/pet/prop set from consistent reference images, then cancel. Confirm in the terms that commercial rights persist for models generated during the paid month.
- Free-tier Meshy output is legally usable in a monetised game only with visible attribution (CC BY 4.0); free-tier Tripo output is not usable commercially at all. For a monetised Roblox game the paid tier is the low-risk choice.
- Suggested clean-up workflow in Blender for an AI mesh (standard practice, not sourced from a specific page in this session): import GLB/FBX → Decimate or re-mesh to a target of roughly 500–3,000 triangles for a prop or pet → fix normals and merge by distance → re-unwrap or keep the generated UVs → bake the generated texture down to 512 or 1024 px → set origin/pivot at the base → export FBX with the settings in section 12 → import with Studio's Importer. Relying on Studio's automatic decimation of a 100k+ triangle AI mesh gives less control than decimating in Blender.

### Gaps
- Not researched (search budget exhausted): Luma Genie, Kaedim, Hunyuan3D, TRELLIS, and each tool's low-poly/quad-remesh, rigging and animation features, and export formats.
- UNVERIFIED LEAD: Meshy and Tripo both offer a low-poly/quad remesh option and auto-rigging with preset animations on paid plans; Tencent's Hunyuan3D open weights are under a Tencent community licence that excludes the EU, UK and South Korea; Microsoft's TRELLIS code is MIT-licensed. Check each licence page.
- Not verified: whether Meshy, Tripo, Hyper3D or Sloyd accept payment from Russia/CIS cards or block Russian IPs. Tripo and Hyper3D are China-based vendors, which may matter for payment options, but this was not checked.
- The exact current price of every plan must be re-read on the vendor page; trackers disagree by up to $10–$40 per tier.

---

## 4. Free CC0 / permissive 3D packs for a pirate, island and treasure theme; Synty, Fab, Unity Asset Store

### Takeaway
Kenney's Pirate Kit and Quaternius's Pirate Kit are both free, explicitly usable commercially with no attribution required (CC0), and between them cover ships, palms, docks, chests, cannons and pirate characters — enough to block out the whole island. Contrary to the common assumption, Unity states Asset Store assets may be used in other engines under its EULA, and Synty's FAQ explicitly allows making your own Roblox game with its packs, but both need the specific listing's licence checked.

### Cited Findings
- **Kenney – Pirate Kit** — https://www.kenney.nl/assets/pirate-kit
  - Listed as 3D, 60 files, with animation, licence Creative Commons CC0; version 2.0 "completely remade" on 25 Dec 2024 (1.0 from 20 Sep 2018). Tags: pirate, boat, ship, island, tropical, character. — [Kenney Pirate Kit](https://www.kenney.nl/assets/pirate-kit)
  - A GameDev.net repost of the update says 70 files including animations and new fortress walls (count conflicts with the 60 on kenney.nl). — [GameDev.net](https://gamedev.net/news/1696-pirate-kit/)
  - Credit to "Kenney.nl" is optional, not mandatory. Commercial use in a monetised Roblox game: allowed. Attribution: not required. — [OpenGameArt: Pirate Kit](https://opengameart.org/content/pirate-kit)
  - Kenney also has a 2D "Pirate Pack". — [Kenney Pirate Pack](https://kenney.nl/assets/pirate-pack)
- **Quaternius – Pirate Kit (70+ models)** — https://quaternius.com
  - 70+ animated characters and environment models in FBX, OBJ, glTF and Blend, "free to use in personal and commercial projects"; the Sketchfab licence field says "Free Standard" while GDevelop's listing says CC0. — [Sketchfab listing](https://sketchfab.com/3d-models/pirate-kit-70-models-52af2bc5ac5846ff84a0d671b897c0a2); [GDevelop listing](https://gdevelop.io/asset-store/free/pirate-kit-3d-pirate-kit)
  - Older Quaternius packs on OpenGameArt are CC0: "Low poly pirate pack" (weapons, chest, telescope) and "Lowpoly ship pack". Commercial use allowed, no attribution. — [Low poly pirate pack](https://opengameart.org/content/low-poly-pirate-pack); [Lowpoly ship pack](https://opengameart.org/content/lowpoly-ship-pack)
  - A collection of Quaternius's CC0 uploads includes "Universal Animation Library", "5 Low poly animals" and "Animated Animales Low Poly" (per-item licences not shown in the summary). — [All CC0 – uploader Quaternius](https://opengameart.org/content/all-cc0-uploader-quaternius)
- **KayKit (Kay Lousberg)** — https://kaylousberg.itch.io
  - Packs include "Forest Nature Pack" (stylised low-poly trees, rocks, grass), "Character Pack: Adventurers" (rigged, animated low-poly characters) and "Resource Bits"; a "KayKit Sale 2026" ran on itch.io. No KayKit pack with "pirate" in the title was found. — [Kay Lousberg on itch.io](https://kaylousberg.itch.io); [KayKit Sale 2026](https://itch.io/s/196032/kaykit-sale-2026); [Resource Bits](https://kaylousberg.itch.io/resource-bits/purchase)
  - The CC0 status of KayKit packs is stated only in a community post in these results, not on a retrieved licence page — check each pack's page. — [itch.io community post](https://itch.io/post/5962285)
- **OpenGameArt** — https://opengameart.org
  - "Lowpoly pirate props" (cave, barrels, crates) is listed CC0; there is a "CC0 assets 3D low poly" collection. Licences are per item, so check each. — [Lowpoly pirate props](https://opengameart.org/content/lowpoly-pirate-props); [CC0 assets 3D low poly](https://opengameart.org/content/cc0-assets-3d-low-poly)
- **Synty Studios (paid)** — https://syntystore.com
  - FAQ: Synty assets can be used in a commercial game. Its Roblox example says a buyer may make their own Roblox game, but assets may not be shared with other users for projects outside the buyer's product; the FAQ also prohibits creating content for "Metaverse-related projects and products". Licences: One Time Purchase Licence and Standard Subscription (All Access Pass) Licence; the EULAs themselves do not name Roblox. — [Synty FAQ](https://syntystore.com/community/faq); [Synty licences overview](https://syntystore.com/pages/licences-overview); [One Time Purchase Licence](https://syntystore.com/pages/one-time-purchase-licence)
- **Unity Asset Store**
  - Unity's support article says Asset Store assets can be used with other engines as long as the buyer complies with the Asset Store EULA (Section 2, End-User's Rights and Obligations). — [Unity Support](https://support.unity.com/hc/en-us/articles/34387186019988-Can-I-use-assets-from-the-Asset-Store-with-other-engines)
  - Publishers must use the standard EULA unless Unity has approved a non-standard licence; listings marked "Restricted Asset" or showing a non-standard EULA carry different terms. — [Asset Store EULA FAQ](https://assetstore.unity.com/browse/eula-faq); [Asset Store Terms of Service and EULA](https://unity.com/legal/as-terms)
- **Fab (Epic)**
  - Epic's licence summary page says the summary is not legally binding and the full Fab EULA governs. — [Licenses and pricing in Fab](https://dev.epicgames.com/documentation/en-us/fab/licenses-and-pricing-in-fab)
  - (opinion, forum reply, not an official Epic statement) Assets under the Fab Standard and Professional licences can be used in any engine; this excludes listings under a legacy marketplace licence or a "Reference Only" licence. — [Unreal forum: use outside Unreal Engine](https://forums.unrealengine.com/t/ability-to-use-purchased-items-outside-of-unreal-engine/2370367)
  - A forum thread asks specifically whether Megascans from Fab may be used in Roblox games; the answer was not retrieved. — [Unreal forum: Megascans on Roblox](https://forums.unrealengine.com/t/using-megascans-on-roblox/2114881)
- **Sketchfab**
  - During the Sketchfab-to-Fab migration, public models under CC BY or Sketchfab's Standard licence could be migrated; CC BY-SA and CC BY-NC were not migrated because Fab has no equivalent. Sketchfab said free models stay downloadable until licensing is switched off there, with notice given first; removal of free licensing was announced for 2025. The actual 2026 state was not confirmed. — [Sketchfab blog: Fab publishing portal](https://sketchfab.com/blogs/community/fab-publishing-portal-open-for-sketchfab-migration); [Epic docs: migrating assets to Fab](https://dev.epicgames.com/documentation/fab/migrating-assets-to-fab); [80.lv](https://80.lv/articles/historians-are-concerned-about-epic-games-sketchfab-to-fab-migration)

### Inferences
- Asset-by-asset coverage for "Bury a Treasure" from free CC0 packs: palms, rocks, docks, ship/shipwreck, cannons, barrels, crates, towers and pirate characters from Kenney Pirate Kit + Quaternius Pirate Kit; trees/rocks/foliage variety from KayKit Forest Nature (licence to confirm); a basic chest and treasure props from Quaternius's pirate pack. What these packs do not cover: 30–60 distinct chest/treasure collectibles with rarity tiers, and 10–20 cute digger pets — those need generation, modification of a base mesh, or commission.
- CC BY assets (Sketchfab, Poly Pizza, free-tier Meshy) are legally usable commercially but need a credits screen in the game; CC BY-NC and "Editorial" assets are not usable in a monetised game.
- Mixing Kenney and Quaternius is visually workable because both are flat-colour low-poly, but proportions and palette differ; a re-colour pass to one shared palette (section 12) hides the seam.
- Synty's "metaverse" exclusion and its Roblox example pull in different directions; a written confirmation from Synty support before buying is cheap insurance.

### Gaps
- Poly Pizza (https://poly.pizza) licence terms were not retrieved. UNVERIFIED LEAD: it is a search site for low-poly models where each model page states CC0 or CC BY and the required credit line.
- The Fab EULA text itself and the Megascans-in-Roblox answer were not read; treat "Fab Standard licence works in any engine" as an unconfirmed forum opinion.
- Whether Sketchfab free downloads still work in December 2026 is unknown.
- itch.io pirate/island packs beyond KayKit were not searched; licences on itch.io are set per creator and must be read per pack.
- The exact file count and contents of Kenney Pirate Kit (60 vs 70) need a look at the download.

---

## 5. Roblox technical limits and best practice for imported assets (late 2026)

### Takeaway
Hard limits: 20,000 triangles per mesh (auto-decimated on import above that), up to 4 bone influences per vertex, MeshPart size up to 2,048 studs per axis, and textures documented up to 4096×4096 for SurfaceAppearance (with a conflicting 1024×1024 line still on the same docs page). Roblox's performance guidance for a baseline device is under 1,000 draw calls and under 1,000,000 triangles on screen, with draw calls and memory mattering more than raw triangle count on mobile.

### Cited Findings
- Individual meshes cannot exceed 20,000 triangles; Studio auto-decimates imports above the limit. — [General specifications](https://create.roblox.com/docs/art/modeling/specifications); [Onboarding for artists](https://create.roblox.com/docs/onboarding/artists)
- Older community figures (21k via the 3D Importer, 10k via Asset Manager) predate current docs. — [DevForum: current mesh triangle limit](https://devforum.roblox.com/t/whats-roblox-current-mesh-triangle-limit/2414597)
- Each dimension of a MeshPart can be at most 2,048 studs; the custom-characters guide says total mesh size should not exceed 2,000 units on any axis. — [Onboarding for artists](https://create.roblox.com/docs/onboarding/artists); [Custom characters](https://create.roblox.com/docs/resources/beyond-the-dark/custom-characters)
- Skinning: a vertex cannot be influenced by more than 4 bones/joints; do not apply influences to the root bone; all bones must be frozen with scale 1,1,1 and rotation 0,0,0; meshes should be watertight and in quads where possible. — [General specifications](https://create.roblox.com/docs/art/modeling/specifications)
- Avatar-specific budgets (not needed for pets/props, but relevant if NPCs are made as R15 avatars): character body total 10,742 triangles; rigid and layered accessories 4,000 triangles each; standard R15 has 15 required joints with up to 37 additional joints in the advanced rig. — [Character body specifications](https://create.roblox.com/docs/avatar/character-bodies/specifications); [Rigid accessory specifications](https://create.roblox.com/docs/avatar/rigid-accessories/specifications)
- Textures: the docs state support for up to 4096×4096 (4K) textures, streamed at lower quality first and raised according to device resources; the same page's UV section still says "up to 1024×1024 pixel spaces for texture maps". A DevForum announcement confirms SurfaceAppearance Color/Normal/Metalness/Roughness maps can use 4K, served only when device and object justify it. — [Texture specifications](https://create.roblox.com/docs/art/modeling/texture-specifications); [4k Texture Rendering announcement](https://devforum.roblox.com/t/4k-texture-rendering/4316229)
- PBR map formats: albedo RGB 24-bit; normal RGB 24-bit, OpenGL tangent-space; roughness, metalness and emissive mask 8-bit single-channel grayscale. — [Texture specifications](https://create.roblox.com/docs/art/modeling/texture-specifications)
- Avatar items can use up to 2048×2048 textures. — [Higher Texture Resolutions announcement](https://devforum.roblox.com/t/higher-texture-resolutions-for-platform-avatars-layered-clothing-and-rigid-accessories/4358444)
- Studio's Importer accepts `.fbx`, `.obj` and `.gltf` (`.glb` is listed alongside); `.fbx` and `.gltf` support multiple mesh objects and hierarchies, basic and PBR textures, rigs, animation data and vertex colours; OBJ is not listed for rigs or animation. — [Importer docs](https://create.roblox.com/docs/studio/importer)
- The 3D Import Queue (full release) lets several `.obj`/`.fbx`/`.gltf` files be selected and imported in one batch. — [3D Import Queue](https://devforum.roblox.com/t/full-release-3d-import-queue/3784554)
- The Open Cloud Create Asset API (scripted uploads, a separate path from Studio) allows up to 20 MB per asset. — [Usage guide for assets](https://create.roblox.com/docs/cloud/guides/usage-assets)
- Performance budget: stay below 1,000 draw calls and 1,000,000 triangles for the game to run well on the baseline device; triangle count is "not as important as the number of draw calls"; low-end and mobile devices have severe memory limits and crash with out-of-memory errors. — [Design for performance](https://create.roblox.com/docs/performance-optimization/design); [Improve performance](https://create.roblox.com/docs/performance-optimization/improve)
- The engine batches identical meshes, and applies frustum and occlusion culling by default; most players use automatic graphics quality (10 levels), which Roblox tunes continually, so exact per-level numbers should not be designed around. — [Improve performance](https://create.roblox.com/docs/performance-optimization/improve)
- Tools: Scene Analysis shows a triangle and draw-call composition of the viewport (not identical to what players see on their devices); SLIM combines parts of heavy models/avatars into fewer draw calls with generated levels of detail. — [Scene Analysis](https://create.roblox.com/docs/performance-optimization/scene-analysis); [SLIM](https://create.roblox.com/docs/workspace/streaming/slim)
- Animation ownership/permissions (developer reports plus one staff quote reported in the threads): animations frequently fail to load ("Failed to load animation with sanitized ID", "User is not authorized to access Asset") when the animation is not owned by the same user or group that owns the experience; a staff reply described this as a limitation of the animation permission model — in Studio you get permission only if the animation is published under a group you belong to. Common fix: re-upload the animation with the experience-owning group selected as creator. Several reports say animations work in the published game even when Studio fails. — [Failed To Load Animation: Asset Access Beta](https://devforum.roblox.com/t/failed-to-load-animation-asset-access-beta/3838581); [Unable to access animations within studio](https://devforum.roblox.com/t/unable-to-access-animations-within-studio/3621823); [Animation failing to load on published group game](https://devforum.roblox.com/t/animation-failing-to-load-on-published-group-game-despite-me-being-the-creator-of-both/3297625)
- (user report, 2026-era) Some users could not access group-owned assets inside an experience owned by the same group, intermittently. — [InsertService LoadAsset "not authorized"](https://devforum.roblox.com/t/insertserviceloadasset-returning-false-user-is-not-authorized-to-access-asset-rejects/4743904)

### Inferences
- Decide the owner before uploading anything: create one Roblox group, publish the experience under it, and upload every animation, mesh, image and sound with that group as creator. Animations uploaded to a personal account will not play in a group-owned game.
- Reasonable self-imposed budgets for this game (derived from the 1,000-draw-call / 1M-triangle guidance, not a Roblox rule): props 200–1,500 triangles, pets 500–2,500, chests 300–1,500, hero pieces such as the shipwreck 5,000–15,000 split into several meshes; one shared palette texture (256–512 px) for most props so many meshes share a material and batch.
- Reusing the same MeshId many times (palms, rocks, one chest mesh for several rarities with different colours) is cheap because identical meshes batch; 60 unique chest meshes with 60 unique 1024 px textures is the expensive way to do rarity.
- 4K textures are available but pointless for a stylised mobile-first simulator; 256–1024 px is enough and protects memory on phones.

### Gaps
- `RenderFidelity` and `CollisionFidelity` documentation was not retrieved. UNVERIFIED LEAD: RenderFidelity has Automatic/Performance/Precise (Automatic gives distance-based LOD); CollisionFidelity has Box/Hull/Default/PreciseConvexDecomposition, and Box or Hull is recommended for small props and non-collidable decoration should have CanCollide/CanTouch/CanQuery off.
- No documented hard limit on bone count per skinned mesh was found in the summaries (only "4 influences per vertex" and avatar joint counts).
- Studio Importer file-size limit not found.
- Texture limit conflict (4096 vs 1024) on the docs page is unresolved; the 4K DevForum announcement suggests 1024 is a stale line.
- Roblox's memory-budget numbers for mobile (MB) were not found; only qualitative guidance.
- 2025–2026 asset-privacy/permission rules for meshes and images (which experiences may load an asset) were not researched.

---

## 6. Animations: tools, Mixamo, pets

### Takeaway
Mixamo animations are free and usable royalty-free in a commercial game without credit, provided the raw files are not redistributed as an asset pack; Roblox's Animation Clip Editor beta now imports FBX and glTF clips, which is the path for Blender/Mixamo/Cascadeur animations. Moon Animator 2 is a paid plugin, reported at $29.99 by secondary sources (unconfirmed). Both free pirate kits ship with animated characters.

### Cited Findings
- Mixamo (Adobe): characters and animations can be used royalty-free for personal, commercial and non-profit projects, including video games; excluded are "blueprints, templates, or asset packages for video game engines which redistribute character or animation raw files as the product". Credit is not required. Sources are Adobe community FAQ posts by an Adobe employee, not the legal terms themselves. — [Mixamo FAQ: licensing, royalties, ownership, EULA and TOS](https://community.adobe.com/t5/mixamo-discussions/mixamo-faq-licensing-royalties-ownership-eula-and-tos/td-p/13234775); [Adobe community: characters and animation for commercial use](https://community.adobe.com/t5/mixamo-discussions/characters-and-animation-for-commercial-use/td-p/14782095)
- Selling in-game skins built from Mixamo stock characters is a grey area; a forum question asking Adobe to confirm in writing had no answer in the results. — [Adobe community question](https://community.adobe.com/questions-696/can-a-mixamo-stock-character-be-sold-as-a-paid-in-app-cosmetic-skin-1644334)
- Animation Clip Editor (Studio Beta): imports FBX and glTF animation from the Animation Editor; clips are saved locally and must then be uploaded. — [DevForum beta announcement](https://devforum.roblox.com/t/studio-beta-animation-clip-editor-improved-importing-and-gltf-support/4260501)
- Studio's Importer reads animation data from `.fbx` and `.gltf`. — [Importer docs](https://create.roblox.com/docs/studio/importer)
- Blender export for rigs: disable "Add Leaf Bones"; disable "Bake Animation" unless the asset contains keyframed animation. — [Export settings](https://create.roblox.com/docs/art/modeling/export-requirements)
- Moon Animator 2: secondary (SEO-style) articles give the Creator Store price as $29.99 one-time; older DevForum posts quote Robux-era prices of roughly 1,000–1,700 Robux; an undated itch.io post mentions a refund and a price "restored to 9.99 USD" without clearly naming the product. Official listing not seen. Articles also warn about free look-alike uploads with similar names (a malware risk). — [TheToolsTrunk](https://thetoolstrunk.com/how-much-is-moon-animator/); [DevForum: Is Moon Animator worth it?](https://devforum.roblox.com/t/is-moon-animator-worth-it/2477738)
- A third-party guide covers exporting from Cascadeur to Roblox Studio as FBX through the Animation Clip Editor with an R15 rig. — [Nilo: Cascadeur to Roblox Studio](https://www.nilo.io/articles/export-animation-cascadeur-roblox-studio)
- Rokoko Studio Preview has an experimental Text-to-Motion feature (outside Roblox). — [Rokoko support](https://support.rokoko.com/hc/en-us/articles/40245637949329-Text-to-Motion-in-Rokoko-Studio-Preview)
- Free animated content: Kenney Pirate Kit lists "Animation" as a feature; Quaternius Pirate Kit has 70+ animated characters and environment models; Quaternius also publishes a "Universal Animation Library". — [Kenney Pirate Kit](https://www.kenney.nl/assets/pirate-kit); [Quaternius Pirate Kit on Sketchfab](https://sketchfab.com/3d-models/pirate-kit-70-models-52af2bc5ac5846ff84a0d671b897c0a2); [OpenGameArt Quaternius collection](https://opengameart.org/content/all-cc0-uploader-quaternius)
- Animation ownership: animations must be uploaded under the user or group that owns the experience or they fail to load (see section 5). — [DevForum](https://devforum.roblox.com/t/animation-failing-to-load-on-published-group-game-despite-me-being-the-creator-of-both/3297625)

### Inferences
- Cheapest route for the 10–20 digger pets, in line with how simulator pets usually behave: no skeleton at all. Keep each pet as one or two MeshParts and animate in code — a sine-wave bob while following the player, a squash-and-stretch tween plus a tilt for "dig", and a small hop for "walk". This avoids rigging, animation uploads and the ownership problem entirely, and one script animates every pet. Reserve real skeletal animation for one or two hero pets if at all.
- For player dig/carry animations, the built-in Animation Editor with an R15 dummy is enough for 2–4 short loops; set animation priority to Action and upload under the game's group.
- Mixamo output needs retargeting to the R15 skeleton before it is useful on player avatars; that step is extra work for beginners, so hand-keying four short R15 clips may be faster than a Mixamo pipeline.
- NPC shopkeepers can be standard R15 rigs dressed with catalogue-style clothing or the animated pirate characters from the Kenney/Quaternius kits, playing a single idle loop.

### Gaps
- Not found: a current, verified price for Moon Animator 2; check the Creator Store listing by the original author before buying, and never install a free copy.
- Not researched: Blender-to-Roblox animation add-ons, Mixamo-to-R15 retarget tools, and free Roblox animation packs. UNVERIFIED LEAD: community Blender add-ons for Roblox rig import/animation export exist (search DevForum for "Blender rig exporter/animation importer").
- UNVERIFIED LEAD: Roblox's built-in "Animation Capture – Body" (video to R15 animation) — see section 2 gaps.
- No sourced benchmark for procedural pet animation cost or for how top simulators animate pets; the recommendation above is an inference.

---

## 7. VFX

### Takeaway
No sources were retrieved for this question because the search budget ran out; everything below is a pointer to verify, not a finding.

### Cited Findings
- BuiltByBit hosts paid Roblox resources (seen as a marketplace listing Roblox animation/model packs), so it is a live marketplace for Roblox assets in 2026; licence terms per listing were not read. — [BuiltByBit listing example](https://builtbybit.com/resources/r6-30-weapon-models-animations.83051/reviews)
- Roblox's Material Generator and Texture Generator can produce 2D textures from prompts (possible source for simple particle sprites and ground decals). — [AI on Roblox docs](https://create.roblox.com/docs/ai/accelerated-workflows)

### Inferences
- The effects this game needs (sand burst when digging, rarity glow/aura on chests, coin shower, explosion for traps) are all achievable with built-in ParticleEmitter, Beam, Trail, PointLight and Highlight instances plus a handful of small sprite textures; none needs a paid pack. A realistic plan is one evening per effect following a tutorial, with sprite textures drawn by hand, generated, or taken from a CC0 particle pack.

### Gaps
- Not researched: ParticleEmitter flipbook limits, recommended VFX plugins, free flipbook texture packs, paid VFX packs (Creator Store, BuiltByBit, ClearlyDev, itch.io) and their licences.
- UNVERIFIED LEAD: ParticleEmitter supports flipbook sprite sheets (2×2, 4×4, 8×8 grids, texture up to 1024×1024); Kenney publishes a CC0 "Particle Pack" of sprite textures (https://kenney.nl/assets/particle-pack); Roblox docs have official tutorials for particle effects such as explosions and volcano/fire (https://create.roblox.com/docs/effects/particle-emitters).
- UNVERIFIED LEAD: ClearlyDev (https://clearlydev.com) and BuiltByBit sell Roblox VFX and UI packs; each listing has its own licence and resale rules; quality and leak/reupload risk vary.

---

## 8. Audio: Roblox licensed library, upload rules, external SFX, AI generators

### Takeaway
Music is effectively solved for free inside Roblox: licensed catalogues (APM, Monstercat, DistroKid's 180,000 tracks, and since July 2026 Too Lost) are in the Creator Store at no cost for use on Roblox only, with a cap of 250 distinct tracks per experience. Own uploads are free within a monthly quota (100 per 30 days unverified, 2,000 ID-verified). AI music is the riskiest option: free tiers are non-commercial and Suno still faces unresolved litigation.

### Cited Findings
- Upload quota: ID-verified accounts can import 2,000 free audio assets per 30 days; unverified accounts 100 per 30 days; the old daily limit was replaced with the monthly one. Earlier announcements quoted much lower numbers (10 and 100 per month) and are superseded. — [Audio assets docs](https://create.roblox.com/docs/audio/assets); [Public Sound Effects Upload announcement](https://devforum.roblox.com/t/public-sound-effects-upload-are-now-available-for-creators/2980704)
- Publishing music requires the uploader to be ID-verified and to have acknowledged the Roblox Audio Terms of Use. — [Audio assets docs](https://create.roblox.com/docs/audio/assets)
- APM Music: Roblox's licence gives access to hundreds of thousands of tracks for use in games; licensed music can only be used on the Roblox platform and may not be downloaded. — [Upcoming Music Changes and Copyright Related Action](https://devforum.roblox.com/t/upcoming-music-changes-and-copyright-related-action/130570)
- Monstercat: catalogue arrangement since July 2020, tracks offered free in the audio library. — [Roblox + Monstercat](https://devforum.roblox.com/t/roblox-monstercat-3/688452)
- DistroKid: since September 2024 about 180,000 DistroKid tracks were added to the Creator Store; to use one you must acquire the asset from the Creator Store into your inventory. — [Amplify Your Experiences with New Music](https://devforum.roblox.com/t/amplify-your-experiences-with-new-music/3164792); [DistroKid × Roblox](https://distrokid.com/id/roblox/)
- Too Lost: independent catalogue added July 2026, searchable in the Creator Store Audio tab and Studio Toolbox, free to developers; artists get no per-play royalty for in-game plays. — [TechTimes, 28 Jul 2026](https://www.techtimes.com/articles/321852/20260728/roblox-adds-independent-music-catalog-creator-store-exposure-model-leaves-pay-gap-open.htm); [Music Business Worldwide](https://www.musicbusinessworldwide.com/too-lost-partners-with-roblox-to-bring-catalog-of-independent-music-to-games-and-virtual-spaces/)
- Other partners named: Symphonic ("hundreds of thousands" of songs) and Clippsly; Roblox runs a Music Top 100 chart from partner distributors. — [Music Business Worldwide: Symphonic](https://musicbusinessworldwide.com/symphonic-inks-deal-to-bring-hundreds-of-thousands-of-songs-to-roblox-with-artists-paid-royalties-for-all-plays); [Music Top 100 Chart beta](https://devforum.roblox.com/t/beta-introducing-the-music-top-100-chart-on-roblox/3301659)
- Restrictions on licensed music: no in-experience streaming service or music library; at most 250 distinct tracks at one time in a single experience; all Creator Store music is for use on Roblox only. — [Amplify Your Experiences with New Music](https://devforum.roblox.com/t/amplify-your-experiences-with-new-music/3164792)
- Sonniss GDC 2026 Game Audio Bundle: free download of 347+ WAV files (7.47 GB), royalty-free; a licensing guide says the free GDC bundles carry the same royalty-free commercial licence as paid content; older bundles (2020, 2023) required no attribution; the 2026 licence text itself was not read. — [Rekkerd](https://rekkerd.org/sonniss-releases-gdc-2026-game-audio-bundle/); [Bedroom Producers Blog, 16 Mar 2026](https://bedroomproducersblog.com/2026/03/16/sonniss-gdc-2026-bundle/); [LicenseOrg: Sonniss](https://licenseorg.com/guide/music-audio/sonniss)
- A long-standing DevForum thread shares Sonniss packs for Roblox use, i.e. developers already use these bundles on the platform. — [Pack of royalty-free sound effects from Sonniss](https://devforum.roblox.com/t/pack-of-royalty-free-sound-effects-from-sonniss/129432)
- Suno: free-tier songs are non-commercial; Pro/Premier grant commercial use; upgrading later does not license songs made on the free plan. Sources disagree on whether the user owns the output or holds a perpetual commercial licence (terms revised after the November 2025 Warner settlement; a Terms of Service version effective 3 September 2026 is cited). UMG and Sony litigation was still active in April 2026 and Round Hill Music sued on 17 August 2026. — [LicenseOrg: AI music licensing 2026](https://licenseorg.com/blog/ai-music-licensing-suno-elevenlabs); [Jack Righteous: AI music commercial rights report 2026](https://jackrighteous.com/en-gb/blogs/ai-creator-tools/ai-music-commercial-rights-report-2026); [Opus: AI music news April 2026](https://www.opus.pro/blog/ai-music-news-april-2026)
- Udio: terms last revised 12 November 2025 are described as the most restrictive — tracks cannot be distributed/released outside the platform. — [LicenseOrg: AI music licensing 2026](https://licenseorg.com/blog/ai-music-licensing-suno-elevenlabs)
- ElevenLabs (music terms): rights depend on plan; the free plan requires credit; self-serve commercial use is reported from $6/month with exclusions that some sources list as film/TV and "Studio Games"; these are music terms, not sound-effect terms. — [ElevenLabs Music Terms](https://elevenlabs.io/music-terms); [LicenseOrg: AI commercial use guide 2026](https://licenseorg.com/blog/ai-commercial-use-guide-2026)

### Inferences
- Lowest-risk audio plan: background music from the in-store licensed catalogue (zero cost, already cleared for Roblox); SFX from the Creator Store's free sound-effect library first, then Sonniss GDC bundles for anything missing (shovel digs, sand, chest creaks, coins), uploaded under the game's group.
- AI-generated music carries two separate risks: licence (paid tier required) and Roblox audio moderation/copyright disputes; given free licensed music exists in the store, AI music is unnecessary for launch.
- A dozen SFX uploads fit easily inside even the unverified quota of 100 per 30 days; ID verification of the group owner is still worth doing because music publishing and public SFX distribution require it.

### Gaps
- Not retrieved: allowed audio formats, maximum length and file size, and the audio privacy/permission rules (which experiences can play an uploaded sound). UNVERIFIED LEAD: since the 2022 audio privacy change, uploaded audio is private by default and must be granted to each experience (automatic when uploaded by the experience's owner/group); formats are MP3/OGG/WAV/FLAC with a length cap of several minutes — check the [Audio assets docs](https://create.roblox.com/docs/audio/assets).
- Not researched (budget exhausted): Freesound, Pixabay, ZapSplat, Kenney audio licences. UNVERIFIED LEADS: Kenney audio packs are CC0; Freesound licences are per sound (CC0, CC BY, or CC BY-NC — only the first two are usable commercially, CC BY needs credit); Pixabay's Content License allows commercial use without attribution but forbids standalone redistribution; ZapSplat's free tier requires attribution and a paid tier removes it.
- ElevenLabs Sound Effects licence terms specifically were not found.
- Whether "Studio Games" in the ElevenLabs exclusion would cover a small indie Roblox game is unclear from the sources.

---

## 9. UI: kits, Figma-to-Roblox, icons, fonts, style conventions

### Takeaway
No sources were retrieved for this question because the search budget ran out. The only sourced data points are commission prices for UI work.

### Cited Findings
- Commission price points (one studio's 2026 rate card): UI icons $10–$20+ each; UI/UX graphics $150–$600. — [Toybox Entertainment rate card](https://devforum.roblox.com/t/%F0%9F%9F%A2open-toybox-entertainment-full-service-creative-studio-usd-robux/4636512)
- Kenney's Pirate Kit is CC0 with optional credit; whether the same holds for Kenney's UI and icon packs was not checked in this session (see Gaps). — [OpenGameArt: Kenney Pirate Kit](https://opengameart.org/content/pirate-kit)

### Inferences
- With no UI artist on the team, the cheapest workable route is: design frames in Figma using a free CC0 UI kit as the base, export 9-slice panel/button images, upload under the game's group, and build with ImageLabel/ImageButton plus UICorner, UIStroke and UIGradient so most of the look is native and resolution-independent.
- Item icons for the inventory, index book and shop (30–60 chests, 10–20 pets) can be rendered from the 3D models themselves with ViewportFrames at runtime, which removes the need to draw or commission dozens of 2D icons and keeps icons in sync with models.

### Gaps
- Not researched: free and paid Roblox UI kits, Figma-to-Roblox plugins, icon packs and their licences, fonts available in Roblox, UI conventions in current simulator hits.
- UNVERIFIED LEADS (check each licence page): Kenney "UI Pack" and "Game Icons" are CC0 (https://kenney.nl/assets); game-icons.net icons are CC BY 3.0 and require attribution (https://game-icons.net); Lucide icons are ISC-licensed, free for commercial use without attribution (https://lucide.dev); Roblox offers a font catalogue in the Creator Store (many are Google Fonts families under the Open Font License) usable through `Font`/`FontFace`; Figma-to-Roblox importer plugins exist on the Creator Store, some paid.
- UNVERIFIED LEAD (convention, not sourced): current simulator hits use thick rounded panels with a dark outline, bold rounded display fonts with a stroke, saturated rarity colours (grey/green/blue/purple/gold/rainbow), large bottom or side HUD buttons sized for thumbs, and a currency bar at the top or side.

---

## 10. Icons and thumbnails

### Takeaway
Roblox asks for a square icon built on a 512×512 template (it is shown as small as 150×150) and 16:9 thumbnails at 1920×1080; all images pass moderation before going live. Commissioned GFX ranges from about $5–$10 (cheap) to $40–$100 for an icon and $100–$350 for a "high-CTR" thumbnail at a studio, or roughly 800–1,000 Robux per icon and 1,000–7,000 Robux per thumbnail from individual artists.

### Cited Findings
- Icons: use a 512×512 template so the icon displays in high resolution at the right aspect ratio; icons scale down to sizes like 150×150 in parts of the site and app; all icons must pass moderation; icons with ambiguous graphics "may lead to unnecessary confusion". — [Experience icons docs](https://create.roblox.com/docs/production/promotion/game-icons)
- Thumbnails: 16:9, ideally 1920×1080; one docs page gives "images under 3MB and 1920x1080 pixels". — [Thumbnails docs](https://create.roblox.com/docs/production/promotion/thumbnails)
- (third-party summary, not official text) Roblox's thumbnail policy requires imagery to represent the actual experience rather than advertise unavailable content. — [Moda: Roblox thumbnail sizes](https://moda.app/resources/sizes/roblox-thumbnail)
- Price points, studio rate card (2026, USD): "high-CTR" thumbnails $100–$350; "high-CTR" game icons $40–$100. — [Toybox Entertainment](https://devforum.roblox.com/t/%F0%9F%9F%A2open-toybox-entertainment-full-service-creative-studio-usd-robux/4636512)
- Price points, individual artists (DevForum portfolio/price threads; several are years old): thumbnail $10 and icon $5 at the cheap end; 5,000–7,000 Robux for a thumbnail and 800–1,000 Robux for an icon with tax covered; a two-character thumbnail with environment for 999 Robux plus 75 Robux per extra character. — [How much would you pay for GFXs?](https://devforum.roblox.com/t/how-much-would-you-pay-for-gfxs/2006228); [DevVinci portfolio](https://devforum.roblox.com/t/open-devvinci-ugc-creatorgraphic-designer/3111694); [GFX artist portfolio](https://devforum.roblox.com/t/open-sheliil-gfx-artist-portfolio-for-hire/1164058)

### Inferences
- The icon is the single highest-leverage art asset (it drives click-through on the home page), so it is the most defensible place to spend commission money; props and terrain are the least defensible.
- A do-it-yourself icon is feasible: pose an avatar with a shovel and an open glowing chest in Blender or in Studio, render or screenshot at high resolution, then add outline, glow and a short title in an image editor. Test readability at 150×150.
- Showing rarities, pets or mechanics in the icon/thumbnail that are not in the game invites moderation and player backlash; keep imagery to what exists.

### Gaps
- Not retrieved: number of thumbnails allowed, video-thumbnail rules and cost, the official wording on misleading imagery, and Roblox's rules on AI-generated promotional images. Primary pages: [Thumbnails docs](https://create.roblox.com/docs/production/promotion/thumbnails), [Experience icons docs](https://create.roblox.com/docs/production/promotion/game-icons).
- No source found on how specific top simulators produce their icons (Blender renders vs commissioned GFX vs AI); the widespread use of commissioned Blender GFX is an unverified community commonplace.
- The price quotes above are attributed to DevForum portfolio threads collectively; which thread holds which quote was not confirmed, and several threads predate 2026.

---

## 11. Hiring and commissions

### Takeaway
No evidence was found that Talent Hub has been shut down; its DevForum tag had activity as late as July 2026. Sourced 2026 price points are thin: a studio rate card puts simple low-poly models at $5–$30+ each, UI/UX at $150–$600, icons $40–$100 and thumbnails $100–$350; older individual-artist quotes for simple pets were 100–500 Robux each.

### Cited Findings
- Talent Hub (https://create.roblox.com/talent) was announced at RDC 2020, opened in beta in 2021 and replaced the DevForum #collaboration category, which was locked. No source found reporting its closure; the DevForum "talent-hub" tag lists threads active in July 2026. — [Introducing Talent Hub Open Beta](https://devforum.roblox.com/t/introducing-talent-hub-open-beta-new-platform-to-find-post-work/1396502); [DevForum tag: talent-hub](https://devforum.roblox.com/tag/talent-hub)
- (opinion) A developer critique says Talent Hub is hard for new developers and that without ID verification you only see ID-verified developers. — [Talent Hub critique](https://pierceisgone.github.io/talenthubrant)
- Studio rate card, 2026 (Toybox Entertainment, accepts USD and Robux): low-complexity modelling $5–$30+ per asset, rising if rigging or advanced textures are needed; UI icons $10–$20+; UI/UX graphics $150–$600; game icons $40–$100; thumbnails $100–$350. — [Toybox Entertainment](https://devforum.roblox.com/t/%F0%9F%9F%A2open-toybox-entertainment-full-service-creative-studio-usd-robux/4636512)
- (old data) An older modeller listing priced simple pets at 100–300 Robux each and harder pets at 300–500 Robux, with the client covering marketplace tax. — [Modeler for hire: cartoony and low-poly](https://devforum.roblox.com/t/open-modeler-for-hire-cartoony-and-low-poly-styles-supported/298333)
- One UGC modeller treats a 10-model low-poly pack as their minimum-price baseline. — [DevVinci portfolio](https://devforum.roblox.com/t/open-devvinci-ugc-creatorgraphic-designer/3111694)
- Fiverr was not searched; no data.

### Inferences
- Order-of-magnitude budget if everything art-related the team cannot do were commissioned at the sourced studio rates: 15 pets at $10–$30 = $150–$450; 40 chest/treasure models at $5–$20 = $200–$800 (far less if rarity is done by recolouring 6–8 base meshes); icon + 3 thumbnails = $150–$600 at studio rates or $20–$60 from budget artists. Props and map from CC0 packs = $0.
- Robux payments lose value to marketplace tax and require the artist to convert via DevEx; many freelancers therefore quote "tax covered" (client pays the extra) or prefer USD. Agree which before work starts.
- Standard scam-avoidance practice for commissions (general freelance practice, not from a retrieved source): check portfolio authenticity with reverse image search and an in-Studio screen-share, pay in milestones (for example 50% after a watermarked preview, 50% on delivery), get source files (.blend/.fbx/.psd) and a written line that rights transfer to the team, and never give Team Create edit access or group roles with spend/payout permission to a contractor.

### Gaps
- Not researched (budget exhausted): HiddenDevs, RoDevs and other Discord communities, their rules and middleman practice; Fiverr prices; DevForum's current recruitment rules; typical 2026 prices for a rigged character, a single animation, a map, and a 10-prop set.
- UNVERIFIED LEAD: HiddenDevs (https://hiddendevs.com) is the largest Roblox developer hiring Discord with skill-role applications and a marketplace channel with posted payment rules; DevForum has no general hiring category since 2021 except posts allowed in Talent Hub.
- Talent Hub's exact status and feature set in December 2026 should be confirmed on its own page.
- Payment channels usable between Russia-based clients and foreign freelancers (PayPal is unavailable in Russia; Robux group payouts are the common workaround) were not researched; this is an unverified practical note.

---

## 12. Blender-to-Roblox pipeline

### Takeaway
Roblox's documented Blender export recipe is FBX with "FBX Unit Scale" and transform scale 0.01, leaf bones off, and animation baking off unless needed; at 0.01 scale one Blender unit equals one stud. Roblox's own Blender plugin ("Upload to Roblox") applies the 0.01 scale automatically and uploads straight from Blender.

### Cited Findings
- Official export settings from Blender: set Transform > Apply Scalings to "FBX Unit Scale"; Transform Scale 0.01; for armatures disable "Add Leaf Bones"; disable "Bake Animation" unless the asset has keyframed animation. — [Export settings](https://create.roblox.com/docs/art/modeling/export-requirements); [Export from Blender (rigid accessories)](https://create.roblox.com/docs/art/accessories/creating-rigid/exporting)
- Roblox's Blender plugin does not read Blender's FBX export settings; by default it auto-scales content to 0.01 before upload, changeable under Preferences > Add-ons > Import-Export: Upload to Roblox > Export Scale (2023-era forum post; check the current plugin version). — [Roblox integration for Blender (DevForum)](https://devforum.roblox.com/t/reference-roblox-integration-for-blender/2546753)
- With 0.01 export scale, one unit of Blender's grid equals one stud in Roblox. — [DevForum: MeshParts larger than original size](https://devforum.roblox.com/t/how-do-i-fix-meshparts-being-larger-than-the-original-size/1671662)
- A free community Blender add-on, "RBX Toolbox", is published on DevForum (features not read). — [RBX Toolbox (Free Blender Addon)](https://devforum.roblox.com/t/rbx-toolbox-free-blender-addon/2170259)
- Studio's Importer accepts `.fbx`, `.obj`, `.gltf`; `.fbx` and `.gltf` carry multiple meshes, hierarchies, PBR textures, rigs, animation and vertex colours. — [Importer docs](https://create.roblox.com/docs/studio/importer)
- Bones must have scale 1,1,1 and rotation 0,0,0 (apply transforms before export); meshes in quads where possible. — [General specifications](https://create.roblox.com/docs/art/modeling/specifications)
- Roblox staff published a Substance Painter PBR guide for SurfaceAppearance texturing. — [Substance Painter – overview, setup and general PBR creation](https://devforum.roblox.com/t/substance-painter-overview-setup-and-general-pbr-creation/2884177)
- A community optimisation guide for Roblox environments exists on DevForum (content not read). — [Optimization For Roblox Environments](https://devforum.roblox.com/t/optimization-for-roblox-environments/3844846)

### Inferences
- Recommended beginner conventions (standard low-poly practice, not quoted from a retrieved page): model at real stud scale with 1 Blender unit = 1 stud and export at 0.01; apply all transforms (Ctrl+A) before export; put the origin at the base centre of props and at the handle/grip of tools (shovel, metal detector) so they attach cleanly to the hand; name objects meaningfully because object names become MeshPart names; keep each asset as one mesh unless parts must move (chest lid as a separate mesh).
- Colour palette trick for low-poly: use a single small palette texture (for example 256×256 or even 64×64 of flat colour swatches), unwrap every face to a point inside the right swatch, and share that one texture across all props, chests and pets. Benefits: one texture in memory, consistent style across packs from different authors, and rarity variants made by shifting UVs or swapping the palette image. Vertex colours also import via FBX/glTF, but a palette texture is easier to re-colour later.
- For rarity variants of chests: 6–8 base meshes × colour/palette swaps × optional aura VFX (section 7) yields 30–60 collectibles without modelling 60 meshes.

### Gaps
- Not researched: which Blender version is recommended in late 2026, the current state and download location of Roblox's official Blender plugin, and beginner tutorials (English and Russian YouTube channels). UNVERIFIED LEAD: Roblox's plugin is open source at https://github.com/Roblox/roblox-blender-plugin; widely recommended beginner Blender material includes Blender Guru's donut series and Grant Abbitt's low-poly tutorials (English); Russian-language Blender and Roblox Studio tutorial channels exist on YouTube and VK Video but none were verified here.
- Whether the "Upload to Roblox" plugin works with the newest Blender release was not checked.
- No sourced statement on vertex colours versus textures performance in Roblox.

---

## Cross-cutting: availability from Russia / CIS

### Takeaway
Roblox itself was blocked in Russia from 3 December 2025 and, per one dated report, restrictions were lifted on 10 June 2026; later status is not fully clear. Selling on the Creator Store requires a Stripe-supported country, which affects earning, not buying. Payment availability for third-party tools from Russia was not verified.

### Cited Findings
- Roskomnadzor blocked Roblox on 3 December 2025. — [PocketGamer.biz](https://www.pocketgamer.biz/russia-bans-roblox-over-harmful-content-claims); [Snob](https://snob.ru/news/roskomnadzor-zablokiroval-roblox/)
- In January 2026 Roblox reportedly began banning users from Russia who tried to bypass the block. — [Mel.fm](https://mel.fm/novosti/6845713-smi-roblox-banit-polzovateley-iz-rossii-kotoryye-pytayutsya-oboyti-blokirovki)
- On 9 June 2026 Russia's Digital Development Ministry sought to lift the ban, saying the platform agreed to meet government requirements; The Moscow Times reported on 10 June 2026 that restrictions were lifted. — [Meduza, 9 Jun 2026](https://meduza.io/en/news/2026/06/09/russia-s-digital-ministry-seeks-to-lift-roblox-ban-saying-the-platform-has-agreed-to-meet-government-requirements); [Interfax](https://interfax.com/newsroom/top-stories/118003/); [The Moscow Times, 10 Jun 2026](https://www.themoscowtimes.com/2026/06/10/russia-backs-down-on-roblox-ban-after-childrens-complaints-a92976/pdf)
- Creator Store sellers must reside in a country supported by Roblox's payments provider (Stripe). — [Creator Store docs](https://create.roblox.com/docs/production/creator-store)

### Inferences
- All recommended free sources (Kenney, Quaternius, OpenGameArt, Sonniss, in-store licensed music, Roblox's built-in AI tools) involve no payment, so they are the least exposed to payment restrictions for a Russia-based team.

### Gaps
- Current (December 2026) accessibility of Roblox, Studio and Creator Hub from Russia was not confirmed beyond the June 2026 reports; a 3DNews page surfaced with an August 2026 date but its content could not be read.
- Not verified for any vendor: acceptance of Russian-issued cards, regional IP blocks (Meshy, Tripo, Hyper3D, Sloyd, Suno, ElevenLabs, Adobe/Mixamo, Fab, Unity, Synty, itch.io). UNVERIFIED LEAD: Adobe (Mixamo login), Epic/Fab and Unity suspended sales or services in Russia in 2022; Visa/Mastercard cards issued in Russia do not work with foreign merchants, so a non-Russian card or intermediary is needed for any paid tool.
