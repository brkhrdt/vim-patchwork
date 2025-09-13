VADER_URL = https://github.com/junegunn/vader.vim.git
VADER_DIR = vader.vim

.PHONY: test clean

test: $(VADER_DIR)
	vim -Nu <(echo 'set rtp+=$(VADER_DIR)\nset rtp+=.') -c 'silent Vader! test/*' > /dev/null

$(VADER_DIR):
	git clone $(VADER_URL) $(VADER_DIR)

clean:
	rm -rf $(VADER_DIR)
