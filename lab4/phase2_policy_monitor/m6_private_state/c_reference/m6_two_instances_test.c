#include "monitor_instance_c.h"

#include <stdio.h>
#include <stdlib.h>

static void check(int condition, const char *label) {
    if (!condition) {
        fprintf(stderr, "FAIL: %s\n", label);
        exit(1);
    }
    printf("PASS: %s\n", label);
}

int main(void) {
    monitor_instance_t baseline;
    monitor_instance_t tightened;

    monitor_instance_init(&baseline, PROFILE_BASELINE);
    monitor_instance_init(&tightened, PROFILE_TIGHTENED_BLOCK_ADMIN_ONLY);

    check(baseline.initialized, "baseline initialized");
    check(tightened.initialized, "tightened initialized");

    check(monitor_instance_eval(&baseline,
                                "block --ip 192.168.60.5",
                                ROLE_OPERATOR,
                                CMD_BLOCK,
                                OPT_BLOCK_IP,
                                DECISION_ALLOW) == DECISION_ALLOW,
          "baseline allows operator block");

    check(monitor_instance_eval(&tightened,
                                "block --ip 192.168.60.5",
                                ROLE_OPERATOR,
                                CMD_BLOCK,
                                OPT_BLOCK_IP,
                                DECISION_ALLOW) == DECISION_DENY,
          "tightened denies operator block");

    check(baseline.processed == 1UL, "baseline counter");
    check(tightened.processed == 1UL, "tightened counter");

    puts("M6 C two-instance test passed.");
    return 0;
}
