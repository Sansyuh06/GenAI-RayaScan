import sys, fitz

try:
    doc = fitz.open(sys.argv[1])
    lines = []
    for i in range(len(doc)):
        lines.append(f"--- PAGE {i+1} ---")
        lines.append(doc[i].get_text())
        
    with open("parsed_ceremony.log", "w", encoding="utf-8") as f:
        f.write("\n".join(lines))
    print("Done")
except Exception as e:
    print("Error:", e)
