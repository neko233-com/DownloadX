//go:build !windows && !darwin

package update

import "errors"

func Apply(string) error      { return errors.New("updates are not supported on this platform") }
func ApplyRequiresQuit() bool { return false }
