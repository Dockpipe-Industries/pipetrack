// SPDX-License-Identifier: Apache-2.0
#include <cstdio>

#if defined(_MSC_VER)
extern "C" long long classify(long long note);
#pragma comment(linker, "/alternatename:classify=PipeTrack.Pitch.Classify")
#elif defined(__APPLE__)
extern "C" long long classify(long long note) asm("_PipeTrack.Pitch.Classify");
#else
extern "C" long long classify(long long note) asm("PipeTrack.Pitch.Classify");
#endif

int main() {
    for (int note = -1; note <= 128; ++note) {
        int expected = 0;
        if (note < 36)
            expected = 1;
        else if (note > 96)
            expected = 2;

        const auto actual = classify(note);
        if (actual != expected) {
            std::fprintf(stderr, "Note %d classified as %lld, expected %d\n", note, actual, expected);
            return 1;
        }
    }
    std::puts("PipeTrack pitch range passed for all 128 MIDI notes and both out-of-range probes.");
    return 0;
}
