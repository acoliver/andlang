/* The portable seed predates the Windows implementations of the runtime
 * entry points. Its own header guard skips the common part of the current
 * runtime. A regenerated seed includes the guarded Windows part itself. */
#include "andlang.c"
#include "../stage0/runtime/andlang_rt.h"
