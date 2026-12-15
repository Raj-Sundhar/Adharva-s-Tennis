class_name Shot
extends RefCounted
## Works out the launch velocity needed for the ball to land on a target spot.

## Velocity from p0 so the ball lands at `target` after exactly T seconds.
static func velocity_for(p0: Vector3, target: Vector3, T: float) -> Vector3:
	var g := Config.gravity
	return Vector3(
		(target.x - p0.x) / T,
		(target.y - p0.y + 0.5 * g * T * T) / T,
		(target.z - p0.z) / T)

## Same, but lengthens the flight (higher arc) until the ball clears the net.
static func velocity_clearing_net(p0: Vector3, target: Vector3, T_min: float, margin := 0.35) -> Vector3:
	var g := Config.gravity
	var T := T_min
	var v := velocity_for(p0, target, T)
	for i in 40:
		v = velocity_for(p0, target, T)
		if absf(v.z) < 0.001:
			break
		var tn := -p0.z / v.z                       # time when ball reaches the net plane
		if tn <= 0.0 or tn >= T:
			break                                   # not crossing the net at all
		var yn := p0.y + v.y * tn - 0.5 * g * tn * tn
		if yn >= Court.net_height_at(p0.x + v.x * tn) + margin:
			break
		T += 0.05
	return v
