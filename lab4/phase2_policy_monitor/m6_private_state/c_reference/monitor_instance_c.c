#include "monitor_instance_c.h"

#include <string.h>

static bool is_safe_input(const char *raw_input) {
    size_t i;
    size_t n = strlen(raw_input);

    if (n > 256U) {
        return false;
    }

    for (i = 0; i < n; ++i) {
        char c = raw_input[i];
        if (c == ';' || c == '|' || c == '&' || c == '`' || c == '$') {
            return false;
        }
    }

    return true;
}

void monitor_instance_init(monitor_instance_t *state, profile_t profile) {
    state->initialized = true;
    state->profile = profile;
    state->processed = 0UL;
    state->last_decision = DECISION_DENY;
}

decision_t monitor_instance_eval(monitor_instance_t *state,
                                 const char *raw_input,
                                 role_t role,
                                 command_t cmd,
                                 option_t opt,
                                 decision_t downstream_decision) {
    decision_t result = DECISION_DENY;

    (void)opt;

    if (!state->initialized) {
        state->last_decision = DECISION_DENY;
        return DECISION_DENY;
    }

    if (!is_safe_input(raw_input)) {
        result = DECISION_DENY;
    } else if (state->profile == PROFILE_TIGHTENED_BLOCK_ADMIN_ONLY &&
               cmd == CMD_BLOCK &&
               role != ROLE_ADMIN) {
        result = DECISION_DENY;
    } else {
        result = downstream_decision;
    }

    state->processed += 1UL;
    state->last_decision = result;
    return result;
}
