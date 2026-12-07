#ifndef MONITOR_INSTANCE_C_H
#define MONITOR_INSTANCE_C_H

#include <stdbool.h>
#include <stddef.h>

typedef enum {
    DECISION_ALLOW = 0,
    DECISION_DENY = 1
} decision_t;

typedef enum {
    ROLE_ADMIN = 0,
    ROLE_OPERATOR = 1,
    ROLE_VIEWER = 2
} role_t;

typedef enum {
    CMD_STATUS = 0,
    CMD_AUDIT = 1,
    CMD_BLOCK = 2,
    CMD_POLICY = 3,
    CMD_UNKNOWN = 4
} command_t;

typedef enum {
    OPT_NONE = 0,
    OPT_BLOCK_IP = 1,
    OPT_OTHER = 2
} option_t;

typedef enum {
    PROFILE_BASELINE = 0,
    PROFILE_TIGHTENED_BLOCK_ADMIN_ONLY = 1
} profile_t;

typedef struct {
    bool initialized;
    profile_t profile;
    unsigned long processed;
    decision_t last_decision;
} monitor_instance_t;

void monitor_instance_init(monitor_instance_t *state, profile_t profile);
decision_t monitor_instance_eval(monitor_instance_t *state,
                                 const char *raw_input,
                                 role_t role,
                                 command_t cmd,
                                 option_t opt,
                                 decision_t downstream_decision);

#endif
