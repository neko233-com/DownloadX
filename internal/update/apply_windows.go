package update

import (
	"os"
	"os/exec"
	"path/filepath"
	"strings"
	"syscall"
)

// Apply starts Windows Installer after this process exits.
func Apply(msiPath string) error {
	exe, err := os.Executable()
	if err != nil {
		return err
	}
	dir, err := os.UserCacheDir()
	if err != nil {
		dir = os.TempDir()
	}
	dir = filepath.Join(dir, "DownloadX")
	if err := os.MkdirAll(dir, 0755); err != nil {
		return err
	}
	script := filepath.Join(dir, "apply-update.cmd")
	quotedMSI := strings.ReplaceAll(msiPath, `"`, `""`)
	quotedExe := strings.ReplaceAll(exe, `"`, `""`)
	body := "@echo off\r\nping 127.0.0.1 -n 3 >nul\r\nmsiexec /i \"" + quotedMSI + "\" /passive /norestart\r\nstart \"\" \"" + quotedExe + "\"\r\ndel \"%~f0\" >nul 2>&1\r\n"
	if err := os.WriteFile(script, []byte(body), 0644); err != nil {
		return err
	}
	cmd := exec.Command("cmd.exe", "/c", script)
	cmd.SysProcAttr = &syscall.SysProcAttr{HideWindow: true, CreationFlags: 0x08000000}
	if err := cmd.Start(); err != nil {
		return err
	}
	return cmd.Process.Release()
}
func ApplyRequiresQuit() bool { return true }
