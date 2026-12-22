SHELL := /usr/bin/env bash
TYPST ?= typst
FONT_PATH ?= $(HOME)/typst-fonts
EXPORT_DIR ?= export

COURSE_SOURCES := $(wildcard courses/*.typ)
BLOG_SOURCES := $(wildcard blog/*.typ)
COURSE_PDFS := $(patsubst courses/%.typ,$(EXPORT_DIR)/courses/%.pdf,$(COURSE_SOURCES))
BLOG_PDFS := $(patsubst blog/%.typ,$(EXPORT_DIR)/blog/%.pdf,$(BLOG_SOURCES))

.PHONY: gen build check-dhall check-typst check clean

gen:
	./scripts/generate_yml.sh

$(EXPORT_DIR)/courses/%.pdf: courses/%.typ
	@mkdir -p $(dir $@)
	$(TYPST) compile --root . --font-path "$(FONT_PATH)" $< $@

$(EXPORT_DIR)/blog/%.pdf: blog/%.typ
	@mkdir -p $(dir $@)
	$(TYPST) compile --root . --font-path "$(FONT_PATH)" $< $@

build: $(COURSE_PDFS) $(BLOG_PDFS)

check-dhall:
	@diff -u config/yaml/courses.yml <(dhall-to-yaml-ng --preserve-null --generated-comment --file ./config/dhall/courses.dhall)
	@diff -u doc/contributors.yml <(dhall-to-yaml-ng --preserve-null --generated-comment --file ./config/dhall/authors.dhall)

check-typst:
	@set -e; for f in $(COURSE_SOURCES) $(BLOG_SOURCES); do \
		echo "Checking $$f..."; \
		$(TYPST) compile --root . --font-path "$(FONT_PATH)" -f pdf "$$f" /dev/null; \
	done

check: check-dhall check-typst

clean:
	rm -rf "$(EXPORT_DIR)"
