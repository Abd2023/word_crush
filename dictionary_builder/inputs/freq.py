import subprocess
import os

try:
    import wordfreq
except ImportError:
    subprocess.check_call(["pip", "install", "wordfreq"])
    import wordfreq

print("Writing frequency_top.txt...")
count = 0
with open('c:/fun_project/yazlab_2/dictionary_builder/inputs/frequency_top.txt', 'w', encoding='utf-8') as f:
    for w in wordfreq.top_n_list('tr', 80000):
        f.write(w + '\n')
        count += 1
print(f"Done writing {count} words.")
