# Local edits only: make -j4 dev (see development.md). Keep check as the reference.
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

# Opt-in measurements only. Do not add these to 'check' or ordinary builds.
.PHONY: pilot-census pilot-cost
pilot-census:
	@test -n "$(ANDC)" || { echo 'supply ANDC=/path/to/self-hosted-compiler' >&2; exit 2; }
	@cd .. && python3 formal/pilot/report.py "$(abspath $(ANDC))" --check formal/pilot/report.json --check-rocq formal/pilot/ReportAssumptions.v
	@cd .. && "$(abspath $(ANDC))" run --error-format=short formal/pilot/census.and

# Bash provides time -p even on hosts without a separate time executable.
# Print sizes only after a successful forced replay. Exclude stale modules.
pilot-cost:
	@bash -c 'time -p "$$@"' _ "$(MAKE)" check-pilot
	@wc -c $(patsubst %.v,%.vo,$(filter pilot/%,$(SOURCES)))

# Development only. The reference check above always replays every source.
.PHONY: dev dev-clean
dev: source-audit
	+$(MAKE) -f dev.mk ROCQ="$(ROCQ)" dev-all

dev-clean:
	rm -f .dev-deps.mk .dev-deps.mk.tmp .dev-tool .dev-tool.tmp
	rm -f $(SOURCES:.v=.vo)
