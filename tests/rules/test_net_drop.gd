extends GdUnitTestSuite
## Unit tests for NetDrop.


func test_it_waits_unseen_until_the_squid_is_close_behind() -> void:
	var drop := NetDrop.new(2000.0)
	drop.step(0.1, 2000.0 - Tuning.FISHING_NET_DROP_AHEAD - 1.0)
	assert_int(drop.state).is_equal(NetDrop.State.WAITING)
	assert_bool(drop.is_in_water()).is_false()
	assert_float(drop.bottom()).is_less(0.0)

	drop.step(0.1, 2000.0 - Tuning.FISHING_NET_DROP_AHEAD)
	assert_int(drop.state).is_equal(NetDrop.State.FALLING)


func test_it_falls_rests_on_the_seabed_then_is_reeled_out_of_sight() -> void:
	var drop := NetDrop.new(2000.0)
	drop.step(0.0, 2000.0)
	var states := {}
	for i in 900:
		drop.step(1.0 / 60.0, 2000.0)
		states[drop.state] = true
		if drop.state == NetDrop.State.RESTING:
			assert_float(drop.bottom()).is_equal(720.0)

	assert_bool(states.has(NetDrop.State.RESTING)).is_true()
	assert_bool(states.has(NetDrop.State.REELING)).is_true()
	assert_int(drop.state).is_equal(NetDrop.State.GONE)
