import urllib.request
import gzip
import os

url = "https://raw.githubusercontent.com/hermitdave/FrequencyWords/master/content/2016/tr/tr_50k.txt"
output_path = "assets/dictionary/turkish_words.txt.gz"

valid_chars = set("abcçdefgğhıijklmnoöprsştuüvyz")

def tr_upper(word):
    # Basic replication of trUpper for saving in uppercase matching what's written on tiles
    out = ""
    for c in word:
        if c == 'i': out += 'İ'
        elif c == 'ı': out += 'I'
        elif c == 'ğ': out += 'Ğ'
        elif c == 'ü': out += 'Ü'
        elif c == 'ş': out += 'Ş'
        elif c == 'ö': out += 'Ö'
        elif c == 'ç': out += 'Ç'
        else: out += c.upper()
    return out

print("Downloading frequency dictionary...")
req = urllib.request.Request(url, headers={'User-Agent': 'Mozilla/5.0'})
with urllib.request.urlopen(req) as response:
    lines = response.read().decode('utf-8').splitlines()

valid_words = []
for line in lines:
    parts = line.strip().split()
    if len(parts) >= 1:
        word = parts[0].lower() # ensuring consistent lower
        if len(word) >= 3 and len(word) <= 12:
            if all(c in valid_chars for c in word):
                valid_words.append(tr_upper(word))
        
        if len(valid_words) >= 8000:
            break

print(f"Extracted {len(valid_words)} common valid Turkish words.")

os.makedirs('assets/dictionary', exist_ok=True)
with gzip.open(output_path, 'wt', encoding='utf-8') as f:
    for w in valid_words:
        f.write(w + "\n")

print(f"Saved optimized dictionary to {output_path} successfully!")
