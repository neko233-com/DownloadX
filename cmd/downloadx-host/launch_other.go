//go:build !windows && !darwin

package main

import "errors"

func launchPlatformGUI() error { return errors.New("GUI launch is unsupported on this platform") }
