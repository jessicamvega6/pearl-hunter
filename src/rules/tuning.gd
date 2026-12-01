class_name Tuning
extends RefCounted
## Gameplay numbers in one place. These are placeholders from
## OPEN_QUESTIONS.md and are expected to change during playtesting.

# Squid movement
const NORMAL_SWIM_SPEED := 240.0      # game px per second
const BOOST_SPEED_MULTIPLIER := 1.6
const ENERGY_DRAIN_PER_SECOND := 0.2  # 20% per second: 5 s of boost from full
const KEY_MOVE_SPEED := 420.0         # game px per second while Up or Down is held
const SQUID_SCREEN_X := 320.0         # how far from the left edge the squid stays
const SQUID_HALF_HEIGHT := 30.0       # keeps the whole squid inside the play area
const SQUID_HIT_SIZE := Vector2(78, 40)  # the box that touches fish, pearls and predators

# Eating fish
const FISH_ENERGY := 0.25  # +25% energy per fish
const FISH_INK := 1        # +1 ink charge per fish

# Entering the cave
const CAVE_LOOP_RADIUS := 90.0
const CAVE_LOOP_SECONDS := 1.1
const CAVE_LOOP_POP := 0.25  # how much bigger the squid gets at the top of the loop
const CAVE_SWIM_IN_SECONDS := 0.7
const CAVE_PAUSE_SECONDS := 0.3  # after the squid disappears, before Level Complete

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
