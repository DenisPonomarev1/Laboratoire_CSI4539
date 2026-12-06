#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <sys/wait.h>

#define MAX_LINE 4096

static int run_one_case(const char *cli_path, const char *input_line, FILE *report, int case_id) {
    char tmp_path[128];
    snprintf(tmp_path, sizeof(tmp_path), "/tmp/m7_input_case_%d.txt", case_id);

    FILE *tmp = fopen(tmp_path, "w");
    if (tmp == NULL) {
        return -1;
    }

    fprintf(tmp, "%s\n", input_line);
    fclose(tmp);

    char cmd[MAX_LINE + 256];
    snprintf(cmd, sizeof(cmd), "%s < %s > /tmp/m7_cli_out.txt 2>&1", cli_path, tmp_path);

    int status = system(cmd);
    int observed_deny = 0;
    if (status != -1 && WIFEXITED(status)) {
        observed_deny = (WEXITSTATUS(status) != 0);
    }

    fprintf(report, "M7_C_%02d,%s,%s\n", case_id, observed_deny ? "DENY" : "ALLOW", observed_deny ? "YES" : "NO");

    remove(tmp_path);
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

    fprintf(report, "case_id,observed,match\n");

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
