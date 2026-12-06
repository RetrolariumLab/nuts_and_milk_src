PYTHON ?= python
RLTOOL ?= rltool
export RLTOOL
# Resolve the verified Kit tools only when a build needs them.
CA65 ?= $(eval CA65 := $$(subst \,/,$$(shell $$(RLTOOL) build-tools path nes ca65)))$(CA65)
LD65 ?= $(eval LD65 := $$(subst \,/,$$(shell $$(RLTOOL) build-tools path nes ld65)))$(LD65)

REVISION ?= jp
OUT := build/revisions/$(REVISION)
ROM := $(OUT)/nuts-milk.nes
PROJECT ?= .retrolarium/$(REVISION)/nuts-milk-$(REVISION).rlj

.DEFAULT_GOAL := help
.PHONY: help split assets-check build verify verify-revisions prepare validate \
	studio-build studio-verify studio-check profile-check check lint format format-check hooks clean _revision _input

_revision:
	$(PYTHON) -c "import sys; sys.exit(0 if '$(REVISION)' == 'jp' else 'Unsupported revision: $(REVISION); expected jp')"

_input: _revision
	$(PYTHON) -c "import hashlib, json, sys; from pathlib import Path; image = next(x for x in json.loads(Path('assets/manifest.json').read_text())['images'] if x['id'] == '$(REVISION)'); path = Path(image['file']); data = path.read_bytes() if path.is_file() else b''; sys.exit(0 if len(data) == image['size'] and hashlib.sha1(data).hexdigest() == image['sha1'] else 'Missing or mismatched input: ' + image['file'])"

# Extraction overwrites private assets. Run once, or deliberately reset edits.
split: _revision
	$(RLTOOL) assets split --image $(REVISION)

assets-check: _revision
	$(RLTOOL) assets check --image $(REVISION)

# Always assemble the current source and assets; never prepare a Studio snapshot here.
build: assets-check
	$(PYTHON) -c "from pathlib import Path; Path('$(OUT)').mkdir(parents=True, exist_ok=True)"
	"$(CA65)" -I . -g -o "$(OUT)/nuts-milk.o" -l "$(OUT)/nuts-milk.lst" src/revisions/jp.asm
	"$(LD65)" -C config/linker/nrom128.cfg -o "$(ROM)" "$(OUT)/nuts-milk.o" \
		-Ln "$(OUT)/nuts-milk.lbl" -m "$(OUT)/nuts-milk.map" --dbgfile "$(OUT)/nuts-milk.dbg"

# Exact reconstruction is separate from checking a Studio project's currentness.
verify: build
	$(RLTOOL) assets verify --image $(REVISION) --built "$(ROM)"

# Japan is the only declared revision; a missing reference input is a failure.
verify-revisions: _input verify

prepare: _revision
	$(RLTOOL) studio prepare nuts_milk.rlj --revision $(REVISION)

validate: prepare
	$(RLTOOL) studio validate $(PROJECT)

studio-build: prepare
	$(RLTOOL) studio build $(PROJECT)

studio-verify: studio-build
	$(RLTOOL) studio verify $(PROJECT)

studio-check: _revision
	$(RLTOOL) studio check nuts_milk.rlj --revision $(REVISION)

# Compare native symbols with the fixed resource spans in the game profile.
profile-check: build
	$(RLTOOL) profile tables --check --revision $(REVISION)

# Explicit local functional scope; no security/ACL/race suites.
check: verify-revisions profile-check studio-check

lint format-check:
	$(RLTOOL) lint

format:
	$(RLTOOL) lint --fix

hooks:
	$(RLTOOL) hooks install --project .

clean:
	$(PYTHON) -c "import shutil; shutil.rmtree('build', ignore_errors=True)"

help:
	$(info Nuts & Milk Japan maintained source)
	$(info   make split                 extract assets once; overwrites local asset edits)
	$(info   make build / verify        build current source/assets; verify requires original bytes)
	$(info   make verify-revisions      verify all declared revisions; missing input fails)
	$(info   make prepare / validate / studio-build / studio-verify / studio-check)
	$(info   make assets-check / profile-check / check / lint / format / format-check / hooks / clean)
	$(info   Output: $(ROM); only REVISION=jp is supported)
	@exit 0
