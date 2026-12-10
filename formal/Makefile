ROCQ ?= rocq
LOADPATH := $(shell grep '^-Q ' _CoqProject)
SOURCES := $(shell grep -E '^(theories|pilot)/[^[:space:]]+\.v$$' _CoqProject)
MODULES := $(patsubst pilot/%.v,ContractPilot.%,$(patsubst theories/%.v,Core0.%,$(SOURCES)))
AUDITS := $(filter %Assumptions.v,$(SOURCES))

.PHONY: all check check-pilot source-audit

# Replay all project sources, even if compiled artifacts already exist.
all: source-audit
	@set -e; for source in $(SOURCES); do \
		printf 'ROCQ %s\n' "$$source"; \
		case ' $(AUDITS) ' in \
			*" $$source "*) \
				output=$$($(ROCQ) compile -q $(LOADPATH) "$$source"); \
				printf '%s\n' "$$output"; \
				if [ -z "$$output" ] || printf '%s\n' "$$output" | grep -qvx 'Closed under the global context'; then \
					printf '%s failed the assumptions audit\n' "$$source" >&2; exit 1; \
				fi ;; \
			*) $(ROCQ) compile -q $(LOADPATH) "$$source" ;; \
		esac; \
	done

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
	@printf '%s\n' 'ROCQ CHECK $(MODULES)'
	@$(ROCQ) check -silent $(LOADPATH) $(MODULES)
	@printf '%s\n' 'Independent kernel replay passed'

check-pilot:
	@$(MAKE) check SOURCES="$(filter pilot/%,$(SOURCES))" MODULES="$(filter ContractPilot.%,$(MODULES))"
