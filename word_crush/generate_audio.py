import wave
import math
import struct
import os

sample_rate = 44100

def make_wav(filename, duration, gen_sample_func):
    num_samples = int(sample_rate * duration)
    with wave.open(filename, 'w') as wav_file:
        wav_file.setnchannels(1)
        wav_file.setsampwidth(2)
        wav_file.setframerate(sample_rate)
        for i in range(num_samples):
            t = float(i) / sample_rate
            value = gen_sample_func(t, i, num_samples)
            sample = int(value * 32767.0)
            sample = max(-32768, min(32767, sample))
            wav_file.writeframes(struct.pack('h', sample))

os.makedirs('assets/audio', exist_ok=True)

# 1. Swipe (short pop)
def swipe(t, i, n):
    freq = 600 + (t * 2000)
    env = max(0, 1 - (i / n))**2
    return math.sin(2 * math.pi * freq * t) * env * 0.3
make_wav('assets/audio/swipe.wav', 0.1, swipe)

# 2. Match (pleasant chime)
def match_snd(t, i, n):
    env = max(0, 1 - (i / n))
    v1 = math.sin(2 * math.pi * 523.25 * t) # C5
    v2 = math.sin(2 * math.pi * 659.25 * t) # E5
    v3 = math.sin(2 * math.pi * 783.99 * t) # G5
    return ((v1 + v2 + v3) / 3.0) * env * 0.4
make_wav('assets/audio/match.wav', 0.6, match_snd)

# 3. Error (buzzer)
def error_snd(t, i, n):
    freq = 150
    env = max(0, 1 - (i / n))
    val = -1 if (t * freq % 1) < 0.5 else 1
    return val * env * 0.2
make_wav('assets/audio/error.wav', 0.3, error_snd)

# 4. Joker (magic shimmer)
def joker_snd(t, i, n):
    freq = 400 + math.sin(t * 50) * 200
    env = max(0, 1 - (i / n))
    return math.sin(2 * math.pi * freq * t) * env * 0.4
make_wav('assets/audio/joker.wav', 0.8, joker_snd)

# 5. BGM (very simple 4-chord loop, 8 seconds)
def bgm_snd(t, i, n):
    # C, F, Am, G
    chord_idx = int(t / 2) % 4
    if chord_idx == 0: freqs = [261.63, 329.63, 392.00] # C
    elif chord_idx == 1: freqs = [349.23, 440.00, 523.25] # F
    elif chord_idx == 2: freqs = [220.00, 261.63, 329.63] # Am
    else: freqs = [392.00, 493.88, 587.33] # G
    
    # Arpeggio
    arp_note = freqs[int(t * 8) % 3]
    arp = math.sin(2 * math.pi * arp_note * t) * 0.1
    
    # Pad
    pad = sum([math.sin(2 * math.pi * f * t) for f in freqs]) / 3.0 * 0.15
    
    # Soft fade in/out for loop seamlessness (optional)
    return arp + pad

make_wav('assets/audio/bgm.wav', 8.0, bgm_snd)

print("Generated all audio files!")
