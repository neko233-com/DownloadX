package update

import "os/exec"

// Apply opens the verified disk image for the user to install in Finder.
func Apply(path string) error {
	cmd := exec.Command("open", path)
	if err := cmd.Start(); err != nil {
		return err
	}
	return cmd.Process.Release()
}
func ApplyRequiresQuit() bool { return false }
