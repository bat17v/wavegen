import std.stdio;
import std.math;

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

void saveWav(string filename, float[] samples) {
    auto file = File(filename, "wb");

    WavHeader header;

    header.dataSize = cast(uint)(samples.length * float.sizeof);

    header.fileSize = cast(uint)(header.dataSize + WavHeader.sizeof - 8);

    file.rawWrite((&header)[0 .. 1]);

    file.rawWrite(samples);
}

void main() {
    float[] buffer = new float[FRAME_SIZE * NUM_FRAMES];

    foreach (frame; 0..NUM_FRAMES) {
        float morph = cast(float)frame / cast(float)(NUM_FRAMES - 1);

        foreach (i; 0..FRAME_SIZE) {
            float phase = (2.0f * PI * i) / FRAME_SIZE;

            // Модулятор 1 (октавой выше)
            //float mod1 = sin(phase * 2.0f) * (morph * 3.0f);

            // Модулятор 2 (на квинту через октаву, добавляет "металл" и злость)
            //float mod2 = sin(phase * 3.0f + mod1) * (morph * 1.5f);

            // Несущая волна (основной тон), фазу которой искривляют оба модулятора
            float smpl = sin(phase);

            smpl += sin(phase * 3) * sin(morph * 5 + 4);

            smpl += sin(phase * 2) * sin(-morph);

            //smpl += sin(phase * 5) * sin(morph * 2);

            if (0.7f < morph && morph < 0.9f) {
                smpl += sin(phase * 6) * sin((morph - 0.7f) / 0.2f);
            }
            
            if (i > 100) {
                //smpl += buffer[FRAME_SIZE * frame + i - 100];
            }

            buffer[FRAME_SIZE * frame + i] = smpl;
        }
    }

    saveWav("table.wav", buffer);
    writeln("Samples: ", buffer.length);
}
