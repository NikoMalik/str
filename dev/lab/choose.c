#include <stdio.h>
#include "str_abi.h"

int main(void) {
    return puts(str_choose()->name) < 0;
}
