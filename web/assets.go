// Package web holds the built browser program of the portal, so that the server is one file.
package web

import (
	"embed"
	"io/fs"
)

// dist is filled by the build of web/client (see README.md). Without a build it holds only a placeholder, and the server sends pages that can be read
// but not used.
//
//go:embed all:dist
var dist embed.FS

// Assets returns the built files and whether there are any.
func Assets() (files fs.FS, built bool) {
	files, err := fs.Sub(dist, "dist")
	if err != nil {
		return dist, false
	}
	_, err = fs.Stat(files, "fw-manifest.json")
	return files, err == nil
}
