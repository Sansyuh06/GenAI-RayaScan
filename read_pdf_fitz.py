import sys
import fitz # PyMuPDF

try:
    doc = fitz.open(sys.argv[1])
    for i in range(len(doc)):
        page = doc[i]
        text = page.get_text()
        if text.strip():
            print(f"--- PAGE {i+1} ---")
            print(text)
except Exception as e:
    print("Error:", e)
