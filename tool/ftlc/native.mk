include GNUmakefile
native-ruby: $(OBJS) main.o $(shell cat native/objects) enc/encinit.o enc/libenc.a enc/libtrans.a
	$(CC) -O0 -w -fstack-protector-strong main.o $(shell cat native/objects) $(OBJS) enc/encinit.o $(addprefix enc/,$(shell ar t enc/libenc.a)) $(addprefix enc/trans/,$(shell ar t enc/libtrans.a)) $(MAINLIBS) -o $@
