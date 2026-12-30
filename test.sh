#!/bin/bash
set -eu
cd "$(dirname "$0")"
work=$(mktemp -d)
xcrun swiftc -swift-version 5 Sources/Arena.swift Sources/Traversal.swift Sources/Coast.swift Sources/Watershed.swift Sources/Outposts.swift Sources/SideQuests.swift Sources/World.swift Sources/Combat.swift Sources/Ascension.swift Sources/Chronicles.swift Sources/Quests.swift Sources/Rifts.swift Sources/Regalia.swift Sources/Language.swift Sources/Mining.swift Sources/Prospecting.swift Sources/TigerTrial.swift Sources/Legends.swift Sources/Expanse.swift Sources/Ascendant.swift Sources/Rewards.swift Sources/Progression.swift Sources/CloseCombat.swift Sources/Dragon.swift Sources/BattleRewards.swift Tests/main.swift -o "$work/KitsuTest"
"$work/KitsuTest"
unlink "$work/KitsuTest"
rmdir "$work"
