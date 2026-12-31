.PHONY: setup demo status revert down
setup:  ; ./lab/setup.sh
demo:   ; ./scripts/demo-rollback.sh
status: ; ./scripts/status.sh
revert: ; ./scripts/manual-revert.sh "$(V)"
down:   ; ./lab/teardown.sh
