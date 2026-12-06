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

# Predators. Speeds are multiples of the squid's normal speed.
const KILLER_WHALE_SPEED := 0.8
const SHARK_SPEED := 1.1
const DOLPHIN_SPEED := 1.5
const SEAL_SPEED := 1.5
const SEA_BIRD_DIVE_SPEED := 2.0
const FISHING_NET_FALL_SPEED := 0.5  # half the squid's normal speed
const PREDATOR_DRIFT_SPEED := 0.3   # swimming toward the squid's side before it sees the squid
const SHARK_SIGHT_RANGE := 200.0    # game px
const SHARK_HIT_SIZE := Vector2(140, 36)
const DOLPHIN_SIGHT_RANGE := 200.0
const DOLPHIN_HIT_SIZE := Vector2(150, 32)
const SEAL_SIGHT_RANGE := 200.0
const SEAL_HIT_SIZE := Vector2(130, 40)
const KILLER_WHALE_SIGHT_RANGE := 200.0
const KILLER_WHALE_HIT_SIZE := Vector2(310, 80)  # the largest body of any predator
const SEA_BIRD_FLOCK_MIN := 5
const SEA_BIRD_FLOCK_MAX := 8
const SEA_BIRD_HIT_SIZE := Vector2(34, 18)
const SEA_BIRD_DIVE_AHEAD_MIN := 200.0  # a bird starts its dive when the squid is this
const SEA_BIRD_DIVE_AHEAD_MAX := 520.0  # far behind it (each bird picks its own)
const FISHING_NET_SIZE := Vector2(380, 330)
const FISHING_NET_DROP_AHEAD := 1450.0  # the net drops when the squid is this far behind it
const FISHING_NET_REST_SECONDS := 1.0  # on the seabed before it's reeled up
const FISHING_NET_REEL_SPEED := 1.5    # x squid normal speed, when reeled back up
const CAUGHT_BOAT_SECONDS := 0.8       # the net hangs from the boat this long before Game Over
const REEL_UP_START_SECONDS := 0.6     # tangled in the net before it's reeled up past the levels
const REEL_UP_LEVEL_SECONDS := 1.0     # to rise past each level
const REEL_UP_HAUL_SECONDS := 1.2      # to haul the net up on the boat's crane

# Music
const LAST_PLAYFUL_MUSIC_LEVEL := 4  # levels 1-4 playful, 5-10 tense and mysterious

# Being eaten
const BLOOD_SECONDS := 3.0           # the blue blood cloud has faded by then
const DEATH_ANIMATION_SECONDS := 2.0 # then Game Over appears, over the thinning cloud
const GAME_OVER_SOUND_DELAY := 0.45  # the "wah-wah" follows the chomp after this long
const BLOOD_BLUE := Color("#3D4DF5")  # vivid ultramarine, used for nothing else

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
const INK_RANGE := 150.0  # radius of the ink cloud; predators touching it are stunned
const INK_CLOUD_SECONDS := 3.0  # how long the cloud stays and keeps stunning
const CAMOUFLAGE_SECONDS := 3.0
const CAMOUFLAGE_OPACITY := 0.1

# Defense cooldown
const BASE_DEFENSE_COOLDOWN := 3.0
const RAPID_USE_WINDOW := 10.0  # measured from the previous deployment
const COOLDOWN_GROWTH := 2.0
