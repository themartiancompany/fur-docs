# SPDX-License-Identifier: AGPL-3.0

#    -----------------------------------------------------
#    Copyright © 2024, 2025, 2026  Pellegrino Prevete
#
#    All rights reserved
#    -----------------------------------------------------
#
#    This program is free software: you can redistribute
#    it and/or modify it under the terms of the
#    GNU Affero General Public License as published by
#    the Free Software Foundation, either version 3 of
#    the License, or (at your option) any later version.
#
#    This program is distributed in the hope that it
#    will be useful, but WITHOUT ANY WARRANTY;
#    without even the implied warranty of
#    MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.
#    See the GNU Affero General Public License for
#    more details.
#
#    You should have received a copy of the
#    GNU Affero General Public License
#    along with this program.
#    If not, see <https://www.gnu.org/licenses/>.

SHELL ?= bash
_VERSION ?= 0.0.0
_PROJECT=fur
_DATA_TYPE ?= docs
_GHPAGES_CUSTOM_DOMAIN ?= true
_DOMAIN_ROOT ?= humaninstrumentalityproject.org
_DOMAIN ?= $(_PROJECT).$(_DATA_TYPE).$(_DOMAIN_ROOT)
_DATA_DOMAIN ?= $(_PROJECT).$(_DATA_TYPE).$(_DOMAIN_ROOT)
_GITHUB_NS ?= themartiancompany
_GHPAGES_HTTP_URL ?= https://$(_GITHUB_NS).github.io/$(_PROJECT)-$(_DATA_TYPE)
_GHPAGES_DATA_HTTP_URL ?= https://$(_GITHUB_NS).github.io/$(_PROJECT)-data
_HTTP_URL ?= https://$(_DOMAIN)
_DATA_HTTP_URL ?= https://$(_DATA_DOMAIN)
HTML_GENERATOR ?= pandoc
PREFIX ?= /usr/local
DOC_DIR=$(DESTDIR)$(PREFIX)/share/doc/$(_PROJECT)
DATA_DIR=$(DESTDIR)$(PREFIX)/share/$(_PROJECT)
MAN_DIR?=$(DESTDIR)$(PREFIX)/share/man

DOCS_MD_FILES=\
  $(wildcard \
      *.md)

DOCS_RST_FILES=\
  $(wildcard \
      *.rst)

_INSTALL_FILE=\
  install \
    -vDm644
_INSTALL_EXE=\
  install \
    -vDm755
_INSTALL_DIR=\
  install \
    -vdm755

all: build-doc

install: install-doc install-man

build-doc:

	mkdir \
	  -p \
	  "build"; \
	if [[ -e "variables.rst" ]]; then \
	  sed \
	    "s/insert.version.here/$(_VERSION)/g" \
	    "variables.rst" > \
	    "build/variables.rst"; \
	fi; \
	_HTTP_URL="$(_HTTP_URL)"; \
	_DATA_HTTP_URL="$(_DATA_HTTP_URL)"; \
	if [[ "$(_GHPAGES_CUSTOM_DOMAIN)" == "true" ]]; then \
	  _HTTP_URL="$(_GHPAGES_HTTP_URL)"; \
	  _DATA_HTTP_URL="$(_GHPAGES_DATA_HTTP_URL)"; \
	fi; \
	if [[ -e "variables.rst" ]]; then \
	  sed \
	    "s|insert.domain.here|$${_HTTP_URL}|g" \
	    -i \
	    "build/variables.rst"; \
	fi; \
	sed \
	  "s|insert.data.domain.here|$${_DATA_HTTP_URL}|g" \
	  -i \
	  "build/variables.rst"; \
	cp \
	  -r \
	  "COPYING" \
	  $(DOCS_MD_FILES) \
	  $(DOCS_RST_FILES) \
	  *".html" \
	  *".tags" \
	  "build"; \
	for _file in *"tags.html"; do \
	  sed \
	    "s|insert.domain.here|$${_HTTP_URL}|g" \
	    -i \
	    "build/$${_file}"; \
	  sed \
	    "s|insert.data.domain.here|$${_DATA_HTTP_URL}|g" \
	    -i \
	    "build/$${_file}"; \
	done; \
	make \
	  build-doc-md-$(HTML_GENERATOR); \
	make \
	  build-doc-rst-$(HTML_GENERATOR); \
	cp \
	  "build/README.html" \
	  "build/index.html"; \
	rm \
	  -vf \
	  "$${PWD}/build/"*".tags" \
	  "$${PWD}/build/"*".tags.html" \
	  "$${PWD}/build/"*".md" \
	  "$${PWD}/build/"*".rst"

build-doc-md-docutils:

	cd \
	  "build"; \
	for _file in $(DOCS_MD_FILES); do \
	  _msg=( \
	    "Processing $${_file}" \
	  ); \
	  echo \
	    "$${_msg[*]}"; \
	  sed \
	    "s/.md)/.html)/g" \
	    -i \
	    "$${PWD}/$${_file}"; \
	  sed \
	    "s/.rst)/.html)/g" \
	    -i \
	    "$${PWD}/$${_file}"; \
	  rst2html \
	    "$${PWD}/$${_file}" \
	    "$${PWD}/$${_file%.md}.html"; \
	done

build-doc-md-pandoc:

	cd \
	  "build"; \
	for _file in $(DOCS_MD_FILES); do \
	  _msg=( \
	    "Processing $${_file}" \
	  ); \
	  echo \
	    "$${_msg[*]}"; \
	  sed \
	    "s/.md)/.html)/g" \
	    -i \
	    "$${PWD}/$${_file}"; \
	  sed \
	    "s/.rst)/.html)/g" \
	    -i \
	    "$${PWD}/$${_file}"; \
	  cat \
	    "$${PWD}/$${_file%.md}.tags" \
	    "$${PWD}/$${_file}" > \
	    "$${PWD}/$${_file%.md}.web.md"; \
	  pandoc \
	    --verbose \
	    -s \
	      "$${PWD}/$${_file%.md}.web.md" \
	    -H \
	      "$${PWD}/$${_file%.md}.tags.html" \
	    -H \
	      "dark-mode.html" \
	    -V \
	      title:"" \
	    -o \
	      "$${PWD}/$${_file%.md}.html"; \
	done

build-doc-rst-docutils:

	cd \
	  "build"; \
	for _file in $(DOCS_RST_FILES); do \
	  _msg=( \
	    "Processing $${_file}" \
	  ); \
	  echo \
	    "$${_msg[*]}"; \
	  rst2html \
	    "$${PWD}/$${_file}" \
	    "$${PWD}/$${_file%.rst}.html"; \
	done

build-doc-rst-pandoc:

	cd \
	  "build"; \
	for _file in $(DOCS_RST_FILES); do \
	  _msg=( \
	    "Processing $${_file}" \
	  ); \
	  echo \
	    "$${_msg[*]}"; \
	  rst2html \
	    "$${PWD}/$${_file}" \
	    "$${PWD}/$${_file%.rst}.html"; \
	  pandoc \
	    --verbose \
	    -s \
	      "$${PWD}/$${_file}" \
	    -H \
	      "$${PWD}/$${_file%.rst}.tags.html" \
	    -H \
	      "dark-mode.html" \
	    -o \
	      "$${PWD}/$${_file%.rst}.html"; \
	done

build-gh-pages:

	git \
	  clone \
	    "https://github.com/$(_GITHUB_NS)/$(_PROJECT)-$(_DATA_TYPE)" \
	    --branch \
	      "gh-pages" \
	    "build" || \
	true; \
	git \
	  init \
	    "build" \
	    --initial-branch \
	      "gh-pages" || \
	true; \
	make \
	  build-doc; \
	git \
	  -C \
	    "build" \
	  remote \
	    add \
	      "origin-$(_GITHUB_NS)" \
	      "github:$(_GITHUB_NS)/$(_PROJECT)-$(_DATA_TYPE)" || \
	true; \
	git \
	  -C \
	    "build" \
	  pull \
	    "origin-$(_GITHUB_NS)" \
	      "gh-pages" || \
	true; \
	cd \
	  "build"; \
	git \
	  add \
	    *".html" \
	    "COPYING"; \
	git \
 	  commit \
	    -a \
	    -S \
	    -m \
	    "Build HTML documentation." || \
	true

install-doc:

	$(INSTALL_FILE) \
	  $(MD_FILES) \
	  $(RST_FILES) \
	  -t \
	  $(DOC_DIR)

publish: publish-gh-pages

publish-gh-pages:

	make \
	  "build-gh-pages"; \
	cd \
	  "build"; \
	git \
	  push \
	    "origin-$(_GITHUB_NS)" \
	    "gh-pages" \
	    --force || \
	true

uninstall: uninstall-man

uninstall-man:

	for _file in $(MAN_FILES); do \
	  rm \
	    -vrf \
	    "$(MAN_DIR)/man1/$${_file%.rst}"; \
	done

_PHONY_TARGETS=\
  build-doc \
  build-doc-md-docutils \
  build-doc-md-pandoc \
  build-doc-rst-docutils \
  build-doc-rst-pandoc \
  build-gh-pages \
  install \
  install-doc \
  install-man \
  publish \
  publish-gh-pages \
  uninstall \
  uninstall-man

.PHONY: $(_PHONY_TARGETS)
