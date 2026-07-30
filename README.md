# Fitnessism

A turn-based strategy prototype centered on family trees, kin selection, fitness expansion, and inbreeding crisis.

## Game Objectives

The current build uses a five-stage functional test quest. The hover quest panel in the family tree area on the left shows step-by-step instructions, costs, completion conditions, and expected outcomes:

1. **Help an individual**: Select a living individual, click "Help Selected Individual", and confirm that health and fertility are restored.
2. **Accept an outsider**: Click "Accept Outsider" and confirm the new individual has zero personal inbreeding and does not inherit the group's background inbreeding.
3. **Attempt reproduction**: Select a living individual aged 16–48, choose a mate, and reproduce; observe success rate, inbreeding, and outcome.
4. **Observe NPCs**: Run one NPC action pass and review each NPC's operation, score, rationale, and mutual mate-selection results.
5. **Consciousness transfer**: Select a living recipient with direct kinship; meet identity, fitness, and resource requirements, then execute; confirm the original body dies and the fitness gene identity is unchanged.

Completing each stage awards 2 action points and 18 resources, so you can test all systems in sequence.

Player actions do not complete quests immediately. You must click "End Player Phase and Advance One Turn" so other individuals act, five years of aging pass, deaths resolve, and disease and environment settle before a quest is confirmed.

## Getting Started

1. Each time you open the project or click "Restart", the initial three-person family tree is restored.
2. Right-click an individual and choose "Set as Protagonist".
3. Click "Start Game" on the right to lock the initial fitness baseline.
4. Left-click a living adult to set them as the current reproduction or help target.
5. Choose a mate on the right, adjust life investment, and execute actions.

You can also click "Auto-Demo All Features" on the right. It resets the current session and automatically:

1. Selects an initial child as the protagonist.
2. Helps a relative and advances 5 years.
3. Plays each NPC autonomous action in turn.
4. Accepts an outsider and advances again.
5. Selects the outsider and attempts reproduction.
6. Continues advancing age, death, and environment.
7. Finds a qualified recipient and performs consciousness transfer.
8. Shows kin-based resource inheritance after the original body dies.
9. Advances one turn and confirms all test quests.
10. After quests complete, auto-advances 3 more turns to show the system does not stop just because quests are done.

The right panel shows the current demo step and offers demo speed from 0.5× to 4×. At 2× and above, temporary text boxes beside NPC actions are hidden, keeping only borders and event log entries. To ensure a full walkthrough, the demo only tops up action points or resources to the minimum needed for the next operation when necessary; it does not mark quests complete directly.

The right panel provides "Start Game", "End Game", and "Restart":

- You cannot start without selecting a protagonist.
- You cannot change the protagonist after the game has started.
- End Game stops all actions and turn resolution.
- Restart clears the current session and restores the initial family tree.
- Fitness change always equals current fitness minus fitness at game start.

## Core Actions

- **Attempt reproduction**: Costs 2 action points and 22 resources. Success rate depends on both parties' health, fertility, reproduction investment, and offspring inbreeding coefficient.
- **Help selected individual**: Costs 1 action point and 12 resources; restores health and fertility.
- **Accept outsider**: Costs 2 action points and resources that increase with turn number; introduces an opposite-sex individual unrelated to the existing family tree.
- **Advance one turn**: All living individuals age; survival, disease, inbreeding crisis, and next-turn resources are resolved.

## Turn Playback

After clicking "End Player Phase and Advance One Turn", other individuals do not resolve instantly—they play out in sequence:

1. The current actor gets a cyan outline; the target gets a purple outline.
2. A temporary text box appears beside the actor's card showing the action, target, expected fitness delta, and main reason.
3. The temporary text box stays for about 0.75 seconds, then the action executes and disappears when state refreshes.
4. The right panel no longer lists each NPC action individually; only the event log keeps historical results.
5. After all individual actions finish, five years of aging, disease, death, and environment are resolved together.

## Resources

Resources belong to each body, not a shared population pool. Each card shows a resource bar from 0 to 100.

- Care or self-preservation: 12
- Reproduction: 22 per party
- Accept outsider: 30
- Consciousness transfer: 45
- Conserve energy: immediately restores 8

Each turn, the environment typically restores about 15–24 resources per living individual. Health affects resource efficiency; the player's intelligence investment raises the current body's recovery rate. After population exceeds 8, per-capita recovery gradually declines but never below 55% of normal, so the resource system cannot fully lock up. After consciousness transfer, the player uses the recipient body's existing resources.

When an individual dies, remaining resources are inherited by kin. For each living heir:

```text
Resources received
= Deceased's remaining resources
× R(deceased, that heir)
/ ΣR(deceased, all living heirs)
```

Individuals with zero kinship do not participate; if no living kin exist, resources are lost. Inheritance is strictly proportional, so heirs may temporarily exceed the normal 100 resource cap; environmental recovery does not erase this surplus. Natural death, player consciousness transfer, and NPC consciousness transfer all use the same inheritance rules.

## Consciousness Transfer

After selecting a candidate recipient, click "Evaluate and Attempt Transfer" on the right, or right-click the recipient and choose consciousness transfer.

- Compares direct kinship between protagonist and recipient, and global kinship vector overlap toward other individuals.
- The recipient agrees only if their expected fitness is not harmed; forced transfer is not possible.
- Transfer costs 3 action points and 45 resources, and requires protagonist fitness of at least 2.
- On success, the protagonist's original body dies immediately, the recipient's original consciousness ends, and only one protagonist consciousness remains.
- The current body determines age, health, and fertility; fitness is always computed from the gene identity of the original consciousness.
- Individuals with no direct kinship cannot undergo consciousness transfer.

## NPC Autonomous Decision Demo

After clicking "End Player Phase and Advance One Turn", each other living individual chooses one primary action:

- **Preserve self**: Restore self when death risk or health loss is high.
- **Care for kin**: Converts kinship-weighted fitness benefit from relatives staying alive.
- **Attempt reproduction**: Weighs success rate, age window, and offspring inbreeding cost; executes only when both parties mutually select each other.
- **Accept outsider**: When low-inbreeding mates are scarce and population is not full, introduces new genetic sources.
- **Consciousness transfer**: Aging or high-death-risk individuals attempt transfer when genetic interests align enough.
- **Conserve energy**: Take no action when expected benefit of other operations does not cover cost.

NPCs use the same simple principle:

```text
Action score
= Change in own future survival and reproduction opportunity
+ Σ(change in other individuals' benefit × kinship coefficient with actor)
− Opportunity cost of resources
− Inbreeding, rearing, and population crowding costs
```

The event log keeps NPC choices, scores, targets, and rejection reasons; live actions appear in temporary text boxes beside individuals. It is not fixed script: choices change as age, health, resources, kinship, and inbreeding shift.

Each NPC performs at most one primary action per turn. To keep simulation stable, each round allows at most 2 new offspring, 1 outsider, and 1 consciousness transfer; auto-reproduction stops when living population reaches 18, and reproduction still requires mutual mate selection.

Family tree editing is also constrained by action points:

- Manually create offspring: 2 action points.
- Add or remove individuals, create parents or mates, edit kinship: 1 action point.
- Move, rename, and view coefficients: no action point cost.

## Life Investment Allocation

- **Intelligence**: Increases personal resources gained from the environment next turn.
- **Survival**: Raises individual survival rate and offsets health loss.
- **Reproduction**: Raises reproduction success rate.

The three investment values auto-normalize to 100. Each benefit uses a diminishing marginal return curve.

## Inbreeding Crisis

- Offspring inbreeding coefficient equals half the parents' kinship coefficient.
- Inbreeding lowers reproduction success, initial health, and fertility.
- When population average inbreeding rises, population-wide health and fertility may decline.
- Accepting outsiders enables low-inbreeding pairings but consumes current resources.

## Individual Card Visuals

- Top left: life stage and actual age.
- Top right: "Safe, Caution, Danger, Critical" based on next-turn survival probability.
- Bottom "Health" bar: health value, using green, yellow-green, orange, and red in order.
- Bottom "Fertility" bar: fertility, using the same color tiers.
- Left inbreeding stripe and border: blue for safe, yellow for mild, orange for high risk, red for severe inbreeding.
- Deceased individuals: gray overlay, diagonal lines, and "Dead" status.

After selecting a mate, the right panel shows reproduction opportunity, offspring inbreeding tier, projected health, and projected fitness gain, while keeping exact numbers.

## Original Family Tree Features

Family tree editing, parent white-dot connections, offspring creation, node drag, one-click layout, kinship and inbreeding coefficient display—all remain. Arrow keys or WASD move the canvas; mouse wheel or right-side buttons zoom.

## Script Structure

- `scripts/family_tree_app.gd`: UI, family tree interaction, and game flow integration.
- `scripts/fitness_game_rules.gd`: Turn rules, resource gains, survival, reproduction, and crisis calculations.
- `scripts/npc_fitness_decision.gd`: NPC candidate actions and expected fitness scoring.
- `scripts/consciousness_transfer_rules.gd`: Consciousness identity, recipient benefit, and transfer conditions.
- `scripts/components/family_tree_view.gd`: Family tree connection drawing.
- `scripts/components/population_dot_hotspot.gd`: White-dot connection interaction.
- `scripts/population_layout_utils.gd`: Family tree layout utilities.
