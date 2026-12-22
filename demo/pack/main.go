// Command pack turns the output of `fw export --target static --ssr` into files that work in any folder of a site.
//
// The export refers to its files from the root of the domain (/_fw/assets/...), and fw export refuses --base together with --ssr. The demo has a single
// page, so it is enough to make those addresses relative to the page. The command also removes what a plain static host does not use, and chooses the dark
// colours before the program has loaded.
package main

import (
	"compress/gzip"
	"flag"
	"fmt"
	"io"
	"io/fs"
	"log"
	"os"
	"path/filepath"
	"strings"
)

// early sets the colours of the reader's choice, or of the system, before the first paint. The page itself was drawn in light colours. The key and the
// attribute are those of the ModeToggle widget, which takes over when the program runs.
const early = `<script>(function(){var m;try{m=JSON.parse(localStorage.getItem("gwfw.mode"))}catch(e){}` +
	`if(m!=="light"&&m!=="dark")m=matchMedia("(prefers-color-scheme: dark)").matches?"dark":"light";` +
	`var e=document.querySelector("#app [data-theme]");if(e)e.setAttribute("data-theme",m)})()</script>`

const icon = `<link rel="icon" href="data:image/svg+xml,%3Csvg xmlns='http://www.w3.org/2000/svg' viewBox='0 0 16 16'%3E%3Crect width='16' height='16' rx='3' fill='%2317603F'/%3E%3Cpath d='M4 5h8M4 8h8M4 11h8M4 12.6h8' stroke='white' stroke-width='1'/%3E%3C/svg%3E">`

func main() {
	dir := flag.String("dir", "demo/dist", "folder with the exported files")
	flag.Parse()
	if err := pack(*dir); err != nil {
		log.Fatal(err)
	}
}

func pack(dir string) error {
	index := filepath.Join(dir, "index.html")
	b, err := os.ReadFile(index)
	if err != nil {
		return err
	}
	page, err := relative(string(b))
	if err != nil {
		return err
	}
	if err := os.WriteFile(index, []byte(page), 0o644); err != nil {
		return err
	}
	var raw, packed int64
	err = filepath.WalkDir(dir, func(p string, d fs.DirEntry, err error) error {
		if err != nil || d.IsDir() {
			return err
		}
		if ext := filepath.Ext(p); ext == ".br" || ext == ".gz" || d.Name() == "fw-prerender.json" {
			return os.Remove(p) // the host compresses by itself and does not read the manifest
		}
		n, z, err := sizes(p)
		raw, packed = raw+n, packed+z
		fmt.Printf("%9d bytes, %8d with gzip  %s\n", n, z, p)
		return err
	})
	fmt.Printf("%9d bytes, %8d with gzip  in all\n", raw, packed)
	return err
}

// relative rewrites the addresses in the page and adds the script and the icon. It fails when the page is not what this program expects.
func relative(page string) (string, error) {
	const root, end, head = `"/_fw/`, `</body>`, `</head>`
	if strings.Count(page, root) < 3 || strings.Count(page, end) != 1 || strings.Count(page, head) != 1 {
		return "", fmt.Errorf("the exported page has changed its form; look at demo/pack")
	}
	page = strings.ReplaceAll(page, root, `"./_fw/`)
	page = strings.Replace(page, head, icon+head, 1)
	// The script must come right after the program's root, which ends before the framework's own loading bar and scripts.
	const after = `<div class="fw-boot"`
	if strings.Count(page, after) != 1 {
		return "", fmt.Errorf("the exported page has no loading bar; look at demo/pack")
	}
	return strings.Replace(page, after, early+after, 1), nil
}

type counter int64

func (c *counter) Write(p []byte) (int, error) { *c += counter(len(p)); return len(p), nil }

func sizes(path string) (raw, packed int64, err error) {
	f, err := os.Open(path)
	if err != nil {
		return 0, 0, err
	}
	defer f.Close()
	var c counter
	z, err := gzip.NewWriterLevel(&c, gzip.BestCompression)
	if err != nil {
		return 0, 0, err
	}
	if raw, err = io.Copy(z, f); err != nil {
		return 0, 0, err
	}
	err = z.Close()
	return raw, int64(c), err
}
