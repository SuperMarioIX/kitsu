# Kitsu 12.1 · Forja Tigrului / Tiger Forgery

[Ghid pentru toate platformele / Controls and build instructions](Mobile/README.md)

| Platformă | Pachet | Prima pornire |
| --- | --- | --- |
| Windows 11 x64 | [Kitsu-Windows.zip](Kitsu-Windows.zip) | Versiune experimentală pentru DirectX 12. Extrage arhiva, instalează [uneltele Swift și C++](PC/README.md#first-launch) și rulează `Build and play.cmd` din folderul extras. După compilare, folosește `Play.cmd`. |
| macOS 13+ | [Kitsu-macOS.zip](Kitsu-macOS.zip) | Extrage arhiva și deschide `Kitsu.app` pe un Mac cu Metal. |
| Android 8+ ARM64 | [Kitsu-Android.apk](Kitsu-Android.apk) | Instalează pachetul de test pe telefon sau tabletă. |
| iPhone și iPad, iOS 16+ | [Kitsu-iOS.zip](Kitsu-iOS.zip) | Extrage proiectul pe Mac și deschide `Kitsu.xcodeproj` în Xcode. |

Pe GitHub, deschide pachetul ales și apasă **Download raw file**. Pachetul Windows conține sursele și resursele necesare pentru a genera `Kitsu.exe` pe PC. Prima compilare necesită internet.

**Pe telefon**, joacă în modul orizontal. Alege o salvare și apasă **Gacha**. Folosește joystickul din stânga, trage pe ecran pentru a întoarce camera și ține apăsat **Atac**. În afara satului, apasă **Sapă**, apoi ține **Minerit** lângă un filon. Din **Meniu** găsești harta, misiunile și salvările. Fiecare dispozitiv are propriile salvări.

Pe Mac, deschide **Kitsu.app** din arhiva extrasă. Jocul rulează local. Poți explora toate cele șase ținuturi în orice ordine. Obții câte un sigiliu pentru prima victorie asupra fiecărui boss.

La pornire, alege una dintre cele **trei salvări** cu tastele **1–3**, cu mouse-ul sau cu săgețile și Enter. Prima preia progresul vechi. Celelalte două pornesc cu câte 1.000 de bani, rasa Om și un toiag. Schimbă salvarea cu **L** în timpul explorării sau din pauză. În timpul duelului cu Asterion sau Nadir te poți retrage cu **I** înainte să schimbi profilul.

## Forja Tigrului / Tiger Forgery

[Tur video / Gameplay · 15 s](Imagini/TigerForgery.mp4) · [Târnăcoape / Pickaxes](Imagini/Pickaxes.png) · [Minerit / Mining](Imagini/Mining.png) · [Statuetă / Statue](Imagini/TigerPaw.png)

**RO** — În afara satului, apasă **B** pentru a scoate sau a pune deoparte târnăcopul. Începi cu cel de fier. Mergi lângă un filon, oprește-te și apasă clic stânga pentru o lovitură. Ține apăsat pentru lovituri repetate. Te poți mișca pentru a întrerupe lovitura. Daunele deja aplicate se păstrează în salvarea ta. Apasă **,** pentru inventar, apoi **Tab** pentru a schimba pagina.

Din punctul de pornire din Kitsu, mergi spre est la pavilionul cu acoperiș verde și emblemă aurie. Apasă **Enter** lângă fierar. Folosește **1–0**, săgețile sau mouse-ul pentru selecție. În pagina Inventar, **Enter** vinde o singură bucată, iar **A** vinde tot stocul materialului selectat, cu confirmare. Jadul valorează **2.000** de monede bucata. În sat, **B** deschide armurăria de unde alegi arma. La pagina Infuzie din forjă, poți consuma o statuetă pentru a crește permanent daunele și viteza de atac a armei echipate cu câte **50%**. Efectul se aplică o singură dată pe armă.

**EN** — Start with the free Iron pick. Outside town, press **B** to equip it or put it away. Stand still beside a deposit. **Left-click** for one swing or hold to repeat. Moving interrupts a swing. Damage already dealt stays on that save. Use **,** to check inventory anywhere during normal play, then **Tab** to change pages.

In Kitsu Village, head east from spawn to the green-roofed pavilion with a gold paw. Press **Enter** beside the smith. Use **1–0**, arrow keys or the mouse to select. In Minerals, **Enter** sells one item. Press **A** twice to sell the selected stack. Each Jade sells for **2,000** coins. The statue is protected from sale. Use **B** in town to equip a weapon. At the forgery, choose **Imbue** and confirm to spend one statue for a permanent **+50% damage and +50% attack speed** on that weapon. It works once per weapon, including bows and crossbows. The bonus leaves power damage and skill cooldowns unchanged.

| Târnăcop / Pickaxe | Preț / Coins | Daune / Hit | Interval |
| --- | ---: | ---: | ---: |
| Fier / Iron | 0 | 225 | 540 ms |
| Bronz regal / Royal Bronze | 12,500 | 320 | 510 ms |
| Lună / Moonstone | 55,000 | 445 | 480 ms |
| Jar aprins / Cinderfang | 145,000 | 580 | 460 ms |
| Furtună / Tempest | 320,000 | 740 | 430 ms |
| Eclipsă / Eclipse | 650,000 | 910 | 400 ms |
| Colțul Tigrului / Tigerfang | 1,200,000 | 1,150 | 370 ms |

| Mărime / Size | PV / HP | Minereu garantat / Guaranteed ore |
| --- | ---: | ---: |
| Mic / Small | 10,000 | 1 |
| Mediu / Medium | 25,000 | 2 |
| Mare / Large | 50,000 | 4 |
| Titan | 80,000 | 7 |

Fiecare filon dă în plus 8–10 fragmente alese independent și se reface în 36 de secunde. Each vein also drops 8–10 independent rolls and replenishes in 36 seconds.

| Material | Șansă / Chance per roll | Preț / Sale price |
| --- | ---: | ---: |
| Piatră / Stone | 50% | 55 |
| Cupru / Copper | 18% | 150 |
| Fier / Iron | 13% | 320 |
| Cuarț / Quartz | 7% | 650 |
| Aur / Gold | 4% | 1,400 |
| Jad / Jade | 3% | 2,000 |
| Jar / Ember | 2.3% | 2,350 |
| Azur / Azure | 1.6% | 2,750 |
| Opal | 1% | 6,500 |
| Statueta Laba Tigrului / Tiger’s Paw Crystal Statue | 0.1% | Infuzie / Imbue |

<details>
<summary>Unde începe misiunea secretă / Hidden quest location</summary>

În Imperiul Solar (**O → 3 → Enter**), mergi la 108 m est de Turnul Nordului. Caută steagurile negre cu embleme aurii. Apasă **Enter** lângă maestrul Rai și acceptă cele 21 de probe. Livrările se fac la Forja Tigrului din Kitsu. Ultimele două lupte sunt Nadir la 8× sau mai sus și Aurex la 20×. Întoarce-te la Rai pentru a cumpăra târnăcopul.

In the Solar Empire (**O → 3 → Enter**), head 108 m east from North Spire. Look for black banners with golden paws. Press **Enter** beside Master Rai and accept the 21 trials. Only the current objective counts. Open **, → Trials** to check your next step. Make deliveries at the Kitsu forgery. The last two fights are Nadir on 8× or higher and Aurex on 20×. Return to Rai to purchase Tigerfang after trial 21.

</details>

## Adâncurile de Jad / Jade Depths

[Tur video / Gameplay](Imagini/JadeDepths.mp4) · [Peșteră / Cavern](Imagini/JadeCavern.png) · [Hartă / Map](Imagini/JadeMap.png) · [Râu / River](Imagini/River.png) · [Serpentine / Mountain path](Imagini/MountainPath.png)

Pe fiecare continent, trei râuri coboară până la ocean. Le poți traversa pe jos. Urmează felinarele pe serpentinele de pe Turnul Nordului și Vârful Purpuriu sau prin trecătoarea satului ascuns.

1. În Kitsu, urmează drumul de la Ren spre vest prin trecătoare. Dacă ai descoperit deja satul Senka, apasă **M → 9 → 4 → F** ca să ajungi direct la Sora.
2. Din centrul satului, mergi cam 48 m spre vest, treci pe sub poarta roșie și urmează felinarele turcoaz. Aterizează la cristalele mari și apasă **Enter**. După descoperirea satului, **M → C** urmărește intrarea.
3. În peșteră, apasă **M** și alege **1** pentru jad, **2** pentru azur sau **3** pentru ieșire. Apasă **B**, apoi ține apăsat clic stânga lângă un filon. Cele 12 filoane se refac individual după 36 de secunde. Folosește minereul la forja din oraș.
4. Poți zbura până la 34 m deasupra solului în peșteră. Apasă **Enter** la poarta luminoasă pentru a reveni în Senka sau **I** pentru a reveni direct în oraș.

Three shallow rivers run to the ocean on each continent. Wade across or use the stepping stones. Lanterns mark the paved switchbacks on North Spire and Crimson Peak and the mountain pass to the hidden village.

1. In Kitsu, take the pass west from Ren. Once you discover Senka, **M → 9 → 4 → F** takes you straight to Sora.
2. Head about 48 m west from the village square through the red gate and follow the turquoise lanterns. Land beside the tall crystals and press **Enter**. After discovering Senka, **M → C** tracks the entrance.
3. In the cavern, open **M** and press **1** for the closest available Jade, **2** for Azure or **3** for the exit. Press **B**, then hold left-click beside a deposit to mine ore for the forge. Each of the twelve deposits replenishes after 36 seconds.
4. Fly up to 34 m above the cavern floor. Press **Enter** on foot at the glowing gate to return to Senka or **I** to return directly to town.

## Turnurile comorilor / Treasure Towers

[Tur video / Gameplay · 12 s](Imagini/TreasureTowers.mp4) · [Hartă / Map](Imagini/TreasureMap.png) · [Akari](Imagini/Akari.png) · [Recompensă / Payout](Imagini/ChestPayout.png)

Fiecare continent are 6 sate noi cu turnuri gemene, 12 turnuri de veghe izolate și încă 30 de locuri de descoperit. Amplasarea lor diferă de la un continent la altul și se păstrează când reîncarci jocul.

- Pe harta **M**, apasă **0** pentru cel mai apropiat sat sau turn cu cel puțin un cufăr nedeschis. Poți alege și o casă turcoaz sau un turn auriu cu mouse-ul. Simbolul devine gri când ai luat toate comorile din acel loc.
- Stelele aurii de pe minihartă arată cuferele din apropiere. Caută și prin ruine, bazaruri, clopotnițe și poieni. Aceste locuri nu sunt marcate pe harta mare.
- Apasă **Enter** lângă cufăr ca să iei banii. Sunt 60 de cufere noi pe fiecare continent, câte trei în fiecare sat și câte unul în celelalte locuri. Fiecare poate fi deschis o singură dată pe salvare. Cuferele vechi și tezaurele din sanctuare se numără separat.

Each continent has six new villages with twin towers, twelve standalone watchtowers and thirty unmarked places to explore. The layout changes between continents and stays the same when you reload.

- Open **M** and press **0** to track the nearest village or watchtower with unopened loot. You can also click a turquoise house or a gold tower. Its symbol turns gray once you've collected every chest there.
- Look for gold stars on the minimap as you approach ruins, markets, bell shrines and secret glades. These smaller locations are hidden on the world map.
- Press **Enter** beside a chest to collect its coins. There are 60 new chests per continent, three in each village and one at each other site. Each pays once per save. The original town chests and quest sanctuaries have separate counters.

## Dincolo de creastă / Beyond the ridge

[Hidden Tides · 13 s · 60 FPS](Imagini/HiddenTides.mp4) · [Harta / Map](Imagini/Continent.png) · [Misiuni / Side quests](Imagini/SideQuests.png)

Cele trei continente au acum fiecare de zece ori suprafața de uscat din 11.7. Orașele vechi și rutele spre gardieni au rămas pe loc. Pe fiecare continent, patru ghizi îți oferă aceleași 12 misiuni secundare. Progresul și recompensele se păstrează separat pentru fiecare continent și fiecare salvare.

1. Deschide **M → 9**, alege un ghid cu **1–4** și apasă **Enter** pentru traseu. În Kitsu, începe cu **1 · Ren**. Urmează felinarele spre satul ascuns. Poți trece munții pe jos.
2. Lângă ghid, apasă **Enter** pentru detalii și din nou pentru a accepta. Apasă **Enter** la obiectele marcate. Pentru o cursă, un salt, o alunecare sau o eschivă trebuie să treci prin marcaj cu mișcarea indicată. Revino la ghid pentru premiu.
3. **M → 9 → 1–4 → F** te duce la un ghid descoperit. Cu **5–7** urmărești zonele secrete. Termină toate cele trei misiuni ale ghidului indicat și deschide lada cu **Enter**.
4. Intră în ocean pentru a înota. Săgeata arată drumul spre țărm. Când ajungi la 1.000 m de cel mai apropiat punct al coastei, jocul te readuce pe plajă. Limita se aplică și zborului deasupra oceanului. Dragonul poate urca până la 400 m deasupra terenului.

Each of the three continents has ten times its former land area. The original towns, bosses and routes remain in place. Each continent has its own progress and rewards for the same 12 side quests.

- Open **M → 9**, select **1–4** and press **Enter** to track a guide. Start with **1 · Ren** in Kitsu. Follow the pass lanterns to reach the hidden village on foot.
- Press **Enter** beside the guide, then **Enter** again to accept. Interact at the marked objects or perform the requested movement through the marker. Return to the guide to claim your reward.
- Select a discovered guide with **M → 9 → 1–4** and press **F** for fast travel outside a timed race. Select **5–7** to track the secret areas. Each opens after you turn in its guide’s three quests. Use **Enter** at the central chest.
- Walk into the ocean to swim. The arrow points back to shore. At 1,000 m from the nearest shoreline you return to dry land, including when flying over the sea. Dragon flight reaches 400 m above the terrain.

Each chest grants 8,000 coins, 1,500 quest XP and a permanent bonus on that continent. You can collect it once per save.

| Kitsu guide | Sanctuary | Bonus |
| --- | --- | --- |
| Mio | Tide Sanctuary | 50% faster swimming |
| Jin | Jade Orchard | 15% faster running |
| Sora | Astral Vault | 25% less flight stamina consumption |

## Windows x64 · DirectX 12

[Arhiva experimentală pentru Windows](Kitsu-Windows.zip) conține codul sursă și resursele jocului. Urmează [instrucțiunile de instalare](PC/README.md), apoi deschide **Build and play.cmd**. Apasă **F8** pentru panoul grafic, **1** pentru DLSS Super Resolution și **2** pentru umbre prin ray tracing. Ambele opțiuni pornesc dezactivate. Versiunea pentru Mac folosește în continuare Metal.

The [Windows source package](Kitsu-Windows.zip) includes an experimental DirectX 12 renderer. See the [PC guide](PC/README.md) for the Windows build tools, GPU test, controls and save transfer. **F8** opens PC Graphics. Both features start off. The Mac app and save folder are unchanged.

To refresh the archive from this Mac source tree, run `python3 PC/export.py --assets --zip` from Kitsu. Run `bash PC/test.sh` for the portable game and headless client tests.

## Mișcare și zbor / Movement and flight

[Ember Wings · 11 s · 60 FPS](Imagini/EmberWings.mp4) · [Dragon](Imagini/DragonClimb.png) · [Hibrid / Hybrid](Imagini/HybridDive.png)

| Comandă / Control | Română | English |
| --- | --- | --- |
| Space | Sari peste atacurile joase. În zbor, menții altitudinea curentă. | Jump over low attacks. In flight, level off at your current height. |
| Ctrl | Aluneci pe sol. În formă normală poți trece pe sub proiectile înalte. | Slide along the ground. In normal form you can slip under high shots. |
| Shift | Pornești o eschivă pe care o poți dirija cu WASD, chiar și în aer. | Dash on the ground or in the air. Steer with WASD. |
| Clic stânga / Left click | Ține apăsat pentru atac. **P → Spațiu** inversează saltul și atacul de pe tastatură. | Hold to attack. **P → Space** swaps the jump and attack bindings on Space and the backtick key. |
| F · Dragon 450 | Decolezi sau aterizezi. Ține W și privește în sus pentru a urca sau în jos pentru picaj. | Take off or land. Hold W and look up to climb or down to dive. |

Sari în timpul unei alunecări sau eschive pentru a păstra viteza. Un salt costă 8 puncte de energie, o alunecare 10, iar o eschivă 20. În zbor, trage cu butonul drept al mouse-ului sau activează **Tab** pentru a dirija camera. Poți regla altitudinea și cu tastele **[** și **]**, între 3 și 400 m deasupra terenului.

Jump during a slide or dash to carry speed into the air. A jump uses 8 stamina, a slide 10 and a dash 20. To steer in flight, right-drag or press **Tab** for mouse lock. The winged fox, Alpha and Hybrid flap faster as they climb, lean into turns and spread their wings in a dive. Use **[** and **]** for manual altitude between 3 and 400 m above the terrain.

## Grafică / Graphics

- **P → G** comută **Modele detaliate**. Acestea sunt activate implicit. Jocul păstrează preferințele grafice salvate anterior. Schimbarea se vede după ce ieși din setări cu **Esc**.
- **P → 1** schimbă intensitatea culorilor. **P → 2** schimbă lumina. **P → 9** comută între limitele de 30, 60 și 120 de cadre pe secundă.
- Ambele moduri au umbre stabilizate, o lumină mai difuză în jurul flăcărilor, vegetație mișcată de vânt și o tranziție lină a camerei când te apropii de un boss de continent. Modelele detaliate adaugă aripi flexibile, solzi, armuri cu margini șlefuite, mantii cu falduri și ornamente pe clădiri. Nu se schimbă raza atacurilor sau coliziunile.

**P → G** toggles **Detailed meshes**. Detailed meshes are on by default. Characters with an explicit graphics setting keep it. Dragon scales, gold-edged wing patterns, woven fabric, carved wood and stone use textures generated in the game. Return to the game with **Esc** to see the change. Try **T** or double-tap **T** with Dragon at mastery 350 or higher to see the curved wing membranes, layered tail scales on Alpha and engraved horns on both forms.

Both modes include softer lighting, steadier shadows, animated foliage, moving clouds, water reflections, and a gradual camera transition near world bosses. Detailed meshes add geometry to characters, equipment, creatures and scenery. They can take more memory and GPU time. To switch back, use **P → G** again. **P → 1** controls Vibrant Visuals separately. **P → 9** changes the frame cap between 30, 60 and 120 FPS.

## Măiestrie și săbii / Mastery and swords

Apasă **K** pentru multiplicatorul puterii active. Fiecare putere, inclusiv Eter Ω, evoluează separat. După nivelul 20, fiecare nivel adaugă 1% din daunele de la nivelul 20. La 500, puterea provoacă de **5,8 ori** daunele de la nivelul 20 cu aceleași bonusuri.

Press **K** to see your active power’s multiplier. Each power, including Aether Ω, scales with its own mastery. Every level past 20 adds 1% of that power’s level 20 damage. At 500, it deals **5.8×** its level 20 damage with the same gear and stats.

| Dragon | Hibrid / Hybrid (T × 2) | Alfa / Alpha (T) | Atac suplimentar / Extra damage |
| --- | ---: | ---: | ---: |
| 350 | −25% | −75% | +0% |
| 425 | −40% | −82,5% | +15% |
| 500 | −55% | −90% | +30% |

În ambele forme, bonusurile cresc la fiecare nivel de la 350 la 500. Reducerea se aplică daunelor primite, inclusiv de la boși, înainte ca scutul să absoarbă lovitura. Atacurile Dragonului păstrează multiplicatorul de transformare de 1,65× și primesc bonusul din ultima coloană. Când revii la normal, pierzi bonusurile de transformare.

Both forms improve every level from 350 to 500. The middle columns show how much incoming damage you avoid, including boss attacks, before your shield absorbs the hit. The final column applies to both forms. It multiplies the existing 1.65× Dragon attack bonus, reaching **2.145×** at 500. Reverting ends both transformation bonuses.

**Săbii** · Katana, Lama eclipsei, Colț de jad, Gemenele, Zero Absolut, Sabia de coral și Apus primesc +50% daune la atacurile de bază și +1 m rază. Apasă **4** pentru armă, apoi ține apăsat **clic stânga**. Dacă trec mai puțin de 1,75 secunde între loviturile reușite, a treia provoacă daune duble. O lovitură asupra unui grup se numără o singură dată. Tehnicile și trezirea armei își păstrează daunele.

**Swords** · Katana, Eclipse Blade, Jade Fang, Twin Roses, Absolute Zero, Coral Saber and Sundown gain 50% more basic attack damage and 1 m of reach. Press **4** to switch to your weapon, then hold **left click**. Land hits less than 1.75 seconds apart to deal double damage on every third hit. A swing that connects with several foes counts once. Weapon arts and awakening damage stay the same.

## Dificultate / Difficulty

În oraș, apasă **P**, apoi **F** sau **← / →**. Poți folosi și săgețile de pe ecran. Fiecare salvare își păstrează dificultatea. Apasă **Esc** în joc pentru a verifica modul activ.

In town, press **P**, then **F** to cycle through the modes. Use **← / →** or click the arrows to go either way. Each save remembers its own difficulty. Press **Esc** in battle to check it.

| Română | English | Viața inamicilor / Enemy HP | Daune primite / Enemy damage |
| --- | --- | --- | --- |
| Mod bebe | Baby Mode | 0.5× | 0.5× |
| Normal | Normal | 1× | 1× |
| Greu | Hard | 4× | 4× |
| Hardcore | Hardcore | 8× | 8× |
| Apocalipsa infernului | Hell's Doomsday | 20× | 20× |

**Mod bebe** orientează atacurile spre un inamic apropiat, inclusiv cu Shift Lock activ. Cercul verde marchează ținta. Tu alegi când ataci. Salvările noi pornesc pe Normal. Vechiul mod Clasic devine Normal, iar vechiul 4× devine Greu.

**Baby Mode** aims at a nearby enemy in range, even with Shift Lock enabled. Look for the mint targeting ring. You still choose when to attack. The assist turns melee swings and Dragon strikes toward enemies, and the beam tracks moving targets. New saves start on Normal. Classic saves load on Normal and old 4× saves load on Hard. Hard now multiplies both enemy HP and damage by four. The previous version doubled each.

### Atacurile boșilor / Boss attacks

La fiecare 100 de puncte de viață maximă peste cele 100 inițiale, atacurile boșilor câștigă 45% din daunele lor de bază. Boșii ignoră o parte din apărarea permanentă. Eschivele, protecțiile temporare și scuturile își păstrează efectul. Monștrii obișnuiți nu primesc bonusul de viață al boșilor.

For every 100 max HP above your starting 100, each boss hit gains 45% of its base damage. A 27-damage hit on Normal deals 27 at 100 HP and about 3,065 at 25,100 HP before defenses or kill bonuses. Bosses partially pierce permanent defenses. Dodges, active guards, Aegis and shields retain their full effects. Only boss attacks scale with your health.

## Niveluri de deblocare / Skill unlock levels

Apasă **K** pentru lista abilităților. Contează nivelul puterii echipate. În oraș vezi următoarea abilitate, iar în luptă vezi nivelul necesar sub fiecare abilitate blocată.

Press **K** to see your skills. Unlocks use the equipped power’s level. The town panel shows the next unlock and the combat bar shows the level needed for each locked move.

| Raritate / Rarity | Z | X | C | V | T | F |
| --- | --- | --- | --- | --- | --- | --- |
| Comună–Legendară / Common–Legendary | 1 | 20 | 40 | 80 | — | — |
| Mitică / Mythic | 1 | 50 | 100 | 200 | — | — |
| Divină / Divine | 1 | 100 | 150 | 250 | 350 | 450 |

**T** este disponibil pentru Dragon și Eter Ω. Doar Dragonul are a șasea abilitate, zborul. Pentru celelalte puteri, **F** rămâne unda de șoc de la nivelul 1.

**T** is available for Dragon and Aether Ω. Only Dragon has a sixth skill, Flight. All other powers keep the basic **F** shockwave at level 1.

## Dragon Alfa și Dragon Hibrid · Alpha and Hybrid Dragon

Cu Dragon echipat, apasă **K** pentru abilități. La nivelul 350, apasă **T** o dată pentru Dragon Alfa sau de două ori în 0,3 secunde pentru Dragon Hibrid. Forma hibridă este un dragon umanoid care zboară la fel de repede ca forma Alfa și folosește aceleași gheare și abilități. Transformarea este trezirea specială a Dragonului și funcționează separat de bonusul de magie din meniul **K → Tab**. Apasă **T** din nou pentru a reveni. În aer pierzi 6 energie pe secundă. Când rămâi fără energie, aterizezi automat.

With Dragon equipped, press **K** to see all six abilities. At Dragon level 350, tap **T** once for Alpha Dragon or twice within 0.3 seconds for Hybrid Dragon. Both forms use sweeping claw attacks and fly at the same speed. After the one-second cooldown, press **T** once to return to normal. You can change form mid-flight. Transforming is independent of the optional magic bonus in **K → Tab**. Flight drains 6 stamina per second and ends automatically at zero.

| Tastă / Key | Nivel / Level | Română | English |
| --- | --- | --- | --- |
| Z | 1 | Fără transformare. Prinde o țintă, arunc-o în aer și izbește-o de sol. | In base form, grab a foe, launch it skyward and slam it down. |
| X | 100 | Fără transformare. Lansează 12 globuri de foc explozive. | In base form, fire 12 explosive fireballs. |
| C | 150 | Taie toate țintele din calea ta. | Rush through enemies and slice each target in your path. |
| V | 250 | Suflu de foc. Îndreaptă camera spre inamici. | Fire a beam from your mouth. Steer with **Q / E** or right-drag. |
| T | 350 | Transformă-te în Dragon Alfa sau revino la normal. | Toggle Alpha Dragon. |
| T × 2 | 350 | Transformă-te în Dragon Hibrid. | Transform into a giant humanoid dragon. |
| F | 450 | Zbor sau aterizare. **[** coboară, **]** urcă. | Take off or land. Move with WASD. **[** descends, **]** climbs. |
| Clic / Click | Alfa / Hibrid | Lovește în arc cu ghearele. A treia lovitură are rază mai mare. | Sweep your claws across a group. Every third hit reaches farther. |

### Atacuri după transformare / Transformed attacks

| Formă / Form | X · Ploaie de foc / Fire Shower | Z · Izbitură / Dragon Slam |
| --- | --- | --- |
| Hibrid / Hybrid (T × 2) | 6 valuri / waves + 1 meteor · 15 m | 0.46 s · 11 m |
| Alfa / Alpha (T) | 7 valuri / waves + 1 meteor · 18 m | 0.68 s · 14 m |

În afara orașului, apasă **X** pentru a lovi zona unei ținte din față ori locul spre care privești. Cercul rămâne pe sol când te deplasezi. Fiecare val lovește o dată fiecare inamic din cerc, iar la final cade un meteorit uriaș. Apasă **Z** pentru a sări spre un inamic din apropiere sau înainte, dacă nu ai țintă. La aterizare, unda de șoc provoacă daune și amețește inamicii. Dacă zburai, te ridici din nou după impact, cât timp ai energie. Apasă **K** pentru detaliile formei active.

Outside town, use **X** to mark the ground around a target in front of you or a spot ahead. The shower stays there as you move. Each wave hits every enemy in the circle once, then a giant meteor lands. Press **Z** to leap at a nearby enemy or jump forward with no target. The shockwave damages and briefly stuns nearby enemies on landing. If you were flying, you rise again while you have stamina. Try **X → Z** to stun enemies inside the shower. Check **K** for your current form’s moves.

Timpul de reîncărcare rămâne același când schimbi forma. Switching forms keeps the same cooldowns. **X** takes 8 seconds and **Z** takes 5.

### Pradă și niveluri / Loot and levels

Arma echipată și puterea activă cresc simultan până la **500**. Orice victorie oferă niveluri, indiferent cum ai lovit. La fiecare a cincea eliminare și la fiecare boss primești arma asociată dacă îți lipsește și o putere de revendicat. Deschide **B** pentru arme și **G** în oraș pentru puteri. Caută romburile aurii, schimbă pagina cu **Tab**, alege puterea și apasă **E**. Dacă înlocuiești altă putere, confirmă cu **E**. Poți păstra o recompensă nefolosită din fiecare tip în fiecare salvare. O putere nouă pornește la nivelul 1. O putere deja descoperită primește 5 niveluri.

Your equipped weapon and active power both gain levels on every kill, up to **500**. A normal enemy gives **3**, a regional boss **20**, an island guardian **45**, Orin **70**, Asterion **80** after awakening, Thalassa **100**, Aurex **150**, and Nadir **200**. Every fifth kill and every boss drop a weapon if missing and a claimable power. Weapons go to **B**. In town, press **G**, use **Tab** to change pages, select a gold diamond and press **E**. Confirm with **E** if switching powers. Use **=** to save your old power first. A dropped power starts at level 1 or grants 5 levels if already discovered. Each save holds one pending drop per power. Claiming a drop costs no coins and leaves pity unchanged.

**Dragon** is a guaranteed drop from Flame Ryu or Aurex. In town, open **G**, go to page **2** and select **6** to claim it. You can also roll Dragon normally.

## Calea eroului

Fiecare punct în **Viață** sau **Rezistență** adaugă 5 la valoarea curentă și la cea maximă. Ambele pornesc de la 100 și ajung la **25.100** cu 5.000 de puncte investite în fiecare. Apărarea reduce separat daunele primite. Salvările vechi cu toate cele cinci atribute la maxim primesc și Viață la maxim la încărcare.

Each point in **Health** or **Stamina** adds 5 to both the current and maximum value of that resource. Each starts at 100 and reaches **25,100** with 5,000 points. Defense still reduces incoming damage. Older saves with all five original stats maxed also receive max Health on load.

Deschide fișa personajului cu **=** sau **F2**. Poți apăsa și pe portretul din stânga sus. **I** te duce în oraș, unde poți salva și echipa rase și puteri.

- **1–3** aleg un loc pentru rasă. **4–6** aleg un loc pentru putere. **S** salvează ce porți în acel moment. Dacă locul e ocupat, confirmă înlocuirea cu **Enter** sau anulează cu **Esc**.
- **Enter** echipează gratuit elementul salvat. Nivelurile și trezirile se păstrează. Numai extragerile plătite cresc contoarele de pity.
- **↑ / ↓** aleg atributul. **← / →** aleg cantitatea și **Spațiu** aplică alegerea. Poți da clic direct pe **+1**, **+15**, **+100** sau **MAX**. Jocul limitează cheltuiala la punctele disponibile și la 5.000 pentru fiecare atribut.

Eroul primește un nivel la fiecare 100 XP din misiuni, până la nivelul 1.000. Fiecare nivel oferă 15 puncte, inclusiv primul. Un erou obișnuit are 15.000 de puncte la nivelul maxim. Rasa activă primește un rang la fiecare 200 XP din misiuni, până la 20. Progresul fiecărei rase se păstrează separat.

Pentru vânători repetabile, deschide **J** în Marea de Perle ori Imperiul Solar sau **J → Tab** în Kitsu. Alege un ghid cu **1–3** și apasă **F** pentru traseu. Lângă ghid, apasă **Enter → F** ca să accepți. Învinge 10, 15 sau 20 de inamici, apoi revino la oricare dintre cei trei ghizi dintr-un oraș și apasă **Enter → F** pentru 500, 800 sau 1.200 XP. Poți avea o vânătoare activă. Misiunile de poveste și cele din sat acordă XP la ridicarea recompensei.

| Atribut | Efect la 5.000 de puncte |
| --- | --- |
| Apărare | Primești cu 55% mai puține daune. |
| Atac | Daune duble cu puteri și arme. |
| Rezistență | Energia crește de la 100 la 25.100, iar regenerarea de la 19 la 45 pe secundă. |
| Viață | Viața maximă crește de la 100 la 25.100. |
| Corp la corp | +150% daune cu armele de contact. |
| Rasă | +50% atac și −20% daune primite. Fiecare rang după primul adaugă 1% atac și reduce daunele primite cu încă 0,4%. |

**4** schimbă modul de luptă. În modul Armă, apropie-te, întoarce-te spre țintă și folosește **clic stânga**. Lovitura se verifică în momentul contactului. Doar Arcul de jad, Arbaleta, Clepsidra și Șoimul lansează proiectile la atacul de bază. Loviturile corp la corp în afara orașului consumă 4–12 energie, iar eschiva cu **Shift** consumă 20. Bara albastră se reface după 0,55 secunde de repaus, de trei ori mai repede în oraș.

### Hero’s Path controls in English

- **= or F2** opens your character sheet. In town, select a race slot with **1–3** or a power slot with **4–6**. **S** saves your equipped item. **Enter** equips a saved item or confirms an overwrite. **Esc** cancels. Saved items keep their progress through rerolls.
- **J** opens city quests. In Kitsu, use **J → Tab**. Pick **1–3** and press **F** to find a guide. Talk with **Enter**, then press **F** to accept a hunt. Defeat 10, 15 or 20 enemies, then use **Enter → F** at any city guide to claim 500, 800 or 1,200 XP. Story quests also award XP once each.
- Every 100 quest XP grants a level and 15 points up to level 1,000. Your equipped race earns a rank every 200 quest XP up to 20. Click a stat button to spend points, or use arrow keys and **Space**. Each stat caps at 5,000.
- **4** switches between power and weapon. Face an enemy and use **left click** to attack. Bows and crossbows shoot from range. Other basic weapon attacks check distance and direction at contact. Melee swings and **Shift** dodges drain the blue stamina bar. Rest briefly to refill it.

## Noutăți în 9.1

### Revanșa cu Aurex și trezirea armurii

În **Imperiul Solar** (**O → 3 → Enter**), urmărește **M → 4** și apasă **Enter** în centrul arenei. După prima victorie, îl poți invoca din nou fără să refaci misiunile. De la a doua victorie primești un **nucleu solar** la fiecare revanșă câștigată, până ai destule pentru toate cele cinci armuri. Prima victorie din versiunea 9.0 se ia în calcul. Versiunea veche păstra doar dacă l-ai învins, fără să numere revanșele.

1. Întoarce-te în oraș cu **I**. La fierărie (**U**), echipează armura pe care vrei să o trezești.
2. Din fierărie, apasă **Tab**, verifică numele armurii echipate și confirmă cu **Enter**. Din oraș poți ajunge la același ecran cu **K → Tab → 4**.
3. Trezirea consumă un singur nucleu solar, fără bani. Armura păstrează sigiliul și trezirea permanentă, inclusiv după ce schimbi echipamentul.

Armura trezită reduce cu **25%** daunele rămase după celelalte reduceri. Tasta **0** activează **Scut solar**, care absoarbe până la **75** de daune timp de **8 secunde** și se reîncarcă în **30 de secunde**. Inelul auriu din jurul portretului arată cât mai poate absorbi scutul.

### Garanții la rolluri (pity)

Puterea și rasa au contoare separate pe fiecare salvare. Numai extragerile plătite avansează contorul, inclusiv duplicatele. Garanțiile se repetă la multiplii fiecărui prag. Un rezultat rar obținut mai devreme îți păstrează progresul. La pragurile care coincid primești o singură extragere cu garanția cea mai înaltă. Rollurile de puteri din salvările vechi se păstrează. Contorul raselor începe la zero în 9.1, deoarece în versiunile vechi se salva doar rasa activă.

| La fiecare | Puteri | Rase |
| --- | --- | --- |
| 50 de rolluri | Mitică sau Divină | Mitică sau mai rară |
| 150 de rolluri | Divină | Divină sau mai rară |
| 300 de rolluri | Divină | Celestă sau mai rară |
| 500 de rolluri | Mitică sau Divină la 500, Divină la 1.500 | Cosmică sau Supremă |
| 750 de rolluri | Divină | Supremă (Primordial) |

Bara **PITY** din **G** și **R** arată progresul. Tabelul de șanse și confirmarea înlocuirii arată probabilitățile pentru următorul roll. Șansele se recalculează proporțional între rezultatele eligibile. Costul rămâne același ca pentru un roll normal.

## Cele trei continente

**O → 1, 2 sau 3 → Enter** te duce în orașul ales cu echipamentul tău. **I** te întoarce în orașul dimensiunii curente. Fiecare oraș are trei ghizi, alchimist, gacha, armurărie și fierărie. Tastele magazinelor funcționează în toată zona sigură. Dimensiunea și progresul se păstrează separat pe fiecare salvare.

| O | Lume | Oraș | Ghizi | Gardian | Armă | Sigiliu |
| --- | --- | --- | --- | --- | --- | --- |
| 1 | Kitsu | Satul Kitsu | Mika, Rin, Taro | Orin | Șoimul | Rasă |
| 2 | Marea de Perle | Portul Iris | Neris, Kai, Luma | Thalassa | Sabia de coral | Armă |
| 3 | Imperiul Solar | Cetatea Helion | Asha, Darius, Sol | Aurex | Apus | Magie |

În Kitsu deschide **J → Tab** pentru noile misiuni. În celelalte două lumi, apasă direct **J**. Selectează ghidul cu **1–3**, apoi apasă **Enter** ca să urmezi săgeata. Când ajungi la el, apasă **Enter** ca să discuți, apoi **Enter** ca să accepți sau să ridici recompensa. Jocul numără și obiectivele îndeplinite înaintea discuției.

1. **Pe culmi**. Deschide **M** și marchează vârfurile cu **1–3**. Urcă până la fiecare focar și aprinde-l cu **Enter** pentru 550 de bani. Întoarce-te la primul ghid pentru arma lumii și 2.500 de bani. **5** și **6** activează tehnicile armei. O poți reechipa din **B**, pagina a doua.
2. **Vânătoare**. Pe hartă, tastele **5–8** marchează taberele. Învinge 6 monștri obișnuiți în Kitsu, 10 în Marea de Perle sau 14 în Imperiul Solar. Al doilea ghid îți dă 4.000 de bani.
3. **Trezire**. După focare și vânătoare, apasă **M → 4**. Invocă gardianul cu **Enter** în centrul arenei. Ferește-te de zonele roșii. Victoria aduce 5.000 de bani prima dată și 1.500 la următoarele încercări. Revino la al treilea ghid pentru 8.500 de bani și sigiliul de trezire.

**Lumea se trezește când ridici sigiliul.** Alergi cu 25% mai repede pe acel continent. Din **M**, apasă **Shift + 1–3** sau butonul **Salt** pentru a ajunge la unul dintre cele trei vârfuri. Primești trei secunde de protecție după salt. Cu Vibrant Visuals pornit, apare o auroră pe cer.

## Trezirea personajului

În orice oraș, apasă **K → Tab**, alege categoria cu **1–4** și confirmă cu **Enter**. Trezirea se aplică rasei, armei, magiei sau armurii echipate. Nivelurile se păstrează. Dacă schimbi echipamentul, bonusul redevine activ când revii la același obiect, aceeași rasă sau aceeași magie. Pentru o altă rasă, armă sau magie, poți refolosi sigiliul și plăti costul trezirii.

| Tastă în luptă | Cerințe | Bonus | Abilitate |
| --- | --- | --- | --- |
| 7 | Orice rasă, 1.500 bani | +25% atac, −15% daune primite | Inimă pură vindecă 45 HP, anulează proiectilele și te protejează 3,5 s |
| 8 | Armă nivel 10, 3.000 bani | +80% daune cu arma | Tăiș spectral lovește inamicii pe 26 m, cu multiplicator ×26 contra boșilor |
| 9 | Magie nivel 20, 5.000 bani | +72% daune cu magia | Apoteoză îngheață inamicii pe 26 m și provoacă daune ×19 |
| 0 | Armură echipată și un nucleu solar | −25% din daunele rămase | Scut solar absoarbe 75 de daune timp de 8 secunde |

Pentru Eter, învinge-l întâi pe Asterion. Eter Ω pornește de la 1 și primește imediat 80 de niveluri.

## Cameră

**P → Tab** deschide setările camerei. Alege cu **↑ / ↓** sau **1–8** și ajustează cu **← / →** ori prin clic pe săgeți. Poți schimba sensibilitatea mouse-ului, distanța, câmpul vizual, înclinarea și viteza de rotire cu Q și E. Poți inversa mouse-ul pe orizontală și dezactiva apropierea în luptă. **8 → Enter** readuce valorile inițiale ale camerei. Modificările se salvează automat.

## Atacuri separate

Cu **4** alegi între arma echipată și puterea activă. **Clic stânga** atacă în stilul ales. Poți ține apăsat pentru atac continuu. În stânga jos vezi stilul, daunele de bază și, pentru săbii și puterile rare sau mai bune, progresul seriei. Fiecare al treilea proiectil din serie provoacă daune suplimentare și o explozie. Menține intervalul dintre lansări sub 1,75 secunde.

Poți lupta cu toiagul încă din prima secundă. Când echipezi o armă, treci pe atacurile ei. După un roll de putere, treci pe puterea extrasă. Schimbarea stilului păstrează ambele echipări. **Z, X, C, V** și **F** folosesc puterea. **5 și 6** declanșează tehnicile armei ascunse sau ale armei primite pe culmi. Ambele seturi de taste funcționează în ambele stiluri. Fiecare eliminare crește nivelul puterii și al armei echipate. Nivelul și vraja armei îi modifică doar atacurile proprii.

În timpul luptei **Tab** comută Shift Lock. În meniurile **O** pentru lumi, **B** pentru armurărie, **G** pentru puteri și **R** pentru rase, **Tab** sau un clic pe numărul paginii schimbă pagina. Tastele numerice aleg o opțiune de pe pagina afișată.

## Cele șase arme ale negustorilor

În sat, deschide **B** și mergi pe pagina 2. Vezi prețul, lumea și indiciul fiecărei arme. Cu **O → Tab** alegi insula. Pe insulă apasă **M** pentru indiciu. Când ajungi lângă negustor, folosește **Enter** pentru ofertă și încă o dată pentru a cumpăra. Cu **Esc** pleci. După cumpărare poți echipa gratuit arma cu **B** și o poți îmbunătăți cu **U** la armurărie. Tehnicile se reîncarcă în 7 și 16 secunde, mai repede pentru Kitsune.

| Lume | Negustor | Armă | Bani | 5 | 6 |
| --- | --- | --- | ---: | --- | --- |
| Atolul Furtunii | Nami | Ancora Zării | 2.400 | Harpon | Naufragiu |
| Livada de Vis | Ren | Gemenele | 3.200 | Dans roz | Înflorire |
| Forja Eclipsei | Enzo | Naginata de foc | 4.400 | Fisură | Vulcan |
| Sori de Chihlimbar | Sahir | Clepsidra | 5.800 | Stază | Recul temporal |
| Turnurile Nopții | Nyx | Lanțul Nopții | 7.200 | Cătușe | Descărcare |
| Coroana Polară | Yrsa | Zero Absolut | 9.500 | Permafrost | Spulberare |

Încearcă **5 → 6** cu Zero Absolut. Permafrost îngheață țintele, iar Spulberare lovește dublu cât timp sunt înghețate. Cu Clepsidra, folosește **Z** și **X**, apoi **6** pentru a le reîncărca imediat.

## Română / English

From the second victory over Aurex in the Solar Empire, each rematch awards a solar core until you have enough for all five suits. Equip the armor you want to awaken in town, then press **K → Tab → 4 → Enter**. You keep its seal. Press **0** in combat to absorb 75 damage over 8 seconds. The cooldown is 30 seconds.

Powers and races have separate pity counters. Every 50th paid roll guarantees Mythic or higher. Every 150th guarantees Divine or higher. Race rolls also guarantee Celestial or higher every 300, Cosmic or higher every 500 and Primordial every 750. Overlapping milestones use the highest tier. Getting a rare item early keeps the counter running.


Apasă **T** pe ecranul de alegere a salvării sau deschide **P → Limbă** și selectează limba dorită. Alegerea se aplică imediat în toată aplicația și se păstrează la următoarea pornire. Numele eroului rămâne exact cum l-ai scris. În luptă, **T** schimbă forma Dragonului sau oprește timpul cu Eter Ω.

Press **4** to switch between your weapon and your power. Hold **left click** to attack. Use **5** and **6** for hidden weapon skills. **Tab** turns pages in the worlds, weapons, powers and races menus. Open **O** for the three continents, **O → Tab** to find a gate and **M** on the island for the merchant clue.

Press **T** on the save screen or open **P → Language** and click English or Română. Your choice applies to all three save slots. To forge your first sword, open the map with **M**, press **Q** to track jade and follow the arrow. Press **Enter** beside the crystals and wait for three strikes. Return with **I**, open the armory with **B**, then press **Q → Enter**.

## Mine și arme făurite

Cele șase galerii au câte două filoane. În Kitsu, deschide **M → Tab** și apasă pe simbolul unui cristal pentru a urmări o mină. Poți folosi și **Q** pentru jad, **W** pentru jar sau **E** pentru azur. Săgeata te conduce spre cel mai apropiat filon disponibil din categoria aleasă. Urmărește șinele și caută cristalele cu inel luminos.

Apasă **B** lângă un filon, apoi clic stânga. Ține apăsat pentru lovituri repetate. Fiecare filon dă materialul său și 8–10 fragmente suplimentare. Poți vinde materialele la Forja Tigrului. Păstrează minereurile necesare rețetelor de mai jos.

Revino cu **I**, deschide armurăria cu **B**, alege rețeta și apasă **Enter**. Prima făurire consumă materialele și echipează arma. Ulterior o poți echipa gratuit și o poți îmbunătăți cu **U** până la nivelul 500.

| Tastă | Armă | Materiale | Efect |
| --- | --- | --- | --- |
| Q | Colț de jad / Jade Fang | 2 jad | Sabie grea cu +65% daune directe la mai puțin de 7 metri |
| W | Pumnii de jar / Ember Fists | 2 jad, 4 jar | A treia lovitură dă daune duble și reface 6 viață |
| E | Barda boreală / Boreal Axe | 2 jad, 2 jar, 4 azur | Lovește și îngheață dușmanii pe o rază de 7,5 metri |

În sat poți încerca animațiile armelor cu **clic stânga** în modul Armă. Folosește **Shift** pentru o eschivă în direcția de mers.

## Armuri și sigilii

În sat, apasă **U** pentru fierărie. Alege o piesă cu **1–9** sau prin clic. **Enter** o cumpără și o echipează. Poți schimba gratuit piesele cumpărate. Fiecare armură își amintește un singur sigiliu. Pentru a-l scoate, selectează-l din nou și apasă **Enter**. Un sigiliu cumpărat poate fi aplicat pe mai multe armuri. Sigiliile de armură sunt separate de cele șase sigilii ale ținuturilor.

| Tastă | Echipament | Efect | Cost |
| --- | --- | --- | --- |
| 1 | Haina de călător | Fără bonus | Inițială |
| 2 | Solzi de bronz | −14% daune primite | 450 |
| 3 | Jad imperial | −27% daune primite, +8% atac | 1.900 |
| 4 | Foc solar | −40% daune primite, +20% atac | 5.200 |
| 5 | Mantia lui Nadir | −55% daune primite, +42% atac | Prima victorie asupra lui Nadir |
| 6 | Bastion | −18% din daunele rămase | 400 |
| 7 | Scânteie | +35% atac | 900 |
| 8 | Mugur | +4 viață pe secundă | 1.200 |
| 9 | Eclipsă totală | +60% atac și +5 viață pe secundă | Prima victorie asupra lui Nadir |

## Nadir, regele abisului

Învinge-i pe Raijin, Mirea și Vulkar pe primele trei insule. Dacă ai deja cele trei victorii în salvare, poți intra direct cu o putere activă. În sat apasă **U**, apoi **F** și **Enter**. Nadir are de 20 de ori viața celui mai rezistent dintre Asterion și Vulkar, calculată pentru progresul și dificultatea profilului.

- **Faza 1** începe cu atacuri în linie, proiectile și unde circulare. Ieși din zonele roșii și folosește Shift pentru a trece printre proiectile.
- **La 75%, 50% și 25% viață** Nadir ridică un scut. Urmărește săgeata și atinge cele două stele aurii în 7, 6 și respectiv 5 secunde. La expirare, explodează o novă și stelele apar în alte poziții.
- **Când scutul cade**, recuperezi până la 25 de viață și provoci daune triple timp de 10 secunde sau până la următorul scut. Păstrează-ți atacurile puternice pentru acest moment.
- **Prima victorie** aduce 50.000 de bani, Mantia lui Nadir și sigiliul Eclipsă totală. Ambele se echipează automat. Primești 10.000 de bani la fiecare victorie ulterioară. Cu **I** te poți retrage.

## Roll away

Folosești doar banii din joc. **G → R** extrage o putere, iar **R → R** extrage o rasă. Fiecare extragere înlocuiește imediat echiparea din categoria respectivă. Apasă **=** înainte de extragere ca să păstrezi echiparea într-un loc liber. O poți echipa din nou în oraș. Progresul fiecărei puteri, inclusiv trezirea Eter Ω, rămâne în salvare. Numerele din cele două meniuri îți arată detalii.

Când ai deja o rasă sau o putere de raritate **Rară** sau mai mare, jocul îți arată costul și probabilitatea de a obține același rezultat. **Enter** confirmă, iar **Esc** anulează fără cost. La prima extragere de putere ai 100 de bani rezervați.

## Personaj, cameră și dificultate

- **P**, apoi **N** deschide editorul numelui. Introdu până la 18 caractere, inclusiv spații și diacritice, și confirmă cu **Enter**. Poți lipi și cu **⌘ V**. Fiecare salvare păstrează propriul nume.
- **Tab** comută Shift Lock. Camera rămâne în spatele eroului, mouse-ul îl rotește, iar A și D fac pași laterali. Shift rămâne pentru eschivă. **Esc** eliberează cursorul în pauză. Poți activa opțiunea și cu **P**, apoi **0**.
- Schimbă dificultatea în oraș cu **P**, apoi **F** sau **← / →**. Multiplicatorul se aplică vieții și daunelor inamicilor. Inamicii răniți păstrează același procent de viață. Eliminările continuă să întărească inamicii din lumea deschisă.
- Cu **O → Tab**, alege una dintre cele șase insule și apasă **Enter**. Urmărește săgeata până la poartă și apasă **Enter** lângă ea. Odată descoperită, poți reveni direct cu **O → Tab**, pagina potrivită, numărul lumii și **Enter**.

## Insulele secrete

Pe fiecare insulă, **M** arată poziția runelor, a altarului și a alchimistului. Apropie-te de ambele rune, apoi apasă **Enter** la altar. Gardianul atacă mai des când ajunge sub jumătate din viață. Pe primele trei insule primești o relicvă și 2.000 de bani la prima victorie. În cele trei lumi de pe pagina a doua te așteaptă Khepra, Noctis și Skadi. Fiecare îți acordă 4.000 de bani și un bonus permanent de +5% la atac la prima victorie, până la +15% în total. Aceste bonusuri se adună peste relicva echipată. Victoriile repetate aduc câte 500 de bani pe toate insulele. **I** te întoarce în sat. Când vizitezi din nou insula, poți reactiva runele și invoca din nou gardianul.

| Dimensiune | Gardian | Armă din tezaur | Relicvă |
| --- | --- | --- | --- |
| Atolul Furtunii | Raijin | Trident astral, cu fulgere care lovesc alte trei ținte | Inima furtunii, atacuri cu 25% mai dese |
| Livada de Vis | Mirea | Evantai roz, cu atac în zonă și vindecare | Lotus etern, 2 viață pe secundă |
| Forja Eclipsei | Vulkar | Lama eclipsei, cu impact pe 7 metri | Soare negru, daune primite reduse cu 30% |

Pe primele trei insule, caută tezaurul folosind indiciul de pe hartă și apasă **Enter** lângă cufăr. Primești arma chiar dacă încă nu ai învins gardianul. În sat poți echipa sau îmbunătăți armele noi la armurărie cu **0**, **–** sau **=**, ori prin clic.

## Alchimie

Apasă **Y** în sat sau lângă alchimistul din sudul fiecărei insule. Alege cu **1–9** sau prin clic și confirmă cu **Enter**.

| Taste | Ce primești |
| --- | --- |
| 1 | Vindecare, +65 viață pentru 90 de bani |
| 2 | Furie, +60% daune timp de 22 de secunde pentru 160 de bani |
| 3 | Aegis, reduci daunele primite cu 55% timp de 20 de secunde pentru 190 de bani |
| 4 | Jar, +30% daune |
| 5 | Vampir, +3 viață la fiecare lovitură directă |
| 6 | Fulger, lovești încă două ținte din apropiere |
| 7–9 | Schimbi gratuit relicva activă dintre cele câștigate |

În luptă, **1**, **2** și **3** consumă poțiunea corespunzătoare. Trebuie să treacă patru secunde între două utilizări. O vrajă costă 450 de bani și o înlocuiește pe cea de pe arma echipată. Fiecare armă își păstrează propria vrajă. Poți purta o singură relicvă.

## Început rapid

1. **I** te teleportează în sat din orice loc, inclusiv în timpul luptei. Viața și energia revin la maxim. Și dacă intri pe jos în sat ești în siguranță.
2. **G** deschide Gacha în sat. **R** face o extragere la prețul afișat. Cu **1–9** sau **0** pentru Eter verifici efectele puterilor. Închizi meniul cu **Esc**.
3. **B** deschide armurăria în sat. Selectează cu **1–9**, **0**, **–**, **=**, **Q**, **W**, **E** sau cu mouse-ul și confirmă cu **Enter**. Arma cumpărată rămâne în colecție și poate fi folosită cu orice putere.
4. Cu **M → Tab** în Kitsu vezi harta locală. Alege un boss cu **1–6** sau prin clic și urmărește săgeata până la sanctuar. **Backspace** pe hartă șterge destinația. Poți selecta și un cufăr auriu sau un NPC. Punctele roșii sunt monștri. Treci pe lângă portalul de lângă fiecare pod ca să-l activezi. Apoi, pe hartă, dă clic pe **Mergi aici** sau apasă **Shift + 1–6** pentru a ajunge direct în regiune.
5. Ține apăsat **clic stânga** pentru a ataca. Dacă ai Foc echipat, încă de la nivelul 1 apasă **Z** lângă un grup de monștri ca să lansezi ciclonul.

## Misiuni

În Kitsu, deschide jurnalul cu **J**, alege cu **1–8** și apasă **Enter** ca să urmărești destinația. În apropierea personajului, **Enter** deschide dialogul. Apasă încă o dată ca să accepți. Poți avea mai multe misiuni începute simultan și poți urmări una. Întoarce-te la personaj după îndeplinirea obiectivului pentru a primi recompensa o singură dată pe salvare.

| Personaj | Unde îl găsești | Obiectiv | Recompensă |
| --- | --- | --- | --- |
| Hina | Satul Kitsu | Aprinde cele trei felinare | 400 |
| Daigo | Satul Kitsu | Arată-i un topor sau o arbaletă | 650 |
| Kaede | Valea Arțarilor | Învinge cinci inamici din vale | 650 |
| Enji | Caldera Roșie | Învinge-l pe Ryu de Foc | 950 |
| Yuki | Culmea de Gheață | Adună trei cristale | 500 și Sulița polară |
| Ren | Pădurea de Jad | Treci prin cinci porți în 30 de secunde | 900 |
| Sora | Dunele de Aur | Activează altarele cu Enter în ordinea din indiciu | 1.200 |
| Nox | Abisul Violet | Adună cele șase sigilii și învinge Umbra Lunii | 1.250 și Coasa Lunii |

Prima poartă pornește cronometrul lui Ren. Dacă expiră timpul, te întorci în sat, călătorești printr-un portal sau reîncarci salvarea, cursa neîncheiată reîncepe la prima poartă. Pentru Enji și Nox, învinge bossul după acceptarea misiunii. Sigiliile deja câștigate contează.

## Echipament și abilități

Un profil nou începe cu 1.000 de bani virtuali și un toiag gratuit. Fiecare monstru învins aduce 50 de bani. Un cufăr găsit pe hartă îți dă 150 de bani o singură dată. Îl deschizi automat apropiindu-te de el. Există 12 cufere. La cumpărarea unei arme, jocul îți rezervă banii pentru prima putere dacă încă nu ai niciuna.

| Armă | Cost | Efect |
| --- | ---: | --- |
| Toiag | 0 | Împungere de aproape |
| Arc de jad | 200 | Atacuri mai dese și rază mai mare |
| Katana | 300 | Daune duble față de toiag și 3 puncte de viață la lovituri de aproape |
| Ciocan | 450 | Atacuri lente și puternice, cu daune în zonă |
| Discuri | 600 | Două ținte simultan |
| Topor | Katana + Ciocan + 400 | Daune în zonă și bonus de aproape |
| Arbaletă | Arc de jad + Katana + 350 | Străpunge inamici aflați pe aceeași linie |
| Sulița polară | Misiunea lui Yuki | Îngheață prima țintă și străpunge inamicii din spatele ei |
| Coasa Lunii | Misiunea lui Nox | Lovește și inamicii din jurul tău și refaci 4 puncte de viață |

La armurărie, selectează **6** sau **7** și apasă **Enter** pentru a combina armele. Ambele piese originale își păstrează nivelurile și rămân în inventar. Pentru a îmbunătăți o armă deținută, selecteaz-o și apasă **U**. Fiecare nivel crește valoarea de bază a armei cu 9 și multiplicatorul de nivel cu 12 puncte procentuale, până la nivelul 10. Fiecare nivel ulterior adaugă 0,8% din daunele de la nivelul 10, până la 500. Prima îmbunătățire costă 150 de bani, apoi prețul crește cu 50 la fiecare nivel.

După fiecare eliminare cresc viața și atacul monștrilor și ale boșilor din cele șase regiuni. Ritmul creșterii scade pe măsură ce se adună eliminările. Verifică procentele în pauză cu **Esc**. Duelul special cu Asterion își păstrează dificultatea proprie.

## Progresul puterilor

Primele zece roll-uri costă câte 100 de bani. Al unsprezecelea costă 150, al doisprezecelea 200, apoi prețul crește cu câte 50 la fiecare extragere reușită. Contorul este comun tuturor puterilor și se păstrează la închidere. Salvarea importată din versiunea 3 păstrează numărul de roll-uri.

Victoriile oferă direct niveluri. Un duplicat din gacha dă 4 XP pentru puterea extrasă. Pentru a urca un nivel doar din duplicate îți trebuie nivelul actual plus 3 XP. Nivelul maxim este **500**. După nivelul 20, fiecare nivel adaugă 1% din daunele de la nivelul 20. Pragurile de pity se aplică și la nivelul maxim. Un duplicat la nivelul maxim echipează puterea fără XP suplimentar.

Apasă **K** ca să vezi abilitățile puterii echipate și experiența necesară. **Z** se deblochează la nivelul 1. Următoarele praguri depind de raritate și apar în tabelul de la începutul ghidului. Cu excepția Dragonului, cele patru abilități au timpi de reîncărcare separați de 14, 8, 17 și 26 de secunde.

| Tastă în Gacha | Putere | Abilitate pe Z |
| --- | --- | --- |
| 1 | Vânt | Taifunul aruncă monștrii înapoi |
| 2 | Foc | Ciclonul caută o țintă, atrage monștri și îi arde timp de 4 secunde |
| 3 | Gheață | Viscolul îngheață o zonă întreagă |
| 4 | Fulger | Furtuna lovește toate țintele din apropiere |
| 5 | Abis | Singularitatea atrage inamicii spre centru |
| 6 | Soare | Aurora vindecă și provoacă daune în jur |
| 7 | Natură | Rădăcinile prind și otrăvesc inamicii |
| 8 | Ocean | Mareea înaintează și respinge grupuri |
| 9 | Piatră | Cutremurul provoacă unde seismice și reduce daunele primite |
| 0 | Eter | Constelația aduce o ploaie de stele |
| Pagina 2 · 1 | Sânge | Puls roșu reface viața la impact |
| Pagina 2 · 2 | Nisip | Sirocco încetinește și împinge grupurile |
| Pagina 2 · 3 | Prismă | Geodă imobilizează țintele |
| Pagina 2 · 4 | Gravitație | Orbită atrage țintele și le lovește mai tare în centru |
| Pagina 2 · 5 | Corb | Stol provoacă daune duble țintelor sub 35% viață |
| Pagina 2 · 6 | Dragon | Prinde inamicul și aruncă-l în aer |
| Pagina 2 · 7 | Auroră | Voal polar vindecă și îngheață |
| Pagina 2 · 8 | Magmă | Falie lovește mai tare sub jumătate din viața țintei |
| Pagina 2 · 9 | Timp | Paradox oprește țintele și scurtează reîncărcarea eschivei |

Auroră, Magmă, Timp, Dragon și Eter au fiecare o șansă de 1% la rollurile fără garanție. Eter are în plus duelul de trezire cu Asterion.

## Rase

Tabelul de mai jos arată șansele înainte de aplicarea garanțiilor. În sat, apasă **R** pentru a deschide meniul raselor. Verifică bonusurile cu **1–6**, apoi apasă **R** pentru o extragere de 150 de bani. Poți echipa o rasă și salva trei pentru mai târziu. Prețul este fix și contorul extragerilor de puteri rămâne neschimbat.

| Rasă | Șansă | Bonus |
| --- | --- | --- |
| Om | 19,1% | Eschivă la 1,4 secunde |
| Zombi | 12% | +8 viață la eliminare |
| Mutant | 8% | +25% viteză de mers și +10% atac |
| Demon | 6% | +32% daune când ai sub 60% viață |
| Înger | 4% | Primești cu 22% mai puține daune |
| Divin | 1% | +35% atac și cu 25% mai puține daune primite |
| Vârcolac | 9% | Atacuri cu 25% mai dese |
| Golem | 7% | −32% daune primite |
| Silf | 8% | +35% viteză de mers |
| Vampir | 5% | +2 viață la impact direct |
| Ronin | 6% | +32% daune cu arma |
| Oracol | 6% | +32% daune cu puterea |
| Fenix | 3% | +5 viață pe secundă când ai sub 50% viață |
| Draconian | 2% | +40% daune contra boșilor |
| Kitsune | 3% | Eschivă la 0,91 secunde, reîncărcarea tehnicilor de armă durează cu 35% mai puțin |
| Serafim | 0,5% | +45% atac, +6 viață pe secundă |
| Leviatan | 0,3% | +50% atac, −35% daune primite |
| Primordial | 0,1% | +70% atac, −40% daune primite, +25% viteză de atac |

## Asterion și Eter Ω

Eter are raritate divină. Șansa de a-l extrage este de 1% la rollurile obișnuite, 10% la garanția Mitică+ și 20% la cea Divină.

Când ai Eter activ la nivelul 20 sau mai mare, apasă **H** în sat și confirmă cu **Enter** pentru duelul cu Asterion. Gardianul are trei faze și 45.000 de puncte de viață pe Normal sau 180.000 pe Greu. Evită cercurile roșii și ieși din benzile marcate pe sol. **I** te retrage. Dacă pierzi sau te retragi, poți încerca din nou fără să pierzi niveluri.

La victorie, **doar Eter** revine la nivelul 1 și primește imediat cele 80 de niveluri de la Asterion. Devine permanent Eter Ω și are din start un atac mai puternic decât Eter la nivelul 20. Razele lovesc și dușmanii din jurul țintei. La nivelul 81 ai acces la **Z** pentru Aripi de foc. Urmează Sabie astrală la 100, Nemurire la 150 și Supernovă la 250. La nivelul 350, **T** oprește inamicii din apropiere și elimină proiectilele lor.

## Setări și seiful secret

Apasă **P** pentru setările profilului. Cu **G** comuți modelele detaliate. Cu **1** comuți Vibrant Visuals, cu **2** alegi zi, apus, noapte sau un ciclu de șase minute. Tastele **3–8** controlează muzica, efectele sonore, vibrația camerei, orientarea automată la atac, miniharta și afișarea daunelor. **9** schimbă limita de cadre între 30, 60 și 120 FPS, în funcție de ecran și de performanța laptopului.

După ce alegi salvarea, apasă **F1** sau **Fn + F1**. Dacă Mac-ul folosește F1 pentru luminozitate, merge și **⌥ + 1**. Tastează **777** și confirmă cu **Enter**. Primești 10.000 de bani virtuali și câte 5 niveluri pentru arma și puterea echipate, până la nivelul 500 pentru ambele. Dacă n-ai încă o putere, primești banii și nivelurile armei. Codul poate fi repetat. **Esc** închide seiful.

## Comenzi pe teren

| Taste | Acțiune |
| --- | --- |
| WASD / săgeți | Mers |
| Q și E / trage cu butonul drept | Rotește camera |
| Spațiu / Ctrl | Salt / alunecare |
| Clic stânga | Atac de bază. Mod bebe activează țintirea automată inclusiv la atacurile corp la corp. |
| 4 | Schimbi între armă și putere |
| 5 / 6 | Tehnicile armei ascunse sau de pe culmi |
| O / O apoi Tab | Continente / Insule |
| 0 | Scut solar pentru armura trezită |
| 7 / 8 / 9 | Trezirea rasei / armei / magiei |
| K apoi Tab | Meniul de trezire |
| P apoi Tab | Sensibilitate și cameră |
| Tab | Shift Lock pe teren, schimbare pagină în meniurile cu mai multe pagini |
| Shift | Eschivă |
| F | Zbor cu Dragon de la nivelul 450 sau undă de șoc cu celelalte puteri |
| Z / X / C / V | Abilități deblocate în funcție de raritate și de nivelul puterii |
| T | Dragon Alfa sau Timp oprit cu Eter Ω de la nivelul 350 |
| T de două ori rapid | Dragon Hibrid de la nivelul 350 |
| K | Lista abilităților și experiența |
| U în sat | Fierărie, apoi F pentru Nadir |
| R / H în sat | Rase / Portalul lui Asterion |
| I | Întoarcere în sat |
| M / M apoi Tab | Continent / Harta locală în Kitsu |
| J / Enter | Jurnal / Interacțiune |
| = / F2 | Atribute, rase și puteri salvate |
| F la un ghid din oraș | Vânătoare repetabilă |
| L / P | Salvări / Setări |
| P apoi F sau ← / → în oraș | Schimbi dificultatea pentru salvarea activă |
| T în Salvări sau Setări | Română / English |
| Q, W, E pe hartă | Urmărește jad, jar sau azur |
| B în afara satului, apoi clic stânga | Echipează târnăcopul și lovește filonul |
| Q, W, E în armurărie | Alege o rețetă de forjă |
| U la armurărie | Îmbunătățește arma selectată |
| G / B în sat | Gacha / Armurărie |
| N | Sunet pornit sau oprit |
| Esc | Închide meniul sau comută pauza |
| Ctrl + ⌘ + F | Ecran complet |
| ⌘ + Q | Ieșire |

Monștrii obișnuiți reapar după 26 de secunde și boșii după 90 de secunde, dacă te-ai îndepărtat de punctul lor de apariție. După înfrângere, apasă Enter sau I pentru a reveni în sat cu progresul păstrat.

## Salvare și verificare

Versiunea 12.1 citește și salvările versiunilor 4–12.0. Scrie separat în fișierele `slot-1.json`, `slot-2.json` și `slot-3.json` din `~/Library/Application Support/Kitsu/`. Fiecare profil își păstrează banii, puterile, rasa, armurile, sigiliile, inventarul, misiunile, portalurile, eliminările și setările. Salvările noi se creează la prima utilizare. La reîncărcare începi în sat și inamicii reapar. Jocul păstrează fișierul inițial `ascension.json` și îl importă o singură dată în primul slot.

Modelele și efectele sunt realizate în Swift și Metal. Coloana sonoră originală din prima versiune a fost creată cu Sound. Arhivele versiunilor 3–11.5 se păstrează separat de acest repository.

Cu Xcode instalat, din directorul Kitsu poți rula testele de logică, compilarea și verificările grafice. Verificările folosesc profiluri de test și scriu capturile în Imagini.

```sh
./test.sh
./build.sh
../Kitsu.app/Contents/MacOS/Kitsu --verify "$PWD/Imagini"
```

To compare rendering time across the village, Dragon and Fire Shower scenes at 1920 × 1164 on the same Mac, run the benchmark from the Kitsu source directory. It uses temporary gameplay state, skips window presentation and HUD drawing, and reports median and 95th percentile GPU times in milliseconds.

```sh
KITSU_RENDER_BENCH=1 ../Kitsu.app/Contents/MacOS/Kitsu --verify "$PWD/Imagini"
```

To check movement and render both Dragon forms in flight, run the following command after building the Mac app.

```sh
KITSU_MOTION=1 ../Kitsu.app/Contents/MacOS/Kitsu --verify "$PWD/Imagini"
```

Use **KITSU_MINING=1** for the forgery, mining, sale inventory, infusion and hidden vendor screens. Use **KITSU_JADE=1** for river, mountain path and cavern captures and the gate and map checks. Set **KITSU_COAST=1** in place of **KITSU_MOTION=1** to check the map, side quests, swimming and 400 m flight. Use **KITSU_TREASURE=1** to check village and tower markers, preview each type of location, and verify chest rewards on each continent.

### Metal benchmark on the M3 MacBook Air

Median GPU time in milliseconds across three runs of 180 measured frames per scene, with 20 warm-up frames per run. Lower values mean the GPU took less time to render a frame. These measurements exclude the HUD, display refresh, and loading a new map.

| Scene | 11.5 | 11.6 standard | 11.6 detailed | 11.7 standard | 11.7 detailed | 11.8 standard | 11.8 detailed | 11.9 standard | 11.9 detailed |
| --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| Kitsu Village | 7.70 | 3.83 | 4.27 | 4.20 | 5.29 | 4.46 | 5.15 | 4.70 | 4.75 |
| Alpha Dragon | 6.73 | 3.46 | 3.71 | 3.85 | 4.77 | 3.92 | 5.01 | 4.47 | 5.62 |
| Fire Shower | 5.38 | 2.96 | 3.27 | 3.30 | 2.86 | 3.30 | 2.86 | 3.61 | 2.99 |
