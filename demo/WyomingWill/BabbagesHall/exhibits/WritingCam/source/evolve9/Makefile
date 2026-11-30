# Makefile to compile everything

IOBJS=	header.h pix.h pix.c

TOBJS=	cross.o fitness.o ga.o geval.o global.o main.o mutate.o		\
	myeval.o run.o select.o shuffle.o term.o utility.o conv.o

OBJS=	${TOBJS} ${IOBJS}

.SUFFIXES: .c
.c.o:	$*.c
	cc -c $*.c

all: ${OBJS}
	cc -o gac cross.o fitness.o ga.o geval.o global.o main.o	\
	mutate.o myeval.o run.o select.o shuffle.o term.o utility.o	\
	conv.o -L/usr/X11R6/lib -lX11 -lm

${TOBJS}: header.h pix.h pix.c

print:
	imprint cross.c fitness.c ga.c geval.c global.c main.c mutate.c	\
	run.c select.c shuffle.c term.c utility.c conv.c pix.c pix.h header.h
