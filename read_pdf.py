import sys
from pypdf import PdfReader

try:
    reader = PdfReader(sys.argv[1])
    for i, page in enumerate(reader.pages):
        print(f"--- PAGE {i+1} ---")
        print(page.extract_text())
except Exception as e:
    print("Error:", e)
