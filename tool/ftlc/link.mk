include GNUmakefile
ftlc-ruby: $(OBJS) main.o dmyext.o enc/encinit.o enc/libenc.a enc/libtrans.a
	$(CC) -O0 -w -fstack-protector-strong main.o dmyext.o $(OBJS) enc/encinit.o $(addprefix enc/,$(shell ar t enc/libenc.a)) $(addprefix enc/trans/,$(shell ar t enc/libtrans.a)) $(MAINLIBS) -o $@
