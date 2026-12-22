---
name: Use this issue template
about: Please read https://github.com/and-rs/dainemo/blob/master/.github/CONTRIBUTING.md
title: ''
labels: ''
assignees: ''

---

### Issue description

Please read https://github.com/and-rs/dainemo/blob/master/.github/CONTRIBUTING.md
before opening an issue.

If you have upgraded, make sure your issue is not covered in the CHANGES file
for your version: https://raw.githubusercontent.com/and-rs/dainemo/master/CHANGES

Describe the problem and the steps to reproduce. Add a minimal Dianemo config if
necessary. Screenshots can be helpful, but no more than one or two.

Do not report bugs (crashes, incorrect behaviour) without reproducing on a Dianemo
built from the latest code in Git.

### Required information

Please provide the following information. These are **required**. Note that bug reports without logs may be ignored or closed without comment.

* Dianemo version (`dianemo -V`).
* Platform (`uname -sp`).
* Terminal in use (xterm, rxvt, etc).
* $TERM *inside* Dianemo (`echo $TERM`).
* $TERM *outside* Dianemo (`echo $TERM`).
* Logs from Dianemo (`dianemo -Ltest kill-server; dianemo -vv -Ltest -f/dev/null new`).
