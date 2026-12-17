import std.stdio;
import std.math;
import std.random;
import std.algorithm;

enum FRAME_SIZE = 2048;
enum NUM_FRAMES = 64;
enum SAMPLE_RATE = 48_000;

align(1) struct WavHeader {
    char[4] riff = "RIFF";
    uint fileSize;
    char[4] wave = "WAVE";
    char[4] fmt = "fmt ";
    uint fmtSize = 16;
    ushort audioFormat = 3;
    ushort numChannels = 1;
    uint sampleRate = SAMPLE_RATE;
    uint byteRate = SAMPLE_RATE * 4;
    ushort blockAlign = 4;
    ushort bitsPerSample = 32;
    char[4] data = "data";
    uint dataSize;
}

align(1) struct WtHeader {
    char[4] vawt = "vawt";
    uint waveSize = FRAME_SIZE;
    ushort waveCount = NUM_FRAMES;
    ushort flags = 0;
}

void saveWav(string filename, float[] samples) {
    auto file = File(filename, "wb");

    WavHeader header;

    header.dataSize = cast(uint)(samples.length * float.sizeof);

    header.fileSize = cast(uint)(header.dataSize + WavHeader.sizeof - 8);

    file.rawWrite((&header)[0 .. 1]);

    file.rawWrite(samples);
}

void saveWt(string filename, float[] samples) {
    auto file = File(filename, "wb");

    WtHeader header;

    file.rawWrite((&header)[0 .. 1]);

    file.rawWrite(samples);
}

void main() {
    float[] buffer = new float[FRAME_SIZE * NUM_FRAMES];
    
    int[][] coef = new int[][](20, 2);

    foreach (harm; 0..20) {
        coef[harm][0] = cast(int)(uniform01() * 10);
        coef[harm][1] = cast(int)(uniform01() * 10);
    }

    float mx = 0.0f;

    foreach (frame; 0..NUM_FRAMES) {
        float morph = cast(float)frame / cast(float)(NUM_FRAMES - 1);

        foreach (i; 0..FRAME_SIZE) {
            float phase = (2.0f * PI * i) / FRAME_SIZE;

            // float smpl = sin(pow(phase, 1 + 2 * morph));
            float smpl = 0.0f;

            foreach (harm; 1..20) {
                smpl += sin(phase * harm + sin(phase * coef[harm][0]) * sin(morph * coef[harm][1]));
            }

            buffer[FRAME_SIZE * frame + i] = smpl;
            mx = max(mx, smpl);
        }
    }

    saveWav("table.wav", buffer);
    saveWt("table.wt", buffer);
    writeln("Samples: ", buffer.length);
    writeln("Mx: ", mx);
}
