ROCQ ?= rocq
LOADPATH := -Q theories Core0
SOURCES := $(shell grep -E '^theories/[^[:space:]]+\.v$$' _CoqProject)
AUDIT := theories/Assumptions.v

.PHONY: all check source-audit

# Replay all project sources, even if compiled artifacts already exist.
all: source-audit
	@set -e; for source in $(filter-out $(AUDIT),$(SOURCES)); do \
		printf 'ROCQ %s\n' "$$source"; \
		$(ROCQ) compile -q $(LOADPATH) "$$source"; \
	done
	@printf 'ROCQ %s\n' '$(AUDIT)'
	@output=$$($(ROCQ) compile -q $(LOADPATH) $(AUDIT)) || exit $$?; \
	printf '%s\n' "$$output"; \
	if [ "$$output" != 'Closed under the global context' ]; then \
		printf '%s\n' 'core0_safety failed the assumptions audit' >&2; exit 1; \
	fi

source-audit:
	@status=0; LC_ALL=C grep -REn --include='*.v' \
		'Admitted|Axiom|(^|[^[:alnum:]_])(admit|Parameters?)([^[:alnum:]_]|$$)' . \
		|| status=$$?; \
	case $$status in \
		1) printf '%s\n' 'Rocq source audit passed' ;; \
		0) printf '%s\n' 'Forbidden declaration or tactic in Rocq sources' >&2; exit 1 ;; \
		*) exit $$status ;; \
	esac

check: all
	@printf '%s\n' 'ROCQ CHECK Core0.Examples Core0.Assumptions'
	@$(ROCQ) check -silent $(LOADPATH) Core0.Examples Core0.Assumptions
	@printf '%s\n' 'Independent kernel replay passed'
