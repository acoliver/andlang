#include <stddef.h>
#include <stdint.h>
#include <stdio.h>

#define CASES 256
#define TAPE_CELLS 4

static const char PROGRAM[] = ",>,<[>[->+>+<<]>>[-<<+>>]<<<-]>>.";
static const size_t PROGRAM_LEN = sizeof(PROGRAM) - 1;

static void build_jumps(size_t *jumps, size_t *stack) {
    size_t depth = 0;
    for (size_t ip = 0; ip < PROGRAM_LEN; ++ip) {
        if (PROGRAM[ip] == '[') {
            stack[depth++] = ip;
        } else if (PROGRAM[ip] == ']') {
            const size_t open = stack[--depth];
            jumps[ip] = open;
            jumps[open] = ip;
        }
    }
}

static uint8_t interpret(const size_t *jumps, const uint8_t input[2]) {
    uint8_t tape[TAPE_CELLS] = {0};
    size_t pointer = 0;
    size_t input_index = 0;
    uint8_t output = 0;

    for (size_t ip = 0; ip < PROGRAM_LEN; ++ip) {
        switch (PROGRAM[ip]) {
            case '>': ++pointer; break;
            case '<': --pointer; break;
            case '+': tape[pointer] = (uint8_t)(tape[pointer] + 1); break;
            case '-': tape[pointer] = (uint8_t)(tape[pointer] - 1); break;
            case '.': output = tape[pointer]; break;
            case ',': tape[pointer] = input[input_index++]; break;
            case '[':
                if (tape[pointer] == 0) ip = jumps[ip];
                break;
            case ']':
                if (tape[pointer] != 0) ip = jumps[ip];
                break;
            default: break;
        }
    }
    return output;
}

int main(void) {
    size_t jumps[sizeof(PROGRAM)] = {0};
    size_t stack[sizeof(PROGRAM)] = {0};
    build_jumps(jumps, stack);

    uint64_t checksum = 0;
    uint64_t weighted = 0;
    uint8_t first = 0;
    uint8_t last = 0;
    for (size_t case_index = 0; case_index < CASES; ++case_index) {
        const uint8_t input[2] = {
            (uint8_t)((case_index * 17 + 3) % 29 + 1),
            (uint8_t)((case_index * 11 + 5) % 31 + 1),
        };
        const uint8_t result = interpret(jumps, input);
        if (case_index == 0) first = result;
        last = result;
        checksum += result;
        weighted += (case_index + 1) * (uint64_t)result;
    }
    printf("cases=%d checksum=%llu weighted=%llu first=%u last=%u\n",
           CASES, (unsigned long long)checksum, (unsigned long long)weighted,
           (unsigned)first, (unsigned)last);
    return 0;
}
