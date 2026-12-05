DEPS="main.o extension.o"
redo-ifchange $DEPS
LDLIBS="$LDLIBS -lpthread"
$CC $LDFLAGS -o $3 $DEPS $objs $LOADLIBES $LDLIBS
