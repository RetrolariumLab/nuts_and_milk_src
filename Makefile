RLTOOL ?= rltool
REVISION ?= jp
PROJECT ?= .retrolarium/$(REVISION)/nuts-milk-$(REVISION).rlj

.PHONY: help split prepare validate build verify verify-revisions studio-check format format-check
help:
	@echo "split / prepare / validate / build / verify / verify-revisions / studio-check / format / format-check"
	@echo "Only Japan is declared. Supply nuts-milk-j.nes; missing input fails."

split:
	$(RLTOOL) assets split --image $(REVISION)

prepare:
	$(RLTOOL) studio prepare nuts_milk.rlj --revision $(REVISION)

validate: prepare
	$(RLTOOL) studio validate $(PROJECT)

build: prepare
	$(RLTOOL) studio build $(PROJECT)

verify: build
	$(RLTOOL) studio verify $(PROJECT)

# studio check verifies every declared revision and does not skip missing ROMs.
verify-revisions:
	$(RLTOOL) studio check nuts_milk.rlj

studio-check:
	$(RLTOOL) studio check nuts_milk.rlj --revision $(REVISION)

format:
	$(RLTOOL) format

format-check:
	$(RLTOOL) format --check
