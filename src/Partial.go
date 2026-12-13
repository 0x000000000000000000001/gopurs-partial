package partial

func _CrashWith[A any](msg string) A {
	panic(msg)
}
