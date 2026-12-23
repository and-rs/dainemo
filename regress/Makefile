TESTS!= echo *.sh
LOGDIR=logs
TEST_TMUX?=../dainemo
REGRESS_TMUX=$(abspath $(TEST_TMUX))
TEST_COMMAND=$(abspath $(LOGDIR))/test-tmux

# These tests exercise the normal-mode label too, so use the real defaults.
pane-indicator.sh floating-pane-copy-position.sh: TEST_COMMAND=$(REGRESS_TMUX)

.PHONY: all prepare $(TESTS)

all: prepare $(TESTS)
	@failed=0; failures=; \
	for test in $(TESTS); do \
		base=$${test##*/}; \
		log="$(LOGDIR)/$${base%.sh}.log"; \
		if [ -f "$$log" ]; then \
			failed=1; \
			failures="$$failures $$test"; \
		fi; \
	done; \
	if [ "$$failed" -ne 0 ]; then \
		echo; \
		echo "failures:"; \
		for test in $$failures; do \
			echo " $$test"; \
		done; \
	else \
		rm -f "$(LOGDIR)/test-tmux" "$(LOGDIR)/dainemo" "$(LOGDIR)/no-pane-indicator.conf"; \
		rmdir "$(LOGDIR)" 2>/dev/null || true; \
	fi; \
	exit $$failed

prepare:
	@mkdir -p "$(LOGDIR)"
	@rm -f "$(LOGDIR)"/*.log
	@cp test-tmux no-pane-indicator.conf "$(LOGDIR)/"
	@ln -sf "$(REGRESS_TMUX)" "$(LOGDIR)/dainemo"

$(TESTS): prepare
	@base="$@"; base=$${base##*/}; \
	log="$(LOGDIR)/$${base%.sh}.log"; \
	start=$$(date +%s); \
	env -i TEST_TMUX="$(TEST_COMMAND)" LC_CTYPE=C.UTF-8 MallocNanoZone=0 SHELL=/bin/sh \
	    sh -x "$@" >"$$log" 2>&1; \
	result=$$?; \
	end=$$(date +%s); \
	case $$result in \
	0) \
		rm -f "$$log"; \
		printf '%-40s PASS (%ss)\n' "$@" "$$((end - start))" ;; \
	101) \
		rm -f "$$log"; \
		printf '%-40s SKIP (%ss)\n' "$@" "$$((end - start))" ;; \
	*) \
		printf '%-40s FAIL (%ss)\n log: %s\n' \
		    "$@" "$$((end - start))" "$$log" ;; \
	esac
