/* ============================================================================
 * test_native.c - native (laptop) tests of the firmware C code
 * Owner: Tadi Lakshmi Sai Srinivas
 *
 * Built with the host compiler and -DG18_NATIVE; hardware is replaced by
 * native_platform.c. Expected values come from reference/sw_reference.py.
 * This checks the algorithms, the driver sequence and the protocol bytes.
 * It does not run on the RISC-V processor (that happens at integration).
 * Run from the package root:  build/native/test_native firmware/tests/data
 * ========================================================================== */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include "platform.h"
#include "workloads.h"
#include "accel_driver.h"
#include "measure.h"
#include "protocol.h"
#include "startup.h"
#include "native_platform.h"

static int failures = 0;
static int checks = 0;
static const char *data_dir;

#define CHECK(condition, ...)                                      \
    do {                                                           \
        checks++;                                                  \
        if (!(condition)) {                                        \
            failures++;                                            \
            printf("ERROR: " __VA_ARGS__);                         \
            printf("\n");                                          \
        }                                                          \
    } while (0)

/* ---- data files ------------------------------------------------------------ */
static void load_pixels(const char *name, uint8_t *pixels)
{
    char path[512];
    snprintf(path, sizeof(path), "%s/%s.txt", data_dir, name);
    FILE *file = fopen(path, "r");
    if (file == NULL) {
        printf("FAIL native_tests: cannot open %s\n", path);
        exit(1);
    }
    for (uint32_t i = 0; i < G18_IMG_PIXELS; i++) {
        // [INTEGRATION CHANGE] Read hex pixels | enforce one-hex-value-per-line golden format | original: int value; fscanf(file, "%d", &value)
        unsigned value;
        if (fscanf(file, "%x", &value) != 1) {
            printf("FAIL native_tests: %s is too short\n", path);
            exit(1);
        }
        pixels[i] = (uint8_t)value;
    }
    fclose(file);
}

typedef struct {
    char name[64];
    char image[32];
    filter_config config;
} test_case;

static int load_cases(test_case *cases, int maximum)
{
    char path[512];
    snprintf(path, sizeof(path), "%s/cases.txt", data_dir);
    FILE *file = fopen(path, "r");
    if (file == NULL) {
        printf("FAIL native_tests: cannot open %s\n", path);
        exit(1);
    }
    int count = 0;
    while (count < maximum) {
        test_case *c = &cases[count];
        int k[9];
        unsigned mode, shift, threshold;
        if (fscanf(file, "%63s %31s %u %u %u %d %d %d %d %d %d %d %d %d", c->name, c->image,
                   &mode, &shift, &threshold, &k[0], &k[1], &k[2], &k[3], &k[4], &k[5],
                   &k[6], &k[7], &k[8]) != 14) {
            break;
        }
        c->config.mode = mode;
        c->config.shift = shift;
        c->config.threshold = threshold;
        for (int i = 0; i < 9; i++) {
            c->config.coeff[i] = (int8_t)k[i];
        }
        count++;
    }
    fclose(file);
    return count;
}

static void copy_to_input(const uint8_t *pixels)
{
    volatile uint8_t *input = IMG_IN;
    for (uint32_t i = 0; i < G18_IMG_PIXELS; i++) {
        input[i] = pixels[i];
    }
}

/* ---- 1. dot product and mean ---------------------------------------------------- */
static void test_scalars(void)
{
    char path[512];
    // [INTEGRATION CHANGE] Select flat hex scalar data | follow the golden format | original: snprintf(path, sizeof(path), "%s/scalars.txt", data_dir);
    snprintf(path, sizeof(path), "%s/scalars.mem", data_dir);
    FILE *file = fopen(path, "r");
    if (file == NULL) {
        printf("FAIL native_tests: cannot open %s\n", path);
        exit(1);
    }
    uint8_t stored[G18_IMG_PIXELS];
    load_pixels("stored_in", stored);
    copy_to_input(stored);

    const int32_t a[8] = { 3, -7, 12, -1, 25, -30, 8, -4 };
    const int32_t b[8] = { -2, 5, 9, -11, 4, 7, -6, 13 };
    // [INTEGRATION CHANGE] Read flat hex scalar goldens | same values without mixed decimal/text records | original: while (fscanf(file, "%15s %ld", word, &first) == 2)
    unsigned golden[9];
    for (int i = 0; i < 9; i++) {
        if (fscanf(file, "%x", &golden[i]) != 1) {
            printf("FAIL native_tests: truncated scalar golden file\n");
            exit(1);
        }
    }
    CHECK((uint32_t)dot_product(a, b, 8) == golden[0], "dot product mismatch");
    for (int i = 1; i < 9; i += 2) {
        int32_t mean = image_mean(IMG_IN, G18_IMG_PIXELS, (int32_t)golden[i]);
        CHECK((uint32_t)mean == golden[i+1], "mean with divisor %u mismatch", golden[i]);
    }
    fclose(file);
}

/* ---- 2. software filters --------------------------------------------------------- */
static void test_filters(test_case *cases, int count)
{
    uint8_t input[G18_IMG_PIXELS];
    uint8_t expected[G18_IMG_PIXELS];
    char name[96];

    for (int i = 0; i < count; i++) {
        snprintf(name, sizeof(name), "%s_in", cases[i].image);
        load_pixels(name, input);
        snprintf(name, sizeof(name), "%s_out", cases[i].name);
        load_pixels(name, expected);
        copy_to_input(input);

        software_filter(IMG_IN, IMG_SW, &cases[i].config);
        uint32_t wrong = 0;
        for (uint32_t p = 0; p < G18_IMG_PIXELS; p++) {
            if (IMG_SW[p] != expected[p]) {
                wrong++;
            }
        }
        CHECK(wrong == 0, "software filter %s: %u pixels differ", cases[i].name, wrong);
    }
    printf("COVER software_filter cases=%d (Gaussian, sharpen, Sobel, custom)\n", count);
}

/* ---- 3. accelerator driver and comparison ------------------------------------------ */
static void test_driver(test_case *cases, int count)
{
    uint8_t input[G18_IMG_PIXELS];
    uint8_t expected[G18_IMG_PIXELS];
    char name[96];
    int custom_seen = 0;

    for (int i = 0; i < count; i++) {
        snprintf(name, sizeof(name), "%s_in", cases[i].image);
        load_pixels(name, input);
        snprintf(name, sizeof(name), "%s_out", cases[i].name);
        load_pixels(name, expected);
        copy_to_input(input);

        mock_reset();
        mock.hw_result = expected;
        mock.reported_cycles = 65802;
        comparison result = compare_filter(&cases[i].config);

        uint32_t config_expected = (cases[i].config.mode == G18_MODE_CUSTOM) ? 12u : 3u;
        CHECK(result.status == ACCEL_OK, "%s: driver status %d", cases[i].name, result.status);
        CHECK(result.mismatches == 0, "%s: %u mismatches", cases[i].name, result.mismatches);
        CHECK(result.hardware_cycles == 65802, "%s: CYCLES not read back", cases[i].name);
        CHECK(result.path_cycles > 0 && result.software_cycles > 0, "%s: timers not used", cases[i].name);
        CHECK(mock.starts == 1 && mock.start_while_busy == 0, "%s: START sequence wrong", cases[i].name);
        CHECK(mock.config_at_start == config_expected,
              "%s: %u configuration writes before START, expected %u",
              cases[i].name, mock.config_at_start, config_expected);
        CHECK(mock.mode == cases[i].config.mode && mock.shift == cases[i].config.shift &&
              mock.threshold == cases[i].config.threshold, "%s: registers not programmed", cases[i].name);
        if (cases[i].config.mode == G18_MODE_CUSTOM) {
            custom_seen = 1;
            for (int k = 0; k < 9; k++) {
                uint32_t sign_extended = (uint32_t)(int32_t)cases[i].config.coeff[k];
                CHECK(mock.coeff_raw[k] == sign_extended, "%s: COEFF[%d] written as %08x",
                      cases[i].name, k, mock.coeff_raw[k]);
            }
        }
    }
    CHECK(custom_seen, "no custom-kernel case was tested");

    /* Five wrong hardware pixels must be counted. */
    load_pixels("noise_in", input);
    load_pixels("noise_gauss_out", expected);
    copy_to_input(input);
    expected[100] ^= 1u; expected[200] ^= 1u; expected[300] ^= 1u; expected[400] ^= 1u; expected[500] ^= 1u;
    mock_reset();
    mock.hw_result = expected;
    comparison result = compare_filter(&cases[3].config);
    CHECK(result.mismatches == 5, "mismatch count %u, expected 5", result.mismatches);

    /* Timeout, busy and configuration errors. */
    accel_timing timing;
    filter_config gauss = { 0, 0, 128, { 0 } };
    mock_reset();
    mock.never_finish = 1;
    CHECK(accel_run(&gauss, 1000, &timing) == ACCEL_ERR_TIMEOUT, "timeout not detected");
    CHECK(mock.busy, "timeout must not abort hardware");
    mock.never_finish = 0;
    while (accel_collect(&timing) == ACCEL_IN_PROGRESS) { }


    mock_reset();
    mock.busy = 1;
    mock.never_finish = 1;
    CHECK(accel_configure(&gauss) == ACCEL_ERR_BUSY, "busy accelerator not detected");

    mock_reset();
    filter_config bad = { 5, 0, 128, { 0 } };
    CHECK(accel_configure(&bad) == ACCEL_ERR_CONFIG, "rejected configuration not detected");
    printf("COVER driver runs=%d timeout=1 busy=1 config_error=1 injected_mismatches=5\n", count + 1);
}

/* ---- 4. protocol ---------------------------------------------------------------------- */
static uint32_t out_u32(uint32_t position)
{
    return (uint32_t)mock.uart_out[position] | ((uint32_t)mock.uart_out[position + 1] << 8) |
           ((uint32_t)mock.uart_out[position + 2] << 16) | ((uint32_t)mock.uart_out[position + 3] << 24);
}

static void push_input(const uint8_t *bytes, uint32_t length)
{
    memcpy(&mock.uart_in[mock.uart_in_len], bytes, length);
    mock.uart_in_len += length;
}

static void test_protocol(test_case *cases, int count)
{
    uint8_t noise[G18_IMG_PIXELS];
    uint8_t expected_custom[G18_IMG_PIXELS];
    uint8_t expected_gauss[G18_IMG_PIXELS];
    const test_case *custom = NULL;

    for (int i = 0; i < count; i++) {
        if (strcmp(cases[i].name, "noise_custom_neg") == 0) {
            custom = &cases[i];
        }
    }
    CHECK(custom != NULL, "custom case missing");
    if (custom == NULL) {
        return;
    }
    load_pixels("noise_in", noise);
    load_pixels("noise_custom_neg_out", expected_custom);
    load_pixels("noise_gauss_out", expected_gauss);

    mock_reset();
    startup_results known = { 11u, 22u, 0u, { 1u, 2u, 3u } };
    protocol_set_startup(&known);

    /* P, T, U + image, F + coefficients */
    push_input((const uint8_t *)"PT", 2);
    push_input((const uint8_t *)"U", 1);
    push_input(noise, G18_IMG_PIXELS);
    uint8_t packet[10] = { 'F' };
    for (int k = 0; k < 9; k++) {
        packet[1 + k] = (uint8_t)custom->config.coeff[k];   /* two's complement */
    }
    push_input(packet, 10);
    for (int i = 0; i < 4; i++) {
        protocol_handle_one_command();
    }

    CHECK(memcmp(mock.uart_out, "P18!", 4) == 0, "ping reply wrong");
    CHECK(memcmp(&mock.uart_out[4], "TST1", 4) == 0, "TST1 tag wrong");
    CHECK(out_u32(8) == 11u && out_u32(12) == 22u && out_u32(16) == 0u &&
          out_u32(20) == 1u && out_u32(24) == 2u && out_u32(28) == 3u, "TST1 values wrong");
    CHECK(memcmp(&mock.uart_out[32], "UOK!", 4) == 0, "upload reply wrong");
    CHECK(memcmp(&mock.uart_out[36], "FOK!", 4) == 0, "coefficient reply wrong");
    CHECK(memcmp((const void *)IMG_IN, noise, G18_IMG_PIXELS) == 0, "uploaded image not in IMG_IN");

    /* R custom: mode 3, shift 3, threshold 300 (little-endian 0x012C) */
    uint32_t start = mock.uart_out_len;
    const uint8_t run_custom[5] = { 'R', 3, 3, 0x2C, 0x01 };
    push_input(run_custom, 5);
    mock.hw_result = expected_custom;
    mock.reported_cycles = 65802;
    protocol_handle_one_command();
    CHECK(mock.uart_out_len - start == 4 + 28 + (2 * G18_IMG_PIXELS), "RES1 length %u", mock.uart_out_len - start);
    CHECK(memcmp(&mock.uart_out[start], "RES1", 4) == 0, "RES1 tag wrong");
    CHECK(out_u32(start + 4) == 3u && out_u32(start + 8) == 300u && out_u32(start + 12) == 3u,
          "RES1 mode/threshold/shift echo wrong");
    CHECK(out_u32(start + 20) == 65802u, "RES1 accelerator cycles wrong");
    CHECK(out_u32(start + 28) == 0u, "RES1 mismatch count %u", out_u32(start + 28));
    CHECK(memcmp(&mock.uart_out[start + 32], expected_custom, G18_IMG_PIXELS) == 0, "RES1 software image wrong");
    CHECK(memcmp(&mock.uart_out[start + 32 + G18_IMG_PIXELS], expected_custom, G18_IMG_PIXELS) == 0, "RES1 hardware image wrong");
    for (int k = 0; k < 9; k++) {
        CHECK(mock.coeff_raw[k] == (uint32_t)(int32_t)custom->config.coeff[k], "uploaded COEFF[%d] wrong", k);
    }

    /* R Gaussian */
    start = mock.uart_out_len;
    const uint8_t run_gauss[5] = { 'R', 0, 4, 128, 0 };
    push_input(run_gauss, 5);
    mock.hw_result = expected_gauss;
    protocol_handle_one_command();
    CHECK(memcmp(&mock.uart_out[start + 32], expected_gauss, G18_IMG_PIXELS) == 0, "Gaussian software image wrong");

    /* Errors: bad mode, bad shift, unknown command */
    start = mock.uart_out_len;
    const uint8_t errors_in[11] = { 'R', 7, 0, 0, 0, 'R', 0, 32, 0, 0, '?' };
    push_input(errors_in, 11);
    uint32_t starts_before = mock.starts;
    protocol_handle_one_command();
    protocol_handle_one_command();
    protocol_handle_one_command();
    CHECK(memcmp(&mock.uart_out[start], "ERR1", 4) == 0 && out_u32(start + 4) == 1u, "bad mode reply");
    CHECK(memcmp(&mock.uart_out[start + 8], "ERR1", 4) == 0 && out_u32(start + 12) == 1u, "bad shift reply");
    CHECK(memcmp(&mock.uart_out[start + 16], "ERR1", 4) == 0 && out_u32(start + 20) == 2u, "unknown reply");
    CHECK(mock.starts == starts_before, "invalid R must not start the accelerator");
    CHECK(mock.uart_in_pos == mock.uart_in_len, "protocol did not consume exactly the sent bytes");
    printf("COVER protocol commands=P,T,U,F,R(custom),R(gauss),ERR1(1),ERR1(1),ERR1(2) bytes_out=%u\n",
           mock.uart_out_len);
}

/* ---- 5. start-up checks ----------------------------------------------------------------- */
static void test_startup(test_case *cases, int count)
{
    uint8_t stored[G18_IMG_PIXELS];
    uint8_t outputs[3][G18_IMG_PIXELS];
    const char *names[3] = { "stored_gauss_out", "stored_sharp_out", "stored_sobel_out" };
    (void)cases;
    (void)count;

    load_pixels("stored_in", stored);
    copy_to_input(stored);
    mock_reset();
    for (int m = 0; m < 3; m++) {
        load_pixels(names[m], outputs[m]);
        mock.hw_by_mode[m] = outputs[m];
    }
    startup_results results;
    run_startup_checks(&results, NULL);
    CHECK((int32_t)results.dot_product == -132, "start-up dot product %d", (int32_t)results.dot_product);
    CHECK(results.mismatches[0] == 0 && results.mismatches[1] == 0 && results.mismatches[2] == 0,
          "start-up mismatches %u %u %u", results.mismatches[0], results.mismatches[1], results.mismatches[2]);
    CHECK(mock.scratch[SCRATCH_DOT] == results.dot_product && mock.scratch[SCRATCH_MEAN] == results.image_mean,
          "scratch registers not written");
    CHECK(mock.starts == 3, "start-up should run the accelerator 3 times");
}

int main(int argc, char **argv)
{
    data_dir = (argc > 1) ? argv[1] : "firmware/tests/data";
    static test_case cases[64];
    int count = load_cases(cases, 64);
    if (count < 10) {
        printf("FAIL native_tests: only %d cases loaded\n", count);
        return 1;
    }

    mock_reset();
    test_scalars();
    test_filters(cases, count);
    test_driver(cases, count);
    test_protocol(cases, count);
    test_startup(cases, count);

    printf("COVER native checks=%d\n", checks);
    if (failures != 0) {
        printf("FAIL native_tests: %d of %d checks failed\n", failures, checks);
        return 1;
    }
    printf("PASS native_tests: %d checks (workloads, driver, protocol, start-up) on the native mock\n", checks);
    return 0;
}
