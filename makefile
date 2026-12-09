CSC ?= csc
CSCFLAGS ?=

PREFIX ?= /usr/local
LOCALD ?= /etc/local.d

TARGET = backbright
SRC = backbright.scm
PERMS = backbright-perms.start

.PHONY: all install uninstall clean

all: $(TARGET)

$(TARGET): $(SRC)
	$(CSC) $(CSCFLAGS) -o $@ $<

install: $(TARGET)
	mkdir -p $(DESTDIR)$(PREFIX)/bin
	install -m 755 $(TARGET) $(DESTDIR)$(PREFIX)/bin/$(TARGET)
	mkdir -p $(DESTDIR)$(LOCALD)
	install -m 755 $(PERMS) $(DESTDIR)$(LOCALD)/$(PERMS)

uninstall:
	rm -f $(DESTDIR)$(PREFIX)/bin/$(TARGET)
	rm -f $(DESTDIR)$(LOCALD)/$(PERMS)

clean:
	rm -f $(TARGET)

