ROCQ ?= rocq
LOADPATH := -Q theories Core0
SOURCES := $(shell grep -E '^theories/[^[:space:]]+\.v$$' _CoqProject)
MODULES := $(patsubst theories/%.v,Core0.%,$(SOURCES))
AUDITS := theories/Assumptions.v theories/Core1Assumptions.v theories/Core2Assumptions.v theories/IndexAssumptions.v theories/ExitAssumptions.v theories/DeferredAssumptions.v theories/DestructionAssumptions.v theories/CapturesAssumptions.v theories/PanicsAssumptions.v theories/OriginsAssumptions.v theories/WitnessAssumptions.v

.PHONY: all check source-audit

# Replay all project sources, even if compiled artifacts already exist.
all: source-audit
	@set -e; for source in $(SOURCES); do \
		printf 'ROCQ %s\n' "$$source"; \
		case ' $(AUDITS) ' in \
			*" $$source "*) \
				output=$$($(ROCQ) compile -q $(LOADPATH) "$$source"); \
				printf '%s\n' "$$output"; \
				if [ "$$output" != 'Closed under the global context' ]; then \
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
