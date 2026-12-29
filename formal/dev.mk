# Invoked by make dev. Never use this as an assurance receipt.
ROCQ ?= rocq
LOADPATH := $(shell grep '^-Q ' _CoqProject)
SOURCES := $(shell grep -E '^(theories|pilot)/[^[:space:]]+\.v$$' _CoqProject)
OBJECTS := $(SOURCES:.v=.vo)
.DELETE_ON_ERROR:
.PHONY: dev-all FORCE
dev-all: $(OBJECTS)
	@echo 'Development compile only. Run make check for full replay.'

# Preserve the timestamp unless the selected installation changes.
.dev-tool: FORCE
	@set -e; { command -v "$(ROCQ)"; $(ROCQ) --version; $(ROCQ) compile -where; } > $@.tmp; \
	if cmp -s $@.tmp $@; then rm $@.tmp; else mv $@.tmp $@; fi

# Let Rocq resolve logical names, imports and generated oracle modules.
.dev-deps.mk: _CoqProject $(SOURCES) .dev-tool dev.mk
	$(ROCQ) dep -f _CoqProject > $@.tmp && mv $@.tmp $@

include .dev-deps.mk

$(OBJECTS): .dev-tool _CoqProject dev.mk
%.vo: %.v
	@echo 'ROCQ $<'
	@set -e; case '$<' in \
	*Assumptions.v) \
		output=$$($(ROCQ) compile -q $(LOADPATH) $<); \
		printf '%s\n' "$$output"; \
		if [ -z "$$output" ] || printf '%s\n' "$$output" | grep -qvx 'Closed under the global context'; then \
			echo '$< failed the assumptions audit' >&2; rm -f $@; exit 1; \
		fi ;; \
	*) $(ROCQ) compile -q $(LOADPATH) $< ;; \
	esac
