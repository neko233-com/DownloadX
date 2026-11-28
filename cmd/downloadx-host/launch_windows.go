//go:build windows

package main

import (
	"errors"
	"os"
	"os/exec"
	"path/filepath"
	"syscall"
)

const detachedProcess = 0x00000008
const createNewProcessGroup = 0x00000200

func configureProcess(cmd *exec.Cmd) {
	cmd.SysProcAttr = &syscall.SysProcAttr{
		HideWindow:    true,
		CreationFlags: detachedProcess | createNewProcessGroup,
	}
}

func launchPlatformGUI() error {
	name := "downloadx-gui.exe"
	if exe, err := os.Executable(); err == nil {
		path := filepath.Join(filepath.Dir(exe), name)
		if info, err := os.Stat(path); err == nil && !info.IsDir() {
			return startGUI(exec.Command(path))
		}
	}
	if path, err := exec.LookPath(name); err == nil {
		return startGUI(exec.Command(path))
	}
	return errors.New("downloadx-gui.exe was not found next to the native host")
}
func startGUI(cmd *exec.Cmd) error {
	configureProcess(cmd)
	if err := cmd.Start(); err != nil {
		return err
	}
	return cmd.Process.Release()
}
