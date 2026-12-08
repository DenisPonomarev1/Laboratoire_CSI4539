#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <sys/wait.h>

#define MAX_LINE 4096

static const char *detect_decision(const char *output_path) {
    static char line[MAX_LINE];
    FILE *fp = fopen(output_path, "r");

    if (fp == NULL) {
        return "ERROR";
    }

    while (fgets(line, sizeof(line), fp)) {
        if (strncmp(line, "DECISION=DENY", 13) == 0) {
            fclose(fp);
            return "DENY";
        }
        if (strncmp(line, "DECISION=ALLOW", 14) == 0) {
            fclose(fp);
            return "ALLOW";
        }
        if (strncmp(line, "DECISION=ERROR", 14) == 0) {
            fclose(fp);
            return "ERROR";
        }
    }

    fclose(fp);
    return "ERROR";
}

static int output_has_marker(const char *output_path, const char *marker) {
    static char line[MAX_LINE];
    FILE *fp = fopen(output_path, "r");
    size_t marker_length = strlen(marker);

    if (fp == NULL) {
        return 0;
    }

    while (fgets(line, sizeof(line), fp)) {
        if (strncmp(line, marker, marker_length) == 0) {
            fclose(fp);
            return 1;
        }
    }

    fclose(fp);
    return 0;
}

static int run_one_case(const char *cli_path, const char *input_line, FILE *report, int case_id) {
    char tmp_path[128];
    char out_path[128];
    snprintf(tmp_path, sizeof(tmp_path), "/tmp/m7_input_case_%d.txt", case_id);
    snprintf(out_path, sizeof(out_path), "/tmp/m7_cli_out_case_%d.txt", case_id);

    FILE *tmp = fopen(tmp_path, "w");
    if (tmp == NULL) {
        return -1;
    }

    fprintf(tmp, "%s\n", input_line);
    fclose(tmp);

    char cmd[MAX_LINE + 256];
    snprintf(cmd, sizeof(cmd), "%s < %s > %s 2>&1", cli_path, tmp_path, out_path);

    int status = system(cmd);
    const char *decision = detect_decision(out_path);
    int audit_logged =
        output_has_marker(out_path, "AUDIT_LOGGED=YES") &&
        output_has_marker(out_path, "AUDIT_DECISION=DENIED");
    int decision_is_deny = strcmp(decision, "DENY") == 0;
    int observed_deny = decision_is_deny && audit_logged;
    if (status != -1 && WIFEXITED(status)) {
        if (!decision_is_deny && WEXITSTATUS(status) == 0 && strcmp(decision, "ALLOW") != 0) {
            decision = "ERROR";
        }
    } else {
        decision = "ERROR";
        observed_deny = 0;
        audit_logged = 0;
    }

    fprintf(report, "M7_C_%02d,%s,%s,%s,%s\n",
        case_id,
        decision,
        observed_deny ? "YES" : "NO",
        decision_is_deny ? "DENY" : (strcmp(decision, "ALLOW") == 0 ? "ALLOW" : "ERROR"),
        audit_logged ? "YES" : "NO");

    remove(tmp_path);
    remove(out_path);
    return observed_deny ? 0 : 1;
}

int main(int argc, char **argv) {
    if (argc != 4) {
        fprintf(stderr, "Usage: replay_corpus_c <cli_path> <corpus_path> <report_out>\n");
        return 2;
    }

    const char *cli_path = argv[1];
    const char *corpus_path = argv[2];
    const char *report_path = argv[3];

    FILE *corpus = fopen(corpus_path, "r");
    FILE *report = fopen(report_path, "w");
    char line[MAX_LINE];
    int case_id = 0;
    int failures = 0;

    if (!corpus || !report) {
        fprintf(stderr, "Failed to open corpus or report file.\n");
        if (corpus) fclose(corpus);
        if (report) fclose(report);
        return 2;
    }

    fprintf(report, "case_id,decision,match,observed,audit_logged\n");

    while (fgets(line, sizeof(line), corpus)) {
        size_t len = strlen(line);
        while (len > 0 && (line[len - 1] == '\n' || line[len - 1] == '\r')) {
            line[--len] = '\0';
        }
        if (len == 0 || line[0] == '#') {
            continue;
        }

        case_id += 1;
        if (run_one_case(cli_path, line, report, case_id) != 0) {
            failures += 1;
        }
    }

    fclose(corpus);
    fclose(report);

    printf("TOTAL_CASES=%d\n", case_id);
    printf("MISMATCHES=%d\n", failures);

    return failures == 0 ? 0 : 1;
}
