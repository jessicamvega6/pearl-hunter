class_name Tuning
extends RefCounted
## Gameplay numbers in one place. These are placeholders from
## OPEN_QUESTIONS.md and are expected to change during playtesting.

# Touch input
const HOLD_TO_BOOST_SECONDS := 0.3
const HOLD_SLOP_PIXELS := 20.0  # how far a finger can drift and still count as a hold

# Defenses
const MAX_INK_CHARGES := 3
const INK_STUN_SECONDS := 3.0
const CAMOUFLAGE_SECONDS := 3.0
const CAMOUFLAGE_OPACITY := 0.1

# Defense cooldown
const BASE_DEFENSE_COOLDOWN := 3.0
const RAPID_USE_WINDOW := 10.0  # measured from the previous deployment
const COOLDOWN_GROWTH := 2.0
