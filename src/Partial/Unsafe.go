package unsafe

func _UnsafePartial[A any](f func(any) A) A {
	return f(nil)
}
