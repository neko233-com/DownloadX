package main

import (
	"errors"
	"os"
	"os/exec"
	"path/filepath"
	"strings"
)

func launchPlatformGUI() error {
	exe, err := os.Executable()
	if err != nil {
		return err
	}
	// The host is inside DownloadX.app/Contents/MacOS.
	bundle := filepath.Clean(filepath.Join(filepath.Dir(exe), "../.."))
	if !strings.HasSuffix(bundle, ".app") {
		return errors.New("native host is not inside DownloadX.app")
	}
	cmd := exec.Command("open", "-a", bundle)
	if err := cmd.Start(); err != nil {
		return err
	}
	return cmd.Process.Release()
}
